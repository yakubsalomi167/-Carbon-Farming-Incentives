# 🌱 Carbon Farming Incentives Smart Contract

A blockchain-based solution for incentivizing sustainable farming practices and carbon sequestration through verified carbon credit systems on the Stacks blockchain.

## 🎯 Overview

The Carbon Farming Incentives contract enables:
- 🏡 **Farm Registration**: Register agricultural properties with carbon sequestration capacity
- ✅ **Verification System**: Trusted verifiers can authenticate farms and carbon credits
- 💰 **Carbon Credit Minting**: Generate carbon credits based on verified farming activities
- 🏪 **Credit Marketplace**: Buy and sell verified carbon credits
- 💎 **Reward System**: Automatic rewards for verified carbon sequestration

## 📋 Features

### Farm Management
- Register farms with location, size, and carbon capacity
- Track farm verification status and registration block height
- Only verified farms can mint carbon credits

### Verifier Network
- Contract owner can add/remove trusted verifiers
- Verifiers authenticate farms and carbon credits
- Transparent verification tracking

### Carbon Credit System
- Mint credits with expiration dates
- Automatic reward distribution upon verification
- Credit ownership tracking and transfers
- Marketplace functionality for buying/selling

### Economic Incentives
- Configurable reward rates for verified credits
- Internal balance system for farmers
- Withdrawal functionality for earned rewards

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- Basic understanding of Clarity smart contracts

### Installation
1. Clone this repository
2. Navigate to the project directory
3. Run `clarinet check` to verify contract compilation

### Testing
```bash
npm install
npm test
```

## 📖 Contract Functions

### Public Functions

#### Farm Registration
```clarity
(register-farm (location (string-ascii 100)) (size uint) (carbon-capacity uint))
```
Register a new farm with location, size in hectares, and carbon sequestration capacity.

#### Verifier Management (Owner Only)
```clarity
(add-verifier (verifier principal))
(remove-verifier (verifier principal))
```
Add or remove trusted verifiers who can authenticate farms and credits.

#### Farm Verification
```clarity
(verify-farm (farm-id uint))
```
Verify a registered farm (requires verifier status).

#### Carbon Credit Operations
```clarity
(mint-carbon-credits (farm-id uint) (amount uint) (expiry-blocks uint))
(verify-carbon-credits (credit-id uint))
```
Mint new carbon credits and verify their authenticity.

#### Marketplace Functions
```clarity
(list-credits-for-sale (credit-id uint) (price uint))
(buy-carbon-credits (credit-id uint))
```
List credits for sale and purchase verified credits.

#### Balance Management
```clarity
(withdraw-balance (amount uint))
```
Withdraw earned rewards from the internal balance system.

#### Configuration (Owner Only)
```clarity
(set-reward-rate (new-rate uint))
(update-verification-fee (new-fee uint))
```
Configure reward rates and verification fees.

### Read-Only Functions

#### Information Retrieval
```clarity
(get-farm-info (farm-id uint))
(get-credit-info (credit-id uint))
(get-farmer-balance (farmer principal))
(get-credit-owner (credit-id uint))
```

#### Status Checks
```clarity
(is-verifier (address principal))
(get-reward-rate)
(get-verification-fee)
(get-next-farm-id)
(get-next-credit-id)
```

## 🔍 Usage Examples

### 1. Register a Farm
```clarity
(contract-call? .carbon-farming-incentives register-farm "Iowa Corn Farm" u100 u500)
```

### 2. Add a Verifier (as contract owner)
```clarity
(contract-call? .carbon-farming-incentives add-verifier 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### 3. Verify a Farm (as verifier)
```clarity
(contract-call? .carbon-farming-incentives verify-farm u1)
```

### 4. Mint Carbon Credits
```clarity
(contract-call? .carbon-farming-incentives mint-carbon-credits u1 u100 u5000)
```

### 5. Verify and Reward Credits
```clarity
(contract-call? .carbon-farming-incentives verify-carbon-credits u1)
```

### 6. List Credits for Sale
```clarity
(contract-call? .carbon-farming-incentives list-credits-for-sale u1 u1000)
```

### 7. Purchase Credits
```clarity
(contract-call? .carbon-farming-incentives buy-carbon-credits u1)
```

## ⚠️ Error Codes

| Code | Description |
|------|-------------|
| u100 | Owner-only function |
| u101 | Resource not found |
| u102 | Resource already exists |
| u103 | Insufficient balance |
| u104 | Not verified |
| u105 | Invalid amount |
| u106 | Unauthorized |
| u107 | Resource expired |

## 🔒 Security Considerations

- Only the contract deployer can add/remove verifiers
- Farms must be verified before minting credits
- Credits must be verified before rewards are distributed
- Credits have expiration dates to prevent stale trading
- Balance checks prevent overdrawing

## 🛣️ Roadmap

- [ ] Integration with real-world carbon measurement systems
- [ ] Multi-signature verifier requirements
- [ ] Automated verification through IoT sensors
- [ ] Carbon offset retirement functionality
- [ ] Integration with external carbon markets

## 📄 License

This project is open source and available under the [MIT License](LICENSE).


## 📞 Support

For questions or support, please open an issue in this repository.

---

*Building a sustainable future, one block at a time* 🌍✨
