# Denial of service (DoS)
DoS vulnerability occurs when a legitimate user, group, or protocol itself is prevented from successfully executing an operation that should otherwise be available.

## #01: Reverting receiver blocks a push payment
**Class:** DoS (external call failure)
**Root cause:** `bid()` refunds the previous bidder inside the same transaction. If that refund reverts, nobody can bid anymore.

**Vulnerable code:** `src/DoS/01-Auction.sol`
**Fix:** `src/DoS/fixes/01-AuctionFixed.sol`

**@Audit:** is there an ETH or token transfer to another user's address inside a function that other users depend on? If that transfer can revert and the revert blocks the function, it's a DoS.


## #02: Unbounded loop
**Class:** DoS (gas limit)
**Root cause:** `distribute()` loops over `users`, which anyone can grow with `join()`. Once the loop costs more than a block's gas, it can never run again.

**Vulnerable code:** `src/DoS/02-Reward.sol`
**Fix:** `src/DoS/fixes/02-RewardFixed.sol`

**@Audit:** is there a `for` loop over an array that users can push into? Who can grow it, and how cheap is it?