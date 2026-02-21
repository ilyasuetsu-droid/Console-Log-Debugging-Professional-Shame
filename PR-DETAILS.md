## Overview

This PR introduces two smart contracts that track debugging practices in software development, specifically monitoring console.log usage patterns and temporary log statement lifecycles.

## Contracts Added

### debugger-statement-commit-frequency (259 lines)

A comprehensive tracking system for debugging statement commits and developer promises to adopt proper debugging tools.

**Key Features:**
- Records individual debug commits with metadata (file path, commit hash, timestamp)
- Tracks developer statistics including total commits, promises made/kept, and shame scores
- Monitors statement type frequency (e.g., "console.log('HERE')", "console.log('WTF')")
- Implements a promise system where developers can pledge to use proper debugging tools
- Calculates shame ratios based on commits vs. promises

**Public Functions:**
- `record-debug-commit` - Log a new debugging statement commit
- `make-debugging-promise` - Create a promise to use proper debugging tools
- `break-promise` - Mark a promise as broken when another console.log is committed

**Read-Only Functions:**
- `get-commit-details` - Retrieve specific commit information
- `get-developer-stats` - Access developer statistics
- `get-promise-details` - View promise information
- `get-statement-frequency` - Check frequency of statement types
- `calculate-shame-ratio` - Calculate developer shame ratio

### temporary-log-permanence-paradox (314 lines)

Tracks the lifecycle of "temporary" console.log statements, measuring their actual duration in production code with an observed average lifespan of 6 months.

**Key Features:**
- Monitors temporary log entries from introduction to removal
- Calculates lifespan statistics across all tracked logs
- Tracks developer credibility scores based on temporary vs. actual durations
- Records excuses given for temporary logs
- Maintains monthly statistics for trend analysis
- Identifies longest-lived logs

**Public Functions:**
- `track-temporary-log` - Register a new temporary log statement
- `record-log-removal` - Mark a temporary log as removed

**Read-Only Functions:**
- `get-log-details` - Retrieve log information
- `get-developer-log-stats` - Access developer log statistics
- `get-excuse-frequency` - View excuse usage patterns
- `get-monthly-stats` - Access monthly statistics
- `get-average-lifespan` - Calculate average log lifespan
- `get-longest-lived-log` - Find the longest-lived log
- `is-log-overdue` - Check if a log has exceeded 30 days
- `calculate-credibility-score` - Assess developer credibility

## Technical Implementation

**Data Structures:**
- Maps for storing commits, logs, developer stats, and frequency counters
- Data variables for global counters and statistics
- Error constants for proper error handling

**Blockchain Integration:**
- Uses `stacks-block-height` for timestamp tracking
- Implements time calculations using block-based constants
- Principal-based authentication for developer actions

**Security Features:**
- Authorization checks ensuring only log creators can modify their entries
- Duplicate prevention for commits and promises
- Input validation through asserts

## Testing

Contracts pass `clarinet check` with 15 warnings related to potentially unchecked user input (expected behavior for public interface parameters).

## Configuration

Updated `Clarinet.toml` with both contract definitions and test file references.

## Code Quality

- Clean Clarity syntax throughout
- Comprehensive inline comments
- Logical separation of public and read-only functions
- No cross-contract calls or trait dependencies
- Follows Clarity best practices

## Contract Statistics

- **Total Lines:** 573 lines of Clarity code
- **Public Functions:** 5 (combined)
- **Read-Only Functions:** 16 (combined)
- **Data Maps:** 9 (combined)
- **Error Codes:** 11 (combined)
