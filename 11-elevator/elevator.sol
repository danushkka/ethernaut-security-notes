// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface ITarget {
    function goTo(uint256) external;
}

contract Building {
    ITarget public target;
    uint256 public counter = 0;

    constructor(address targetAddress) {
        target = ITarget(targetAddress);
    }

    function isLastFloor(uint256) external returns (bool) {
        if (counter == 0) {
            counter++;
            return false;
        } else {
            return true;
        }
    }

    function callGoTo(uint256 _floor) external {
        target.goTo(_floor);
    }
}
