# Ignix Fuel Management Contract

A comprehensive Clarity smart contract for managing fuel operations on a space station, including fuel deposits, consumption tracking, crew certification, and emergency protocols.

## Overview

The Ignix Fuel Management Contract provides a secure and efficient system for handling fuel operations in a space environment. It features role-based access control, emergency procedures, and comprehensive tracking of all fuel-related activities.

## Features

- **Fuel Depot Management**: Secure fuel storage and distribution system
- **Role-Based Access Control**: Station commander and certified crew member permissions
- **Emergency Protocols**: Emergency fuel transfers and station lockdown capabilities
- **Comprehensive Tracking**: Complete logs of fuel deliveries and consumption
- **Crew Certification System**: Manage crew member access to fuel operations
- **Station Security**: Lockdown functionality to prevent fuel operations during emergencies

## Contract Architecture

### Constants

- `STATION_COMMANDER`: The contract deployer becomes the station commander
- Error codes for various failure scenarios (300-305)

### Data Storage

**Variables:**
- `fuel-storage`: Current fuel amount in the station depot
- `station-in-lockdown`: Boolean flag for emergency lockdown status
- `total-fuel-deliveries`: Cumulative fuel delivered to the station
- `total-fuel-consumed`: Cumulative fuel consumed from the station

**Maps:**
- `certified-crew`: Tracks crew member certification status
- `crew-fuel-deliveries`: Individual crew member delivery records
- `fuel-consumption-log`: Individual crew member consumption records

## Functions

### Public Functions

#### `activate-fuel-depot()`
- **Access**: Station commander only
- **Purpose**: Initialize the fuel depot system and certify the commander
- **Returns**: `(ok true)` on success

#### `deliver-fuel(fuel-units: uint)`
- **Access**: Any user (during normal operations)
- **Purpose**: Deliver fuel to the station depot
- **Parameters**: `fuel-units` - Amount of fuel to deliver (must be > 0)
- **Payment**: Transfers STX tokens equivalent to fuel units
- **Returns**: Amount of fuel delivered

#### `consume-fuel(fuel-units: uint)`
- **Access**: Certified crew members and station commander
- **Purpose**: Consume fuel from the station depot
- **Parameters**: `fuel-units` - Amount of fuel to consume (must be > 0)
- **Returns**: Amount of fuel consumed
- **Restrictions**: Cannot exceed available fuel storage

#### `emergency-fuel-transfer(fuel-units: uint, destination: principal)`
- **Access**: Station commander only
- **Purpose**: Emergency fuel transfer to specified destination
- **Parameters**: 
  - `fuel-units` - Amount of fuel to transfer
  - `destination` - Recipient address
- **Returns**: Amount of fuel transferred

#### `certify-crew-member(crew-member: principal)`
- **Access**: Station commander only
- **Purpose**: Grant fuel operation permissions to a crew member
- **Parameters**: `crew-member` - Address to certify
- **Returns**: `(ok true)` on success

#### `revoke-crew-certification(crew-member: principal)`
- **Access**: Station commander only
- **Purpose**: Remove fuel operation permissions from a crew member
- **Parameters**: `crew-member` - Address to decertify
- **Returns**: `(ok true)` on success

#### `set-station-lockdown(lockdown-active: bool)`
- **Access**: Station commander only
- **Purpose**: Activate or deactivate station lockdown
- **Parameters**: `lockdown-active` - Boolean flag for lockdown status
- **Returns**: Current lockdown status

### Read-Only Functions

#### `get-fuel-storage()`
- **Returns**: Current fuel storage amount

#### `get-station-status()`
- **Returns**: Comprehensive station status object containing:
  - `fuel-storage`: Current fuel amount
  - `lockdown`: Lockdown status
  - `total-deliveries`: Total fuel delivered
  - `total-consumed`: Total fuel consumed

#### `check-crew-certification(crew-member: principal)`
- **Returns**: Boolean indicating if the crew member is certified

#### `get-crew-deliveries(crew-member: principal)`
- **Returns**: Total fuel delivered by the specified crew member

#### `get-crew-consumption(crew-member: principal)`
- **Returns**: Total fuel consumed by the specified crew member

#### `get-station-commander()`
- **Returns**: Address of the station commander

#### `is-in-lockdown()`
- **Returns**: Current lockdown status

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 300 | `ERR_CLEARANCE_DENIED` | Insufficient permissions for operation |
| 301 | `ERR_FUEL_SHORTAGE` | Insufficient fuel in storage |
| 302 | `ERR_INVALID_FUEL_AMOUNT` | Invalid fuel amount (must be > 0) |
| 303 | `ERR_STATION_LOCKDOWN` | Operation blocked due to station lockdown |
| 304 | `ERR_CREW_ALREADY_CERTIFIED` | Crew member is already certified |
| 305 | `ERR_CREW_NOT_CERTIFIED` | Crew member is not certified |

## Usage Examples

### Deploying the Contract

```clarity
;; Deploy the contract - deployer becomes station commander
;; Then activate the fuel depot
(contract-call? .spacestation-fuel activate-fuel-depot)
```

### Basic Fuel Operations

```clarity
;; Deliver fuel to the station (costs STX)
(contract-call? .spacestation-fuel deliver-fuel u1000)

;; Consume fuel (certified crew only)
(contract-call? .spacestation-fuel consume-fuel u250)

;; Check current fuel levels
(contract-call? .spacestation-fuel get-fuel-storage)
```

### Crew Management

```clarity
;; Certify a new crew member (commander only)
(contract-call? .spacestation-fuel certify-crew-member 'SP1EXAMPLE...)

;; Check certification status
(contract-call? .spacestation-fuel check-crew-certification 'SP1EXAMPLE...)

;; Revoke certification (commander only)
(contract-call? .spacestation-fuel revoke-crew-certification 'SP1EXAMPLE...)
```

### Emergency Procedures

```clarity
;; Activate station lockdown (commander only)
(contract-call? .spacestation-fuel set-station-lockdown true)

;; Emergency fuel transfer (commander only)
(contract-call? .spacestation-fuel emergency-fuel-transfer u500 'SP1DESTINATION...)
```

## Security Features

1. **Role-Based Access**: Only the station commander can manage crew certifications and emergency procedures
2. **Lockdown Protection**: All fuel operations are disabled during station lockdown except emergency transfers
3. **Input Validation**: All functions validate input parameters to prevent invalid operations
4. **Fuel Shortage Protection**: Consumption and transfers cannot exceed available fuel storage
5. **Comprehensive Logging**: All operations are tracked for audit purposes

## Integration Guide

### Prerequisites
- Clarity development environment
- STX tokens for fuel delivery operations
- Understanding of Clarity smart contract interactions

### Deployment Steps
1. Deploy the contract to your chosen Stacks network
2. Call `activate-fuel-depot()` to initialize the system
3. Certify initial crew members using `certify-crew-member()`
4. Begin fuel operations

### Testing Recommendations
- Test all error conditions with appropriate assertions
- Verify role-based access controls
- Test lockdown functionality
- Validate fuel accounting accuracy
- Test emergency procedures