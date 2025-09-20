# ExecutiveChoice

ExecutiveChoice is a transparent voting mechanism for C-suite appointments and strategic decisions built on the Stacks blockchain using Clarity smart contracts. This decentralized platform enables stakeholders to propose candidates for executive positions and vote on strategic decisions in a transparent, blockchain-based manner.

## Features

- **Executive Position Management**: Support for CEO, CTO, CFO, and COO positions
- **Proposal Creation**: Stakeholders can propose candidates for executive roles
- **Weighted Voting System**: Voting power can be configured for different stakeholders
- **Time-bound Proposals**: Automatic expiration after voting period (24 hours)
- **Transparent Results**: All votes and outcomes are recorded on-chain
- **Access Control**: Contract owner can manage voting power and system settings
- **Proposal Execution**: Automatic appointment of successful candidates
- **Governance Controls**: Ability to enable/disable voting and close proposals

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Voting Period**: 144 blocks (~24 hours assuming 10-minute blocks)
- **Minimum Voting Power**: 1 unit
- **Supported Positions**: 4 C-suite roles (CEO, CTO, CFO, COO)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- [Node.js](https://nodejs.org/) (v16 or higher) for testing
- [Stacks CLI](https://docs.stacks.co/understand-stacks/command-line-interface) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ExecutiveChoice
```

2. Navigate to the contract directory:
```bash
cd ExecutiveChoice_contract
```

3. Install dependencies for testing:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Deploy the Contract

```bash
clarinet deploy --testnet
```

### Initialize Voting Power

```clarity
;; Set voting power for stakeholders (only contract owner)
(contract-call? .ExecutiveChoice set-voting-power 'SP1EXAMPLE... u100)
```

### Create a Proposal

```clarity
;; Propose a candidate for CEO position
(contract-call? .ExecutiveChoice create-proposal
  'SP1CANDIDATE... ;; candidate address
  u1 ;; position (1 = CEO)
  "New CEO Proposal" ;; title
  "Proposing John Doe as our new CEO based on his 15 years of experience..." ;; description
)
```

### Vote on a Proposal

```clarity
;; Vote in favor of proposal #1
(contract-call? .ExecutiveChoice vote u1 true)

;; Vote against proposal #1
(contract-call? .ExecutiveChoice vote u1 false)
```

### Execute a Successful Proposal

```clarity
;; Execute proposal after voting period ends (if passed)
(contract-call? .ExecutiveChoice execute-proposal u1)
```

## Contract Functions Documentation

### Public Functions

#### `set-voting-power(address: principal, power: uint)`
Sets voting power for a stakeholder address. Only callable by contract owner.

**Parameters:**
- `address`: Principal address of the stakeholder
- `power`: Voting power units to assign

**Returns:** `(response bool uint)`

#### `create-proposal(candidate: principal, position: uint, title: string-ascii, description: string-ascii)`
Creates a new proposal for executive appointment.

**Parameters:**
- `candidate`: Principal address of the proposed candidate
- `position`: Executive position (1=CEO, 2=CTO, 3=CFO, 4=COO)
- `title`: Proposal title (max 100 characters)
- `description`: Proposal description (max 500 characters)

**Returns:** `(response uint uint)` - Returns proposal ID on success

#### `vote(proposal-id: uint, vote-for: bool)`
Casts a vote on an active proposal.

**Parameters:**
- `proposal-id`: ID of the proposal to vote on
- `vote-for`: true for yes vote, false for no vote

**Returns:** `(response bool uint)`

#### `execute-proposal(proposal-id: uint)`
Executes a passed proposal, appointing the candidate to the position.

**Parameters:**
- `proposal-id`: ID of the proposal to execute

**Returns:** `(response bool uint)`

#### `close-proposal(proposal-id: uint)`
Closes an active proposal. Only callable by contract owner or proposer.

**Parameters:**
- `proposal-id`: ID of the proposal to close

**Returns:** `(response bool uint)`

#### `toggle-voting()`
Enables or disables the voting system. Only callable by contract owner.

**Returns:** `(response bool uint)` - Returns new voting status

### Read-Only Functions

#### `get-proposal(proposal-id: uint)`
Retrieves detailed information about a proposal.

#### `get-voting-power(address: principal)`
Returns the voting power of a given address.

#### `get-vote(proposal-id: uint, voter: principal)`
Gets vote details for a specific voter and proposal.

#### `get-executive(position: uint)`
Returns current executive holder for a position.

#### `get-proposal-counter()`
Returns the current proposal counter.

#### `is-voting-enabled()`
Checks if voting is currently enabled.

#### `get-position-name(position: uint)`
Returns the human-readable name for a position ID.

#### `has-proposal-passed(proposal-id: uint)`
Checks if a proposal has more votes for than against.

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Setup

1. **Initialize Voting Power**: Set voting power for initial stakeholders
2. **Configure Governance**: Ensure proper access controls are in place
3. **Test Functionality**: Create test proposals to verify system operation

## Security Notes

### Access Controls
- Only the contract owner can set voting power for addresses
- Only the contract owner can toggle voting system on/off
- Proposals can only be closed by the contract owner or original proposer

### Voting Safeguards
- Users cannot vote twice on the same proposal
- Voting requires minimum voting power (1 unit)
- Proposals automatically expire after the voting period
- Only active proposals accept votes

### Execution Requirements
- Proposals can only be executed after the voting period ends
- Proposals must have more votes for than against to be executed
- Each proposal can only be executed once

### Recommendations
- Regularly audit voting power distributions
- Monitor proposal creation and voting patterns
- Implement additional governance mechanisms for critical decisions
- Consider multi-signature requirements for sensitive operations
- Establish clear procedures for emergency situations

## Error Codes

- `u100`: Not authorized
- `u101`: Proposal not found
- `u102`: Proposal expired
- `u103`: Already voted
- `u104`: Invalid position
- `u105`: Proposal not active
- `u106`: Insufficient voting power

## Testing

Run the test suite to verify contract functionality:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions, please open an issue in the repository or contact the development team.