import { ethers } from "ethers";

async function signBridgeMessage(
    validatorPrivateKey: string,
    userAddress: string,
    amount: string,
    nonce: number
) {
    const wallet = new ethers.Wallet(validatorPrivateKey);
    
    // Hash the data consistent with Solidity's abi.encodePacked
    const messageHash = ethers.solidityPackedKeccak256(
        ["address", "uint256", "uint256"],
        [userAddress, ethers.parseEther(amount), nonce]
    );

    // Sign the hash
    const signature = await wallet.signMessage(ethers.toBeArray(messageHash));
    return signature;
}

export { signBridgeMessage };
