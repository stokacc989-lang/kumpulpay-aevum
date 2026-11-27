// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../contracts/KumpulPay.sol";

contract MockUSD8 is IERC20 {
    mapping(address => uint256) public override balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
    }

    function transfer(address to, uint256 amount) external override returns (bool) {
        require(balanceOf[msg.sender] >= amount, "insufficient");
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external override returns (bool) {
        require(balanceOf[from] >= amount, "insufficient");
        require(allowance[from][msg.sender] >= amount, "allowance");
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        return true;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }
}

contract KumpulPayTest is Test {
    KumpulPay public pay;
    MockUSD8 public token;
    address organizer = address(0xA11CE);
    address beneficiary = address(0xBEEF);
    address alice = address(0xA11C3);
    address bob = address(0xB0B);

    function setUp() public {
        token = new MockUSD8();
        pay = new KumpulPay(address(token));
        token.mint(alice, 100_000000);
        token.mint(bob, 100_000000);
        vm.prank(alice);
        token.approve(address(pay), type(uint256).max);
        vm.prank(bob);
        token.approve(address(pay), type(uint256).max);
    }

    function testHappyPathClaim() public {
        vm.prank(organizer);
        uint256 id = pay.createPot(beneficiary, 10_000000, uint64(block.timestamp + 1 days), "Kelas renang anak");
        vm.prank(alice);
        pay.pledge(id, 6_000000);
        vm.prank(bob);
        pay.pledge(id, 4_000000);
        assertEq(pay.statusOf(id), 0);
        vm.warp(block.timestamp + 1 days + 1);
        assertEq(pay.statusOf(id), 1);
        vm.prank(beneficiary);
        pay.claim(id);
        assertEq(token.balanceOf(beneficiary), 10_000000);
        assertEq(pay.statusOf(id), 3);
    }

    function testRefundWhenGoalMissed() public {
        vm.prank(organizer);
        uint256 id = pay.createPot(beneficiary, 10_000000, uint64(block.timestamp + 1 days), "Kado guru");
        vm.prank(alice);
        pay.pledge(id, 6_000000);
        vm.warp(block.timestamp + 1 days + 1);
        assertEq(pay.statusOf(id), 2);
        vm.prank(alice);
        pay.refund(id);
        assertEq(token.balanceOf(alice), 100_000000);
        vm.prank(beneficiary);
        vm.expectRevert(KumpulPay.NotFunded.selector);
        pay.claim(id);
    }

    function testCannotPledgeAfterDeadline() public {
        vm.prank(organizer);
        uint256 id = pay.createPot(beneficiary, 10_000000, uint64(block.timestamp + 1 days), "x");
        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(alice);
        vm.expectRevert(KumpulPay.PotClosed.selector);
        pay.pledge(id, 1_000000);
    }

    function testCannotClaimEarlyOrByNonBeneficiary() public {
        vm.prank(organizer);
        uint256 id = pay.createPot(beneficiary, 10_000000, uint64(block.timestamp + 1 days), "x");
        vm.prank(alice);
        pay.pledge(id, 10_000000);
        vm.prank(beneficiary);
        vm.expectRevert(KumpulPay.PotClosed.selector);
        pay.claim(id);
        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(alice);
        vm.expectRevert(KumpulPay.NotBeneficiary.selector);
        pay.claim(id);
    }

    function testBadParamsRevert() public {
        vm.prank(organizer);
        vm.expectRevert(KumpulPay.ZeroAddress.selector);
        pay.createPot(address(0), 10_000000, uint64(block.timestamp + 1 days), "x");
        vm.prank(organizer);
        vm.expectRevert(KumpulPay.GoalTooSmall.selector);
        pay.createPot(beneficiary, 100, uint64(block.timestamp + 1 days), "x");
        vm.prank(organizer);
        vm.expectRevert(KumpulPay.BadDeadline.selector);
        pay.createPot(beneficiary, 10_000000, uint64(block.timestamp - 1), "x");
    }
}
