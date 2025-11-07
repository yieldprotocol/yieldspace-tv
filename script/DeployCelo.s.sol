// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity 0.8.19;

import "forge-std/Script.sol";
import {PoolNonTv} from "../src/Pool/Modules/PoolNonTv.sol";

contract DeployCelo is Script {
    address constant CKES = 0x456a3D042C0DbD3db53D5489e98dFb038553B0d0;
    address constant USDT = 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e;

    address constant FY_CKES = 0x774Dce3065C04A61D564470f78b07411Bd38edc5;
    address constant FY_USDT = 0xCD3F00B3C646210DE13557d6C555E98efea7F767;

    // Pool parameters
    // Tenor: 3 months = 7,884,000 seconds
    // ts = (1 << 64) / 7,884,000 = 2,339,826,654,429
    int128 constant TS = 2339826654429;

    // g1Fee: 0.20% = 20 basis points
    uint16 constant G1_FEE = 20;

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        // Deploy PoolNonTv for cKES
        PoolNonTv poolCKES = new PoolNonTv(
            CKES,
            FY_CKES,
            TS,
            G1_FEE
        );
        console.log("PoolNonTv cKES deployed at:", address(poolCKES));

        // Deploy PoolNonTv for USDT
        PoolNonTv poolUSDT = new PoolNonTv(
            USDT,
            FY_USDT,
            TS,
            G1_FEE
        );
        console.log("PoolNonTv USDT deployed at:", address(poolUSDT));

        vm.stopBroadcast();
    }
}
