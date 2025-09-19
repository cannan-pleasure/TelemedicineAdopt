# TelemedicineAdopt

A synthetic assets smart contract providing remote healthcare and digital health platform exposure on the Stacks blockchain. This contract enables users to mint, trade, and manage synthetic telemedicine assets while tracking platform metrics and facilitating decentralized healthcare consultations.

## 🚀 Features

- **Platform Registration**: Healthcare platforms can register and set consultation rates
- **Synthetic Token System**: Users can purchase TMED tokens representing telemedicine platform exposure
- **Consultation Booking**: Book and manage telemedicine consultations using synthetic tokens
- **Platform-Specific Balances**: Track user balances across different healthcare platforms
- **Fee Management**: Configurable platform fees with automatic distribution
- **Access Control**: Platform-specific ownership and admin controls
- **Pause Functionality**: Emergency pause capability for contract security
- **SIP-010 Compliance**: Implements standard fungible token interface

## 📊 Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-010 Fungible Token
- **Token Symbol**: TMED
- **Token Name**: TelemedicineAdopt
- **Decimals**: 6
- **Clarity Version**: 2
- **Epoch**: 2.5

## 🛠 Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) v16+ for testing
- [Git](https://git-scm.com/)

### Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd TelemedicineAdopt
   ```

2. **Install dependencies**
   ```bash
   cd TelemedicineAdopt_contract
   npm install
   ```

3. **Verify installation**
   ```bash
   clarinet check
   ```

## 📖 Usage Examples

### Platform Registration

```clarity
;; Register a new telemedicine platform
(contract-call? .TelemedicineAdopt register-platform "HealthCare Plus" u1000000)
;; Returns: (ok u1) - platform ID
```

### Purchase Tokens

```clarity
;; Purchase 100 TMED tokens for platform 1
(contract-call? .TelemedicineAdopt purchase-tokens u1 u100000000)
;; Cost calculated as: amount * platform consultation rate
```

### Book Consultation

```clarity
;; Book consultation with specific provider
(contract-call? .TelemedicineAdopt book-consultation
  u1 ;; platform-id
  'SP1PROVIDER... ;; provider principal
  u50000000) ;; amount in micro-tokens
```

### Complete Consultation

```clarity
;; Complete consultation (callable by platform owner or provider)
(contract-call? .TelemedicineAdopt complete-consultation u1)
```

## 📋 Contract Functions Documentation

### Public Functions

#### Core Token Functions

- **`initialize(initial-supply)`** - Initialize contract with initial token supply (owner only)
- **`transfer(amount, sender, recipient, memo)`** - Transfer tokens between users

#### Platform Management

- **`register-platform(name, consultation-rate)`** - Register new healthcare platform
- **`deactivate-platform(platform-id)`** - Deactivate platform (platform owner only)

#### Token Operations

- **`purchase-tokens(platform-id, amount)`** - Purchase synthetic tokens for specific platform
- **`book-consultation(platform-id, provider, amount)`** - Book consultation using tokens
- **`complete-consultation(consultation-id)`** - Mark consultation as completed

#### Admin Functions

- **`set-platform-fee(new-fee)`** - Update platform fee (owner only, max 10%)
- **`set-paused(paused-state)`** - Pause/unpause contract (owner only)

### Read-Only Functions

#### Token Information
- **`get-name()`** - Returns token name
- **`get-symbol()`** - Returns token symbol
- **`get-decimals()`** - Returns token decimals
- **`get-balance(owner)`** - Get token balance for address
- **`get-total-supply()`** - Get total token supply
- **`get-token-uri(token-id)`** - Get token metadata URI

#### Platform & Consultation Data
- **`get-platform(platform-id)`** - Get platform details
- **`get-user-platform-balance(user, platform-id)`** - Get user balance for specific platform
- **`get-consultation(consultation-id)`** - Get consultation details
- **`get-platform-stats()`** - Get overall platform statistics
- **`get-user-platforms(owner)`** - Get platforms owned by user
- **`can-afford-consultation(user, platform-id, amount)`** - Check if user can afford consultation

## 🚀 Deployment Guide

### Local Development

1. **Start local blockchain**
   ```bash
   clarinet integrate
   ```

2. **Deploy to local network**
   ```bash
   clarinet deploy --devnet
   ```

### Testnet Deployment

1. **Configure testnet settings**
   ```bash
   # Edit settings/Testnet.toml with your testnet configuration
   ```

2. **Deploy to testnet**
   ```bash
   clarinet deploy --testnet
   ```

### Mainnet Deployment

1. **Configure mainnet settings**
   ```bash
   # Edit settings/Mainnet.toml with your mainnet configuration
   ```

2. **Deploy to mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## 🧪 Testing

Run the comprehensive test suite:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

## 🔒 Security Notes

### Access Controls
- **Contract Owner**: Can initialize contract, set fees, pause/unpause operations
- **Platform Owners**: Can register platforms, deactivate their platforms, complete consultations
- **Providers**: Can complete consultations they're assigned to
- **Users**: Can purchase tokens, book consultations, transfer tokens

### Security Features
- **Input Validation**: All functions validate inputs and amounts
- **Balance Checks**: Ensures users have sufficient balance before operations
- **Platform Verification**: Validates platform existence and active status
- **Fee Limits**: Platform fees capped at 10% maximum
- **Pause Mechanism**: Emergency pause capability for security incidents
- **Ownership Verification**: Strict ownership checks for sensitive operations

### Best Practices
- Always check return values when calling contract functions
- Verify platform status before purchasing tokens
- Monitor consultation completion to ensure proper token distribution
- Use appropriate error handling for all contract interactions

### Error Codes
- `u100` - Owner only operation
- `u101` - Not token owner
- `u102` - Insufficient balance
- `u103` - Invalid amount
- `u104` - Platform not found
- `u105` - Already registered
- `u106` - Invalid platform
- `u107` - Transfer failed

## 📁 Project Structure

```
TelemedicineAdopt/
├── TelemedicineAdopt_contract/
│   ├── contracts/
│   │   └── TelemedicineAdopt.clar     # Main contract
│   ├── settings/
│   │   ├── Devnet.toml               # Development settings
│   │   ├── Testnet.toml              # Testnet settings
│   │   └── Mainnet.toml              # Mainnet settings
│   ├── tests/                        # Test files (Vitest)
│   ├── Clarinet.toml                 # Clarinet configuration
│   ├── package.json                  # Node.js dependencies
│   └── tsconfig.json                 # TypeScript configuration
└── README.md                         # This file
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## 📄 License

This project is licensed under the ISC License.

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [SIP-010 Fungible Token Standard](https://github.com/stacksgov/sips/blob/main/sips/sip-010/sip-010-fungible-token-standard.md)
- [Clarinet Documentation](https://docs.hiro.so/clarinet)

## 📞 Support

For questions and support, please open an issue in the repository or refer to the Stacks community resources.