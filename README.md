# NutraMint

Nutrition biotech protocol minting synthetic assets tracking personalized diet technology, nutrigenomics, and health food innovation.

## Overview

NutraMint is a decentralized protocol built on the Stacks blockchain that enables the tokenization of nutrition-related synthetic assets. The protocol allows users to create personalized nutrition profiles, mint tokens representing various nutritional categories, and track nutrigenomic data on-chain.

## Features

### Fungible Token System
- Native NUTRA token with 6 decimal precision
- Mintable tokens tied to specific nutrition asset categories
- Transfer and burn capabilities for token holders

### Personalized Nutrition Profiles
- Create and manage individual dietary profiles
- Store health goals and dietary preferences on-chain
- Support for genomic data hashing for privacy-preserving nutrigenomics

### Synthetic Nutrition Assets
- Register new nutrition assets across five categories:
  - Vitamins (Category 1)
  - Minerals (Category 2)
  - Proteins (Category 3)
  - Nutrigenomic markers (Category 4)
  - Superfoods (Category 5)
- Track total supply and creator information per asset
- Metadata URI support for extended asset information

### Nutrigenomic Data Records
- Record genetic marker data linked to nutrition
- Verification system for validated nutrigenomic information
- User-controlled record management with privacy-preserving hashes

### Protocol Administration
- Multi-admin support with role-based access control
- Protocol pause functionality for emergency situations
- Configurable mint fees

## Technical Specifications

| Specification | Value |
|---------------|-------|
| Blockchain | Stacks |
| Smart Contract Language | Clarity |
| Token Standard | SIP-010 Fungible Token |
| Token Name | NutraMint Token |
| Token Symbol | NUTRA |
| Token Decimals | 6 |
| Default Mint Fee | 1,000,000 microSTX (1 STX) |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u101 | ERR-INVALID-AMOUNT | Amount must be greater than zero |
| u102 | ERR-ASSET-NOT-FOUND | Referenced asset does not exist |
| u103 | ERR-ASSET-ALREADY-EXISTS | Asset with identifier already exists |
| u104 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance for operation |
| u105 | ERR-INVALID-PROFILE | Profile data validation failed |
| u106 | ERR-PROFILE-EXISTS | User profile already created |
| u107 | ERR-PROFILE-NOT-FOUND | User profile does not exist |
| u108 | ERR-INVALID-PARAMETERS | Invalid function parameters |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v1.0.0 or higher)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) (optional, for deployment)
- Node.js (v16 or higher, for testing)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/NutraMint.git
cd NutraMint
```

2. Install dependencies and verify the Clarinet project:
```bash
cd NutraMint_contract
clarinet check
```

3. Run the test suite:
```bash
clarinet test
```

4. Launch the local development console:
```bash
clarinet console
```

## Usage Examples

### Creating a User Profile

```clarity
(contract-call? .NutraMint create-profile
    "vegan"
    "Optimize energy levels and micronutrient intake"
    0x0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef)
```

### Registering a Nutrition Asset

```clarity
;; Register a new vitamin asset (category u1)
(contract-call? .NutraMint register-asset
    "Vitamin D3 Synthetic"
    u1
    "ipfs://QmExampleMetadataHash...")
