(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-not-verified (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-expired (err u107))

(define-data-var next-farm-id uint u1)
(define-data-var next-credit-id uint u1)
(define-data-var reward-rate uint u10)
(define-data-var verification-fee uint u1000000)

(define-map farms
    uint
    {
        owner: principal,
        location: (string-ascii 100),
        size: uint,
        carbon-capacity: uint,
        verified: bool,
        registration-height: uint,
    }
)

(define-map carbon-credits
    uint
    {
        farm-id: uint,
        amount: uint,
        verified: bool,
        verification-date: uint,
        expiry-height: uint,
        price: uint,
        for-sale: bool,
    }
)

(define-map farmer-balances
    principal
    uint
)
(define-map verifier-status
    principal
    bool
)
(define-map credit-ownership
    uint
    principal
)
(define-map pending-verifications
    uint
    principal
)

(define-public (register-farm
        (location (string-ascii 100))
        (size uint)
        (carbon-capacity uint)
    )
    (let ((farm-id (var-get next-farm-id)))
        (asserts! (> size u0) err-invalid-amount)
        (asserts! (> carbon-capacity u0) err-invalid-amount)
        (map-set farms farm-id {
            owner: tx-sender,
            location: location,
            size: size,
            carbon-capacity: carbon-capacity,
            verified: false,
            registration-height: stacks-block-height,
        })
        (var-set next-farm-id (+ farm-id u1))
        (ok farm-id)
    )
)

(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set verifier-status verifier true)
        (ok true)
    )
)

(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-delete verifier-status verifier)
        (ok true)
    )
)

(define-public (verify-farm (farm-id uint))
    (let (
            (farm (unwrap! (map-get? farms farm-id) err-not-found))
            (is-verifier (default-to false (map-get? verifier-status tx-sender)))
        )
        (asserts! is-verifier err-unauthorized)
        (asserts! (not (get verified farm)) err-already-exists)
        (map-set farms farm-id (merge farm { verified: true }))
        (map-set pending-verifications farm-id tx-sender)
        (ok true)
    )
)

(define-public (mint-carbon-credits
        (farm-id uint)
        (amount uint)
        (expiry-blocks uint)
    )
    (let (
            (farm (unwrap! (map-get? farms farm-id) err-not-found))
            (credit-id (var-get next-credit-id))
            (expiry-height (+ stacks-block-height expiry-blocks))
        )
        (asserts! (is-eq tx-sender (get owner farm)) err-unauthorized)
        (asserts! (get verified farm) err-not-verified)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= amount (get carbon-capacity farm)) err-invalid-amount)
        (map-set carbon-credits credit-id {
            farm-id: farm-id,
            amount: amount,
            verified: false,
            verification-date: u0,
            expiry-height: expiry-height,
            price: u0,
            for-sale: false,
        })
        (map-set credit-ownership credit-id tx-sender)
        (var-set next-credit-id (+ credit-id u1))
        (ok credit-id)
    )
)

(define-public (verify-carbon-credits (credit-id uint))
    (let (
            (credit (unwrap! (map-get? carbon-credits credit-id) err-not-found))
            (is-verifier (default-to false (map-get? verifier-status tx-sender)))
        )
        (asserts! is-verifier err-unauthorized)
        (asserts! (not (get verified credit)) err-already-exists)
        (asserts! (< stacks-block-height (get expiry-height credit)) err-expired)
        (map-set carbon-credits credit-id
            (merge credit {
                verified: true,
                verification-date: stacks-block-height,
            })
        )
        (try! (reward-farmer credit-id))
        (ok true)
    )
)

(define-private (reward-farmer (credit-id uint))
    (let (
            (credit (unwrap! (map-get? carbon-credits credit-id) err-not-found))
            (owner (unwrap! (map-get? credit-ownership credit-id) err-not-found))
            (reward-amount (* (get amount credit) (var-get reward-rate)))
            (current-balance (default-to u0 (map-get? farmer-balances owner)))
        )
        (map-set farmer-balances owner (+ current-balance reward-amount))
        (ok reward-amount)
    )
)

