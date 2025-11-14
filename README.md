# Ethereal Testament Protocol

## Overview

The Ethereal Testament Protocol is a Clarity smart contract deployed on the Stacks blockchain that enables users to establish and manage posthumous digital asset distribution. It provides a decentralized, trustless mechanism for creating digital wills with automated execution based on vitality verification.

## Key Features

- **Testament Creation**: Establish a digital testament with designated custodians
- **Beneficiary Management**: Assign multiple beneficiaries with customized asset allocations
- **Vitality Beacons**: Proof-of-life mechanism through periodic pulse transmissions
- **Automated Execution**: Testament crystallization triggered after vitality threshold expiry
- **Multi-Asset Support**: Handle STX, BTC, NFTs, digital assets, physical assets, and other resources
- **Flexible Allocation**: Distribute assets in percentage-based apportionments (1-100%)

## Core Concepts

### Testament Architect
The creator and owner of a testament who configures beneficiaries and maintains vitality beacons.

### Custodian
A trusted third party designated to execute the testament after verifying the architect's vitality threshold has expired.

### Beneficiary
An individual or entity designated to receive a specific apportionment of the architect's assets.

### Vitality Beacon
A periodic "pulse" transmission that proves the architect's continued presence. Failure to transmit within the configured cadence enables testament execution.

### Crystallization
The finalization and execution of a testament, making it immutable and triggering asset distribution.

## Usage

### 1. Inaugurate a Testament

```clarity
(inaugurate-testament 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Creates a new testament with a designated custodian. The custodian cannot be the architect themselves.

### 2. Designate Beneficiaries

```clarity
(designate-beneficiary 
    'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE
    u25
    "STX"
    (some u"Primary heir - son"))
```

Assigns beneficiaries with:
- **beneficiary-identity**: The recipient's principal address
- **apportionment**: Percentage allocation (1-100)
- **artifact-category**: Asset type (STX, BTC, NFT, DIGITAL-ASSET, PHYSICAL-ASSET, OTHER)
- **annotation**: Optional metadata describing the allocation

### 3. Transmit Vitality Pulses

```clarity
(transmit-pulse (some u7776000))
```

Sends a periodic vitality signal with a custom pulse cadence (30-365 days in seconds). This proves the architect is still active.

### 4. Crystallize Testament (Custodian Only)

```clarity
(crystallize-testament 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

The custodian can execute this function only after the vitality threshold has expired (no pulse received within the configured cadence).

### 5. Manage Testament

**Nullify Testament:**
```clarity
(nullify-testament)
```
Deactivates the testament (cannot be done after crystallization).

**Reassign Custodian:**
```clarity
(reassign-custodian 'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE)
```
Changes the designated custodian.

## Read-Only Functions

- `(retrieve-testament architect)` - Get testament details
- `(retrieve-beneficiary testament-architect beneficiary-identity)` - Get beneficiary allocation
- `(is-testament-activated architect)` - Check if testament is active
- `(retrieve-vitality-status architect)` - Get last pulse information
- `(retrieve-recognized-artifact-categories)` - List valid asset types

## Validation Rules

### Apportionment Constraints
- Minimum: 1% per beneficiary
- Maximum: 100% total across all beneficiaries
- Updates adjust total allocations dynamically

### Pulse Cadence
- Minimum: 2,592,000 seconds (30 days)
- Maximum: 31,536,000 seconds (365 days)

### Artifact Categories
Valid types: `STX`, `BTC`, `NFT`, `DIGITAL-ASSET`, `PHYSICAL-ASSET`, `OTHER`

### Security Rules
- Architects cannot be their own custodian or beneficiary
- Testaments cannot be modified after crystallization
- Only custodians can crystallize testaments
- Crystallization requires expired vitality threshold

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-FORBIDDEN-INVOCATION | Unauthorized access attempt |
| u101 | ERR-TESTAMENT-PREEXISTS | Testament already exists for architect |
| u102 | ERR-TESTAMENT-ABSENT | Testament not found |
| u103 | ERR-INVALID-BENEFICIARY | Invalid beneficiary configuration |
| u104 | ERR-TESTAMENT-CRYSTALLIZED | Testament already finalized |
| u105 | ERR-INADEQUATE-RESERVES | Insufficient funds |
| u106 | ERR-INVALID-CHRONOLOGY | Invalid time period |
| u107 | ERR-VOID-APPORTIONMENT | Zero or invalid allocation |
| u108 | ERR-INVALID-CUSTODIAN | Invalid custodian configuration |
| u109 | ERR-INVALID-ARTIFACT-CATEGORY | Unsupported asset type |
| u110 | ERR-INVALID-ANNOTATION | Invalid metadata format |
| u111 | ERR-INVALID-DISTRIBUTION-QUANTUM | Allocation exceeds limits |

## Security Considerations

1. **Custodian Selection**: Choose a trustworthy custodian who will honor your wishes
2. **Pulse Cadence**: Set appropriate intervals based on your communication patterns
3. **Testament Immutability**: Once crystallized, testaments cannot be modified
4. **Total Allocations**: Ensure apportionments don't exceed 100% collectively
5. **Beneficiary Privacy**: Annotations are stored on-chain and publicly visible

## Use Cases

- Digital asset inheritance planning
- NFT collection distribution
- Bitcoin multi-sig contingency planning
- Estate planning for crypto holdings
- Business succession arrangements
- Family trust automation

