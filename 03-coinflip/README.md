# [Challenge 3: Coin Flip](https://ethernaut.openzeppelin.com/level/0xA62fE5344FE62AdC1F356447B669E9E6D10abaaF)

The goal of this challenge is to predict the outcome at least 10 times.

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CoinFlip {
    uint256 public consecutiveWins;
    uint256 lastHash;
    uint256 FACTOR = 57896044618658097711785492504343953926634992332820282019728792003956564819968;

    constructor() {
        consecutiveWins = 0;
    }

    function flip(bool _guess) public returns (bool) {
        uint256 blockValue = uint256(blockhash(block.number - 1));

        if (lastHash == blockValue) {
            revert();
        }

        lastHash = blockValue;
        uint256 coinFlip = blockValue / FACTOR;
        bool side = coinFlip == 1 ? true : false;

        if (side == _guess) {
            consecutiveWins++;
            return true;
        } else {
            consecutiveWins = 0;
            return false;
        }
    }
}
```

## 1. Understanding.
The contract assumes that its `side` calculation is random enough and hard to predict. It uses some complicated hashing and calculation mechanics that are supposed to create that "randomness effect". Also, it ensures that it's impossible to call `flip()` on the same block more than once.

## 2. Hypothesizing.
The "problem" here, as well as on every other public blockchain, is that everything happening in the contract is visible (even if stored in `storage` or maked `private`). Especially when openly accessible public variables are used, such as `block.number` or declared `FACTOR`.

The approach here would be to use those public variables and try to pre-calculate the `side` and call `flip()` with it as a parameter. However, since calling `flip()` on the same block more than once is prohibited, the most convenient way would be plainly wait for around 30 seconds and call `flip()` again up to 10 times.

**The steps would be:**
1. Calculate the expected `side` using the same math;
2. Call `flip()` 10 times.

## 3. Attack.
This challenge requires calculations with on-chain data (`block.number`), so I'll have to write a contract and deploy it: 

**Step 0: Arrange**

First of all, since I need to interact with another contract, I have to write an `interface` for it:
```solidity
interface ITarget {
    function flip(bool _guess) external returns (bool);
}
```

Then I declare it and assign it to the targeted address (provided by Ethernaut):
```solidity
ITarget target;

constructor(address targetAddress) {
    target = ITarget(targetAddress);
}
```

It's convenient to do it in the `constructor()`, but we can also create a special `setTarget()` function and assign it there.

I also added `uint256 FACTOR = 57896044618658097711785492504343953926634992332820282019728792003956564819968` to use it for calculations (an alternative way would be calling `target.FACTOR()`).

**Step 1: Calculate `side`**

I set `callFlip()` function which will contain both calculations and `flip()` call, since I need to use Solidity's atomicity. After that I just copy-paste the code from the targeted contract:
```solidity
uint256 blockValue = uint256(blockhash(block.number - 1));
uint256 coinFlip = blockValue / FACTOR;
bool side = coinFlip == 1 ? true : false;
```

**Step 2: Call `flip()`**

After `side` is calculated I call `flip()` via
```solidity
target.flip(side);
```

I need to do it 10 times to satisfy the conditions of the challenge. After it's done, **Challenge solved.**

My contract is deployed at [`0xb8ABB61D73F77A3E9487D63840Fbade2de7FEE01`](https://sepolia.etherscan.io/address/0xb8ABB61D73F77A3E9487D63840Fbade2de7FEE01).

## Prevent.
First of all, one has to ensure that all sensitive variables are unavailable to read (especially private keys). They may be stored in an uncommitted `.env`.

Secondly, sensitive math should not be done in the contract where everyone can read it. Especially, if it uses openly accessible public variables such as the mentioned `block.number` or `msg.sender`. It should happen separately and better using already audited and secured ways.

Thirdly, speaking of audited and secured ways, to work with randomness in Solidity one should use [Chainlink VRF](https://docs.chain.link/vrf). There are other options (like using [keccak256](https://www.cyfrin.io/glossary/keccak256) or [VDF](https://tokenminds.co/blog/verifiable-delay-functions)), but they need some data to be passed into them (which is also managable with the right approach), so VRF is the go-to tool.