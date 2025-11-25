# showKey

A Clarity smart contract for registering podcast format intellectual property on-chain, establishing ownership, and managing licensing rights for synthetic spin-off content on the Stacks blockchain.

## Overview

showKey enables podcast creators to register their show format and concept as intellectual property on the blockchain, providing immutable proof of ownership and a decentralized system for managing licensing rights for derivative works, including AI-generated synthetic content.

## Features

- **On-Chain IP Registration**: Register podcast show formats and concepts with immutable blockchain records
- **Ownership Management**: Transfer ownership of registered shows to new principals
- **License Granting**: Issue licenses to third parties for creating synthetic spin-off content
- **License Control**: Revoke licenses and set expiration dates for time-limited agreements
- **Show Management**: Update show details, activate/deactivate shows as needed
- **Comprehensive Tracking**: Query shows by owner, licenses by show or licensee
- **License Validation**: Verify license validity including expiration checks

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 3
- **Epoch**: Latest

### Data Structures

#### Shows
Each registered show contains:
- `owner`: Principal address of the show owner
- `title`: ASCII string up to 100 characters
- `description`: UTF-8 string up to 500 characters
- `format-concept`: UTF-8 string up to 500 characters describing the format
- `registered-at`: Block height when registered
- `active`: Boolean status flag

#### Licenses
Each license contains:
- `show-id`: Reference to the licensed show
- `licensee`: Principal address of the license holder
- `license-type`: ASCII string up to 50 characters
- `granted-by`: Principal address of the grantor
- `granted-at`: Block height when granted
- `expires-at`: Optional block height for expiration
- `active`: Boolean status flag
- `terms`: UTF-8 string up to 500 characters

