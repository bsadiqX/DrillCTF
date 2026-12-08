// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;
import {Test} from "forge-std/Test.sol";
import {DrillToken} from "../../src/DrillToken.sol";
import {Reward} from "../../src/DoS/02-Reward.sol";

contract RewardTest is Test {
    DrillToken token;
    Reward reward;

    function setUp() public {
        token = new DrillToken();
        reward = new Reward(token);
        token.transfer(address(reward), 1_000_000 ether);
    }

    function _join(uint256 count) internal {
        for (uint256 i = 1; i < count; i++) {
            vm.prank(address(uint160(i)));
            reward.join();
        }
    }

    function test_distributeWorksWithFewUsers() public {
        _join(10);
        vm.warp(block.timestamp + 31 days);
        (bool ok, ) = address(reward).call{gas: 30_000_000}(abi.encodeCall(Reward.distribute, ()));
        assertTrue(ok);
    }

    function test_distributeBlockedWithManyUsers() public {
        _join(2000);
        vm.warp(block.timestamp + 31 days);
        (bool ok, ) = address(reward).call{gas: 30_000_000}(abi.encodeCall(Reward.distribute, ()));
        assertFalse(ok);
    }
}