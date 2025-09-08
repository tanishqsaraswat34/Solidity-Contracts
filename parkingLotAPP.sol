// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ParkingLot {
    struct ParkingSpot {
        uint256 id;
        bool isOccupied;
        address occupant;
        uint256 timeParked;
    }

    mapping(uint256 => ParkingSpot) public PARK;
    uint256 public price = 1 ether;
    address public owner;
    uint256 public totalSpots;

    event CheckedIn(address indexed _owner, uint256 _spotId);
    event CheckedOut(address indexed _owner, uint256 _spotId, uint256 _price);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function checkIn(uint256 _spotId) public payable {
        require(msg.value >= price, "Insufficient payment");
        require(!PARK[_spotId].isOccupied, "Spot already taken");

        PARK[_spotId] = ParkingSpot({
            id: _spotId,
            isOccupied: true,
            occupant: msg.sender,
            timeParked: block.timestamp
        });

        emit CheckedIn(msg.sender, _spotId);
    }

    function checkOut(uint256 _spotId) public {
        require(PARK[_spotId].occupant == msg.sender, "Not your parking spot");

        PARK[_spotId].isOccupied = false;

        emit CheckedOut(msg.sender, _spotId, price);

        // Optional: refund could be done here based on timeParked, if desired
        // delete PARK[_spotId]; // Optional: reset or clear the mapping entry
    }

    function withdraw() public onlyOwner {
        payable(owner).transfer(address(this).balance);
    }

    function getParkingDetails(uint256 _spotId) public view returns (ParkingSpot memory) {
        return PARK[_spotId];
    }

    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
