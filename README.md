# Decentralized Event Ticketing System

A blockchain-based smart contract solution for event ticketing that prevents scalping, fraud, and provides transparent, immutable ticket ownership.

## 🎯 Problem Statement

The current ticketing industry suffers from several critical issues:
- **Scalping**: Tickets are bought by bots and resold at inflated prices
- **Fraud**: Fake tickets and double-spending issues
- **High Fees**: Intermediary platforms charge excessive fees
- **Lack of Transparency**: No visibility into ticket ownership and transfer history
- **Centralized Control**: Single points of failure and censorship

## 🚀 Solution

Our smart contract provides:
- **Immutable Ticket Ownership**: Each ticket is an NFT with verifiable ownership
- **Anti-Scalping Measures**: Programmable resale controls and price limits
- **Transparent Pricing**: All transactions are recorded on-chain
- **Automatic Refunds**: Smart contract handles event cancellations
- **Fraud Prevention**: Cryptographic verification of ticket authenticity

## 🏗️ Smart Contract Features

### Core Functions
1. **Event Creation**: Organizers can create events with pricing and capacity
2. **Ticket Purchase**: Users can buy tickets with automatic refund for excess payment
3. **Ticket Transfer**: Secure resale mechanism with price controls
4. **Ticket Usage**: Mark tickets as used for event entry
5. **Event Cancellation**: Automatic refund system for cancelled events
6. **Fund Withdrawal**: Organizers can withdraw revenue after events

### Security Features
- **Reentrancy Protection**: Prevents reentrancy attacks
- **Access Control**: Only event organizers can manage their events
- **Input Validation**: Comprehensive parameter validation
- **Error Handling**: Clear error messages and revert conditions

## 🛠️ Technical Implementation

### Smart Contract Architecture
- **ERC721 Standard**: Each ticket is a unique NFT
- **OpenZeppelin Libraries**: Battle-tested security implementations
- **Event Logging**: Comprehensive event emission for transparency
- **Gas Optimization**: Efficient storage and computation patterns

### Key Mappings
- `events`: Event details and metadata
- `tickets`: Individual ticket information
- `userTickets`: User's ticket collection
- `eventTickets`: Tickets for specific events

## 📋 Prerequisites

- Node.js (v16 or higher)
- npm or yarn
- Hardhat
- Alchemy account (for Sepolia testnet)
- Etherscan account (for contract verification)
- Sepolia ETH for gas fees

## 🚀 Installation & Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd decentralized-ticketing-system
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Configure environment**
   ```bash
   cp env.example .env
   # Edit .env with your API keys and private key
   ```

4. **Compile contracts**
   ```bash
   npm run compile
   ```

5. **Run tests**
   ```bash
   npm test
   ```

## 🌐 Deployment

### Deploy to Sepolia Testnet

1. **Get Sepolia ETH**
   - Visit [Sepolia Faucet](https://sepoliafaucet.com/)
   - Request test ETH for your wallet

2. **Deploy contract**
   ```bash
   npm run deploy
   ```

3. **Verify contract**
   ```bash
   npm run verify
   ```

## 📊 Usage Examples

### Creating an Event
```javascript
await eventTicket.createEvent(
  "Blockchain Conference 2024",
  "Annual blockchain technology conference",
  ethers.parseEther("0.1"), // 0.1 ETH per ticket
  100, // Maximum 100 tickets
  Math.floor(Date.now() / 1000) + 86400 // Event date
);
```

### Purchasing a Ticket
```javascript
await eventTicket.purchaseTicket(eventId, { 
  value: ethers.parseEther("0.1") 
});
```

### Transferring a Ticket
```javascript
await eventTicket.transferTicket(
  ticketId, 
  newOwnerAddress, 
  ethers.parseEther("0.15") // New price
);
```

## 🧪 Testing

The contract includes comprehensive tests covering:
- Event creation and validation
- Ticket purchase and refunds
- Ticket transfers and resale
- Ticket usage and validation
- Event cancellation and refunds
- Access control and security

Run tests with:
```bash
npm test
```

## 📈 Business Model

### Revenue Streams
1. **Transaction Fees**: Small percentage on ticket sales
2. **Premium Features**: Advanced analytics and management tools
3. **API Access**: Third-party integration services
4. **White-label Solutions**: Custom implementations for enterprises

### Market Advantages
- **Lower Costs**: Reduced intermediary fees
- **Better Security**: Cryptographic ticket verification
- **Global Access**: No geographical restrictions
- **Transparency**: Public audit trail of all transactions

## 🔮 Future Enhancements

1. **Dynamic Pricing**: AI-driven price optimization
2. **Loyalty Programs**: Token-based rewards system
3. **Cross-chain Support**: Multi-blockchain compatibility
4. **Mobile Integration**: Native mobile app development
5. **Analytics Dashboard**: Real-time event insights

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For questions and support:
- Create an issue on GitHub
- Contact: [your-email@domain.com]
- Documentation: [link-to-docs]

## 🙏 Acknowledgments

- OpenZeppelin for security libraries
- Hardhat for development framework
- Ethereum Foundation for blockchain infrastructure
- Community contributors and testers
