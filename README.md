# Commercial Kitchen Equipment Management System

A comprehensive blockchain-based system for managing commercial kitchen and food service equipment using Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides a complete solution for commercial kitchen operators to manage their equipment lifecycle, maintenance schedules, safety compliance, and rental agreements through transparent, immutable smart contracts.

## Features

### Equipment Registry
- Register and track all kitchen equipment with detailed specifications
- Maintain equipment ownership and transfer records
- Track equipment location and status updates

### Maintenance Management
- Schedule preventive maintenance tasks
- Record maintenance history and costs
- Track service provider performance
- Predictive maintenance alerts based on usage patterns

### Safety & Compliance
- Food safety compliance tracking
- Health department certification management
- Safety inspection records and scheduling
- Automated compliance reporting

### Rental & Lease Management
- Equipment rental agreements and terms
- Lease payment tracking and automation
- Rental availability and booking system
- Transparent pricing and fee structure

### Warranty & Service Coordination
- Warranty registration and tracking
- Service provider coordination and ratings
- Parts inventory and replacement tracking
- Energy efficiency monitoring and optimization

## Smart Contracts

### 1. Equipment Registry (`equipment-registry.clar`)
Core contract for registering and managing equipment records.

### 2. Maintenance Scheduler (`maintenance-scheduler.clar`)
Handles maintenance scheduling, tracking, and service provider management.

### 3. Safety Compliance (`safety-compliance.clar`)
Manages food safety certifications, inspections, and compliance records.

### 4. Rental Manager (`rental-manager.clar`)
Handles equipment rental agreements, payments, and availability.

### 5. Warranty Tracker (`warranty-tracker.clar`)
Manages warranty information, service coordination, and parts tracking.

## Data Types

### Equipment
- Equipment ID (unique identifier)
- Type (oven, refrigerator, fryer, etc.)
- Brand and model information
- Serial number and specifications
- Purchase date and cost
- Current location and status
- Energy efficiency ratings

### Maintenance Record
- Maintenance ID
- Equipment ID reference
- Service type (preventive, repair, inspection)
- Scheduled and completed dates
- Service provider information
- Cost and parts used
- Next maintenance due date

### Safety Certification
- Certification ID
- Equipment or facility reference
- Certification type (food safety, health dept, etc.)
- Issue and expiration dates
- Certifying authority
- Compliance status

### Rental Agreement
- Agreement ID
- Equipment ID reference
- Renter information
- Rental period and terms
- Payment schedule and amounts
- Security deposit and conditions
- Return conditions

## Installation

1. Install Clarinet CLI
2. Clone this repository
3. Run `clarinet check` to validate contracts
4. Run `npm test` to execute test suite
5. Deploy contracts using `clarinet deploy`

## Usage

### Registering Equipment
```clarity
(contract-call? .equipment-registry register-equipment 
  "OVEN-001" 
  "Commercial Convection Oven" 
  "Vulcan" 
  "VC4GD" 
  "SN123456789" 
  u50000)
