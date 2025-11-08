// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity 0.8.19;

import "forge-std/Script.sol";
import {IERC20} from "@yield-protocol/utils-v2/src/token/IERC20.sol";
import {IPool} from "../src/interfaces/IPool.sol";

contract InitializeCelo is Script {
    // Deployed pool addresses (from DeployCelo.s.sol output)
    address constant CKES_POOL = 0x0870dE39Aab3046cAC6E2F6Bc0Bd7c8e61c30f1f;
    address constant USDT_POOL = 0x84b5f96510C160D7Ca1Db2540339Fab7646e9F33;

    // Token addresses (environment-specific)
    address constant CKES = 0x456a3D042C0DbD3db53D5489e98dFb038553B0d0;
    address constant USDT = 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e;
    address constant FY_CKES = 0x774Dce3065C04A61D564470f78b07411Bd38edc5;
    address constant FY_USDT = 0xCD3F00B3C646210DE13557d6C555E98efea7F767;

    // Initial liquidity configuration
    // Using small amounts for initial testing
    uint256 constant INITIAL_CKES = 646 * 1e18;  // 646 cKES (18 decimals)
    uint256 constant INITIAL_USDT = 5 * 1e6;     // 5 USDT (6 decimals)

    // Additional fyToken amounts (1/9 of initial for tradeable state)
    uint256 constant ADDITIONAL_FY_CKES = INITIAL_CKES / 9;  // ~71.78 fyCKES
    uint256 constant ADDITIONAL_FY_USDT = INITIAL_USDT / 9;  // ~0.556 fyUSDT

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("===========================================");
        console.log("Initialization Script for Celo Pools");
        console.log("===========================================");
        console.log("Deployer address:", deployer);
        console.log("");

        vm.startBroadcast(deployerPrivateKey);

        // Initialize cKES pool
        initializePool(
            CKES_POOL,
            CKES,
            FY_CKES,
            INITIAL_CKES,
            ADDITIONAL_FY_CKES,
            deployer,
            "cKES"
        );

        console.log("");

        // Initialize USDT pool
        initializePool(
            USDT_POOL,
            USDT,
            FY_USDT,
            INITIAL_USDT,
            ADDITIONAL_FY_USDT,
            deployer,
            "USDT"
        );

        vm.stopBroadcast();

        console.log("");
        console.log("===========================================");
        console.log("Initialization Complete");
        console.log("===========================================");
    }

    /// @notice Initialize a pool with liquidity (idempotent)
    /// @param poolAddress The deployed pool address
    /// @param baseToken The base token address
    /// @param fyToken The fyToken address
    /// @param initialBase Amount of base tokens to initialize with
    /// @param additionalFY Additional fyTokens to add for tradeable state
    /// @param recipient Address to receive LP tokens
    /// @param name Pool name for logging
    function initializePool(
        address poolAddress,
        address baseToken,
        address fyToken,
        uint256 initialBase,
        uint256 additionalFY,
        address recipient,
        string memory name
    ) internal {
        IPool pool = IPool(poolAddress);

        console.log("-------------------------------------------");
        console.log("Pool:", name);
        console.log("Address:", poolAddress);

        // IDEMPOTENCY CHECK: Skip if already initialized
        uint256 totalSupply = pool.totalSupply();
        if (totalSupply > 0) {
            console.log("Status: ALREADY INITIALIZED (totalSupply=%s)", totalSupply);
            console.log("Skipping...");
            console.log("-------------------------------------------");
            return;
        }

        console.log("Status: NOT INITIALIZED");
        console.log("");

        // Check balances before proceeding
        uint256 baseBalance = IERC20(baseToken).balanceOf(recipient);
        uint256 fyBalance = IERC20(fyToken).balanceOf(recipient);

        console.log("Required base tokens:", initialBase);
        console.log("Available base tokens:", baseBalance);
        console.log("Required fyTokens (optional):", additionalFY);
        console.log("Available fyTokens:", fyBalance);
        console.log("");

        require(baseBalance >= initialBase, "Insufficient base token balance");

        // Step 1: Transfer base tokens to pool for initialization
        console.log("Step 1: Transferring %s base tokens to pool", initialBase);
        IERC20(baseToken).transfer(poolAddress, initialBase);

        // Step 2: Initialize pool
        console.log("Step 2: Calling pool.init()");
        (uint256 baseIn, uint256 fyTokenIn, uint256 lpMinted) = pool.init(recipient);

        console.log("Pool initialized successfully!");
        console.log("  Base used: %s", baseIn);
        console.log("  FyToken used: %s", fyTokenIn);
        console.log("  LP tokens minted: %s", lpMinted);
        console.log("");

        // Step 3 (optional): Add fyTokens for tradeable state
        if (fyBalance >= additionalFY && additionalFY > 0) {
            console.log("Step 3: Adding %s fyTokens for tradeable state", additionalFY);
            IERC20(fyToken).transfer(poolAddress, additionalFY);
            uint128 baseOut = pool.sellFYToken(recipient, 0);
            console.log("FyTokens sold for %s base tokens", baseOut);
            console.log("Pool is now in tradeable state!");
        } else {
            console.log("Step 3: SKIPPED (insufficient fyTokens)");
            console.log("Warning: Pool initialized but not yet tradeable");
            console.log("Pool will need fyTokens added separately");
        }

        console.log("-------------------------------------------");
    }
}
