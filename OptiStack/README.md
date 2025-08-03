# OptiStack Smart Contract

## Overview

OptiStack is a comprehensive and optimized stack data structure implementation built as a smart contract for the Stacks blockchain using Clarity. It provides a robust, secure, and feature-rich stack implementation with advanced operations, permission management, and optimization features.

## Features

### Core Stack Operations
- **Create Stack**: Initialize new stack instances
- **Push/Pop**: Standard LIFO (Last In, First Out) operations
- **Peek**: View top element without modification
- **Clear**: Remove all elements efficiently

### Advanced Operations
- **Random Access**: Get elements at specific indices
- **Search**: Find elements and return their positions
- **Bulk Operations**: Retrieve entire stack contents
- **Size Queries**: Check stack size and empty status

### Permission System
- **Ownership Model**: Each stack has a designated owner
- **Granular Permissions**: Separate read and write permissions
- **Permission Management**: Grant, revoke, and transfer capabilities
- **Access Control**: Secure operations with authorization checks

### Optimization Features
- **Resource Management**: Configurable maximum stack size (1000 elements)
- **Efficient Storage**: Optimized data structures using Clarity maps
- **Performance Tracking**: User stack count monitoring
- **Metadata**: Creation and modification timestamps

## Architecture

### Data Structures

```clarity
;; Main stack storage
(define-map stacks 
  { stack-id: uint }
  {
    elements: (list 1000 uint),
    size: uint,
    owner: principal,
    created-at: uint,
    last-modified: uint
  }
)

;; Permission management
(define-map stack-permissions
  { stack-id: uint, user: principal }
  { can-read: bool, can-write: bool }
)

;; User analytics
(define-map user-stack-count
  { user: principal }
  { count: uint }
)
```

### Constants

- `max-stack-size`: 1000 elements (prevents resource exhaustion)
- `contract-owner`: The deployer of the contract
- Error constants for comprehensive error handling

## Installation

### Prerequisites
- Stacks blockchain environment
- Clarity CLI or compatible development environment
- STX tokens for transaction fees

### Deployment

1. **Clone or download the contract**:
```bash
git clone <repository-url>
cd optistack-contract
```

2. **Deploy using Clarity CLI**:
```bash
clarinet deploy --testnet
```

3. **Or deploy using Stacks Explorer**:
   - Copy the contract code
   - Deploy via Stacks Explorer interface
   - Note the contract address for interaction

## Usage

### Basic Stack Operations

```clarity
;; Create a new stack
(contract-call? .optistack create-stack)
;; Returns: (ok stack-id)

;; Push elements
(contract-call? .optistack push u1 u42)
(contract-call? .optistack push u1 u100)
(contract-call? .optistack push u1 u200)

;; Pop element
(contract-call? .optistack pop u1)
;; Returns: (ok u200)

;; Peek at top element
(contract-call? .optistack peek u1)
;; Returns: (ok u100)
```

### Permission Management

