// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CoinFlipGame {
    address public owner;
    uint public minBet = 0.01 ether;

    enum Choice { Heads, Tails }

    struct Bet {
        address payable player;
        uint amount;
        Choice choice;
        bool claimed;
    }

    Bet[] public bets;
    Choice public result;
    bool public resultSet;

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner.");
        _;
    }

    modifier whenResultNotSet() {
        require(!resultSet, "Result already set.");
        _;
    }

    modifier whenResultSet() {
        require(resultSet, "Result not set yet.");
        _;
    }

    function placeBet(uint8 _choice) external payable whenResultNotSet {
        require(msg.value >= minBet, "Bet is too low.");
        require(_choice == 0 || _choice == 1, "Invalid choice.");

        bets.push(Bet({
            player: payable(msg.sender),
            amount: msg.value,
            choice: Choice(_choice),
            claimed: false
        }));
    }

    function setResult(uint8 _result) external onlyOwner whenResultNotSet {
        require(_result == 0 || _result == 1, "Invalid result.");
        result = Choice(_result);
        resultSet = true;
    }

    function claimReward(uint betIndex) external whenResultSet {
        Bet storage bet = bets[betIndex];
        require(msg.sender == bet.player, "Not your bet.");
        require(!bet.claimed, "Already claimed.");

        bet.claimed = true;

        if (bet.choice == result) {
            uint prize = bet.amount * 2;
            require(address(this).balance >= prize, "Not enough balance.");
            (bool sent, ) = bet.player.call{value: prize}("");
            require(sent, "Failed to send prize.");
        }
        // else: player lost, nothing sent.
    }

    function resetGame() external onlyOwner {
        delete bets;
        resultSet = false;
    }

    function getTotalBets() external view returns (uint) {
        return bets.length;
    }

    function getContractBalance() external view returns (uint) {
        return address(this).balance;
    }

    receive() external payable {}
}
