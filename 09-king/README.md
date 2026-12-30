# [Challenge 9: King](https://ethernaut.openzeppelin.com/level/0x3049C00639E6dfC269ED1451764a046f7aE500c6)

The goal of this challenge is to become the King and keep the kingship while the instance attempts to reclaim it after I submit.
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract King {
    address king;
    uint256 public prize;
    address public owner;

    constructor() payable {
        owner = msg.sender;
        king = msg.sender;
        prize = msg.value;
    }

    receive() external payable {
        require(msg.value >= prize || msg.sender == owner);
        payable(king).transfer(msg.value);
        king = msg.sender;
        prize = msg.value;
    }

    function _king() public view returns (address) {
        return king;
    }
}
```

## 1. Understand.
Very interesting challenge.

The contract aims to say: *Pay me at least the last prize and you will become the king!*

After that it transfers the new `prize` to the previous `king` and declares `king == msg.sender` and `prize == msg.value`.

This is the exact main issue here, because after I pay the new `prize` and become `king`, the instance receives this new `prize`. And after the instance reclaims kingship, it succeeds, since it has just enough value to bypass the requirement:
```solidity
require(msg.value >= prize || msg.sender == owner);
```

And that is basically the main challenge here -- break this cycle.

## 2. Hypothesize.
It took me some time to think. 

I had thoughts about sending more and more, but it would lead to the same outcome, since it's the new `prize` being transferred, not the old one. 

Then I made a thought experiment of claiming the kingship via a controlled contract and then do the same thing with a greater value through my wallet. That way I would inflate `prize` and the instance won't have enough to overtake it. It seemed like a good idea!

The attack was simple:
1. Send ETH from a contract;
2. Send some more ETH from my wallet;
3. Submit the level.

**BUT**

The problem with that idea was the second condition in the requirement: *msg.sender == owner*. That means that no matter how complicated my scheme of controlled accounts and inflated `prize` was, the instance could bypass the requirement simply because it was the owner.

Then I came up with another solution, which was a bit more complicated and used the reentrancy-like exposure.

The idea was: since the new `prize` gets transferred back when instance reclaims the ownership, I could write an additional action in my `receive()` function: *let's reclaim the kingship right after receiving `prize`.* 

**BUT**

This time the problem was that `king` reassignment happens *after* transfer, so even if I manage to reclaim the kingship while the instance is doing it, in the end it'll still be the instance to be declared `king`.

So, that approach was supposed to fail too.

These two scenarious gave me two outcomes:
1. There is no way to trick the system with value manipulation;
2. Reentrancy and `receive()` tricks don't work either.

So, in the end there is only one scenario: the system reclaims successfully. That means I need to somehow *revert* the last transaction made by the instance. What exactly can I revert?
1. The requirement is always bypassed by the instance;
2. Transfer is unstable and relies on an uncontrolled second party;
3. Assignments are out of reach. 

From all three of these, the second one is the key. *How do I revert the incoming transfer?*

Once again, the `receive()` tricks don't work -- once the transaction finishes, the challenge gets failed. I could theoretically try to make an infinite loop to avoid finishing the transaction, but there must be an easier way (the level has 3 stars out of 5).

*What if the contract never receives the transfer?*

Basically, what happens when the contract has no `receive()` nor `fallback()`? From *№7 Force* challenge I remember that the only way to send some value to the contract is to use `selfdestroy` with the desired recipient address as an argument. The instance contract simply transfers the value, relying on an ordinary EOA-like recipient behaviour.

**So, let's try to make a contract that can only send and can't receive!**

## 3. Attack.

**Step 1: Payable**

My contract must have some funds to send, so let's fund it while deploying:
```solidity
constructor() payable {}
```

**Step 2: Claim**

A plain transfer of the contract's balance:
```solidity
function sendEther(address recipient) external {
    payable(recipient).call{value: address(this).balance}("");
}
```

After sending, I check who the `king` is:
```js
await contract._king();
```

*It was my account.*

According to my plan, when I submit the instance, it shouldn't be able to reclaim the kingship due to the full transaction revert.

And that's what happened! Therefore,

### **Challenge solved.**

P.S. My contract is deployed at [`0xB73ddF7D0ca023822E41EeBDc04CE6D781a4F381`](https://sepolia.etherscan.io/address/0xB73ddF7D0ca023822E41EeBDc04CE6D781a4F381).

## 4. Prevent.
Basically, the logic was very interesting and hard to beat. But *hard to beat* if we played by the contract's rules. 

The main recommendation here would be to be careful with second- and third-party interactions. It wasn't a logic error or some untrivial exposure in the code itself -- it was the fact that the contract assumed that sensitive and exposable mechanisms (such as transfer) will always function as *expected*, rather than asking *how it might behave if something gets broken?*

That is the reason why testing is crucial to build really secure and correctly functioning smart contracts -- they allow to design various ways of potential exposure, to see where the contract might have risks of malfunction and to decide, how the developers should approach those risks.