### Limits
- Maximum 100 shows per owner
- Maximum 100 licenses per show
- Maximum 100 licenses per licensee

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- [Node.js](https://nodejs.org/) (v14 or higher)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd showKey
```

2. Navigate to the contract directory:
```bash
cd showKey_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet check
```

## Usage Examples

### Register a Show

Register a new podcast show format on-chain:

```clarity
(contract-call? .showKey register-show
  "The Future Tech Podcast"
  u"A weekly deep dive into emerging technologies and their impact on society"
  u"Interview-based format with industry experts, 45-60 minute episodes, structured as: intro, main interview, rapid-fire Q&A, and future predictions segment"
)
;; Returns: (ok u0) - Show ID 0
```

### Update Show Details

Update the description and format concept (owner only):

```clarity
(contract-call? .showKey update-show
  u0
  u"An in-depth exploration of cutting-edge technologies reshaping our world"
  u"Enhanced interview format with industry leaders, 60-minute episodes including: cold open, deep-dive interview, audience questions, and closing thoughts"
)
;; Returns: (ok true)
```

### Grant a License

Grant a license for creating synthetic spin-off content:

```clarity
(contract-call? .showKey grant-license
  u0  ;; show-id
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; licensee
  "synthetic-spinoff"  ;; license-type
  (some u52560)  ;; expires-at (approximately 1 year in blocks)
  u"Licensed to create AI-generated podcast episodes using the show format. Must credit original show. Cannot sublicense."
)
;; Returns: (ok u0) - License ID 0
```

### Check License Validity

Verify if a license is currently valid:

```clarity
(contract-call? .showKey is-license-valid u0)
;; Returns: (ok true) if active and not expired
```

### Revoke a License

Revoke an active license (show owner only):

```clarity
(contract-call? .showKey revoke-license u0)
;; Returns: (ok true)
```

### Transfer Show Ownership

Transfer a show to a new owner:

```clarity
(contract-call? .showKey transfer-show
  u0
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
)
;; Returns: (ok true)
```

### Query Functions

Get show details:
```clarity
(contract-call? .showKey get-show u0)
```

Get all shows owned by a principal:
```clarity
(contract-call? .showKey get-owner-shows 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

Get license details:
```clarity
(contract-call? .showKey get-license u0)
```

Get all licenses for a show:
```clarity
(contract-call? .showKey get-show-licenses u0)
```

Get all licenses held by a licensee:
```clarity
(contract-call? .showKey get-licensee-licenses 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### register-show
```clarity
(define-public (register-show
  (title (string-ascii 100))
  (description (string-utf8 500))
  (format-concept (string-utf8 500))
))
```
Registers a new podcast show IP on-chain.
- **Parameters**: title, description, format-concept
- **Returns**: `(ok uint)` with the new show ID
- **Authorization**: Any principal can register

#### update-show
```clarity
(define-public (update-show
  (show-id uint)
  (description (string-utf8 500))
  (format-concept (string-utf8 500))
))
```
Updates an existing show's description and format concept.
- **Parameters**: show-id, description, format-concept
- **Returns**: `(ok true)` on success
- **Authorization**: Show owner only
- **Errors**: `err-not-found`, `err-unauthorized`

#### deactivate-show
```clarity
(define-public (deactivate-show (show-id uint)))
```
Deactivates a show (prevents new licenses from being granted).
- **Parameters**: show-id
- **Returns**: `(ok true)` on success
- **Authorization**: Show owner only
- **Errors**: `err-not-found`, `err-unauthorized`

#### reactivate-show
```clarity
(define-public (reactivate-show (show-id uint)))
```
Reactivates a previously deactivated show.
- **Parameters**: show-id
- **Returns**: `(ok true)` on success
- **Authorization**: Show owner only
- **Errors**: `err-not-found`, `err-unauthorized`

#### grant-license
```clarity
(define-public (grant-license
  (show-id uint)
  (licensee principal)
  (license-type (string-ascii 50))
  (expires-at (optional uint))
  (terms (string-utf8 500))
))
```
Grants a license for synthetic spin-off content creation.
- **Parameters**: show-id, licensee, license-type, expires-at, terms
- **Returns**: `(ok uint)` with the new license ID
- **Authorization**: Show owner only
- **Errors**: `err-not-found`, `err-unauthorized`, `err-invalid-license`

#### revoke-license
```clarity
(define-public (revoke-license (license-id uint)))
```
Revokes an active license.
- **Parameters**: license-id
- **Returns**: `(ok true)` on success
- **Authorization**: Show owner only
- **Errors**: `err-not-found`, `err-unauthorized`

#### transfer-show
```clarity
(define-public (transfer-show (show-id uint) (new-owner principal)))
```
Transfers show ownership to a new principal.
- **Parameters**: show-id, new-owner
- **Returns**: `(ok true)` on success
- **Authorization**: Current show owner only
- **Errors**: `err-not-found`, `err-unauthorized`

### Read-Only Functions

#### get-show
```clarity
(define-read-only (get-show (show-id uint)))
```
Retrieves show details by ID.
- **Returns**: `(ok (optional {...}))` with show data or none

#### get-owner-shows
```clarity
(define-read-only (get-owner-shows (owner principal)))
```
Retrieves all show IDs owned by a principal.
- **Returns**: `(ok (optional (list 100 uint)))` with show IDs or none

#### get-license
```clarity
(define-read-only (get-license (license-id uint)))
```
Retrieves license details by ID.
- **Returns**: `(ok (optional {...}))` with license data or none

#### is-license-valid
```clarity
(define-read-only (is-license-valid (license-id uint)))
```
Checks if a license is currently valid (active and not expired).
- **Returns**: `(ok bool)` - true if valid, false otherwise

#### get-show-licenses
```clarity
(define-read-only (get-show-licenses (show-id uint)))
```
Retrieves all license IDs for a specific show.
- **Returns**: `(ok (optional (list 100 uint)))` with license IDs or none

#### get-licensee-licenses
```clarity
(define-read-only (get-licensee-licenses (licensee principal)))
```
Retrieves all license IDs held by a licensee.
- **Returns**: `(ok (optional (list 100 uint)))` with license IDs or none

#### get-next-show-id
```clarity
(define-read-only (get-next-show-id))
```
Returns the next show ID that will be assigned.
- **Returns**: `(ok uint)`

#### get-next-license-id
```clarity
(define-read-only (get-next-license-id))
```
Returns the next license ID that will be assigned.
- **Returns**: `(ok uint)`

#### is-show-owner
```clarity
(define-read-only (is-show-owner (show-id uint) (principal-check principal)))
```
Checks if a principal owns a specific show.
- **Returns**: `(ok bool)` - true if owner, false otherwise

### Error Codes

- `u100`: `err-owner-only` - Operation requires contract owner privileges
- `u101`: `err-not-found` - Show or license not found
- `u102`: `err-already-exists` - Resource already exists
- `u103`: `err-unauthorized` - Caller is not authorized for this operation
- `u104`: `err-invalid-license` - License cannot be granted (e.g., show is inactive)
- `u105`: `err-license-expired` - License has expired

## Deployment Guide

### Testing Locally

1. Run unit tests:
```bash
clarinet test
```

2. Open Clarinet console for interactive testing:
```bash
clarinet console
```

3. Deploy to local Devnet:
```bash
clarinet integrate
```

### Deploying to Testnet

1. Configure your testnet settings in `showKey_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Deploying to Mainnet

1. Review and configure mainnet settings in `showKey_contract/settings/Mainnet.toml`

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

**Important**: Ensure you have sufficient STX tokens for deployment fees and thoroughly audit the contract before mainnet deployment.

## Security Considerations

### Access Control
- Show ownership is validated for all modification operations
- Only show owners can update, deactivate, or transfer their shows
- Only show owners can grant or revoke licenses for their shows
- No administrative backdoors or contract owner privileges for user operations

### Data Integrity
- Show and license IDs are sequentially assigned and immutable
- Registration timestamps use block height for tamper-proof records
- Once registered, show titles cannot be changed (only description and format)
- Historical ownership is preserved when shows are transferred

### License Management
- Licenses can expire based on block height
- License validation checks both active status and expiration
- Revoked licenses cannot be reactivated (immutable revocation)
- License terms are stored on-chain for transparency

### Limitations
- Maximum 100 shows per owner (prevents unbounded list growth)
- Maximum 100 licenses per show (prevents unbounded list growth)
- Maximum 100 licenses per licensee (prevents unbounded list growth)
- No mechanism for dispute resolution (consider off-chain agreements)

### Best Practices
- Store detailed license terms on-chain for legal clarity
- Use appropriate expiration dates for time-limited licenses
- Verify license validity before relying on licensing rights
- Consider multi-signature wallets for high-value show ownership
- Maintain off-chain records of detailed contracts and agreements
- Regular audits of active licenses and show status

## Use Cases

### Podcast Creators
- Register original podcast formats and concepts
- Prove ownership and registration date
- License format to AI companies for synthetic content generation
- Maintain control over derivative works

### AI Content Creators
- Obtain legitimate licenses for using podcast formats
- Verify license validity on-chain
- Create synthetic spin-off content with legal clarity
- Track licensed shows and expiration dates

### IP Management Platforms
- Query all shows and licenses for discovery
- Verify ownership and licensing status
- Facilitate licensing marketplace
- Provide analytics on IP registration trends

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices.

## License

This project is available under the MIT License. See LICENSE file for details.

## Support

For questions, issues, or feature requests, please open an issue in the repository.
