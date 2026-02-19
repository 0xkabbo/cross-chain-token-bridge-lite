// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract BridgeToken is ERC20, ERC20Burnable, Ownable {
    using ECDSA for bytes32;

    address public validator;
    mapping(bytes32 => bool) public processedRaws;

    event BridgeRequest(address indexed user, uint256 amount, uint256 nonce);
    event TokensReceived(address indexed user, uint256 amount, uint256 nonce);

    constructor(string memory name, string memory symbol, address _validator) 
        ERC20(name, symbol) 
        Ownable(msg.sender) 
    {
        validator = _validator;
    }

    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    /**
     * @dev Initiate bridge by burning tokens on source chain
     */
    function bridgeAsset(uint256 amount, uint256 nonce) external {
        _burn(msg.sender, amount);
        emit BridgeRequest(msg.sender, amount, nonce);
    }

    /**
     * @dev Finalize bridge by minting tokens on destination chain via signature
     */
    function receiveAsset(
        address user, 
        uint256 amount, 
        uint256 nonce, 
        bytes calldata signature
    ) external {
        bytes32 messageHash = keccak256(abi.encodePacked(user, amount, nonce));
        bytes32 ethSignedMessageHash = MessageHashUtils.toEthSignedMessageHash(messageHash);
        
        require(!processedRaws[ethSignedMessageHash], "Transfer already processed");
        require(ethSignedMessageHash.recover(signature) == validator, "Invalid signature");

        processedRaws[ethSignedMessageHash] = true;
        _mint(user, amount);
        
        emit TokensReceived(user, amount, nonce);
    }
}
