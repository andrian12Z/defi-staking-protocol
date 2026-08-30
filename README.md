# DeFi Staking Protocol

A Solidity-based ERC20 staking protocol built with Foundry and OpenZeppelin.

This project implements a simple DeFi staking system where users can deposit ERC20 tokens, earn time-based rewards, claim their rewards, and withdraw their staked tokens.

## Features

* ERC20 token staking
* 10% annual reward rate
* Reward funding by the protocol owner
* Reward claiming
* Staking withdrawal
* `SafeERC20` for safer ERC20 interactions
* `ReentrancyGuard` protection
* `Ownable` access control
* Total staked balance accounting
* Protection against withdrawing users' staked funds as unused rewards

## How It Works

```text
User
 │
 │ stake()
 ▼
Staking Contract
 │
 ├── tracks staked amount
 ├── calculates rewards over time
 │
 ├── claimReward()
 │       ↓
 │   User receives reward
 │
 └── unstake()
         ↓
      User receives principal
```

## Reward Model

The protocol currently uses a fixed annual reward rate:

```text
REWARD_RATE = 10%
```

Rewards are calculated based on:

```text
staked amount
×
annual reward rate
×
elapsed time
```

The reward calculation is time-based and uses `block.timestamp`.

## Smart Contract Security

The contract uses several OpenZeppelin security components:

### SafeERC20

ERC20 transfers are performed using OpenZeppelin's `SafeERC20` library.

```solidity
using SafeERC20 for IERC20;
```

This provides safer handling of ERC20 token transfers and approvals.

### ReentrancyGuard

The following state-changing functions use `nonReentrant`:

```text
stake()
unstake()
claimReward()
```

This helps protect token-transfer functions from reentrancy attacks.

### Ownable

Administrative functionality such as funding and withdrawing unused rewards is restricted to the contract owner.

### Total Staked Accounting

The protocol tracks:

```solidity
uint256 public totalStaked;
```

This allows the contract to distinguish user principal from unused reward funds.

The owner cannot withdraw an amount that would reduce the contract balance below the total amount currently staked by users.

## Project Structure

```text
defi-staking-protocol/
│
├── src/
│   ├── MockToken.sol
│   └── Staking.sol
│
├── script/
│   └── Deploy.s.sol
│
├── lib/
│   ├── forge-std/
│   └── openzeppelin-contracts/
│
├── foundry.toml
├── foundry.lock
├── .gitignore
└── README.md
```

## Tech Stack

* Solidity
* Foundry
* OpenZeppelin Contracts
* ERC20
* Ethereum Virtual Machine

## Local Development

Clone the repository:

```bash
git clone https://github.com/andrian12Z/defi-staking-protocol.git
cd defi-staking-protocol
```

Install dependencies if required:

```bash
forge install
```

Compile the contracts:

```bash
forge build
```

## Local Deployment

The project can be deployed to a local Anvil blockchain using the deployment script:

```bash
anvil
```

Then, from another terminal:

```bash
forge script script/Deploy.s.sol:DeployScript \
    --rpc-url http://127.0.0.1:8545 \
    --broadcast
```

The deployment script deploys:

```text
MockToken
Staking
```

## Local Protocol Flow

The protocol was tested locally through the following lifecycle:

```text
Deploy contracts
       ↓
Fund reward pool
       ↓
Approve staking contract
       ↓
Stake tokens
       ↓
Accumulate rewards
       ↓
Claim rewards
       ↓
Unstake tokens
```

The project was also tested using Anvil's local blockchain environment to simulate the passage of time.

## Testnet Deployment

The protocol has been successfully deployed to the Ethereum Sepolia testnet.

### Network

* Network: Ethereum Sepolia
* Chain ID: 11155111

### Contracts

| Contract  | Address                                      |
| --------- | -------------------------------------------- |
| MockToken | `0x2279B7A0a67DB372996a5FaB50D91eAA73d2eBe6` |
| Staking   | `0x8A791620dd6260079BF849Dc5567aDC3F2FdC318` |

### Explorer

* Staking Contract: https://sepolia.etherscan.io/address/0x8A791620dd6260079BF849Dc5567aDC3F2FdC318
* MockToken Contract: https://sepolia.etherscan.io/address/0x2279B7A0a67DB372996a5FaB50D91eAA73d2eBe6

The deployment demonstrates that the staking protocol can be deployed and operated on a public Ethereum test network.

## Future Improvements

Potential improvements include:

* Configurable reward rate
* Multiple staking pools
* Emergency pause mechanism
* Improved reward accounting
* Automated deployment scripts
* On-chain governance
* Frontend interface
* Mainnet deployment after additional security review and auditing

## Disclaimer

This project is an educational and portfolio project.

It has not been professionally audited and should not be used with real funds in production.

