# Privacy-Preserving AI Bounty Judge

## Overview

This project implements a privacy-preserving bounty judging flow using the commit-reveal pattern on Solidity.

The main problem is that public submissions allow other participants to copy, improve, and resubmit someone else's idea. To prevent this, participants first submit only a cryptographic commitment. The real answer stays hidden until the reveal phase.

Only valid revealed submissions can be evaluated by AI.

## Lifecycle

### 1. Create Bounty

The bounty organizer creates a bounty with two deadlines:

- commit deadline;
- reveal deadline.

The commit deadline defines when hidden submissions stop being accepted. The reveal deadline defines when participants must reveal their answers.

### 2. Commit Phase

During this phase, participants do not submit their real answers. They submit only a commitment hash:

```solidity
keccak256(abi.encode(answer, salt, msg.sender, bountyId))
```

This proves that the participant had an answer at the time of submission, but does not reveal the answer itself.

### 3. Reveal Phase

After the commit deadline, participants reveal:

- answer;
- salt.

The contract recomputes the hash and checks whether it matches the original commitment.

If the hash matches, the submission becomes valid. If the answer, salt, wallet, or bounty ID is different, the reveal fails.

### 4. AI Judging

After the reveal phase ends, AI judging can begin.

The AI should receive all valid revealed submissions together as one batch. It should not make a separate LLM call for every answer.

This makes judging more consistent, cheaper, and fairer.

### 5. Finalization

After judging is complete, the winner is finalized.

The winner must be selected from valid revealed submissions only. This prevents unrevealed or invalid submissions from winning.

## Reflection Question

A fair competition begins with equal conditions for everyone. During the submission phase, no one should be able to see other participants' answers, only their cryptographic fingerprint, which is the commitment. The rules, deadlines, and final winner should remain public so the process can be checked by anyone. AI should evaluate only valid revealed submissions and compare them according to the bounty criteria. Humans should define the rules, supervise the process, and resolve disputes when something unusual happens. This combination of privacy, transparency, AI evaluation, and human oversight creates a bounty system that participants can trust.
