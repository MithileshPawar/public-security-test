// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title UncheckedToken
 * @dev ERC20-like token with additional vulnerability patterns.
 */
contract UncheckedToken {
    string public name = "TestToken";
    string public symbol = "TST";
    uint8 public decimals = 18;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    address public admin;

    constructor(uint256 _initialSupply) {
        admin = msg.sender;
        totalSupply = _initialSupply;
        balanceOf[msg.sender] = _initialSupply;
    }

    // SWC-104: Unchecked Call Return Value
    function transfer(address to, uint256 amount) external returns (bool) {
        require(balanceOf[msg.sender] >= amount, "Insufficient");
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        return true;
    }

    // Delegatecall to arbitrary address — SWC-112
    function execute(address target, bytes calldata data) external {
        require(msg.sender == admin, "Not admin");
        (bool success, ) = target.delegatecall(data);
        require(success, "Delegatecall failed");
    }

    // SWC-106: Unprotected SELFDESTRUCT
    function destroy() external {
        // Missing access control on selfdestruct
        selfdestruct(payable(msg.sender));
    }

    // Gas-intensive unbounded loop — SWC-128
    function airdrop(address[] calldata recipients, uint256 amount) external {
        for (uint256 i = 0; i < recipients.length; i++) {
            balanceOf[recipients[i]] += amount;
            totalSupply += amount;
        }
    }
}
