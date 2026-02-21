# Console Log Debugging Professional Shame

A satirical yet functional smart contract system that monitors and tracks the prevalence of console.log debugging statements in production code.

## Overview

This project implements a blockchain-based tracking system for debugging practices in software development. It humorously monitors the frequency and lifecycle of "temporary" debugging statements that somehow make it into production code.

## Contracts

### 1. debugger-statement-commit-frequency

Tracks the frequency of debugging statement commits and monitors promises to use "proper debugging tools" while developers continue adding console.log statements.

**Key Features:**
- Records commit events containing debugging statements
- Tracks promises made to use proper debugging tools
- Maintains statistics on debugging statement frequency
- Monitors developer commitment patterns

### 2. temporary-log-permanence-paradox

Measures the lifespan of supposedly "temporary" console.log statements in the codebase, with data showing an average lifespan of 6 months.

**Key Features:**
- Tracks introduction date of "temporary" logs
- Measures actual duration in production
- Calculates average lifespan statistics
- Records removal events and patterns

## Technical Details

This system is built using Clarity smart contracts on the Stacks blockchain, providing:
- Immutable records of debugging statement lifecycle
- Transparent tracking of development practices
- Community-driven accountability metrics
- Historical analysis capabilities

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd Console-Log-Debugging-Professional-Shame
```

2. Install dependencies:
```bash
npm install
```

3. Check contracts:
```bash
clarinet check
```

## Usage

### Testing

Run the test suite:
```bash
npm test
```

Check contract syntax:
```bash
clarinet check
```

### Deployment

Deploy to devnet:
```bash
clarinet integrate
```

## Contract Interactions

### Recording Debug Statements

```clarity
;; Record a new debugging statement
(contract-call? .debugger-statement-commit-frequency record-debug-commit 
  u123456 
  "console.log('HERE')")
```

### Tracking Temporary Logs

```clarity
;; Track a temporary log entry
(contract-call? .temporary-log-permanence-paradox track-temporary-log
  u789012
  "console.log('WILL REMOVE BEFORE COMMIT')")
```

## Project Structure

```
Console-Log-Debugging-Professional-Shame/
├── contracts/
│   ├── debugger-statement-commit-frequency.clar
│   └── temporary-log-permanence-paradox.clar
├── tests/
│   ├── debugger-statement-commit-frequency.test.ts
│   └── temporary-log-permanence-paradox.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Development

This project uses Clarinet for smart contract development. The contracts are written in Clarity, a decidable smart contract language optimized for predictability and security.

### Contract Standards

- All contracts follow Clarity best practices
- No cross-contract calls or trait implementations
- Clean, self-contained logic
- Comprehensive error handling

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

MIT License

## Acknowledgments

This project is a humorous take on common debugging practices in software development. It serves both as entertainment and as a functional demonstration of smart contract capabilities.

## Support

For issues, questions, or contributions, please open an issue on GitHub.

---

*"The best debugger was, is, and will always be console.log()" - Anonymous Developer, 2024*
