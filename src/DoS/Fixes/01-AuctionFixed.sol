// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

// Fix: pull over push. bid() never sends ETH, users withdraw their own refund.
contract AuctionPull {
    address public highestBidder;
    uint256 public highestBid;
    address public owner;
    mapping(address user => uint256) public pending;

    error BidTooLow();
    error FailedTransaction();

    constructor() payable {
        owner = msg.sender;
        highestBidder = msg.sender;
        highestBid = msg.value;
    }

    function bid() public payable {
        if (msg.value <= highestBid) revert BidTooLow();

        // record what is owed instead of sending it
        pending[highestBidder] += highestBid;

        highestBidder = msg.sender;
        highestBid = msg.value;
    }

    function withdraw() external {
        uint256 amt = pending[msg.sender];
        pending[msg.sender] = 0; // zero before sending
        (bool ok, ) = msg.sender.call{value: amt}("");
        if (!ok) revert FailedTransaction();
    }
}