```

### Minting Tokens

```clarity
;; Mint 1000 tokens for asset ID 1 (requires 1 STX fee)
(contract-call? .NutraMint mint-nutrition-tokens u1 u1000)
```

### Transferring Tokens

```clarity
;; Transfer 500 NUTRA tokens to another user
(contract-call? .NutraMint transfer-tokens u500 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Transfer asset-specific balance
(contract-call? .NutraMint transfer-asset-balance u1 u250 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Recording Nutrigenomic Data

```clarity
;; Record a genetic marker (requires existing profile)
(contract-call? .NutraMint record-nutrigenomic-data
    "MTHFR-C677T"
    0xabcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789)
```

### Querying Data

```clarity
;; Get asset details
(contract-call? .NutraMint get-asset u1)

;; Get user profile
(contract-call? .NutraMint get-profile tx-sender)

;; Get token balance
(contract-call? .NutraMint get-token-balance tx-sender)

;; Get user asset balance
(contract-call? .NutraMint get-user-asset-balance tx-sender u1)

;; Check protocol status
(contract-call? .NutraMint is-protocol-paused)
```

## Contract Functions Documentation

### Public Functions

#### Administrator Management

| Function | Parameters | Description |
|----------|------------|-------------|
| `add-administrator` | `(new-admin principal)` | Add a new protocol administrator (owner only) |
| `remove-administrator` | `(admin principal)` | Remove an administrator (owner only) |

#### Profile Management

| Function | Parameters | Description |
|----------|------------|-------------|
| `create-profile` | `(dietary-type string-ascii 32)` `(health-goals string-ascii 128)` `(genomic-hash buff 32)` | Create a new user nutrition profile |
| `update-profile` | `(dietary-type string-ascii 32)` `(health-goals string-ascii 128)` | Update existing profile information |

#### Asset Management

| Function | Parameters | Description |
|----------|------------|-------------|
| `register-asset` | `(name string-ascii 64)` `(category uint)` `(metadata-uri string-ascii 256)` | Register a new synthetic nutrition asset |
| `deactivate-asset` | `(asset-id uint)` | Deactivate an asset (creator or admin only) |

#### Token Operations

| Function | Parameters | Description |
|----------|------------|-------------|
| `mint-nutrition-tokens` | `(asset-id uint)` `(amount uint)` | Mint NUTRA tokens for a specific asset |
| `transfer-tokens` | `(amount uint)` `(recipient principal)` | Transfer NUTRA tokens to another user |
| `transfer-asset-balance` | `(asset-id uint)` `(amount uint)` `(recipient principal)` | Transfer asset-specific token balance |
| `burn-tokens` | `(amount uint)` | Burn tokens from sender's balance |

#### Nutrigenomic Records

| Function | Parameters | Description |
|----------|------------|-------------|
| `record-nutrigenomic-data` | `(marker-type string-ascii 64)` `(data-hash buff 32)` | Record new nutrigenomic data (requires profile) |
| `verify-nutrigenomic-record` | `(user principal)` `(record-id uint)` | Verify a nutrigenomic record (admin only) |

#### Protocol Administration

| Function | Parameters | Description |
|----------|------------|-------------|
| `set-mint-fee` | `(new-fee uint)` | Update the minting fee (owner only) |
| `set-protocol-paused` | `(paused bool)` | Pause or unpause the protocol (owner only) |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-asset` | `(asset-id uint)` | Asset details or none |
| `get-profile` | `(user principal)` | User profile or none |
| `get-user-asset-balance` | `(user principal)` `(asset-id uint)` | User's balance for specific asset |
| `get-token-balance` | `(user principal)` | User's total NUTRA token balance |
| `get-total-assets` | - | Total number of registered assets |
| `get-total-profiles` | - | Total number of user profiles |
| `get-mint-fee` | - | Current minting fee in microSTX |
| `is-protocol-paused` | - | Protocol pause status |
| `get-nutrigenomic-record` | `(user principal)` `(record-id uint)` | Nutrigenomic record details |
| `get-user-record-count` | `(user principal)` | Number of records for user |
| `get-token-name` | - | Token name ("NutraMint Token") |
| `get-token-symbol` | - | Token symbol ("NUTRA") |
| `get-token-decimals` | - | Token decimal places (6) |
| `get-total-supply` | - | Total token supply |

## Deployment Guide

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`:
```toml
[project]
name = "NutraMint"

[[project.requirements]]
contract_id = "SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9.nft-trait"
```

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review and apply deployment:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Configuration

After deployment, the contract owner should:

1. Set appropriate mint fees based on network conditions
2. Add trusted administrators for nutrigenomic verification
3. Monitor protocol activity and adjust parameters as needed

## Data Structures

### Nutrition Asset

```clarity
{
    name: (string-ascii 64),
    category: uint,
    creator: principal,
    total-supply: uint,
    metadata-uri: (string-ascii 256),
    active: bool,
    created-at: uint
}
```

### User Profile

```clarity
{
    profile-id: uint,
    dietary-type: (string-ascii 32),
    health-goals: (string-ascii 128),
    genomic-hash: (buff 32),
    created-at: uint,
    updated-at: uint
}
```

### Nutrigenomic Record

```clarity
{
    marker-type: (string-ascii 64),
    data-hash: (buff 32),
    timestamp: uint,
    verified: bool
}
```

## Security Considerations

### Access Control
- Contract owner has exclusive rights to manage administrators and protocol settings
- Administrators can verify nutrigenomic records but cannot modify protocol parameters
- Asset creators can deactivate their own assets
- Users can only modify their own profiles and records

### Protocol Safety
- Emergency pause functionality allows halting all minting and transfer operations
- Mint fees prevent spam attacks and provide protocol sustainability
- Input validation on all public functions prevents invalid state transitions

### Data Privacy
- Genomic data is stored as 32-byte hashes, not raw genetic information
- Users control their own profile and record creation
- On-chain data is public; sensitive information should be hashed off-chain

### Best Practices
- Always verify transaction parameters before signing
- Test operations on testnet before mainnet deployment
- Keep private keys secure and use hardware wallets for significant holdings
- Monitor protocol announcements for security updates

## Asset Categories Reference

| Category ID | Name | Description |
|-------------|------|-------------|
| u1 | Vitamin | Synthetic vitamin-based nutrition assets |
| u2 | Mineral | Mineral and trace element assets |
| u3 | Protein | Protein and amino acid assets |
| u4 | Nutrigenomic | Gene-nutrition interaction markers |
| u5 | Superfood | Functional food and superfood assets |

## License

This project is licensed under the MIT License. See the LICENSE file for details.

## Contributing

Contributions are welcome. Please submit pull requests with clear descriptions of changes and ensure all tests pass before submission.

## Support

For questions, issues, or feature requests, please open an issue in the GitHub repository or contact the development team through official channels.
