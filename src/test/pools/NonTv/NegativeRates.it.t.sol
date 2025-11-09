// SPDX-License-Identifier: BUSL-1.1
pragma solidity >=0.8.13;

import "forge-std/Test.sol";

import "../../../interfaces/IPool.sol";

contract NegativeRatesIntegrationTest is Test {
    // Deployed Celo pools - PoolNonTv with 3-month tenor (deployed Nov 2025, matures Feb 2026)
    IPool constant fyCKES2602Pool = IPool(0x0870dE39Aab3046cAC6E2F6Bc0Bd7c8e61c30f1f);
    IPool constant fyUSDT2602Pool = IPool(0x84b5f96510C160D7Ca1Db2540339Fab7646e9F33);

    bool fyCKESPoolInitialized;
    bool fyUSDTPoolInitialized;

    function setUp() public {
        // Using Celo network - forking at latest block
        vm.createSelectFork("celo");

        // Check if pools are initialized with liquidity
        (uint104 sharesReservesCKES, uint104 fyTokenReservesCKES, , ) = fyCKES2602Pool.getCache();
        fyCKESPoolInitialized = sharesReservesCKES > 0 && fyTokenReservesCKES > 0;

        (uint104 sharesReservesUSDT, uint104 fyTokenReservesUSDT, , ) = fyUSDT2602Pool.getCache();
        fyUSDTPoolInitialized = sharesReservesUSDT > 0 && fyTokenReservesUSDT > 0;
    }

    function testSellFYTokenPreviewFYCKES2602(uint128 fyTokenIn) public {
        if (!fyCKESPoolInitialized) {
            vm.skip(true);
        }
        fyTokenIn = uint128(bound(fyTokenIn, 1e12, fyCKES2602Pool.maxFYTokenIn()));

        uint256 baseOut = fyCKES2602Pool.sellFYTokenPreview(fyTokenIn);
        assertLe(baseOut, fyTokenIn, "baseOut < fyTokenIn");
    }

    function testSellBasePreviewFYCKES2602(uint128 baseIn) public {
        if (!fyCKESPoolInitialized) {
            vm.skip(true);
        }
        baseIn = uint128(bound(baseIn, 1e12, fyCKES2602Pool.maxBaseIn()));

        uint256 fyTokenOut = fyCKES2602Pool.sellBasePreview(baseIn);
        assertGe(fyTokenOut, baseIn, "fyTokenOut > baseIn");
    }

    function testBuyFYTokenPreviewFYCKES2602(uint128 fyTokenOut) public {
        if (!fyCKESPoolInitialized) {
            vm.skip(true);
        }
        fyTokenOut = uint128(bound(fyTokenOut, 1e12, fyCKES2602Pool.maxFYTokenOut()));

        uint256 baseIn = fyCKES2602Pool.buyFYTokenPreview(fyTokenOut);
        assertLe(baseIn, fyTokenOut, "baseIn < fyTokenOut");
    }

    function testBuyBasePreviewFYCKES2602(uint128 baseOut) public {
        if (!fyCKESPoolInitialized) {
            vm.skip(true);
        }
        baseOut = uint128(bound(baseOut, 1e12, fyCKES2602Pool.maxBaseOut()));

        uint256 fyTokenIn = fyCKES2602Pool.buyBasePreview(baseOut);
        assertGe(fyTokenIn, baseOut, "fyTokenIn > baseOut");
    }

    function testSellFYTokenPreviewFYUSDT2602(uint128 fyTokenIn) public {
        if (!fyUSDTPoolInitialized) {
            vm.skip(true);
        }
        fyTokenIn = uint128(bound(fyTokenIn, 1e3, fyUSDT2602Pool.maxFYTokenIn()));

        uint256 baseOut = fyUSDT2602Pool.sellFYTokenPreview(fyTokenIn);
        assertLe(baseOut, fyTokenIn, "baseOut < fyTokenIn");
    }

    function testSellBasePreviewFYUSDT2602(uint128 baseIn) public {
        if (!fyUSDTPoolInitialized) {
            vm.skip(true);
        }
        baseIn = uint128(bound(baseIn, 1e3, fyUSDT2602Pool.maxBaseIn()));

        uint256 fyTokenOut = fyUSDT2602Pool.sellBasePreview(baseIn);
        assertGe(fyTokenOut, baseIn, "fyTokenOut > baseIn");
    }

    function testBuyFYTokenPreviewFYUSDT2602(uint128 fyTokenOut) public {
        if (!fyUSDTPoolInitialized) {
            vm.skip(true);
        }
        fyTokenOut = uint128(bound(fyTokenOut, 1e3, fyUSDT2602Pool.maxFYTokenOut()));

        uint256 baseIn = fyUSDT2602Pool.buyFYTokenPreview(fyTokenOut);
        assertLe(baseIn, fyTokenOut, "baseIn < fyTokenOut");
    }

    function testBuyBasePreviewFYUSDT2602(uint128 baseOut) public {
        if (!fyUSDTPoolInitialized) {
            vm.skip(true);
        }
        baseOut = uint128(bound(baseOut, 1e3, fyUSDT2602Pool.maxBaseOut()));

        uint256 fyTokenIn = fyUSDT2602Pool.buyBasePreview(baseOut);
        assertGe(fyTokenIn, baseOut, "fyTokenIn > baseOut");
    }
}
