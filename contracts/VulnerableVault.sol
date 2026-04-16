// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title VulnerableVault
 * @dev A deliberately vulnerable contract for security scanning testing.
 *      Contains multiple vulnerability classes that OpenGrep + LLM should detect.
 */
contract VulnerableVault {
    mapping(address => uint256) public balances;
    address public owner;
    bool private locked;

    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);

    constructor() {
        owner = msg.sender;
    }

    // SWC-107: Reentrancy — external call before state update
    function withdraw(uint256 amount) external {
        require(balances[msg.sender] >= amount, "Insufficient balance");

        // Vulnerable: sends ETH before updating balance
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");

        // State update AFTER external call — classic reentrancy
        balances[msg.sender] -= amount;

        emit Withdrawal(msg.sender, amount);
    }

    function deposit() external payable {
        balances[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    // SWC-120: Weak Randomness — using block.timestamp for randomness
    function lottery() external view returns (bool) {
        uint256 random = uint256(
            keccak256(abi.encodePacked(block.timestamp, block.prevrandao, msg.sender))
        );
        return random % 2 == 0;
    }

    // SWC-105: Unprotected Ether Withdrawal — missing access control
    function emergencyDrain() external {
        // No access control! Anyone can drain
        payable(msg.sender).transfer(address(this).balance);
    }

    // SWC-101: Integer Overflow (pre-0.8.0 pattern, but still flagged by some rules)
    function unsafeAdd(uint8 a, uint8 b) external pure returns (uint8) {
        unchecked {
            return a + b; // Unchecked arithmetic
        }
    }

    // SWC-115: tx.origin Authentication
    function transferOwnership(address newOwner) external {
        require(tx.origin == owner, "Not owner");
        owner = newOwner;
    }

    // SWC-131: Unused return value from external call
    function riskyApproval(address token, address spender, uint256 amount) external {
        // Return value not checked
        IERC20(token).approve(spender, amount);
    }

    // SWC-116: Block values as time proxy
    function isExpired(uint256 deadline) external view returns (bool) {
        return block.timestamp > deadline;
    }

    // Receive function for accepting ETH
    receive() external payable {
        balances[msg.sender] += msg.value;
    }
}

interface IERC20 {
    function approve(address spender, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}
