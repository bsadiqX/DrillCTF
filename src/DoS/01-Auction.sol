// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

contract Auction {
    address public highestBidder;
    uint256 public highestBid;
    address public owner;

    error BidTooLow();
    error FailedTransaction();

    // owner seeds the auction with a starting bid
    constructor() payable {
        owner = msg.sender;
        highestBidder = msg.sender;
        highestBid = msg.value;
    }

    function bid() public payable {
        if (msg.value <= highestBid) revert BidTooLow();

        address oldBidder = highestBidder;
        uint256 oldBid = highestBid;

        highestBidder = msg.sender;
        highestBid = msg.value;

        (bool ok, ) = oldBidder.call{value: oldBid}("");
        if (!ok) revert FailedTransaction();
    }
}