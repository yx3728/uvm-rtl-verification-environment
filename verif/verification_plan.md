# FIFO Verification Plan

## DUT Assumptions

- Single-clock synchronous FIFO
- Active-low asynchronous reset
- `push` is accepted when `full == 0`
- `pop` is accepted when `empty == 0`
- Simultaneous push/pop preserves count when neither side is blocked

## Critical Scenarios

| ID | Scenario | Strategy | Coverage |
|----|----------|----------|----------|
| RST-001 | Reset clears state | Directed reset at boot and mid-traffic | reset crossed with fill level |
| ORD-001 | FIFO ordering | Scoreboard queue model | push/pop ordering bins |
| FULL-001 | Full boundary | Random bursts until full | count full bin, overflow attempt |
| EMPTY-001 | Empty boundary | Random pops until empty | count empty bin, underflow attempt |
| SIM-001 | Simultaneous push/pop | Constrained random operation mix | push x pop x count cross |

## Assertions

- Reset clears count, empty, and full flags
- Overflow attempts do not increment count
- Underflow attempts do not decrement count
- Protocol signals remain stable during sampled clocking blocks

## Coverage Closure

Coverage gaps are reviewed after each regression. Additional directed sequences should be added for uncovered count transitions, reset timing windows, and illegal operation attempts.

