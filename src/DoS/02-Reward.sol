// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

import {DrillToken} from "../DrillToken.sol";

contract Reward {
    DrillToken public token;
    address public owner;
    address[] public users;
    uint256 public deadline = block.timestamp + 30 days;
    uint256 public rewardAmount = 1 ether;
    mapping(address user => uint256) public balances;

    constructor(DrillToken _token) {
        token = _token;
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    /// @notice Join the reward program before the deadline.
    /// @dev Anyone can call this. Each new address is pushed into `users` and owed `rewardAmount`.
    /// After the deadline joining is closed and the owner is expected to call `distribute()`.
    function join() external {
        if (block.timestamp > deadline) revert();
        if (balances[msg.sender] == 0) { // checks if user has already joined
            users.push(msg.sender);
            balances[msg.sender] = rewardAmount;
        }
    }

    /// @notice Pay every joined user. Only the owner, only after the deadline.
    function distribute() external onlyOwner {
        require(block.timestamp > deadline, "too early");
        for (uint256 i; i < users.length; i++) {
            address user = users[i];
            uint256 amt = balances[user];
            balances[user] = 0; // a repeated call pays 0, even though owner is trusted to call the function only once.
            token.transfer(user, amt);
        }
    }
}