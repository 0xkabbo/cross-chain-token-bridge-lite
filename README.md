# Cross-Chain Token Bridge Lite

A professional framework for building custom cross-chain bridges. This implementation follows the "Burn-and-Mint" pattern, ensuring a constant total supply across multiple networks while enabling seamless liquidity migration.

## How it Works
1. **Source Chain:** User calls `bridgeAsset()`. The contract burns the user's tokens and emits a `BridgeRequest` event.
2. **Off-Chain Relayer:** An off-chain service monitors events and signs a message authorizing the minting on the destination chain.
3. **Destination Chain:** User (or relayer) calls `receiveAsset()` with the validator's signature to mint the equivalent token amount.



## Security Features
* **ECDSA Verification:** Prevents unauthorized minting by requiring a valid signature from a trusted validator.
* **Nonce Tracking:** Replay protection to ensure each bridge transaction is only processed once.
* **Threshold Ready:** Can be expanded to a multi-sig validator set for production use.

## Setup
1. Deploy `BridgeToken.sol` on both Chain A and Chain B.
2. Configure the `validator` address to match your off-chain signer.
3. Grant the `MINTER_ROLE` to the Bridge contract.
