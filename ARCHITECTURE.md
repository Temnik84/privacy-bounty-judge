# Architecture Note

## Standard Commit-Reveal Architecture

### What is public on-chain

The smart contract stores:

- bounty ID;
- commit deadline;
- reveal deadline;
- participant address;
- commitment hash;
- reveal status;
- validity status;
- final winner.

This gives the system transparency and makes the process verifiable.

### What stays hidden before reveal

Before the reveal phase, the real answer and salt are not stored on-chain.

They remain with the participant off-chain. Other participants can see that someone submitted a commitment, but they cannot know the answer.

### What becomes public after reveal

During the reveal phase, the participant publishes the answer and salt.

The contract verifies:

```solidity
keccak256(abi.encode(answer, salt, msg.sender, bountyId))
```

If the computed hash matches the original commitment, the answer becomes valid and can be judged.

## Ritual-Native Hidden Submissions

In an advanced Ritual-native version, the system can use encrypted submissions and TEE-backed execution.

### On-chain

The blockchain stores:

- commitment;
- encrypted reference or metadata;
- participant address;
- bounty ID;
- final judging result.

### Off-chain or private environment

The encrypted answers remain hidden outside the public chain.

Inside Ritual's trusted execution environment, the answers can be decrypted and prepared for AI judging.

### AI judging flow

The LLM receives all valid submissions together as one batch.

This is important because the assignment specifically asks not to make one LLM call per answer. Batch judging allows the AI to compare submissions consistently and fairly.

### Final result

Only the final ranking or winner is returned to the public system.

This design protects participant ideas while still allowing transparent verification of the process.
