# Deployment Guide: Decentralized Event Ticketing System

## Prerequisites

Before deploying the smart contract, ensure you have the following:

### 1. Required Software
- **Node.js** (v16 or higher): [Download here](https://nodejs.org/)
- **npm** or **yarn**: Package manager
- **Git**: Version control system

### 2. Blockchain Accounts
- **MetaMask Wallet**: [Install MetaMask](https://metamask.io/)
- **Alchemy Account**: [Sign up for Alchemy](https://www.alchemy.com/)
- **Etherscan Account**: [Sign up for Etherscan](https://etherscan.io/register)

### 3. Testnet Requirements
- **Sepolia ETH**: Get test ETH from [Sepolia Faucet](https://sepoliafaucet.com/)
- **Alchemy API Key**: Create a new app on Sepolia testnet
- **Etherscan API Key**: Generate API key from Etherscan

## Installation Steps

### Step 1: Clone and Setup Project
```bash
# Clone the repository
git clone <repository-url>
cd decentralized-ticketing-system

# Install dependencies
npm install
```

### Step 2: Environment Configuration
```bash
# Copy environment template
cp env.example .env

# Edit .env file with your credentials
nano .env
```

**Required Environment Variables:**
```env
ALCHEMY_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
PRIVATE_KEY=your_private_key_without_0x_prefix
ETHERSCAN_API_KEY=your_etherscan_api_key
```

### Step 3: Get Sepolia Test ETH
1. Visit [Sepolia Faucet](https://sepoliafaucet.com/)
2. Connect your MetaMask wallet
3. Switch to Sepolia testnet
4. Request test ETH (you'll need ~0.1 ETH for deployment)

### Step 4: Compile and Test
```bash
# Compile contracts
npm run compile

# Run tests
npm test
```

## Deployment Process

### Step 1: Deploy to Sepolia
```bash
# Deploy contract
npm run deploy
```

**Expected Output:**
```
Deploying EventTicket contract...
EventTicket deployed to: 0x1234567890abcdef...
Transaction hash: 0xabcdef1234567890...
Deployment info saved to deployment-info.json
```

### Step 2: Verify Contract
```bash
# Verify on Etherscan
npm run verify
```

**Expected Output:**
```
Successfully verified contract EventTicket on Etherscan.
https://sepolia.etherscan.io/address/0x1234567890abcdef...
```

### Step 3: Test Deployment
```bash
# Test the deployed contract
npx hardhat console --network sepolia
```

## Troubleshooting

### Common Issues and Solutions

#### Issue 1: "Insufficient funds for gas"
**Solution:** Get more Sepolia ETH from the faucet

#### Issue 2: "Network connection failed"
**Solution:** Check your Alchemy URL and internet connection

#### Issue 3: "Contract verification failed"
**Solution:** Ensure all constructor parameters are correct

#### Issue 4: "Private key not found"
**Solution:** Check your .env file and private key format

## Post-Deployment Testing

### 1. Create an Event
```javascript
const contract = await ethers.getContractAt("EventTicket", "CONTRACT_ADDRESS");
await contract.createEvent(
  "Test Event",
  "Test Description", 
  ethers.parseEther("0.1"),
  100,
  Math.floor(Date.now() / 1000) + 86400
);
```

### 2. Purchase a Ticket
```javascript
await contract.purchaseTicket(1, { value: ethers.parseEther("0.1") });
```

### 3. Check Ticket Ownership
```javascript
const owner = await contract.ownerOf(1);
console.log("Ticket owner:", owner);
```

## Screenshots for Report

### Required Screenshots:
1. **Deployment Transaction**: Screenshot of successful deployment
2. **Etherscan Verification**: Contract verified on Etherscan
3. **Transaction Hash**: Deployment transaction details
4. **Contract Interaction**: Testing contract functions
5. **Gas Usage**: Deployment gas consumption

### How to Take Screenshots:
1. **Deployment**: Capture terminal output showing deployment success
2. **Etherscan**: Screenshot of verified contract page
3. **Transaction**: Screenshot of transaction details on Etherscan
4. **Testing**: Screenshot of contract function calls
5. **Gas**: Screenshot of gas usage in MetaMask or Etherscan

## Security Considerations

### Private Key Security
- Never commit private keys to version control
- Use environment variables for sensitive data
- Consider using hardware wallets for production

### Network Security
- Verify you're on the correct network (Sepolia)
- Double-check contract addresses before interactions
- Test thoroughly before mainnet deployment

## Next Steps

After successful deployment:

1. **Documentation**: Update README with contract address
2. **Testing**: Perform comprehensive functionality tests
3. **Integration**: Prepare for frontend integration
4. **Monitoring**: Set up contract monitoring and alerts

## Support

If you encounter issues:
1. Check the troubleshooting section above
2. Review the error messages carefully
3. Ensure all prerequisites are met
4. Contact support with specific error details

## Production Considerations

For mainnet deployment:
- Use hardware wallets for deployment
- Implement multi-signature requirements
- Conduct security audits
- Set up monitoring and alerting
- Plan for upgrade mechanisms
