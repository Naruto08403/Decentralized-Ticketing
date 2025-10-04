// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
// Counters is deprecated in newer OpenZeppelin versions

/**
 * @title EventTicket
 * @dev A decentralized event ticketing system that prevents scalping and fraud
 * @author Your Name
 */
contract EventTicket is ERC721, Ownable, ReentrancyGuard {
    // State variables
    uint256 private _ticketIds;
    uint256 private _eventIds;
    
    struct Event {
        uint256 eventId;
        string name;
        string description;
        uint256 price;
        uint256 maxTickets;
        uint256 ticketsSold;
        uint256 eventDate;
        address organizer;
        bool isActive;
        bool isCancelled;
    }
    
    struct Ticket {
        uint256 ticketId;
        uint256 eventId;
        address owner;
        bool isUsed;
        bool isResold;
        uint256 purchasePrice;
        uint256 purchaseTime;
    }
    
    // Mappings
    mapping(uint256 => Event) public events;
    mapping(uint256 => Ticket) public tickets;
    mapping(address => uint256[]) public userTickets;
    mapping(uint256 => uint256[]) public eventTickets;
    mapping(address => bool) public authorizedResellers;
    
    // Events
    event EventCreated(uint256 indexed eventId, string name, address indexed organizer);
    event TicketPurchased(uint256 indexed ticketId, uint256 indexed eventId, address indexed buyer, uint256 price);
    event TicketTransferred(uint256 indexed ticketId, address indexed from, address indexed to);
    event TicketUsed(uint256 indexed ticketId, address indexed user);
    event TicketResold(uint256 indexed ticketId, address indexed from, address indexed to, uint256 price);
    event EventCancelled(uint256 indexed eventId, address indexed organizer);
    event RefundIssued(uint256 indexed ticketId, address indexed owner, uint256 amount);
    
    // Modifiers
    modifier onlyEventOrganizer(uint256 eventId) {
        require(events[eventId].organizer == msg.sender, "Only event organizer can perform this action");
        _;
    }
    
    modifier eventExists(uint256 eventId) {
        require(events[eventId].eventId != 0, "Event does not exist");
        _;
    }
    
    modifier ticketExists(uint256 ticketId) {
        require(tickets[ticketId].ticketId != 0, "Ticket does not exist");
        _;
    }
    
    modifier notUsed(uint256 ticketId) {
        require(!tickets[ticketId].isUsed, "Ticket has already been used");
        _;
    }
    
    constructor() ERC721("EventTicket", "ETK") Ownable(msg.sender) {}
    
    /**
     * @dev Create a new event
     * @param name Event name
     * @param description Event description
     * @param price Ticket price in wei
     * @param maxTickets Maximum number of tickets
     * @param eventDate Event date (Unix timestamp)
     */
    function createEvent(
        string memory name,
        string memory description,
        uint256 price,
        uint256 maxTickets,
        uint256 eventDate
    ) external returns (uint256) {
        require(bytes(name).length > 0, "Event name cannot be empty");
        require(price > 0, "Price must be greater than 0");
        require(maxTickets > 0, "Max tickets must be greater than 0");
        require(eventDate > block.timestamp, "Event date must be in the future");
        
        _eventIds++;
        uint256 newEventId = _eventIds;
        
        events[newEventId] = Event({
            eventId: newEventId,
            name: name,
            description: description,
            price: price,
            maxTickets: maxTickets,
            ticketsSold: 0,
            eventDate: eventDate,
            organizer: msg.sender,
            isActive: true,
            isCancelled: false
        });
        
        emit EventCreated(newEventId, name, msg.sender);
        return newEventId;
    }
    
    /**
     * @dev Purchase a ticket for an event
     * @param eventId The event ID
     */
    function purchaseTicket(uint256 eventId) external payable nonReentrant eventExists(eventId) {
        Event storage eventData = events[eventId];
        
        require(eventData.isActive, "Event is not active");
        require(!eventData.isCancelled, "Event has been cancelled");
        require(eventData.ticketsSold < eventData.maxTickets, "No tickets available");
        require(msg.value >= eventData.price, "Insufficient payment");
        require(block.timestamp < eventData.eventDate, "Event has already occurred");
        
        // Create new ticket
        _ticketIds++;
        uint256 newTicketId = _ticketIds;
        
        tickets[newTicketId] = Ticket({
            ticketId: newTicketId,
            eventId: eventId,
            owner: msg.sender,
            isUsed: false,
            isResold: false,
            purchasePrice: eventData.price,
            purchaseTime: block.timestamp
        });
        
        // Update event data
        eventData.ticketsSold++;
        
        // Add to user's tickets
        userTickets[msg.sender].push(newTicketId);
        eventTickets[eventId].push(newTicketId);
        
        // Mint NFT
        _safeMint(msg.sender, newTicketId);
        
        // Refund excess payment
        if (msg.value > eventData.price) {
            payable(msg.sender).transfer(msg.value - eventData.price);
        }
        
        emit TicketPurchased(newTicketId, eventId, msg.sender, eventData.price);
    }
    
    /**
     * @dev Transfer ticket to another address (resale)
     * @param ticketId The ticket ID
     * @param to The recipient address
     * @param newPrice The new price for the ticket
     */
    function transferTicket(
        uint256 ticketId,
        address to,
        uint256 newPrice
    ) external ticketExists(ticketId) notUsed(ticketId) {
        require(ownerOf(ticketId) == msg.sender, "You don't own this ticket");
        require(to != address(0), "Cannot transfer to zero address");
        require(to != msg.sender, "Cannot transfer to yourself");
        require(newPrice > 0, "Price must be greater than 0");
        
        // Update ticket data
        tickets[ticketId].isResold = true;
        tickets[ticketId].owner = to;
        
        // Transfer NFT
        _transfer(msg.sender, to, ticketId);
        
        // Update user ticket lists
        _removeFromUserTickets(msg.sender, ticketId);
        userTickets[to].push(ticketId);
        
        emit TicketTransferred(ticketId, msg.sender, to);
        emit TicketResold(ticketId, msg.sender, to, newPrice);
    }
    
    /**
     * @dev Mark a ticket as used (entry to event)
     * @param ticketId The ticket ID
     */
    function useTicket(uint256 ticketId) external ticketExists(ticketId) notUsed(ticketId) {
        require(ownerOf(ticketId) == msg.sender, "You don't own this ticket");
        
        tickets[ticketId].isUsed = true;
        
        emit TicketUsed(ticketId, msg.sender);
    }
    
    /**
     * @dev Cancel an event and issue refunds
     * @param eventId The event ID
     */
    function cancelEvent(uint256 eventId) external onlyEventOrganizer(eventId) eventExists(eventId) {
        Event storage eventData = events[eventId];
        
        require(!eventData.isCancelled, "Event already cancelled");
        require(block.timestamp < eventData.eventDate, "Event has already occurred");
        
        eventData.isCancelled = true;
        eventData.isActive = false;
        
        // Issue refunds for all sold tickets
        uint256[] memory eventTicketList = eventTickets[eventId];
        for (uint256 i = 0; i < eventTicketList.length; i++) {
            uint256 ticketId = eventTicketList[i];
            if (!tickets[ticketId].isUsed) {
                address ticketOwner = ownerOf(ticketId);
                uint256 refundAmount = tickets[ticketId].purchasePrice;
                
                tickets[ticketId].isUsed = true; // Mark as used to prevent double refund
                
                payable(ticketOwner).transfer(refundAmount);
                emit RefundIssued(ticketId, ticketOwner, refundAmount);
            }
        }
        
        emit EventCancelled(eventId, msg.sender);
    }
    
    /**
     * @dev Withdraw funds from ticket sales
     * @param eventId The event ID
     */
    function withdrawFunds(uint256 eventId) external onlyEventOrganizer(eventId) eventExists(eventId) {
        Event storage eventData = events[eventId];
        
        require(eventData.organizer == msg.sender, "Only organizer can withdraw");
        require(!eventData.isCancelled, "Cannot withdraw from cancelled event");
        require(block.timestamp > eventData.eventDate, "Event has not occurred yet");
        
        uint256 totalRevenue = eventData.ticketsSold * eventData.price;
        require(totalRevenue > 0, "No funds to withdraw");
        
        // Reset tickets sold to prevent double withdrawal
        eventData.ticketsSold = 0;
        
        payable(msg.sender).transfer(totalRevenue);
    }
    
    /**
     * @dev Get user's tickets
     * @param user The user address
     * @return Array of ticket IDs owned by the user
     */
    function getUserTickets(address user) external view returns (uint256[] memory) {
        return userTickets[user];
    }
    
    /**
     * @dev Get event tickets
     * @param eventId The event ID
     * @return Array of ticket IDs for the event
     */
    function getEventTickets(uint256 eventId) external view returns (uint256[] memory) {
        return eventTickets[eventId];
    }
    
    /**
     * @dev Get event details
     * @param eventId The event ID
     * @return Event struct
     */
    function getEventDetails(uint256 eventId) external view eventExists(eventId) returns (Event memory) {
        return events[eventId];
    }
    
    /**
     * @dev Get ticket details
     * @param ticketId The ticket ID
     * @return Ticket struct
     */
    function getTicketDetails(uint256 ticketId) external view ticketExists(ticketId) returns (Ticket memory) {
        return tickets[ticketId];
    }
    
    /**
     * @dev Internal function to remove ticket from user's list
     * @param user The user address
     * @param ticketId The ticket ID to remove
     */
    function _removeFromUserTickets(address user, uint256 ticketId) internal {
        uint256[] storage userTicketList = userTickets[user];
        for (uint256 i = 0; i < userTicketList.length; i++) {
            if (userTicketList[i] == ticketId) {
                userTicketList[i] = userTicketList[userTicketList.length - 1];
                userTicketList.pop();
                break;
            }
        }
    }
    
    /**
     * @dev Override to add custom token URI
     * @param tokenId The token ID
     * @return Token URI
     */
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        require(ownerOf(tokenId) != address(0), "Token does not exist");
        
        return string(abi.encodePacked(
            "https://api.eventtickets.com/metadata/",
            Strings.toString(tokenId)
        ));
    }
}
