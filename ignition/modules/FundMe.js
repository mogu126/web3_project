import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

const FundMeModule = buildModule("FundMeModule", (m) => {
  const lockupPeriod = m.getParameter("lockupPeriod", 400);
  
  const fundMe = m.contract("FundMe", [lockupPeriod]);

  console.log(fundMe.contractName)
 
  return { fundMe };
});

export default FundMeModule;