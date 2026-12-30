# ethernaut-security-notes
Notebook of cracking Ethernaut challenges with my understanding, hypothesizing, solutions, recommendations and useful knowledge received.

## To solve the challenges I followed the pattern:
### 1. Understand.
The very first step is to look at the contract and identify its main assumptions and intended guarantees (e.g. "only owner can withdraw" or "the contract's balance cannot go below zero" etc.).

### 2. Hypothesize.
After identifying the main assumptions I tried to find a way to break those assumptions and take control over the contract. I was investigating potential security flaws that I could take advantage of.

### 3. Attack.
When I found a theoretical way to break the contract I started acting: either used developer console with embedded Ethernaut functionality or wrote a specific contract in Remix IDE that performed the attack.

### 4. Prevent.
This is the part where I proposed my own solutions on how to make the given contract more secure and protect it from the outlined exposure.

### 5. What I learned.
An optional section where I wrote things and concepts of Solidity development that I learned from a challenge.
