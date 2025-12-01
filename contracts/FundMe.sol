//SPDX-License-Identifier: MIT

pragma solidity ^0.8.30;
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

//1.create a payment collection function
//2.Record investors and view related info
//3. During the lock-up period, if the receips reach the target value, the manufacturer can withdraw funds.
//4. if the receips don't reach the target value, investors will receive a refund after the lock-up period.

contract FundMe{
    mapping(address => uint256) public fundsToAmount;
    uint256 constant MINIMUN_VALUE = 1 * 10 ** 18; //usd

    AggregatorV3Interface public dataFeed;

    uint256 constant TARGET_FUND = 3 * 10 ** 18;
    address public owner;

    uint256 deploymentTimestamp;
    uint256 lockUp;
    address ERC20Addr;

    bool public getFundSucess = false;

    constructor(uint256 _lockup){
        dataFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        owner = msg.sender;
        deploymentTimestamp = block.timestamp;
        lockUp = _lockup;
    }


    function Fund() external payable{
        require(convertEthToUsd(msg.value) >= MINIMUN_VALUE, "send at least 1 ETH");
        require(block.timestamp < deploymentTimestamp + lockUp, "Lockup period has ended");
        fundsToAmount[msg.sender] = msg.value;
    }

      /**
   * Returns the latest answer.
   */
  function getChainlinkDataFeedLatestAnswer() public view returns (int256) {
    // prettier-ignore
    (
      /* uint80 roundId */
      ,
      int256 answer,
      /*uint256 startedAt*/
      ,
      /*uint256 updatedAt*/
      ,
      /*uint80 answeredInRound*/
    ) = dataFeed.latestRoundData();
    return answer;
  }

  function convertEthToUsd(uint256 ethAmount) internal view returns (uint256) {
    uint256 ethPrice = uint256(getChainlinkDataFeedLatestAnswer());
    return ethAmount * ethPrice/(10 ** 8);
  }

  function setFunderToMount(address _Addr, uint256 _AmountUpToDate) external {
    require(msg.sender == ERC20Addr, "You don't have permission to call this function.");
    fundsToAmount[_Addr] = _AmountUpToDate;
  }

  function setERC20Addr(address _ERC20Addr) public onlyOwner{
    ERC20Addr = _ERC20Addr;
  }

  function getFund() external windowClosed onlyOwner{
    require(convertEthToUsd(address(this).balance) >= TARGET_FUND, "Target hasn't been reached");
   
    payable(msg.sender).transfer(address(this).balance);

    // bool success = payable(msg.sender).send(address(this).balance);
    // require(success, "transfer get failed.");

    // bool success;
    // (success,) = payable(msg.sender).call{value: address(this).balance}("");
    fundsToAmount[msg.sender] = 0;
    getFundSucess = true;
  }

  function refund() external windowClosed{
    require(convertEthToUsd(address(this).balance) < TARGET_FUND, "Target has been reached");
    require(fundsToAmount[msg.sender] != 0, "there is no fund for you!");

    
    bool success;
    (success,) = payable(msg.sender).call{value: fundsToAmount[msg.sender]}("");
    require(success, "Transfer tx failed!");

    fundsToAmount[msg.sender] = 0;
  }

  modifier windowClosed(){
    require(block.timestamp >= deploymentTimestamp + lockUp, "Lockup period has not ended");
    _;
  }

  modifier onlyOwner(){
    require(msg.sender == owner, "This function can only be called by owner.");
    _;
  }
}