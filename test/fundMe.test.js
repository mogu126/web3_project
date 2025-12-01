import { expect, assert } from "chai";

import FundMeModule from "../ignition/modules/FundMe.js";
import { network } from "hardhat";

const { ethers, ignition } = await network.connect();

describe('test FundMe contract', () => {
    let fundMe;
    let firstAccount;
    beforeEach(async () => {
    // 使用 Ignition 部署合约 (get ignition from the network connection)
    const { fundMe: deployedFundMe } = await ignition.deploy(FundMeModule);
       fundMe = deployedFundMe;
       
       // 获取第一个账户
       const signers = await ethers.getSigners();
       firstAccount = signers[0];
       console.log(firstAccount.address);
       console.log(fundMe.target);
    })

    it('test if the owner is the msg.sender', async () => {
       
        await fundMe.waitForDeployment();
        
        assert.equal((await fundMe.owner()), firstAccount.address);
    })

    it("test if dataFeed is assigned correctly", async () => {
       
        const dataFeedAddress = await fundMe.dataFeed();
        console.log(dataFeedAddress);
        expect(dataFeedAddress).to.equal('0x694AA1769357215DE4FAC081bf1f309aDC325306');
    })
})