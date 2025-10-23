# Organ Donation Registry

A blockchain-based transparent and verifiable registry system for organ donors with priority matching for recipients.

## Overview

The Organ Donation Registry creates an immutable, transparent system for recording organ donor wishes and ensuring organs are allocated to the highest-priority matched recipients. With over 17 million people needing organ transplants annually but only 2% receiving them, this system aims to improve efficiency and trust in organ allocation.

## Problem Statement

The current organ donation system faces several critical challenges:
- Lack of transparency in organ allocation processes
- Delays in matching donors with recipients
- Limited trust in the fairness of distribution
- Inefficient tracking of donor wishes and recipient priorities
- 98% of people needing transplants don't receive them due to system inefficiencies

## Solution

This smart contract system provides:
- **Immutable Donor Registry**: Permanent, tamper-proof record of donor wishes
- **Priority-Based Matching**: Automated matching based on medical compatibility and urgency
- **Transparent Allocation**: All decisions recorded on-chain for full transparency
- **Outcome Tracking**: Complete tracking of transplant outcomes and success rates
- **Real-time Availability**: Instant visibility into organ availability and recipient needs

## Features

### For Donors
- Register donation wishes with specific organ preferences
- Update or revoke donor status at any time
- Transparent record of donation intentions

### For Recipients
- Register for organ waiting lists with medical priority levels
- View position in queue and estimated waiting time
- Transparent matching process

### For Medical Facilities
- Verify donor authorization instantly
- Access priority-matched recipient lists
- Report transplant outcomes for tracking

## Smart Contract: organ-donor-registry

The core contract manages:
- Donor registration and profile management
- Organ availability tracking
- Recipient registration and priority queuing
- Matching algorithms based on compatibility
- Transplant outcome recording
- Statistical reporting

## Technical Architecture

Built on Stacks blockchain using Clarity smart contracts:
- Immutable data storage
- Transparent verification
- Automated matching logic
- On-chain governance
- Privacy-preserving design

## Real-World Impact

- **17M+ people** need organ transplants annually
- **Only 2%** receive transplants under current systems
- **Blockchain verification** ensures donor wishes are honored
- **Priority matching** ensures fair, transparent allocation
- **Reduced wait times** through efficient matching

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for blockchain interaction

### Installation

```bash
# Clone the repository
git clone https://github.com/williamsribena/organ-donation-registry.git

# Navigate to project directory
cd organ-donation-registry

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Check contracts
clarinet check
```

## Usage

### Register as Donor
```clarity
(contract-call? .organ-donor-registry register-donor 
  "John Doe" 
  u30 
  (list "kidney" "liver"))
```

### Register as Recipient
```clarity
(contract-call? .organ-donor-registry register-recipient
  "Jane Smith"
  u5
  "kidney"
  u8)
```

### Match Donor to Recipient
```clarity
(contract-call? .organ-donor-registry match-organ
  u1
  u1)
```

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License

## Disclaimer

This is a demonstration project for blockchain-based organ donation systems. It is not intended for production use in medical settings without proper regulatory approval and comprehensive testing.

## Contact

For questions or collaboration opportunities, please open an issue on GitHub.

---

**Building trust and transparency in organ donation, one block at a time.**