```clarity
;; Grant read permission
(contract-call? .optistack grant-permission u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true false)

;; Grant write permission
(contract-call? .optistack grant-permission u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true true)

;; Transfer ownership
(contract-call? .optistack transfer-ownership u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## API Reference

### Read-Only Functions

#### `get-stack (stack-id uint)`
Returns complete stack information including elements, size, owner, and timestamps.

**Parameters:**
- `stack-id`: Unique identifier for the stack

**Returns:**
- `(some stack-data)` if stack exists
- `none` if stack not found

#### `get-stack-size (stack-id uint)`
Returns the current number of elements in the stack.

**Parameters:**
- `stack-id`: Unique identifier for the stack

**Returns:**
- `(ok size)` if successful
- `(err err-stack-not-found)` if stack doesn't exist

#### `is-empty (stack-id uint)`
Checks if the stack contains no elements.

**Parameters:**
- `stack-id`: Unique identifier for the stack

**Returns:**
- `(ok true)` if stack is empty
- `(ok false)` if stack has elements
- `(err err-stack-not-found)` if stack doesn't exist

#### `peek (stack-id uint)`
Returns the top element without removing it.

**Parameters:**
- `stack-id`: Unique identifier for the stack

**Returns:**
- `(ok element)` if successful
- `(err err-stack-empty)` if stack is empty
- `(err err-stack-not-found)` if stack doesn't exist

#### `get-element-at (stack-id uint) (index uint)`
Retrieves element at specific index (0 = bottom, size-1 = top).

**Parameters:**
- `stack-id`: Unique identifier for the stack
- `index`: Zero-based index position

**Returns:**
- `(ok element)` if successful
- `(err err-invalid-index)` if index out of bounds
- `(err err-stack-not-found)` if stack doesn't exist

#### `search (stack-id uint) (element uint)`
Finds the index of an element in the stack.

**Parameters:**
- `stack-id`: Unique identifier for the stack
- `element`: Value to search for

**Returns:**
- `(ok (some index))` if element found
- `(ok none)` if element not found
- `(err err-stack-not-found)` if stack doesn't exist

#### `get-all-elements (stack-id uint)`
Returns all elements in the stack as a list.

**Parameters:**
- `stack-id`: Unique identifier for the stack

**Returns:**
- `(ok elements-list)` if successful
- `(err err-stack-not-found)` if stack doesn't exist

#### `has-permission (stack-id uint) (user principal) (permission string-ascii)`
Checks if a user has specific permissions on a stack.

**Parameters:**
- `stack-id`: Unique identifier for the stack
- `user`: Principal to check permissions for
- `permission`: "read" or "write"

**Returns:**
- `true` if user has permission
- `false` if user doesn't have permission

#### `get-user-stack-count (user principal)`
Returns the number of stacks owned by a user.

**Parameters:**
- `user`: Principal to check

**Returns:**
- `uint`: Number of stacks owned

#### `get-total-stacks ()`
Returns the total number of stacks in the system.

**Returns:**
- `uint`: Total stack count

### Public Functions

#### `create-stack ()`
Creates a new stack owned by the transaction sender.

**Returns:**
- `(ok stack-id)` with the new stack's unique identifier

#### `push (stack-id uint) (element uint)`
Adds an element to the top of the stack.

**Parameters:**
- `stack-id`: Unique identifier for the stack
- `element`: Value to push onto the stack

**Returns:**
- `(ok new-size)` if successful
- `(err err-stack-full)` if stack has reached maximum capacity
- `(err err-unauthorized)` if caller lacks write permission
- `(err err-stack-not-found)` if stack doesn't exist

#### `pop (stack-id uint)`
Removes and returns the top element from the stack.

**Parameters:**
- `stack-id`: Unique identifier for the stack

**Returns:**
- `(ok element)` if successful
- `(err err-stack-empty)` if stack is empty
- `(err err-unauthorized)` if caller lacks write permission
- `(err err-stack-not-found)` if stack doesn't exist

#### `clear (stack-id uint)`
Removes all elements from the stack.

**Parameters:**
- `stack-id`: Unique identifier for the stack

**Returns:**
- `(ok true)` if successful
- `(err err-unauthorized)` if caller lacks write permission
- `(err err-stack-not-found)` if stack doesn't exist

#### `grant-permission (stack-id uint) (user principal) (can-read bool) (can-write bool)`
Grants permissions to another user (owner only).

**Parameters:**
- `stack-id`: Unique identifier for the stack
- `user`: Principal to grant permissions to
- `can-read`: Whether to grant read permission
- `can-write`: Whether to grant write permission

**Returns:**
- `(ok true)` if successful
- `(err err-unauthorized)` if caller is not the owner
- `(err err-stack-not-found)` if stack doesn't exist

#### `revoke-permission (stack-id uint) (user principal)`
Revokes all permissions from a user (owner only).

**Parameters:**
- `stack-id`: Unique identifier for the stack
- `user`: Principal to revoke permissions from

**Returns:**
- `(ok true)` if successful
- `(err err-unauthorized)` if caller is not the owner
- `(err err-stack-not-found)` if stack doesn't exist

#### `transfer-ownership (stack-id uint) (new-owner principal)`
Transfers stack ownership to another principal (owner only).

**Parameters:**
- `stack-id`: Unique identifier for the stack
- `new-owner`: Principal to transfer ownership to

**Returns:**
- `(ok true)` if successful
- `(err err-unauthorized)` if caller is not the owner
- `(err err-stack-not-found)` if stack doesn't exist

#### `delete-stack (stack-id uint)`
Permanently deletes a stack (owner only).

**Parameters:**
- `stack-id`: Unique identifier for the stack

**Returns:**
- `(ok true)` if successful
- `(err err-unauthorized)` if caller is not the owner
- `(err err-stack-not-found)` if stack doesn't exist

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Operation restricted to contract owner |
| u101 | `err-stack-empty` | Stack has no elements |
| u102 | `err-stack-full` | Stack has reached maximum capacity |
| u103 | `err-invalid-index` | Index is out of bounds |
| u104 | `err-stack-not-found` | Stack with given ID doesn't exist |
| u105 | `err-unauthorized` | User lacks required permissions |

## Security Considerations

### Access Control
- **Ownership Verification**: All administrative functions verify caller is the stack owner
- **Permission Checks**: Write operations require appropriate permissions
- **Principle of Least Privilege**: Separate read/write permissions

### Resource Management
- **Stack Size Limits**: Maximum 1000 elements prevents resource exhaustion
- **Gas Optimization**: Efficient operations to minimize transaction costs
- **Memory Management**: Proper cleanup on stack deletion

### Data Integrity
- **Input Validation**: All parameters are validated before processing
- **State Consistency**: Atomic operations ensure consistent state
- **Error Handling**: Comprehensive error reporting

### Best Practices
- **Transaction Ordering**: Consider MEV and front-running implications
- **Permission Auditing**: Regularly review granted permissions
- **Backup Strategies**: Consider data recovery mechanisms

## Examples

### Building a Simple Calculator Stack

```clarity
;; Create calculator stack
(contract-call? .optistack create-stack)
;; Returns: (ok u1)