(define-public (list-credits-for-sale
        (credit-id uint)
        (price uint)
    )
    (let (
            (credit (unwrap! (map-get? carbon-credits credit-id) err-not-found))
            (owner (unwrap! (map-get? credit-ownership credit-id) err-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-unauthorized)
        (asserts! (get verified credit) err-not-verified)
        (asserts! (> price u0) err-invalid-amount)
        (asserts! (< stacks-block-height (get expiry-height credit)) err-expired)
        (map-set carbon-credits credit-id
            (merge credit {
                price: price,
                for-sale: true,
            })
        )
        (ok true)
    )
)

(define-public (buy-carbon-credits (credit-id uint))
    (let (
            (credit (unwrap! (map-get? carbon-credits credit-id) err-not-found))
            (current-owner (unwrap! (map-get? credit-ownership credit-id) err-not-found))
            (buyer-balance (default-to u0 (map-get? farmer-balances tx-sender)))
            (seller-balance (default-to u0 (map-get? farmer-balances current-owner)))
        )
        (asserts! (get for-sale credit) err-not-found)
        (asserts! (get verified credit) err-not-verified)
        (asserts! (< stacks-block-height (get expiry-height credit)) err-expired)
        (asserts! (>= buyer-balance (get price credit)) err-insufficient-balance)
        (asserts! (not (is-eq tx-sender current-owner)) err-unauthorized)
        (map-set farmer-balances tx-sender (- buyer-balance (get price credit)))
        (map-set farmer-balances current-owner
            (+ seller-balance (get price credit))
        )
        (map-set credit-ownership credit-id tx-sender)
        (map-set carbon-credits credit-id
            (merge credit {
                for-sale: false,
                price: u0,
            })
        )
        (ok true)
    )
)

(define-public (withdraw-balance (amount uint))
    (let ((current-balance (default-to u0 (map-get? farmer-balances tx-sender))))
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)
        (map-set farmer-balances tx-sender (- current-balance amount))
        (ok amount)
    )
)

(define-public (set-reward-rate (new-rate uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-rate u0) err-invalid-amount)
        (var-set reward-rate new-rate)
        (ok true)
    )
)

(define-public (update-verification-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set verification-fee new-fee)
        (ok true)
    )
)

(define-read-only (get-farm-info (farm-id uint))
    (map-get? farms farm-id)
)

(define-read-only (get-credit-info (credit-id uint))
    (map-get? carbon-credits credit-id)
)

(define-read-only (get-farmer-balance (farmer principal))
    (default-to u0 (map-get? farmer-balances farmer))
)

(define-read-only (get-credit-owner (credit-id uint))
    (map-get? credit-ownership credit-id)
)

(define-read-only (is-verifier (address principal))
    (default-to false (map-get? verifier-status address))
)

(define-read-only (get-reward-rate)
    (var-get reward-rate)
)

(define-read-only (get-verification-fee)
    (var-get verification-fee)
)

(define-read-only (get-next-farm-id)
    (var-get next-farm-id)
)

(define-read-only (get-next-credit-id)
    (var-get next-credit-id)
)

(define-public (deposit-stx (amount uint))
    (let (
            (cp (as-contract tx-sender))
            (current (default-to u0 (map-get? farmer-balances tx-sender)))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender cp))
        (map-set farmer-balances tx-sender (+ current amount))
        (ok true)
    )
)

(define-public (redeem-stx (amount uint))
    (let (
            (cp (as-contract tx-sender))
            (current (default-to u0 (map-get? farmer-balances tx-sender)))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= current amount) err-insufficient-balance)
        (try! (stx-transfer? amount cp tx-sender))
        (map-set farmer-balances tx-sender (- current amount))
        (ok true)
    )
)
