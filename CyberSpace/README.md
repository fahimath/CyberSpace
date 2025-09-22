# CyberSpace Guild Matrix

A sophisticated smart contract system for managing succession protocols and resource allocation in virtual guild operations on the Stacks blockchain.

## Overview

The CyberSpace Guild Matrix is a decentralized digital asset succession protocol that enables guild administrators to manage digital assets, establish inheritance mechanisms, and maintain operational continuity in virtual environments. Built on the Stacks blockchain, this system provides a secure and transparent way to handle digital succession in gaming guilds, virtual organizations, and decentralized communities.

## Features

### Core Functionality
- **Node Management**: Initialize and manage guild nodes with designated moderators
- **Digital Asset Inheritance**: Register inheritors with specific data allocations and access permissions
- **Session Management**: Track admin sessions with customizable cycle durations
- **Succession Protocol**: Automated execution of inheritance protocols when admins become inactive
- **Data Flow Control**: Comprehensive validation and sanitization of all data inputs

### Security Features
- **Access Control**: Role-based permissions for admins, moderators, and inheritors
- **Input Validation**: Comprehensive sanitization of all user inputs
- **Protocol Protection**: Prevents unauthorized modifications once succession is executed
- **Data Integrity**: Enforces valid data types and allocation ratios

## Contract Structure

### Data Maps
- `cyberspace-nodes`: Stores node information including online status, moderator, and data flow
- `cyberspace-inheritors`: Maps admin-inheritor relationships with allocation details
- `cyberspace-admin-records`: Tracks admin login/logout patterns and session cycles

### Constants
- **Data Types**: Supports 6 categories of digital assets (Neural Interfaces, Quantum Processors, etc.)
- **Session Limits**: 30 days minimum, 365 days maximum session cycles
- **Data Ratios**: 1-100 allocation ratio range with comprehensive validation

## Public Functions

### Node Operations

#### `initialize-node(moderator: principal)`
Creates a new guild node with a designated moderator.
- **Parameters**: `moderator` - Principal address of the node moderator
- **Requirements**: Moderator cannot be the same as admin
- **Returns**: Success or error code

#### `disconnect-node()`
Safely disconnects a node from the CyberSpace network.
- **Requirements**: Protocol must not be booted
- **Effects**: Sets node offline while preserving data

#### `update-moderator(new-moderator: principal)`
Updates the moderator for an existing node.
- **Parameters**: `new-moderator` - New moderator's principal address
- **Requirements**: Cannot be executed after protocol boot

### Inheritance Management

#### `register-inheritor(inheritor, flow, data, log)`
Registers an inheritor with specific allocation and access parameters.
- **Parameters**:
  - `inheritor`: Principal address of the inheritor
  - `flow`: Data allocation amount (1-100)
  - `data`: Type of digital asset (must be from valid types list)
  - `log`: Optional access log entry (max 256 characters)
- **Validation**: Comprehensive input sanitization and ratio validation
- **Effects**: Updates total data flow and inheritor records

### Session Management

#### `submit-logout-report(optional-cycle)`
Records admin logout with session cycle information.
- **Parameters**: `optional-cycle` - Session duration in seconds (optional)
- **Default**: Uses minimum session cycle if not provided
- **Validation**: Ensures cycle duration is within valid range

#### `execute-succession-protocol(node-admin)`
Executes the succession protocol for inactive admins.
- **Parameters**: `node-admin` - Principal of the inactive admin
- **Requirements**: 
  - Must be called by the designated moderator
  - Admin must be past their session cycle duration
  - Node must have registered inheritors
- **Effects**: Boots protocol and transfers control

## Read-Only Functions

### Data Access
- `get-node(admin)`: Retrieve node information
- `get-inheritor(node-admin, inheritor)`: Get inheritor details
- `get-admin-records(admin)`: Access admin session records
- `is-node-online(admin)`: Check node online status
- `get-valid-data-types()`: List supported digital asset types

## Error Codes

| Code | Description |
|------|-------------|
| u100 | ERR-ACCESS-DENIED |
| u101 | ERR-NODE-ALREADY-ONLINE |
| u102 | ERR-NODE-NOT-FOUND |
| u103 | ERR-INVALID-ADMIN |
| u104 | ERR-PROTOCOL-BOOTED |
| u105 | ERR-INSUFFICIENT-BANDWIDTH |
| u106 | ERR-INVALID-SESSION-DURATION |
| u107 | ERR-ZERO-DATA-FLOW |
| u108 | ERR-INVALID-MODERATOR |
| u109 | ERR-INVALID-DATA-TYPE |
| u110 | ERR-INVALID-ACCESS-LOG |
| u111 | ERR-INVALID-DATA-RATIO |

## Usage Examples

### Basic Node Setup
```clarity
;; Initialize a new guild node
(initialize-node 'SP1234...MODERATOR)

;; Register an inheritor for quantum processors
(register-inheritor 
    'SP5678...INHERITOR 
    u25 
    "QUANTUM-PROCESSORS" 
    (some u"Critical system access - Level 5"))

;; Submit logout report with 90-day cycle
(submit-logout-report (some u7776000))
```

### Succession Execution
```clarity
;; Moderator executes succession after admin inactivity
(execute-succession-protocol 'SP1234...INACTIVE-ADMIN)
```

## Data Types

The system supports six categories of digital assets:
- `NEURAL-INTERFACES`: Brain-computer interface assets
- `QUANTUM-PROCESSORS`: Quantum computing resources
- `DIGITAL-ARTIFACTS`: Unique digital collectibles
- `CYBER-TECH`: General cybernetic technology
- `DATA-STREAMS`: Information flow resources
- `NETWORK-PROTOCOLS`: Communication protocols

## Security Considerations

### Input Validation
All user inputs undergo comprehensive validation:
- Data types must match predefined valid types
- Allocation ratios are bounded and sanitized
- Access logs are length-validated and sanitized
- Session durations are within acceptable ranges

### Access Control
- Only designated moderators can execute succession protocols
- Admins cannot designate themselves as moderators or inheritors
- Protocol execution is irreversible and protected from tampering

### Data Integrity
- Total data flow is tracked and cannot exceed maximum ratios
- All state changes are atomically executed
- Failed validations result in immediate transaction reversal
