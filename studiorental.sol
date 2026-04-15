 // SPDX-License-Identifier: MIT
pragma solidity >=0.8.0 <0.9.0;

contract RecordingStudioRental {
    // state variables
    address payable public owner;
    bool public available;
    uint public ratePerDay;

    uint public bookedDays;
    uint public minimumDays;

    // NEW: Studio name
    string public studioName;

    // events
    event Log(address indexed sender, string message);
    event OwnershipTransferred(address indexed oldOwner, address indexed newOwner);

    constructor() {
        owner = payable(msg.sender);
        available = true;
        ratePerDay = 2 ether;

        bookedDays = 0;
        minimumDays = 0;

        studioName = "Blackwater Studio";
    }

    // MODIFIERS
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can use this function.");
        _;
    }

    modifier onlyAvailable() {
        require(available, "Studio is not available");
        _;
    }

    modifier notCurrentOwner(address newOwner) {
        require(newOwner != owner, "Already the owner");
        _;
    }

    modifier positiveRate(uint newRate) {
        require(newRate > 0, "Rate must be greater than zero");
        _;
    }

    // FUNCTIONS
    function bookStudio(uint numDays) public payable onlyAvailable {
        require(numDays > minimumDays, "Booking must be at least 1 day");

        uint minOffer = ratePerDay * numDays;
        require(msg.value >= minOffer, "Insufficient payment");

        (bool sent, ) = owner.call{value: msg.value}("");
        require(sent, "Failed to send Ether");

        available = false;
        bookedDays = numDays;

        emit Log(owner, "Studio has been booked.");
        emit Log(msg.sender, "I booked the recording studio.");
    }

    function makeStudioAvailable() public onlyOwner {
        available = true;
        bookedDays = 0;
    }

    function transferOwnership(address payable newOwner)
        public
        onlyOwner
        notCurrentOwner(newOwner)
    {
        require(newOwner != address(0), "Invalid address");

        address oldOwner = owner;
        owner = newOwner;

        emit OwnershipTransferred(oldOwner, newOwner);
    }

    function updateRate(uint newRate)
        public
        onlyOwner
        positiveRate(newRate)
    {
        ratePerDay = newRate;
        emit Log(msg.sender, "I have changed the rate.");
    }

    // STATUS FUNCTION
    function getStudioStatus() public view returns (string memory) {
        if (available) {
            return "Studio is available for booking.";
        } else {
            return "Studio is currently booked and unavailable.";
        }
    }
}