;; Push operands
(contract-call? .optistack push u1 u10)
(contract-call? .optistack push u1 u5)
(contract-call? .optistack push u1 u15)

;; Peek at result
(contract-call? .optistack peek u1)
;; Returns: (ok u15)

;; Get all values for verification
(contract-call? .optistack get-all-elements u1)
;; Returns: (ok (u10 u5 u15))
```

### Multi-User Stack with Permissions

```clarity
;; Owner creates stack
(contract-call? .optistack create-stack)
;; Returns: (ok u2)

;; Grant read-only access to user
(contract-call? .optistack grant-permission u2 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true false)

;; Grant full access to another user
(contract-call? .optistack grant-permission u2 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG true true)

;; Transfer ownership
(contract-call? .optistack transfer-ownership u2 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### Stack Analytics

```clarity
;; Check user's stack count
(contract-call? .optistack get-user-stack-count 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get system statistics
(contract-call? .optistack get-total-stacks)

;; Search for specific values
(contract-call? .optistack search u1 u42)
```

## Testing

### Unit Tests

Create comprehensive test cases covering:

1. **Basic Operations**
   - Stack creation
   - Push/pop operations
   - Empty stack handling

2. **Permission System**
   - Access control verification
   - Permission granting/revoking
   - Ownership transfers

3. **Edge Cases**
   - Maximum capacity handling
   - Invalid indices
   - Non-existent stacks

4. **Security Tests**
   - Unauthorized access attempts
   - Resource exhaustion protection
   - State consistency verification

### Integration Tests

Test interaction with other contracts and real-world scenarios:

- Multi-contract stack sharing
- High-frequency operations
- Concurrent access patterns
- Gas optimization verification

## Performance Considerations

### Gas Optimization
- **Efficient Data Structures**: Using maps for O(1) access
- **Minimal Storage**: Optimized data layout
- **Batch Operations**: Consider implementing batch push/pop for efficiency

### Scalability
- **Stack Limits**: Current limit of 1000 elements per stack
- **User Limits**: No artificial limits on stack count per user
- **System Limits**: Total stacks limited by blockchain capacity

### Monitoring
- **Stack Size Tracking**: Monitor for approaching limits
- **Permission Auditing**: Regular review of granted permissions
- **Usage Analytics**: Track popular operations for optimization

## Roadmap

### Planned Features
- **Batch Operations**: Multi-element push/pop
- **Stack Templates**: Predefined stack configurations
- **Event Logging**: Enhanced monitoring capabilities
- **Governance Features**: Community-driven parameter updates

### Potential Improvements
- **Dynamic Sizing**: Configurable stack size limits
- **Advanced Permissions**: Role-based access control
- **Integration APIs**: Standard interfaces for DeFi protocols
- **Optimization**: Gas usage improvements

## Contributing

We welcome contributions to OptiStack! Please follow these guidelines:

### Development Process
1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests
4. Ensure all tests pass
5. Submit a pull request

### Code Standards
- Follow Clarity best practices
- Include comprehensive documentation
- Add appropriate error handling
- Maintain backward compatibility

### Testing Requirements
- Unit tests for all new features
- Integration tests for complex scenarios
- Performance benchmarks for optimizations
- Security audits for permission changes