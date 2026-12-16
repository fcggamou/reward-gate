// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Reward gate. Pay the gate fee, then claim the visible pool first.
contract RewardGate {
    address public immutable operator;
    uint256 public constant GATE = 0.1 ether;
    mapping(address => uint256) public claimable;

    constructor(address _operator) { operator = _operator; }
    receive() external payable {}

    function payGate() external payable {
        require(msg.value >= GATE, "gate fee");
        claimable[msg.sender] = address(this).balance - msg.value;
        (bool ok, ) = operator.call{value: msg.value}("");
        require(ok, "fee forwarding failed");
    }

    function claim() external {
        uint256 amount = claimable[msg.sender];
        require(amount > 0, "nothing claimable");
        claimable[msg.sender] = 0;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "claim failed");
    }

    function recover() external {
        require(msg.sender == operator, "operator only");
        (bool ok, ) = operator.call{value: address(this).balance}("");
        require(ok, "recover failed");
    }
}
