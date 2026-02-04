EcycleX is a decentralized platform that incentivizes proper electronic waste disposal through blockchain-based rewards. Users earn tokens for responsibly recycling electronic devices, creating a transparent and verifiable system for tracking e-waste management.

## Overview

Electronic waste is one of the fastest-growing waste streams globally. EcycleX addresses this environmental challenge by creating economic incentives for proper e-waste disposal. The platform tokenizes recycling activities, allowing users to earn rewards while contributing to environmental sustainability.

## Features

- **E-Waste Registration**: Register electronic devices with detailed specifications for tracking
- **Recycling Center Management**: Authorized facilities can verify and process e-waste
- **Token Rewards**: Earn ECX tokens based on device type and condition
- **Verification System**: Multi-step verification ensures authentic recycling activities
- **Recycling History**: Transparent tracking of all recycling transactions
- **User Statistics**: Track individual contributions and rewards earned
- **Weight-Based Rewards**: Calculate rewards based on device weight and category
- **Status Tracking**: Monitor recycling requests from submission to completion

## Smart Contract Architecture

The EcycleX smart contract manages:
- User registration and verification
- Recycling center authorization
- E-waste item registration and tracking
- Reward calculation and distribution
- Recycling request lifecycle management
- Statistics and reporting

## Token Economics

ECX tokens are awarded based on:
- Device category (phones, laptops, tablets, monitors, etc.)
- Device condition (working, damaged, broken)
- Weight of the device
- Verification by authorized recycling centers

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
clarinet check
```

### Running Tests

```bash
clarinet test
```

## Contract Functions

### Public Functions
- `register-user`: Register as a platform user
- `register-recycling-center`: Register as an authorized recycling facility
- `register-ewaste`: Submit e-waste for recycling
- `verify-ewaste`: Recycling centers verify submitted items
- `complete-recycling`: Finalize recycling and distribute rewards
- `claim-rewards`: Users claim their earned tokens

### Read-Only Functions
- `get-user-info`: Retrieve user profile and statistics
- `get-recycling-center-info`: Get recycling center details
- `get-ewaste-info`: View e-waste item information
- `get-user-rewards`: Check user reward balance
- `get-total-recycled`: View platform-wide recycling statistics

## Security

- Only authorized recycling centers can verify e-waste
- Multiple verification steps prevent fraud
- Immutable record of all recycling activities
- Time-stamped transactions for audit trails

## Environmental Impact

EcycleX contributes to:
- Reduced landfill waste
- Increased proper e-waste disposal rates
- Economic incentives for environmental action
- Transparent tracking of recycling efforts
- Community engagement in sustainability

## License

MIT License

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.
