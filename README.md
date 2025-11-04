# Peer Lending Student Loans

## Overview

The Peer Lending Student Loans platform is an innovative blockchain-based alternative student loan system that connects alumni lenders with current students at their alma mater. Built on the Stacks blockchain using Clarity smart contracts, this platform enables reduced interest rates, flexible terms, and community-driven student financing while maintaining transparency and security.

## Purpose

This system aims to:
- **Match students with alumni lenders** from the same institution for community-driven lending
- **Assess creditworthiness** using transparent, fair criteria for loan approval
- **Manage loan terms** including amounts, interest rates, and repayment schedules
- **Process repayments** with automatic tracking and verification
- **Track default rates** for risk management and lender protection

## Key Features

### For Students (Borrowers)
- Register with student verification
- Apply for loans with flexible amounts
- View available lenders from their school
- Accept loan offers with clear terms
- Make repayments on transparent schedules
- Track loan balance and payment history
- Build credit reputation on-chain

### For Alumni (Lenders)
- Register as verified lenders
- Set lending capacity and terms
- Choose students to support
- Offer competitive interest rates
- Monitor loan performance
- Receive automated repayments
- Track portfolio and returns
- Support their alma mater community

### For Universities
- Verify student enrollment
- Monitor loan activity
- Support alumni-student connections
- Track default rates
- Ensure compliance
- Facilitate community engagement

### For Administrators
- Verify lenders and students
- Monitor platform health
- Manage risk parameters
- Generate analytics
- Handle defaults
- Ensure regulatory compliance

## Smart Contract Architecture

### Student Loan Manager Contract

The core smart contract manages:

1. **Student & Lender Registration**
   - Student enrollment verification
   - Alumni lender verification
   - University affiliation tracking
   - Credit history initialization

2. **Creditworthiness Assessment**
   - On-chain credit scoring
   - GPA consideration (if provided)
   - Previous loan history
   - Repayment track record
   - Risk tier classification

3. **Loan Matching & Creation**
   - Student loan requests
   - Lender offer creation
   - Terms negotiation
   - Automated matching
   - Loan origination

4. **Loan Terms Management**
   - Principal amount tracking
   - Interest rate calculation
   - Repayment schedule
   - Due date management
   - Early payoff handling

5. **Repayment Processing**
   - Payment acceptance
   - Balance updating
   - Interest calculation
   - Payment history tracking
   - Completion verification

6. **Default Tracking**
   - Missed payment detection
   - Default threshold management
   - Lender notification
   - Credit score impact
   - Recovery process

## Technology Stack

- **Blockchain**: Stacks (Bitcoin Layer-2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet Test Suite
- **Network**: Stacks Mainnet/Testnet

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v16 or higher)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/babalolaferanmi81/Peer-lending-student-loans.git

# Navigate to project directory
cd Peer-lending-student-loans

# Install dependencies
npm install

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

### Project Structure

```
Peer-lending-student-loans/
├── contracts/
│   └── student-loan-manager.clar  # Main smart contract
├── tests/
│   └── student-loan-manager.test.ts # Contract tests
├── settings/
│   ├── Devnet.toml               # Development network config
│   ├── Testnet.toml              # Testnet configuration
│   └── Mainnet.toml              # Mainnet configuration
├── Clarinet.toml                 # Project configuration
└── README.md                     # This file
```

## Usage

### Deploying Contracts

```bash
# Check contract validity
clarinet check

# Run in console for testing
clarinet console

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

### Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/student-loan-manager.test.ts
```

## Contract Functions

### Registration
- `register-student`: Register student with university affiliation
- `register-lender`: Register alumni lender with university connection
- `verify-student`: Admin verification of student enrollment
- `verify-lender`: Admin verification of alumni status
- `get-student-profile`: Retrieve student information
- `get-lender-profile`: Retrieve lender information

### Loan Management
- `create-loan-request`: Student requests loan with amount and terms
- `create-loan-offer`: Lender offers loan to specific student
- `accept-loan-offer`: Student accepts lender's offer
- `get-loan-details`: View loan information
- `get-active-loans-count`: Count active loans for user

### Creditworthiness
- `assess-credit-score`: Calculate student credit score
- `update-credit-score`: Modify score based on payment history
- `get-credit-tier`: Determine risk tier for lending decisions

### Repayment
- `make-payment`: Process loan payment
- `calculate-interest`: Compute interest owed
- `get-payment-history`: View all payments for a loan
- `check-payment-due`: Verify if payment is overdue

### Default Management
- `mark-default`: Flag loan as defaulted
- `calculate-default-penalty`: Compute late fees
- `get-default-rate`: Platform-wide default statistics
- `handle-recovery`: Process recovered funds

## Benefits

### Lower Interest Rates
Alumni lenders can offer rates 2-5% lower than traditional lenders due to reduced overhead and community motivation.

### Flexible Terms
Customized repayment schedules based on post-graduation employment and income.

### Community Connection
Strengthens alumni-student relationships and university community bonds.

### Transparent Process
Blockchain ensures all terms, payments, and histories are verifiable and immutable.

### Credit Building
On-chain payment history helps students build verifiable credit records.

## Risk Management

- Creditworthiness assessment before loan approval
- Diversification encouraged for lender portfolios
- Default tracking and risk-adjusted pricing
- University involvement in verification
- Transparent historical data for decision-making
- Smart contract automation reduces errors

## Security Considerations

- University verification required for students
- Alumni verification required for lenders
- Multi-signature admin controls
- Payment validation before balance updates
- Immutable loan terms after acceptance
- Default protection mechanisms

## Compliance

Designed with awareness of:
- Truth in Lending Act (TILA) requirements
- Fair Credit Reporting Act (FCRA)
- State usury laws
- Student loan regulations
- Privacy regulations (FERPA)
- Anti-money laundering (AML) requirements

## Use Cases

### Recent Graduate Scenario
Alumni from 5 years ago lends $10,000 at 4% interest to current senior, knowing their alma mater experience and wanting to help the next generation.

### Refinancing Scenario
Student with existing high-interest private loans (8-12%) refinances with alumni network at 5% rate, saving thousands over loan lifetime.

### Income-Sharing Agreement
Lender and student agree to flexible repayment based on post-graduation income percentages rather than fixed amounts.

## Roadmap

- **Phase 1**: Core contract deployment (Current)
- **Phase 2**: Student and lender web portals
- **Phase 3**: Mobile applications
- **Phase 4**: Integration with university systems
- **Phase 5**: Credit bureau reporting integration
- **Phase 6**: Multi-university expansion
- **Phase 7**: Loan marketplace features
- **Phase 8**: Automated underwriting AI

## Support

For questions or issues:
- Open a GitHub issue
- Contact: support@peer-lending-student-loans.com

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built to make higher education more affordable through community-driven lending. Special thanks to alumni, students, and universities committed to accessible education financing.

---

**Note**: This project is under active development. Smart contracts should be thoroughly audited and comply with all applicable lending regulations before mainnet deployment with real funds.

**Legal Disclaimer**: This platform is for demonstration purposes. Actual implementation requires legal review, regulatory compliance, and appropriate licensing for student loan origination.
