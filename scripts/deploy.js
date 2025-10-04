const { ethers } = require("hardhat");

async function main() {
  console.log("Deploying EventTicket contract...");
  
  // Get the contract factory
  const EventTicket = await ethers.getContractFactory("EventTicket");
  
  // Deploy the contract
  const eventTicket = await EventTicket.deploy();
  
  await eventTicket.waitForDeployment();
  
  const address = await eventTicket.getAddress();
  
  console.log("EventTicket deployed to:", address);
  console.log("Transaction hash:", eventTicket.deploymentTransaction().hash);
  
  // Save deployment info
  const fs = require('fs');
  const deploymentInfo = {
    contractAddress: address,
    transactionHash: eventTicket.deploymentTransaction().hash,
    network: "sepolia",
    timestamp: new Date().toISOString()
  };
  
  fs.writeFileSync(
    'deployment-info.json', 
    JSON.stringify(deploymentInfo, null, 2)
  );
  
  console.log("Deployment info saved to deployment-info.json");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
