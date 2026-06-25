# Test Plan

## Commit Phase

1. A participant can submit a commitment during the commit phase.
2. A participant cannot submit an empty commitment.
3. A participant cannot submit two commitments for the same bounty.
4. A participant cannot submit a commitment after the commit deadline.
5. A participant cannot submit to a bounty that does not exist.

## Reveal Phase

1. A participant can reveal after the commit deadline.
2. A participant cannot reveal before the commit deadline.
3. A participant cannot reveal after the reveal deadline.
4. Reveal succeeds when answer, salt, wallet, and bountyId match the original commitment.
5. Reveal fails if the answer is changed.
6. Reveal fails if the salt is changed.
7. Reveal fails if another wallet tries to reveal the commitment.
8. Reveal fails if the bountyId is different.
9. A participant cannot reveal the same submission twice.
10. Only correctly revealed submissions become valid.

## AI Judging

1. judgeAll cannot be called before the reveal phase ends.
2. judgeAll can be called after the reveal phase ends.
3. judgeAll cannot be called twice for the same bounty.
4. AI judging should only include valid revealed submissions.
5. All valid submissions should be judged in one batch.

## Winner Finalization

1. finalizeWinner cannot be called before judging is complete.
2. finalizeWinner rejects an invalid winner index.
3. finalizeWinner rejects an unrevealed or invalid submission.
4. finalizeWinner works when the selected winner is valid.
5. finalizeWinner cannot be called twice for the same bounty.
