
A decentralized platform that bridges the gap between students seeking internship opportunities and verified companies offering positions. The system leverages blockchain technology to ensure credential authenticity, transparent application tracking, and trustless interactions between all parties.

## Overview

The Internship Placement Network creates a secure, transparent ecosystem where:
- Students can register with verified on-chain credentials
- Companies maintain verified profiles with reputation scores
- Internship positions are posted with clear requirements and compensation
- Applications are tracked immutably on the blockchain
- Credential validation happens automatically through cryptographic proofs

## Core Features

### Student Management
- Profile registration with credential verification
- Skill set and education tracking
- Application history and status tracking
- Reputation building through completed internships

### Company Management
- Verified company registration system
- Reputation scoring based on past internships
- Position posting and management
- Application review and selection workflow

### Position Management
- Detailed internship posting creation
- Duration, compensation, and requirement specification
- Position status tracking (open/filled/cancelled)
- Applicant management per position

### Application System
- Student application submission
- Multi-stage application status tracking
- Company-side application review
- Completion verification and feedback

### Credential Validation
- On-chain credential issuance and verification
- Skill certification by authorized issuers
- Credential expiry management
- Tamper-proof credential storage

## Smart Contract Architecture

The system consists of a single comprehensive smart contract that manages:
- Student profiles and credentials
- Company profiles and reputation
- Internship position listings
- Application lifecycle management
- Credential validation logic

## Data Structures

### Students
- Principal identifier
- Profile information
- Verified credentials list
- Application history
- Completion count

### Companies
- Principal identifier
- Verification status
- Reputation score
- Active positions
- Past internship count

### Positions
- Unique position ID
- Company owner
- Requirements and description
- Duration and compensation
- Application deadline
- Current status

### Applications
- Unique application ID
- Student and position references
- Application timestamp
- Current status
- Company feedback

### Credentials
- Credential ID
- Student holder
- Issuer authority
- Credential type
- Issuance and expiry dates
- Verification status

## Security Features

- Role-based access control
- Principal-based authentication
- Immutable application records
- Verified credential issuance only by authorized parties
- Reputation system to incentivize good behavior

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation
```bash
clarinet check
```

### Testing
Run the test suite to verify contract functionality:
```bash
clarinet test
```

## Usage Examples

### Register as a Student
Students can create profiles and add their verified credentials to participate in the network.

### Register as a Company
Companies undergo verification to post internship positions and review applications.

### Post an Internship
Verified companies can create detailed internship listings with specific requirements.

### Apply for a Position
Students with matching credentials can submit applications to open positions.

### Verify Credentials
Authorized issuers can validate and issue credentials to students on-chain.

## Project Structure

```
internship-placement-network/
├── contracts/
│   └── internship-placement-network.clar
├── tests/
│   └── internship-placement-network_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## License

MIT
