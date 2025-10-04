const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("EventTicket", function () {
  let eventTicket;
  let owner;
  let addr1;
  let addr2;
  let addrs;

  beforeEach(async function () {
    [owner, addr1, addr2, ...addrs] = await ethers.getSigners();
    
    const EventTicket = await ethers.getContractFactory("EventTicket");
    eventTicket = await EventTicket.deploy();
    await eventTicket.waitForDeployment();
  });

  describe("Event Creation", function () {
    it("Should create an event successfully", async function () {
      const tx = await eventTicket.createEvent(
        "Blockchain Conference 2024",
        "Annual blockchain technology conference",
        ethers.parseEther("0.1"), // 0.1 ETH
        100, // max tickets
        Math.floor(Date.now() / 1000) + 86400 // 24 hours from now
      );
      
      await tx.wait();
      
      const event = await eventTicket.getEventDetails(1);
      expect(event.name).to.equal("Blockchain Conference 2024");
      expect(event.price).to.equal(ethers.parseEther("0.1"));
      expect(event.maxTickets).to.equal(100);
      expect(event.organizer).to.equal(owner.address);
    });

    it("Should fail to create event with invalid parameters", async function () {
      await expect(
        eventTicket.createEvent(
          "", // empty name
          "Description",
          ethers.parseEther("0.1"),
          100,
          Math.floor(Date.now() / 1000) + 86400
        )
      ).to.be.revertedWith("Event name cannot be empty");

      await expect(
        eventTicket.createEvent(
          "Test Event",
          "Description",
          0, // zero price
          100,
          Math.floor(Date.now() / 1000) + 86400
        )
      ).to.be.revertedWith("Price must be greater than 0");
    });
  });

  describe("Ticket Purchase", function () {
    let eventId;

    beforeEach(async function () {
      const tx = await eventTicket.createEvent(
        "Test Event",
        "Test Description",
        ethers.parseEther("0.1"),
        10,
        Math.floor(Date.now() / 1000) + 86400
      );
      await tx.wait();
      eventId = 1;
    });

    it("Should purchase ticket successfully", async function () {
      const ticketPrice = ethers.parseEther("0.1");
      
      await expect(
        eventTicket.connect(addr1).purchaseTicket(eventId, { value: ticketPrice })
      ).to.emit(eventTicket, "TicketPurchased");

      const userTickets = await eventTicket.getUserTickets(addr1.address);
      expect(userTickets.length).to.equal(1);
      expect(userTickets[0]).to.equal(1);
    });

    it("Should fail to purchase ticket with insufficient payment", async function () {
      await expect(
        eventTicket.connect(addr1).purchaseTicket(eventId, { 
          value: ethers.parseEther("0.05") // less than required
        })
      ).to.be.revertedWith("Insufficient payment");
    });

    it("Should refund excess payment", async function () {
      const excessPayment = ethers.parseEther("0.2");
      const ticketPrice = ethers.parseEther("0.1");
      
      const initialBalance = await ethers.provider.getBalance(addr1.address);
      
      await eventTicket.connect(addr1).purchaseTicket(eventId, { value: excessPayment });
      
      const finalBalance = await ethers.provider.getBalance(addr1.address);
      const spent = initialBalance - finalBalance;
      
      // Should have spent exactly the ticket price (plus gas)
      expect(spent).to.be.closeTo(ticketPrice, ethers.parseEther("0.01"));
    });
  });

  describe("Ticket Transfer", function () {
    let eventId;
    let ticketId;

    beforeEach(async function () {
      const tx = await eventTicket.createEvent(
        "Test Event",
        "Test Description",
        ethers.parseEther("0.1"),
        10,
        Math.floor(Date.now() / 1000) + 86400
      );
      await tx.wait();
      eventId = 1;

      await eventTicket.connect(addr1).purchaseTicket(eventId, { 
        value: ethers.parseEther("0.1") 
      });
      ticketId = 1;
    });

    it("Should transfer ticket successfully", async function () {
      await expect(
        eventTicket.connect(addr1).transferTicket(ticketId, addr2.address, ethers.parseEther("0.15"))
      ).to.emit(eventTicket, "TicketTransferred");

      const newOwner = await eventTicket.ownerOf(ticketId);
      expect(newOwner).to.equal(addr2.address);
    });

    it("Should fail to transfer ticket not owned by caller", async function () {
      await expect(
        eventTicket.connect(addr2).transferTicket(ticketId, addr1.address, ethers.parseEther("0.15"))
      ).to.be.revertedWith("You don't own this ticket");
    });
  });

  describe("Ticket Usage", function () {
    let eventId;
    let ticketId;

    beforeEach(async function () {
      const tx = await eventTicket.createEvent(
        "Test Event",
        "Test Description",
        ethers.parseEther("0.1"),
        10,
        Math.floor(Date.now() / 1000) + 86400
      );
      await tx.wait();
      eventId = 1;

      await eventTicket.connect(addr1).purchaseTicket(eventId, { 
        value: ethers.parseEther("0.1") 
      });
      ticketId = 1;
    });

    it("Should mark ticket as used", async function () {
      await expect(
        eventTicket.connect(addr1).useTicket(ticketId)
      ).to.emit(eventTicket, "TicketUsed");

      const ticket = await eventTicket.getTicketDetails(ticketId);
      expect(ticket.isUsed).to.be.true;
    });

    it("Should fail to use ticket twice", async function () {
      await eventTicket.connect(addr1).useTicket(ticketId);
      
      await expect(
        eventTicket.connect(addr1).useTicket(ticketId)
      ).to.be.revertedWith("Ticket has already been used");
    });
  });

  describe("Event Cancellation", function () {
    let eventId;

    beforeEach(async function () {
      const tx = await eventTicket.createEvent(
        "Test Event",
        "Test Description",
        ethers.parseEther("0.1"),
        10,
        Math.floor(Date.now() / 1000) + 86400
      );
      await tx.wait();
      eventId = 1;
    });

    it("Should cancel event and issue refunds", async function () {
      // Purchase a ticket first
      await eventTicket.connect(addr1).purchaseTicket(eventId, { 
        value: ethers.parseEther("0.1") 
      });

      const initialBalance = await ethers.provider.getBalance(addr1.address);

      // Cancel the event
      await expect(
        eventTicket.cancelEvent(eventId)
      ).to.emit(eventTicket, "EventCancelled");

      // Check that refund was issued
      const finalBalance = await ethers.provider.getBalance(addr1.address);
      expect(finalBalance).to.be.greaterThan(initialBalance);
    });
  });
});
