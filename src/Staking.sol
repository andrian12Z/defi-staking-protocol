// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract Staking is ReentrancyGuard, Ownable {
	using SafeERC20 for IERC20;
    IERC20 public immutable stakingToken;
    uint256 public totalStaked;

    uint256 public constant REWARD_RATE = 10;

    struct UserInfo {
        uint256 amount;
        uint256 reward;
        uint256 lastUpdateTime;
    }

    mapping(address => UserInfo) public users;
	event Staked(address indexed user, uint256 amount);
event Unstaked(address indexed user, uint256 amount);
event RewardClaimed(address indexed user, uint256 amount);
event RewardsFunded(address indexed owner, uint256 amount);
    constructor(address _stakingToken)
        Ownable(msg.sender)
    {
        stakingToken = IERC20(_stakingToken);
    }
	function fundRewards(uint256 amount) external onlyOwner {
    require(amount > 0, "Amount must be greater than zero");

    stakingToken.safeTransferFrom(
        msg.sender,
        address(this),
        amount
    );

    emit RewardsFunded(msg.sender, amount);
}
    function withdrawUnusedRewards(uint256 amount)
        external
        onlyOwner
    {
        uint256 availableRewards =
            stakingToken.balanceOf(address(this)) - totalStaked;

        require(
            amount <= availableRewards,
            "Insufficient unused rewards"
        );

        stakingToken.safeTransfer(
            msg.sender,
            amount
        );
    }
    function stake(uint256 amount) external nonReentrant {
        require(amount > 0, "Amount must be greater than zero");

        _updateReward(msg.sender);

        stakingToken.safeTransferFrom(
            msg.sender,
            address(this),
            amount
        );

        users[msg.sender].amount += amount;
 	    totalStaked += amount;
        emit Staked(msg.sender, amount);
   }

    function unstake(uint256 amount) external nonReentrant {
        require(amount > 0, "Amount must be greater than zero");

        require(
            users[msg.sender].amount >= amount,
            "Insufficient staked balance"
        );

        _updateReward(msg.sender);

        users[msg.sender].amount -= amount;
        totalStaked -= amount;

        stakingToken.safeTransfer(
            msg.sender,
            amount
        );
	emit Unstaked(msg.sender, amount);
    }

    function claimReward() external nonReentrant {
        _updateReward(msg.sender);

        uint256 reward = users[msg.sender].reward;

        require(reward > 0, "No reward available");
	
	require(
    stakingToken.balanceOf(address(this)) >= reward,
    "Insufficient reward pool"
);
        users[msg.sender].reward = 0;

        stakingToken.safeTransfer(
            msg.sender,
            reward
        );
	emit RewardClaimed(msg.sender, reward);
    }

    function earned(address account)
        public
        view
        returns (uint256)
    {
        UserInfo memory user = users[account];

        uint256 pending = (
            user.amount *
            REWARD_RATE *
            (block.timestamp - user.lastUpdateTime)
        ) / 100 / 365 days;

        return user.reward + pending;
    }

    function _updateReward(address account) internal {
        UserInfo storage user = users[account];

        if (user.lastUpdateTime == 0) {
            user.lastUpdateTime = block.timestamp;
            return;
        }

        uint256 pending = (
            user.amount *
            REWARD_RATE *
            (block.timestamp - user.lastUpdateTime)
        ) / 100 / 365 days;

        user.reward += pending;
        user.lastUpdateTime = block.timestamp;
    }
}
