// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/DeflationaryToken.sol";

contract DeflationaryTokenTest is Test {
    DeflationaryToken public token;
    
    address public alice = address(1);
    address public bob = address(2);
    address public deployer;
    
    function setUp() public {
        deployer = address(this);
        token = new DeflationaryToken("Deflationary Token", "DEFL");
    }
    
    function test_InitialSupply() public view {
        assertEq(token.totalSupply(), 100_000_000 * 1e18);
        assertEq(token.decimals(), 18);
        assertEq(token.name(), "Deflationary Token");
        assertEq(token.symbol(), "DEFL");
    }
    
    function test_Mint() public {
        token.mint(alice, 1000 * 1e18);
        
        assertEq(token.balanceOf(alice), 1000 * 1e18);
        assertEq(token.totalSupply(), 100_000_000 * 1e18 + 1000 * 1e18);
    }
    
    function test_Rebase_HalvesBalance() public {
        // Alice 铸造代币
        token.mint(alice, 1000 * 1e18);
        
        uint256 balanceBefore = token.balanceOf(alice);
        assertEq(balanceBefore, 1000 * 1e18);
        
        // 执行通缩（减少到 50%）
        uint256 newSupply = token.totalSupply() / 2;
        token.rebase(newSupply);
        
        // Alice 的余额应该减半
        uint256 balanceAfter = token.balanceOf(alice);
        assertEq(balanceAfter, balanceBefore / 2);
        
        // 检查总供应量减半
        assertEq(token.totalSupply(), newSupply);
        
        console.log("Before rebase balance:", balanceBefore);
        console.log("After rebase balance:", balanceAfter);
    }
    
    function test_AnnualDeflation() public {
        // Alice 和 Bob 各铸造 1000 代币
        token.mint(alice, 1000 * 1e18);
        token.mint(bob, 1000 * 1e18);
        
        uint256 aliceBalanceBefore = token.balanceOf(alice);
        uint256 bobBalanceBefore = token.balanceOf(bob);
        uint256 totalSupplyBefore = token.totalSupply();
        
        console.log("Before annual deflation:");
        console.log("Alice balance:", aliceBalanceBefore);
        console.log("Bob balance:", bobBalanceBefore);
        console.log("Total supply:", totalSupplyBefore);
        
        // 执行年度通缩
        token.annualDeflation();
        
        // 检查每年递减 1%
        uint256 expectedSupply = totalSupplyBefore * 99 / 100;
        assertEq(token.totalSupply(), expectedSupply);
        
        // Alice 和 Bob 的余额应该都减少 1%
        assertEq(token.balanceOf(alice), aliceBalanceBefore * 99 / 100);
        assertEq(token.balanceOf(bob), bobBalanceBefore * 99 / 100);
        
        console.log("After annual deflation:");
        console.log("Alice balance:", token.balanceOf(alice));
        console.log("Bob balance:", token.balanceOf(bob));
        console.log("Total supply:", token.totalSupply());
    }
    
    function test_MultipleYears() public {
        token.mint(alice, 1000 * 1e18);
        
        uint256 balanceYear0 = token.balanceOf(alice);
        
        console.log("=== Multiple years deflation test ===");
        console.log("Year 0 balance:", balanceYear0);
        
        // 第一年
        token.annualDeflation();
        uint256 balanceYear1 = token.balanceOf(alice);
        console.log("Year 1 balance:", balanceYear1);
        
        // 第二年
        token.annualDeflation();
        uint256 balanceYear2 = token.balanceOf(alice);
        console.log("Year 2 balance:", balanceYear2);
        
        // 第三年
        token.annualDeflation();
        uint256 balanceYear3 = token.balanceOf(alice);
        console.log("Year 3 balance:", balanceYear3);
        
        // 验证每年递减
        assertEq(balanceYear1, balanceYear0 * 99 / 100);
        assertEq(balanceYear2, balanceYear1 * 99 / 100);
        assertEq(balanceYear3, balanceYear2 * 99 / 100);
        
        // 验证总共递减了约 3%
        uint256 expected = balanceYear0 * 99 * 99 * 99 / (100 * 100 * 100);
        assertApproxEqRel(balanceYear3, expected, 1e15); // 允许小幅误差
        
        console.log("Expected balance:", expected);
        console.log("Actual balance:", balanceYear3);
    }
    
    function test_TransferAfterRebase() public {
        token.mint(alice, 1000 * 1e18);
        
        // 通缩 50%
        token.rebase(token.totalSupply() / 2);
        
        // Alice 转账给 Bob
        uint256 transferAmount = 100 * 1e18;
        vm.prank(alice);
        token.transfer(bob, transferAmount);
        
        assertEq(token.balanceOf(bob), transferAmount);
        
        console.log("Transfer amount:", transferAmount);
        console.log("Bob received:", token.balanceOf(bob));
    }
    
    function test_ProportionalOwnership() public {
        // Alice 和 Bob 按比例铸造
        token.mint(alice, 1000 * 1e18);
        token.mint(bob, 2000 * 1e18);
        
        uint256 totalBefore = token.totalSupply();
        
        // Alice 应该拥有约 1/3 (33.33%)
        // 由于初始供应量很大，计算会有精度误差
        uint256 aliceBalanceBefore = token.balanceOf(alice);
        uint256 bobBalanceBefore = token.balanceOf(bob);
        
        // 验证比例约为 1:2
        uint256 ratio = aliceBalanceBefore * 1e18 / bobBalanceBefore;
        assertApproxEqRel(ratio, 5e17, 1e16); // 应该是 0.5 (1:2)
        
        // 执行通缩
        token.annualDeflation();
        
        // 验证比例保持不变
        uint256 aliceBalanceAfter = token.balanceOf(alice);
        uint256 bobBalanceAfter = token.balanceOf(bob);
        uint256 ratioAfter = aliceBalanceAfter * 1e18 / bobBalanceAfter;
        assertApproxEqRel(ratioAfter, 5e17, 1e16);
        
        console.log("Before deflation Alice balance:", aliceBalanceBefore);
        console.log("Before deflation Bob balance:", bobBalanceBefore);
        console.log("After deflation Alice balance:", aliceBalanceAfter);
        console.log("After deflation Bob balance:", bobBalanceAfter);
    }
    
    function test_SharesMechanism() public {
        token.mint(alice, 1000 * 1e18);
        
        uint256 sharesBefore = token.sharesOf(alice);
        uint256 totalSharesBefore = token.totalShares();
        
        console.log("=== Shares mechanism test ===");
        console.log("Shares before deflation:", sharesBefore);
        console.log("Total shares before deflation:", totalSharesBefore);
        
        // 执行通缩
        token.rebase(token.totalSupply() / 2);
        
        uint256 sharesAfter = token.sharesOf(alice);
        uint256 totalSharesAfter = token.totalShares();
        
        // 份额不应该改变
        assertEq(sharesBefore, sharesAfter);
        assertEq(totalSharesBefore, totalSharesAfter);
        
        console.log("Shares after deflation:", sharesAfter);
        console.log("Total shares after deflation:", totalSharesAfter);
        
        // 但余额会改变
        assertLt(token.balanceOf(alice), 1000 * 1e18);
        console.log("Balance change:", token.balanceOf(alice));
    }
}
