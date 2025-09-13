module MyModule::SimpleVoting {
    use aptos_framework::signer;
    use std::vector;

    /// Struct representing a voting poll
    struct Poll has store, key {
        question: vector<u8>,     // The voting question
        yes_votes: u64,           // Number of yes votes
        no_votes: u64,            // Number of no votes
        voters: vector<address>,  // List of addresses that have voted
    }

    /// Function to create a new poll with a question
    public fun create_poll(creator: &signer, question: vector<u8>) {
        let poll = Poll {
            question,
            yes_votes: 0,
            no_votes: 0,
            voters: vector::empty<address>(),
        };
        move_to(creator, poll);
    }

    /// Function for users to cast their vote (true for yes, false for no)
    public fun cast_vote(voter: &signer, poll_owner: address, vote: bool) acquires Poll {
        let voter_addr = signer::address_of(voter);
        let poll = borrow_global_mut<Poll>(poll_owner);
        
        // Check if voter has already voted
        let i = 0;
        let len = vector::length(&poll.voters);
        while (i < len) {
            assert!(*vector::borrow(&poll.voters, i) != voter_addr, 1); // Error code 1: Already voted
            i = i + 1;
        };

        // Record the vote
        if (vote) {
            poll.yes_votes = poll.yes_votes + 1;
        } else {
            poll.no_votes = poll.no_votes + 1;
        };

        // Add voter to the list
        vector::push_back(&mut poll.voters, voter_addr);
    }
}
