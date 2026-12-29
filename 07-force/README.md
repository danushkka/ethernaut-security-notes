# [Challenge 7: Force](https://ethernaut.openzeppelin.com/level/0xb6c2Ec883DaAac76D8922519E63f875c2ec65575)

The goal of this challenge is to send some ETH to the contract.
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Force { /*
                   MEOW ?
         /\_/\   /
    ____/ o o \
    /~____  =ø= /
    (______)__m_m)
                   */ }
```

## 1. Understand.
New task for me here - interacting with an empty contract.

I genuienly had no idea what to do here, since no `receive()` or even `fallback()` is present - just really an empty contract. So I reached for some help and found `selfdestruct()`.

What it is:
1. A special method that allowed (until [**EIP-6780**](https://eips.ethereum.org/EIPS/eip-6780)) to destroy the contract's code and storage and send the contract's balance to another address.
2. After **EIP-6780** the destruction part was altered -- now `selfdestruct` destroys the contract only if called in `constructor`. Otherwise the contract execution gets stopped and balance transferring happens.

## 2. Hypothesize.
The second part means that theoretically I can send ETH to any address if my contract gets `selfdestruct`ed in its `constructor`.

**That would be my Attack.**

## 3. Attack.
Since `selfdestruct` is purely Solidity method, I need to write a contract and deploy it:
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract AttackForce {
    constructor(address payable target) payable {
        selfdestruct(target);
    }
}
```

The contract must have some ETH to send it, so I need to give it some value when deploying. That's why I make my `constructor` `payable`. The `target` address must be `payable` too to receive value.

I send `1000000000000000` wei, which is `0.001` ether -- that should be my contract's balance and the balance of the target.

**Let's check the balance of the target instance:**
```js
await getBalance(instance);
```

The outcome was **0.001**, so

### **Challenge solved.**

P.S. My contract is deployed at [`0x851194B209330936cF32bE95B2eA257958f92559`](https://sepolia.etherscan.io/address/0x851194B209330936cF32bE95B2eA257958f92559).

You won't see any code btw, since `selfdestruct` had its job done :)

## Prevent.
Surprisingly, there is nothing to prevent here, since this is basically how Solidity's internal feature works. One should just be careful with `selfdestruct`:

It doesn't destroy the contract and its storage anymore (only if not called while deploying), but it sends the money to a targeted address, so make sure its the one you want it to be.

## What I learned.
I got to know the `selfdestruct` method:
1. how it works,
2. what i does,
3. how it worked before and after the update,
4. how to manage it (e.g. the difference between placing it into `constructor` and into other functions).