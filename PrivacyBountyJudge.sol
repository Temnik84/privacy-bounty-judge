// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Privacy-Preserving AI Bounty Judge
/// @notice A simple commit-reveal bounty system for EVM-compatible chains.
contract PrivacyBountyJudge {
    struct Submission {
        address participant;
        bytes32 commitment;
        string answer;
        bytes32 salt;
        bool revealed;
        bool valid;
    }

    struct Bounty {
        uint256 commitDeadline;
        uint256 revealDeadline;
        bool judged;
        bool finalized;
        uint256 winnerIndex;
        Submission[] submissions;
        mapping(address => uint256) submissionIndex;
        mapping(address => bool) hasSubmitted;
    }

    mapping(uint256 => Bounty) private bounties;

    event BountyCreated(uint256 indexed bountyId, uint256 commitDeadline, uint256 revealDeadline);
    event CommitmentSubmitted(uint256 indexed bountyId, address indexed participant, bytes32 commitment);
    event AnswerRevealed(uint256 indexed bountyId, address indexed participant);
    event Judged(uint256 indexed bountyId, bytes llmInput);
    event WinnerFinalized(uint256 indexed bountyId, uint256 winnerIndex, address indexed winner);

    function createBounty(
        uint256 bountyId,
        uint256 commitDeadline,
        uint256 revealDeadline
    ) external {
        require(commitDeadline > block.timestamp, "Commit deadline must be in the future");
        require(revealDeadline > commitDeadline, "Reveal deadline must be after commit deadline");

        Bounty storage bounty = bounties[bountyId];
        require(bounty.commitDeadline == 0, "Bounty already exists");

        bounty.commitDeadline = commitDeadline;
        bounty.revealDeadline = revealDeadline;

        emit BountyCreated(bountyId, commitDeadline, revealDeadline);
    }

    function submitCommitment(uint256 bountyId, bytes32 commitment) external {
        Bounty storage bounty = bounties[bountyId];

        require(bounty.commitDeadline != 0, "Bounty does not exist");
        require(block.timestamp <= bounty.commitDeadline, "Commit phase has ended");
        require(!bounty.hasSubmitted[msg.sender], "Participant already submitted");
        require(commitment != bytes32(0), "Invalid commitment");

        bounty.submissions.push(
            Submission({
                participant: msg.sender,
                commitment: commitment,
                answer: "",
                salt: bytes32(0),
                revealed: false,
                valid: false
            })
        );

        bounty.submissionIndex[msg.sender] = bounty.submissions.length - 1;
        bounty.hasSubmitted[msg.sender] = true;

        emit CommitmentSubmitted(bountyId, msg.sender, commitment);
    }

    function revealAnswer(
        uint256 bountyId,
        string calldata answer,
        bytes32 salt
    ) external {
        Bounty storage bounty = bounties[bountyId];

        require(bounty.commitDeadline != 0, "Bounty does not exist");
        require(block.timestamp > bounty.commitDeadline, "Reveal phase has not started");
        require(block.timestamp <= bounty.revealDeadline, "Reveal phase has ended");
        require(bounty.hasSubmitted[msg.sender], "No commitment found");

        uint256 index = bounty.submissionIndex[msg.sender];
        Submission storage submission = bounty.submissions[index];

        require(!submission.revealed, "Answer already revealed");

        bytes32 computedHash = keccak256(
            abi.encode(answer, salt, msg.sender, bountyId)
        );

        require(computedHash == submission.commitment, "Invalid reveal");

        submission.answer = answer;
        submission.salt = salt;
        submission.revealed = true;
        submission.valid = true;

        emit AnswerRevealed(bountyId, msg.sender);
    }

    function judgeAll(uint256 bountyId, bytes calldata llmInput) external {
        Bounty storage bounty = bounties[bountyId];

        require(bounty.commitDeadline != 0, "Bounty does not exist");
        require(block.timestamp > bounty.revealDeadline, "Reveal phase has not ended");
        require(!bounty.judged, "Already judged");

        bounty.judged = true;

        emit Judged(bountyId, llmInput);
    }

    function finalizeWinner(uint256 bountyId, uint256 winnerIndex) external {
        Bounty storage bounty = bounties[bountyId];

        require(bounty.commitDeadline != 0, "Bounty does not exist");
        require(bounty.judged, "Bounty has not been judged yet");
        require(!bounty.finalized, "Winner already finalized");
        require(winnerIndex < bounty.submissions.length, "Invalid winner index");
        require(bounty.submissions[winnerIndex].valid, "Winner must be a valid revealed submission");

        bounty.finalized = true;
        bounty.winnerIndex = winnerIndex;

        emit WinnerFinalized(
            bountyId,
            winnerIndex,
            bounty.submissions[winnerIndex].participant
        );
    }

    function getSubmissionCount(uint256 bountyId) external view returns (uint256) {
        return bounties[bountyId].submissions.length;
    }

    function getSubmission(
        uint256 bountyId,
        uint256 index
    )
        external
        view
        returns (
            address participant,
            bytes32 commitment,
            string memory answer,
            bool revealed,
            bool valid
        )
    {
        Submission storage submission = bounties[bountyId].submissions[index];

        return (
            submission.participant,
            submission.commitment,
            submission.answer,
            submission.revealed,
            submission.valid
        );
    }
}
