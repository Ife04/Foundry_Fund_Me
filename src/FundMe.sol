// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {
    AggregatorV3Interface
} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {priceConverter} from "./priceConverter.sol";

contract FundMe {
    using priceConverter for uint256;
    uint256 public constant MINIMUM_USD = 5e18;
    AggregatorV3Interface private s_priceFeed;

    address[] private s_funders;
    mapping(address funders => uint256 amountFunded)
        private s_addressToAmountFunded;

    address private immutable OWNER;

    constructor(address priceFeed) {
        OWNER = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeed);
    }
    function getVersion() public view returns (uint256) {
        return s_priceFeed.version();
    }

    function fund() public payable {
        require(
            msg.value.getConversionRate(s_priceFeed) >= MINIMUM_USD,
            "didnt send enough ETH"
        );
        s_funders.push(msg.sender);
        s_addressToAmountFunded[msg.sender] = s_addressToAmountFunded[
            msg.sender
        ] = msg.value;
    }

    function cheaperWithdraw() public onlyOwner {
        uint256 fundersLenght = s_funders.length;

        for (
            uint256 funderIndex = 0;
            funderIndex < fundersLenght;
            funderIndex++
        ) {
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0;
        }
        // reset array
        s_funders = new address[](0);

        //withdraw the fund's

        // //transfer
        // payable (msg.sender).transfer(address(this).balance);

        // //send
        //  bool sendSuccess = payable(msg.sender).send(address(this).balance);
        //        require(sendSuccess,"send failed");

        (bool callSuccess, ) = payable(msg.sender).call{
            value: address(this).balance
        }("");
        require(callSuccess, "Call failed");
    }

    function withdraw() public onlyOwner {
        // for(/* starting index, ending index , step amount*/)
        // 0,10,1
        for (
            uint256 funderIndex = 0;
            funderIndex < s_funders.length;
            funderIndex++
        ) {
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0;
        }
        // reset array
        s_funders = new address[](0);

        //withdraw the fund's

        // //transfer
        // payable (msg.sender).transfer(address(this).balance);

        // //send
        //  bool sendSuccess = payable(msg.sender).send(address(this).balance);
        //        require(sendSuccess,"send failed");

        (bool callSuccess, ) = payable(msg.sender).call{
            value: address(this).balance
        }("");
        require(callSuccess, "Call failed");
    }

    modifier onlyOwner() {
        _onlyOwner();
        _;
    }

    function _onlyOwner() internal view {
        require(msg.sender == OWNER, "Sender is not owner!!!!");
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }

    function getAddressToAmountFunded(
        address fundingAddress
    ) external view returns (uint256) {
        return s_addressToAmountFunded[fundingAddress];
    }
    function getFunder(uint256 index) external view returns (address) {
        return s_funders[index];
    }

    function getOwner() external view returns (address) {
        return OWNER;
    }
}
