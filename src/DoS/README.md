# Denial of service (DoS)
DoS vulnerability occurs when a legitimate user, group, or protocol itself is prevented from successfully executing an operation that should otherwise be available.

## #01: Reverting receiver blocks a push payment

**Class:** DoS (external call failure)
**Root cause:** `bid()` refunds the previous bidder inside the same transaction. If that refund reverts, nobody can bid anymore.

**Vulnerable code:** `src/DoS/01-Auction.sol` `test/DoS/01-Auction.t.sol`

**Fix:** pull over push. Record what is owed in a `pending` mapping and let users call `withdraw()` themselves. A failing receiver then only blocks its own withdrawal.

**@Audit:** is there an ETH or token transfer to another user's address inside a function that other users depend on? If that transfer can revert and the revert blocks the function, it's a DoS.