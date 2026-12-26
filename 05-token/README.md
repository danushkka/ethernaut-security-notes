# [Challenge 5: Token](https://ethernaut.openzeppelin.com/level/0x478f3476358Eb166Cb7adE4666d04fbdDB56C407)

The goal of this challenge is to "own" as many tokens as possible.
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.6.0;

contract Token {
    mapping(address => uint256) balances;
    uint256 public totalSupply;

    constructor(uint256 _initialSupply) public {
        balances[msg.sender] = totalSupply = _initialSupply;
    }

    function transfer(address _to, uint256 _value) public returns (bool) {
        require(balances[msg.sender] - _value >= 0);
        balances[msg.sender] -= _value;
        balances[_to] += _value;
        return true;
    }

    function balanceOf(address _owner) public view returns (uint256 balance) {
        return balances[_owner];
    }
}
```

## 1. Understanding.
This one was a bit more difficult.

The contract looks good overall: accurate checks that `_value` does not exceed `balance` of `msg.sender`, the rest of accounting is correct and accurate. However *-- the part that I missed when I was solving this --* we need to look at the version of Solidity: 0.6.0. 

That means *-- and I'll remember it since now --* that the contract might me vulnerable to underflows and overflows, when a subtraction or addition (and other math operations) behave mathematically incorrect, but Solidity treats it fine. E.g. when I subtract 101 from 100 I basically get:

**100 - 101 = 2^256 - 1.**

Numbers in that version of Solidity exist in some sort of a *"circle"* or rather a *"clock"*: when you reach the top or the bottom you end up at the very opposite end. 

My formulas to understand it are:

**A - B = 2^n - (B - A), if B > A**

and

**A + B = (2^n - 1) - |A - B|, if A + B > 2^n - 1**, where **n** is the number you measure uint in (e.g uint256 or uint8).

Overall it means that one can use that mechanic to exploit the accounting.

## 2. Hypothesizing.
So, considering that underlowing subtraction always results in a positive number, the first requirement 
```solidity
require(balances[msg.sender] - _value >= 0)
```

is always `true`.

So I can basically type in any number I want and get that amount of tokens. However, these lines

```solidity
balances[msg.sender] -= _value;
balances[_to] += _value;
```

mean that no matter how much I send to my own address, I will end up with the same amount:

**100 - 101 = 2^256 - 1**

**2^256 - 1 + 101 = 100**

So I have to transfer to a second account. 

**The attack is:**

Call `transfer()` with a second account and my `balance + 1` (21 here) as arguments. I use `balance + 1` to ensure to get exaclty maximum amount possible of 2^256 - 1.

## 3. Attack.
Since there is no restriction of `tx.origin != msg.sender` I will use developer command line implemented in Ethernaut.
```js
await contract.transfer(mySecondWallet, 21);
```

After that I check my balance:
```js
await contract.balanceOf(player);
```

There was a huge number, therefore

### **Challenge solved.**

## 4. Prevent.
Two options here:
1. Either use a Solidity version >= 0.8.0 that implemented default under- and overflow checks, or
2. Use `OpenZeppelin`'s `SafeMath` library that also prevents such Solidity accounting "features" from affecting your contract (and much other math stuff too!).

But the best approach is the combination of both!

## 5. What I learned.
In this challenge I dived deeper into underflow and overflow mechanics:
1. I learned how it works conceptually and mathematically,
2. how Solidity version affects crucial parts of the code,
3. and how to prevent such issues from happening.