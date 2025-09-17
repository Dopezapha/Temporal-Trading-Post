# ChronoMarket: Decentralized Temporal Powers Exchange

A secure blockchain-based marketplace built on Stacks that enables users to trade temporal manipulation abilities with built-in escrow protection, reputation tracking, dispute resolution, and automated settlements.

## Overview

ChronoMarket is a smart contract that facilitates the buying and selling of temporal powers - abilities that allow users to manipulate time flow. The platform provides a secure trading environment with comprehensive protection mechanisms for both buyers and sellers.

## Features

### Core Marketplace Functionality
- **Temporal Power Listings**: Create listings for various types of temporal manipulation abilities
- **Secure Transactions**: Built-in escrow system protects both buyers and sellers
- **Automated Settlements**: Payments are automatically released after escrow period
- **Dispute Resolution**: Administrative system for handling transaction disputes
- **Reputation System**: Track user performance and build trust through ratings

### Temporal Power Types
1. **Time Slowdown Power** (Type 1): Ability to decelerate time flow
2. **Time Speedup Power** (Type 2): Ability to accelerate time flow  
3. **Time Freeze Power** (Type 3): Ability to completely halt time
4. **Time Rewind Power** (Type 4): Ability to reverse temporal flow

### Security Features
- Escrow protection with one-week buyer protection period
- Multi-layered validation for all transactions
- Comprehensive error handling with specific error codes
- Platform fee collection (2% transaction fee)
- Anti-fraud measures preventing self-purchases

## Contract Architecture

### Data Maps
- `power-marketplace-entries`: Core marketplace listings storage
- `user-wallet-balances`: User balance management within the contract
- `purchased-temporal-powers`: Record of all purchased powers
- `marketplace-user-reputation`: User reputation and transaction history
- `user-transaction-reviews`: User-generated reviews and ratings
- `transaction-escrow-accounts`: Secure transaction escrow management
- `transaction-dispute-cases`: Dispute tracking and resolution

### Key Constants
- Platform fee: 2% (200 basis points)
- Escrow protection period: 604,800 seconds (1 week)
- Maximum description length: 256 characters
- Maximum review length: 500 characters
- Maximum dispute reason length: 1,000 characters

## Public Functions

### Marketplace Operations
- `list-temporal-power-for-sale`: Create new power listings
- `buy-temporal-power-with-escrow`: Purchase powers with escrow protection
- `remove-power-listing`: Remove listings (seller only)
- `complete-escrow-payment-release`: Release escrowed payments

### Power Management
- `use-purchased-temporal-power`: Activate purchased temporal abilities
- `add-funds-to-marketplace-balance`: Deposit STX to marketplace wallet
- `withdraw-funds-from-marketplace-balance`: Withdraw STX from marketplace

### Dispute System
- `file-transaction-dispute`: File disputes for problematic transactions
- `resolve-dispute-case`: Administrative dispute resolution (owner only)

### Administrative Functions
- `collect-platform-revenue`: Collect accumulated platform fees (owner only)
- `setup-marketplace-contract`: Initialize contract settings (owner only)

## Read-Only Functions

### Data Retrieval
- `fetch-marketplace-listing`: Get listing details by ID
- `check-user-wallet-balance`: Check user's marketplace balance
- `get-purchased-power-details`: Retrieve purchased power information
- `fetch-user-reputation-stats`: Get user reputation statistics
- `get-marketplace-overview-stats`: Platform-wide statistics

### Utility Functions
- `compute-platform-transaction-fee`: Calculate platform fees
- `is-valid-temporal-power-type`: Validate power type
- `calculate-enhanced-user-reputation`: Calculate comprehensive user reputation
- `is-user-trusted-seller`: Determine if user is a trusted seller
- `get-power-type-display-name`: Get human-readable power names

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-UNAUTHORIZED-ACCESS | Unauthorized access attempt |
| 101 | ERR-RESOURCE-ALREADY-EXISTS | Resource already exists |
| 102 | ERR-RESOURCE-NOT-FOUND | Requested resource not found |
| 103 | ERR-INSUFFICIENT-BALANCE | Insufficient balance for operation |
| 104 | ERR-INVALID-AMOUNT-SPECIFIED | Invalid amount provided |
| 105 | ERR-ITEM-ALREADY-SOLD | Item has already been sold |
| 106 | ERR-CANNOT-PURCHASE-OWN-LISTING | Cannot purchase own listing |
| 107 | ERR-INVALID-TIME-DURATION | Invalid time duration specified |
| 108 | ERR-INVALID-PRICE-AMOUNT | Invalid price amount |
| 109 | ERR-REVIEW-ALREADY-EXISTS | Review already exists |
| 110 | ERR-CANNOT-REVIEW-OWN-ITEM | Cannot review own item |
| 111 | ERR-INVALID-RATING-VALUE | Invalid rating value |
| 112 | ERR-DISPUTE-ALREADY-CREATED | Dispute already created |
| 113 | ERR-DISPUTE-NOT-FOUND | Dispute case not found |
| 114 | ERR-DISPUTE-ALREADY-RESOLVED | Dispute already resolved |
| 115 | ERR-ESCROW-TIME-EXPIRED | Escrow protection period expired |
| 116 | ERR-ESCROW-STILL-ACTIVE | Escrow still active |

## Usage Examples

### Creating a Power Listing
```clarity
(contract-call? .chronomarket list-temporal-power-for-sale 
  u1              ;; time-slowdown-power
  u3600           ;; 1 hour duration
  u1000000        ;; 1 STX price
  "Slow time by 50% for strategic advantage")
```

### Purchasing a Power
```clarity
(contract-call? .chronomarket buy-temporal-power-with-escrow u1)
```

### Using a Purchased Power
```clarity
(contract-call? .chronomarket use-purchased-temporal-power u1)
```

### Filing a Dispute
```clarity
(contract-call? .chronomarket file-transaction-dispute 
  u1 
  "Power did not work as described in listing")
```

## Security Considerations

1. **Escrow Protection**: All purchases are held in escrow for one week
2. **Dispute Resolution**: Administrative oversight for transaction conflicts
3. **Reputation System**: Build trust through transparent user ratings
4. **Anti-Fraud**: Multiple validation checks prevent fraudulent transactions
5. **Access Control**: Owner-only functions for administrative operations

## Platform Economics

- **Transaction Fee**: 2% of each sale goes to platform
- **Escrow Period**: 7 days for buyer protection
- **Automatic Release**: Payments auto-release after escrow period
- **Dispute Resolution**: Manual review by platform administrators

## Development Status

This smart contract is designed for the Stacks blockchain and implements comprehensive marketplace functionality with advanced security features. The contract is structured to handle complex temporal power trading scenarios while maintaining user safety and platform integrity.