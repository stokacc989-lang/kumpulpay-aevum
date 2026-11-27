// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title KumpulPay — group money pot in tUSD8 on Aevum testnet
/// @notice A pot is created with a funding goal (tUSD8, 6 decimals) and a
///         deadline. Anyone can pledge tUSD8. After the deadline:
///         - if the goal was reached, the beneficiary claims the whole pot;
///         - if not, every pledger can refund their own pledge.
///         Funds can never get stuck: exactly one of claim / refund is
///         always available after the deadline, and there is no admin key.
/// @dev Written for the Aevum Builder Challenge #1 (QDay, DoraHacks),
///      build window 16 Nov – 11 Dec 2026. Aevum is Shanghai EVM:
///      no Cancun opcodes, no transient storage. No external deps.
/// @author xunervel (solo builder)
interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract KumpulPay {
    IERC20 public immutable token; // tUSD8 on Aevum testnet

    struct Pot {
        address organizer;
        address beneficiary;
        uint256 goal; // tUSD8 base units (6 decimals)
        uint64 deadline; // unix seconds
        uint256 raised;
        bool claimed;
        string memo;
    }

    uint256 public potCount;
    mapping(uint256 => Pot) public pots;
    mapping(uint256 => mapping(address => uint256)) public pledged;

    uint64 public constant MAX_DURATION = 30 days;
    uint256 public constant MIN_GOAL = 1_000000; // 1 tUSD8

    event PotCreated(uint256 indexed potId, address indexed organizer, address indexed beneficiary, uint256 goal, uint64 deadline, string memo);
    event Pledged(uint256 indexed potId, address indexed pledger, uint256 amount, uint256 raised);
    event Claimed(uint256 indexed potId, address indexed beneficiary, uint256 amount);
    event Refunded(uint256 indexed potId, address indexed pledger, uint256 amount);

    error ZeroAddress();
    error GoalTooSmall();
    error BadDeadline();
    error PotNotFound();
    error PotClosed();
    error ZeroAmount();
    error NotFunded();
    error NotBeneficiary();
    error AlreadyClaimed();
    error NothingToRefund();
    error TransferFailed();

    bool private _locked;

    modifier nonReentrant() {
        require(!_locked, "reentrant");
        _locked = true;
        _;
        _locked = false;
    }

    constructor(address token_) {
        if (token_ == address(0)) revert ZeroAddress();
        token = IERC20(token_);
    }

    /// @notice Create a pot. The organizer pays no fee; the pot holds pledges in escrow.
    function createPot(address beneficiary_, uint256 goal_, uint64 deadline_, string calldata memo_) external returns (uint256 potId) {
        if (beneficiary_ == address(0)) revert ZeroAddress();
        if (goal_ < MIN_GOAL) revert GoalTooSmall();
        if (deadline_ <= block.timestamp || deadline_ > block.timestamp + MAX_DURATION) revert BadDeadline();
        potId = potCount++;
        pots[potId] = Pot({
            organizer: msg.sender,
            beneficiary: beneficiary_,
            goal: goal_,
            deadline: deadline_,
            raised: 0,
            claimed: false,
            memo: memo_
        });
        emit PotCreated(potId, msg.sender, beneficiary_, goal_, deadline_, memo_);
    }

    /// @notice Pledge tUSD8 to an open pot. Caller must approve this contract first.
    function pledge(uint256 potId_, uint256 amount_) external nonReentrant {
        Pot storage pot = pots[potId_];
        if (potId_ >= potCount) revert PotNotFound();
        if (block.timestamp >= pot.deadline) revert PotClosed();
        if (amount_ == 0) revert ZeroAmount();
        if (!token.transferFrom(msg.sender, address(this), amount_)) revert TransferFailed();
        pledged[potId_][msg.sender] += amount_;
        pot.raised += amount_;
        emit Pledged(potId_, msg.sender, amount_, pot.raised);
    }

    /// @notice After the deadline, if the goal was reached, the beneficiary takes the pot.
    function claim(uint256 potId_) external nonReentrant {
        Pot storage pot = pots[potId_];
        if (potId_ >= potCount) revert PotNotFound();
        if (block.timestamp < pot.deadline) revert PotClosed();
        if (pot.raised < pot.goal) revert NotFunded();
        if (msg.sender != pot.beneficiary) revert NotBeneficiary();
        if (pot.claimed) revert AlreadyClaimed();
        pot.claimed = true;
        uint256 amount = pot.raised;
        if (!token.transfer(pot.beneficiary, amount)) revert TransferFailed();
        emit Claimed(potId_, pot.beneficiary, amount);
    }

    /// @notice After the deadline, if the goal was NOT reached, each pledger gets their money back.
    function refund(uint256 potId_) external nonReentrant {
        Pot storage pot = pots[potId_];
        if (potId_ >= potCount) revert PotNotFound();
        if (block.timestamp < pot.deadline) revert PotClosed();
        if (pot.raised >= pot.goal) revert NotFunded();
        uint256 amount = pledged[potId_][msg.sender];
        if (amount == 0) revert NothingToRefund();
        pledged[potId_][msg.sender] = 0;
        if (!token.transfer(msg.sender, amount)) revert TransferFailed();
        emit Refunded(potId_, msg.sender, amount);
    }

    /// @notice Human-readable status: 0 open, 1 funded (claimable), 2 failed (refundable), 3 claimed.
    function statusOf(uint256 potId_) external view returns (uint8) {
        if (potId_ >= potCount) revert PotNotFound();
        Pot storage pot = pots[potId_];
        if (pot.claimed) return 3;
        if (block.timestamp < pot.deadline) return 0;
        return pot.raised >= pot.goal ? 1 : 2;
    }
}
