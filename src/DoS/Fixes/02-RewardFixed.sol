// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

import {DrillToken} from "../../DrillToken.sol";

// Fix 1: pull over push. Each user claims their own reward, no loop.
contract RewardPull {
    DrillToken public token;
    uint256 public deadline = block.timestamp + 30 days;
    uint256 public rewardAmount = 1 ether;
    mapping(address user => uint256) public balances;
    mapping(address user => bool) public joined;

    constructor(DrillToken _token) {
        token = _token;
    }

    function join() external {
        if (block.timestamp > deadline) revert();
        if (!joined[msg.sender]) {
            joined[msg.sender] = true;
            balances[msg.sender] = rewardAmount;
        }
    }

    function claim() external {
        require(block.timestamp > deadline, "too early");
        uint256 amt = balances[msg.sender];
        balances[msg.sender] = 0;
        token.transfer(msg.sender, amt);
    }
}

// Fix 2: batching. The owner pays a slice per call, `nextIndex` remembers where it stopped.

// Fix 3: cap the array. Weakest fix, an attacker can fill the cap and lock real users out.

// Fix 4: merkle tree. The list lives off-chain, only the root is stored.

// There is no join(): the owner builds the tree off-chain and passes the root in.
