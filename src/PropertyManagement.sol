// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract PropertyManagement {
    using SafeERC20 for IERC20;

    address public owner;
    IERC20 public paymentToken;

    struct Property {
        address owner;
        uint id;
        string details;
        uint256 price;
        bool forSale;
    }

    uint idCounter;

    mapping(uint256 => Property) public properties;
    uint256 public nextId;

    event PropertyCreated(uint256 id, address creator, uint256 price);
    event PropertyUpdated(uint256 id);
    event PropertyRemoved(uint256 id);
    event PropertyPurchased(uint256 id, address buyer);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    modifier onlyCreator(uint256 id) {
        require(msg.sender == properties[id].owner, "Not creator");
        _;
    }

    constructor(address _token) {
        owner = msg.sender;
        paymentToken = IERC20(_token);
    }

    function createProperty(string memory details, uint256 price) external {
        idCounter++;
        properties[nextId] = Property(
            msg.sender,
            idCounter,
            details,
            price,
            true
            
        );

        emit PropertyCreated(nextId, msg.sender, price);
        nextId++;
    }

    function updateProperty(uint256 id, string memory details)
        external
        onlyCreator(id)
    {
        properties[id].details = details;
        emit PropertyUpdated(id);
    }

    function removeProperty(uint256 id) external onlyCreator(id) {
        delete properties[id];
        emit PropertyRemoved(id);
    }

    function purchaseProperty(uint256 id) external {
        Property storage p = properties[id];

        require(p.forSale, "Nof for sale");

        paymentToken.safeTransferFrom(msg.sender, p.owner, p.price);

        p.owner = msg.sender;
        p.forSale = false;

        emit PropertyPurchased(id, msg.sender);
    }

    function adminRemoveProperty(uint256 id) external onlyOwner {
        delete properties[id];
        emit PropertyRemoved(id);
    }

      function getAllProperties() external view returns (Property[] memory) {
        Property[] memory allProperties = new Property[](nextId);
        for (uint256 i = 0; i < nextId; i++) {
            allProperties[i] = properties[i];
        }
        return allProperties;
    }
}