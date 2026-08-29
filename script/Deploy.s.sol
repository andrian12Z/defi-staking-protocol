// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {MockToken} from "../src/MockToken.sol";
import {Staking} from "../src/Staking.sol";

contract DeployScript is Script {
    function run() external returns (MockToken token, Staking staking) {
        vm.startBroadcast();

        token = new MockToken();
        staking = new Staking(address(token));

        vm.stopBroadcast();
    }
}
