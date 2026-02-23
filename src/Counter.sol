pragma solidity ^0.8.26;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract PropertyManager is ReentrancyGuard, Ownable {

    uint256 public prices;

    struct Property {
        uint8 id;
        bool hasPaid;
    }

    uint256[] public property;

    mapping(uint256 => Property) public ownership;
    mapping(uint256 => mapping(address => bool)) public propertyOwnership;

    constructor() Ownable(msg.sender) {}

    function createProperty(uint8 _id, bool _haspaid) public payable nonReentrant {
        require(msg.value > 0, "Payment required to create property");
        for (uint i=0; i<property.length; i++) {
            require(property[i] != _id, "Property already exists");
        }
        property.push(_id);
            ownership[_id] = Property(_id, _haspaid);
        }

    function removeProperty(uint8 _id) public onlyOwner {
        for(uint i=0; i<property.length; i++) {
            if (property[i] == _id) {
                property[i] = property[property.length -1];
                property.pop();
                break;
            }
        }
    }

    function getProperty() public view returns (uint256[] memory) {
        return property;
        }

    function withdraw() public onlyOwner nonReentrant {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        (bool success, ) = payable(owner()).call{value: balance}("");
        require(success, "Withdrawal failed");
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    function propertyForSale(uint8 _id, uint256 _Price) public view returns (bool) {
    require(_id >= 0 && _id < property.length, "Invalid property ID");
    require(ownership[_id].hasPaid == false, "Property has already been paid for and is not for sale");
    if (ownership[_id].hasPaid == false) {
        return (_Price ==  100|| _Price == 200|| _Price == 300||_Price == 400);
    }
    return true;
}
    
   function buyPurchaseProperty(uint8 _id, address _to) public payable {
        require(msg.value > 0, "please enter an amount for the property you want to purchase");
        bool found = false;
        for (uint8 i = 0; i < property.length; i++) {
            if (property[i] == _id ) {
                found = true;
                require(ownership[_id].hasPaid == false, "this property has been paid for and hence has been purchased");
                ownership[_id].hasPaid = true;
                propertyOwnership[_id][_to] = true;
                break;
            }
        }
        require(found, "Property does not exist");
    }
}