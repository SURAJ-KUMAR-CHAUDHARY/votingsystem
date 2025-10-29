// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title DecentralizedVoting
 * @dev A transparent and secure voting system on the blockchain
 */
contract DecentralizedVoting {
    
    struct Proposal {
        string description;
        uint256 voteCount;
        uint256 deadline;
        bool executed;
        mapping(address => bool) voters;
    }
    
    address public owner;
    uint256 public proposalCount;
    mapping(uint256 => Proposal) public proposals;
    mapping(address => bool) public registeredVoters;
    
    event VoterRegistered(address indexed voter);
    event ProposalCreated(uint256 indexed proposalId, string description, uint256 deadline);
    event VoteCast(uint256 indexed proposalId, address indexed voter);
    event ProposalExecuted(uint256 indexed proposalId);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    modifier onlyRegisteredVoter() {
        require(registeredVoters[msg.sender], "You are not a registered voter");
        _;
    }
    
    constructor() {
        owner = msg.sender;
    }
    
    /**
     * @dev Register a new voter (only owner can register voters)
     * @param _voter Address of the voter to register
     */
    function registerVoter(address _voter) external onlyOwner {
        require(!registeredVoters[_voter], "Voter already registered");
        require(_voter != address(0), "Invalid address");
        
        registeredVoters[_voter] = true;
        emit VoterRegistered(_voter);
    }
    
    /**
     * @dev Create a new proposal
     * @param _description Description of the proposal
     * @param _durationInDays Duration for which voting will be open
     */
    function createProposal(string memory _description, uint256 _durationInDays) external onlyOwner {
        require(bytes(_description).length > 0, "Description cannot be empty");
        require(_durationInDays > 0, "Duration must be greater than 0");
        
        uint256 proposalId = proposalCount;
        Proposal storage newProposal = proposals[proposalId];
        newProposal.description = _description;
        newProposal.voteCount = 0;
        newProposal.deadline = block.timestamp + (_durationInDays * 1 days);
        newProposal.executed = false;
        
        proposalCount++;
        emit ProposalCreated(proposalId, _description, newProposal.deadline);
    }
    
    /**
     * @dev Cast a vote for a proposal
     * @param _proposalId ID of the proposal to vote for
     */
    function vote(uint256 _proposalId) external onlyRegisteredVoter {
        require(_proposalId < proposalCount, "Invalid proposal ID");
        Proposal storage proposal = proposals[_proposalId];
        
        require(block.timestamp < proposal.deadline, "Voting period has ended");
        require(!proposal.voters[msg.sender], "You have already voted for this proposal");
        require(!proposal.executed, "Proposal already executed");
        
        proposal.voters[msg.sender] = true;
        proposal.voteCount++;
        
        emit VoteCast(_proposalId, msg.sender);
    }
    
    /**
     * @dev Get proposal details
     * @param _proposalId ID of the proposal
     * @return description The proposal description
     * @return voteCount Number of votes received
     * @return deadline Voting deadline timestamp
     * @return executed Whether proposal was executed
     */
    function getProposal(uint256 _proposalId) external view returns (
        string memory description,
        uint256 voteCount,
        uint256 deadline,
        bool executed
    ) {
        require(_proposalId < proposalCount, "Invalid proposal ID");
        Proposal storage proposal = proposals[_proposalId];
        
        return (
            proposal.description,
            proposal.voteCount,
            proposal.deadline,
            proposal.executed
        );
    }
    
    /**
     * @dev Check if an address has voted for a specific proposal
     * @param _proposalId ID of the proposal
     * @param _voter Address of the voter
     * @return bool Whether the voter has voted
     */
    function hasVoted(uint256 _proposalId, address _voter) external view returns (bool) {
        require(_proposalId < proposalCount, "Invalid proposal ID");
        return proposals[_proposalId].voters[_voter];
    }
    
    /**
     * @dev Execute a proposal after voting deadline (only owner)
     * @param _proposalId ID of the proposal to execute
     */
    function executeProposal(uint256 _proposalId) external onlyOwner {
        require(_proposalId < proposalCount, "Invalid proposal ID");
        Proposal storage proposal = proposals[_proposalId];
        
        require(block.timestamp >= proposal.deadline, "Voting period not ended yet");
        require(!proposal.executed, "Proposal already executed");
        
        proposal.executed = true;
        emit ProposalExecuted(_proposalId);
    }
}
