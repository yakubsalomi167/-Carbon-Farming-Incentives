(define-constant err-not-found (err u404))
(define-constant err-unauthorized (err u403))
(define-constant err-invalid (err u400))

(define-data-var next-attestation-id uint u1)
(define-data-var total-attestations uint u0)
(define-data-var active-attestations uint u0)

(define-map attestations
  uint
  {
    submitter: principal,
    hash: (buff 32),
    category: (string-ascii 32),
    weight: uint,
    revoked: bool,
  }
)

(define-public (create-attestation
        (hash (buff 32))
        (category (string-ascii 32))
        (weight uint)
    )
    (let (
            (id (var-get next-attestation-id))
        )
        (asserts! (> weight u0) err-invalid)
        (map-set attestations id {
            submitter: tx-sender,
            hash: hash,
            category: category,
            weight: weight,
            revoked: false,
        })
        (var-set next-attestation-id (+ id u1))
        (var-set total-attestations (+ (var-get total-attestations) u1))
        (var-set active-attestations (+ (var-get active-attestations) u1))
        (ok id)
    )
)

(define-public (revoke-attestation (id uint))
    (let (
            (att (unwrap! (map-get? attestations id) err-not-found))
        )
        (asserts! (is-eq (get submitter att) tx-sender) err-unauthorized)
        (asserts! (not (get revoked att)) err-invalid)
        (map-set attestations id (merge att { revoked: true }))
        (var-set active-attestations (- (var-get active-attestations) u1))
        (ok true)
    )
)

(define-public (verify-attestation
        (id uint)
        (hash (buff 32))
    )
    (let (
            (att (unwrap! (map-get? attestations id) err-not-found))
        )
        (asserts! (not (get revoked att)) err-invalid)
        (if (is-eq (get hash att) hash)
            (ok true)
            err-invalid
        )
    )
)

(define-read-only (get-attestation (id uint))
    (map-get? attestations id)
)

(define-read-only (get-attestation-stats)
    {
        total: (var-get total-attestations),
        active: (var-get active-attestations),
        next-id: (var-get next-attestation-id),
    }
)
