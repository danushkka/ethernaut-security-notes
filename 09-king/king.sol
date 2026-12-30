// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract King {
    constructor() payable {}

    function sendEther(address recipient) external {
        payable(recipient).call{value: address(this).balance}("");
    }
}
