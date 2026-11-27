// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../contracts/KumpulPay.sol";

/// @notice Deploy KumpulPay to Aevum testnet (or any EVM chain).
/// Usage: TOKEN=0x456569838f1d43009A91ebA4263147Afd7233483 forge script script/Deploy.s.sol --rpc-url https://rpc-test.qday.info --broadcast --legacy
/// Deployer key: cast wallet import aevum-deployer --interactive, then --account aevum-deployer
/// (or --private-key $KEY for a test-only key).
contract Deploy is Script {
    function run() external returns (KumpulPay pay) {
        address token = vm.envOr("TOKEN", address(0x456569838f1d43009A91ebA4263147Afd7233483));
        vm.startBroadcast();
        pay = new KumpulPay(token);
        vm.stopBroadcast();
        console2.log("KumpulPay deployed:", address(pay));
        console2.log("token:", token);
    }
}
