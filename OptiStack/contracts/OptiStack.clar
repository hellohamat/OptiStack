;; OptiStack - Optimized Stack Data Structure Smart Contract
;; A comprehensive stack implementation with advanced operations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-stack-empty (err u101))
(define-constant err-stack-full (err u102))
(define-constant err-invalid-index (err u103))
(define-constant err-stack-not-found (err u104))
(define-constant err-unauthorized (err u105))

;; Maximum stack size to prevent resource exhaustion
(define-constant max-stack-size u1000)

;; Data Variables
(define-data-var next-stack-id uint u1)
(define-data-var total-stacks uint u0)

;; Stack structure: contains elements list, size, and metadata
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

;; Stack access permissions
(define-map stack-permissions
  { stack-id: uint, user: principal }
  { can-read: bool, can-write: bool }
)

;; User stack count for optimization
(define-map user-stack-count
  { user: principal }
  { count: uint }
)

;; Read-only functions

;; Get stack information
(define-read-only (get-stack (stack-id uint))
  (map-get? stacks { stack-id: stack-id })
)

;; Get stack size
(define-read-only (get-stack-size (stack-id uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data (ok (get size stack-data))
    (err err-stack-not-found)
  )
)

;; Check if stack is empty
(define-read-only (is-empty (stack-id uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data (ok (is-eq (get size stack-data) u0))
    (err err-stack-not-found)
  )
)

;; Peek at top element without removing it
(define-read-only (peek (stack-id uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data 
      (if (> (get size stack-data) u0)
        (ok (unwrap-panic (element-at (get elements stack-data) (- (get size stack-data) u1))))
        (err err-stack-empty)
      )
    (err err-stack-not-found)
  )
)

;; Get element at specific index (0 = bottom, size-1 = top)
(define-read-only (get-element-at (stack-id uint) (index uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (if (< index (get size stack-data))
        (ok (unwrap-panic (element-at (get elements stack-data) index)))
        (err err-invalid-index)
      )
    (err err-stack-not-found)
  )
)

;; Search for element in stack (returns index or none)
(define-read-only (search (stack-id uint) (element uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (ok (index-of (get elements stack-data) element))
    (err err-stack-not-found)
  )
)

;; Helper function to extract elements up to a certain size using fold
(define-private (extract-elements (elements (list 1000 uint)) (size uint))
  (if (is-eq size u0)
    { result: (list), count: u0, target: u0 }
    (fold build-element-list elements { result: (list), count: u0, target: size })
  )
)

;; Helper function for fold operation to build element list
(define-private (build-element-list (element uint) (acc { result: (list 1000 uint), count: uint, target: uint }))
  (if (< (get count acc) (get target acc))
    {
      result: (unwrap-panic (as-max-len? (append (get result acc) element) u1000)),
      count: (+ (get count acc) u1),
      target: (get target acc)
    }
    acc
  )
)

;; Get all elements as list
(define-read-only (get-all-elements (stack-id uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (ok (get result (extract-elements (get elements stack-data) (get size stack-data))))
    (err err-stack-not-found)
  )
)

;; Check user permissions
(define-read-only (has-permission (stack-id uint) (user principal) (permission (string-ascii 5)))
  (let ((perms (map-get? stack-permissions { stack-id: stack-id, user: user })))
    (match perms
      perm-data
        (if (is-eq permission "read")
          (get can-read perm-data)
          (if (is-eq permission "write")
            (get can-write perm-data)
            false
          )
        )
      false
    )
  )
)

;; Get user stack count
(define-read-only (get-user-stack-count (user principal))
  (default-to u0 (get count (map-get? user-stack-count { user: user })))
)

;; Get total number of stacks
(define-read-only (get-total-stacks)
  (var-get total-stacks)
)

;; Helper function to check if user can write to stack
(define-private (can-write-stack (stack-id uint) (user principal))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (or 
        (is-eq (get owner stack-data) user)
        (has-permission stack-id user "write")
      )
    false
  )
)

;; Helper function to check if user can read from stack
(define-private (can-read-stack (stack-id uint) (user principal))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (or 
        (is-eq (get owner stack-data) user)
        (has-permission stack-id user "read")
        (has-permission stack-id user "write")
      )
    false
  )
)

;; Public functions

;; Create a new stack
(define-public (create-stack)
  (let (
    (stack-id (var-get next-stack-id))
    (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
  )
    (map-set stacks
      { stack-id: stack-id }
      {
        elements: (list),
        size: u0,
        owner: tx-sender,
        created-at: current-time,
        last-modified: current-time
      }
    )
    (map-set user-stack-count
      { user: tx-sender }
      { count: (+ (get-user-stack-count tx-sender) u1) }
    )
    (var-set next-stack-id (+ stack-id u1))
    (var-set total-stacks (+ (var-get total-stacks) u1))
    (ok stack-id)
  )
)

;; Push element onto stack
(define-public (push (stack-id uint) (element uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (if (can-write-stack stack-id tx-sender)
        (if (< (get size stack-data) max-stack-size)
          (let (
            (new-elements (unwrap-panic (as-max-len? (append (get elements stack-data) element) u1000)))
            (new-size (+ (get size stack-data) u1))
            (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
          )
            (map-set stacks
              { stack-id: stack-id }
              (merge stack-data {
                elements: new-elements,
                size: new-size,
                last-modified: current-time
              })
            )
            (ok new-size)
          )
          (err err-stack-full)
        )
        (err err-unauthorized)
      )
    (err err-stack-not-found)
  )
)

;; Pop element from stack
(define-public (pop (stack-id uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (if (can-write-stack stack-id tx-sender)
        (if (> (get size stack-data) u0)
          (let (
            (top-element (unwrap-panic (element-at (get elements stack-data) (- (get size stack-data) u1))))
            (new-elements (get result (extract-elements (get elements stack-data) (- (get size stack-data) u1))))
            (new-size (- (get size stack-data) u1))
            (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
          )
            (map-set stacks
              { stack-id: stack-id }
              (merge stack-data {
                elements: new-elements,
                size: new-size,
                last-modified: current-time
              })
            )
            (ok top-element)
          )
          (err err-stack-empty)
        )
        (err err-unauthorized)
      )
    (err err-stack-not-found)
  )
)

;; Clear all elements from stack
(define-public (clear (stack-id uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (if (can-write-stack stack-id tx-sender)
        (let (
          (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
        )
          (map-set stacks
            { stack-id: stack-id }
            (merge stack-data {
              elements: (list),
              size: u0,
              last-modified: current-time
            })
          )
          (ok true)
        )
        (err err-unauthorized)
      )
    (err err-stack-not-found)
  )
)

;; Grant permissions to another user
(define-public (grant-permission (stack-id uint) (user principal) (can-read bool) (can-write bool))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (if (is-eq (get owner stack-data) tx-sender)
        (begin
          (map-set stack-permissions
            { stack-id: stack-id, user: user }
            { can-read: can-read, can-write: can-write }
          )
          (ok true)
        )
        (err err-unauthorized)
      )
    (err err-stack-not-found)
  )
)

;; Revoke permissions from user
(define-public (revoke-permission (stack-id uint) (user principal))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (if (is-eq (get owner stack-data) tx-sender)
        (begin
          (map-delete stack-permissions { stack-id: stack-id, user: user })
          (ok true)
        )
        (err err-unauthorized)
      )
    (err err-stack-not-found)
  )
)

;; Transfer stack ownership
(define-public (transfer-ownership (stack-id uint) (new-owner principal))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (if (is-eq (get owner stack-data) tx-sender)
        (let (
          (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
        )
          (map-set stacks
            { stack-id: stack-id }
            (merge stack-data {
              owner: new-owner,
              last-modified: current-time
            })
          )
          ;; Update user stack counts
          (map-set user-stack-count
            { user: tx-sender }
            { count: (- (get-user-stack-count tx-sender) u1) }
          )
          (map-set user-stack-count
            { user: new-owner }
            { count: (+ (get-user-stack-count new-owner) u1) }
          )
          (ok true)
        )
        (err err-unauthorized)
      )
    (err err-stack-not-found)
  )
)

;; Delete stack (only owner)
(define-public (delete-stack (stack-id uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack-data
      (if (is-eq (get owner stack-data) tx-sender)
        (begin
          (map-delete stacks { stack-id: stack-id })
          (map-set user-stack-count
            { user: tx-sender }
            { count: (- (get-user-stack-count tx-sender) u1) }
          )
          (var-set total-stacks (- (var-get total-stacks) u1))
          (ok true)
        )
        (err err-unauthorized)
      )
    (err err-stack-not-found)
  )
)