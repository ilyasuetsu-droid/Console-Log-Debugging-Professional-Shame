;; title: debugger-statement-commit-frequency
;; version: 1.0.0
;; summary: Tracks debugging statement commits and proper tool adoption promises
;; description: Monitors frequency of console.log commits while tracking developer promises to use proper debugging tools

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-EXISTS (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-OVERFLOW (err u104))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables
(define-data-var total-debug-commits uint u0)
(define-data-var total-promises-made uint u0)
(define-data-var total-promises-broken uint u0)
(define-data-var average-commits-per-dev uint u0)
(define-data-var registered-developers uint u0)

;; Data maps
;; Track individual debug commits
(define-map debug-commits
  { commit-id: uint }
  {
    developer: principal,
    statement-type: (string-ascii 50),
    timestamp: uint,
    file-path: (string-ascii 200),
    commit-hash: (string-ascii 40)
  }
)

;; Track developer statistics
(define-map developer-stats
  { developer: principal }
  {
    total-commits: uint,
    promises-made: uint,
    promises-kept: uint,
    last-commit-time: uint,
    shame-score: uint
  }
)

;; Track promises to use proper debugging tools
(define-map debugging-promises
  { promise-id: uint }
  {
    developer: principal,
    promise-text: (string-ascii 200),
    made-at: uint,
    fulfilled: bool,
    broken-count: uint
  }
)

;; Track statement types frequency
(define-map statement-types
  { statement: (string-ascii 50) }
  { count: uint }
)

;; Helper function to check if caller is contract owner
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Record a new debug commit
(define-public (record-debug-commit 
  (commit-id uint)
  (statement-type (string-ascii 50))
  (file-path (string-ascii 200))
  (commit-hash (string-ascii 40)))
  (let
    (
      (current-time stacks-block-height)
      (dev-stats (default-to 
        { total-commits: u0, promises-made: u0, promises-kept: u0, last-commit-time: u0, shame-score: u0 }
        (map-get? developer-stats { developer: tx-sender })
      ))
      (statement-count (default-to { count: u0 } (map-get? statement-types { statement: statement-type })))
    )
    ;; Check if commit already exists
    (asserts! (is-none (map-get? debug-commits { commit-id: commit-id })) ERR-ALREADY-EXISTS)
    
    ;; Store commit data
    (map-set debug-commits
      { commit-id: commit-id }
      {
        developer: tx-sender,
        statement-type: statement-type,
        timestamp: current-time,
        file-path: file-path,
        commit-hash: commit-hash
      }
    )
    
    ;; Update developer stats
    (map-set developer-stats
      { developer: tx-sender }
      {
        total-commits: (+ (get total-commits dev-stats) u1),
        promises-made: (get promises-made dev-stats),
        promises-kept: (get promises-kept dev-stats),
        last-commit-time: current-time,
        shame-score: (+ (get shame-score dev-stats) u10)
      }
    )
    
    ;; Update statement type frequency
    (map-set statement-types
      { statement: statement-type }
      { count: (+ (get count statement-count) u1) }
    )
    
    ;; Update global counters
    (var-set total-debug-commits (+ (var-get total-debug-commits) u1))
    
    ;; Register developer if first time
    (if (is-eq (get total-commits dev-stats) u0)
      (var-set registered-developers (+ (var-get registered-developers) u1))
      true
    )
    
    (ok commit-id)
  )
)

;; Make a promise to use proper debugging tools
(define-public (make-debugging-promise
  (promise-id uint)
  (promise-text (string-ascii 200)))
  (let
    (
      (current-time stacks-block-height)
      (dev-stats (default-to 
        { total-commits: u0, promises-made: u0, promises-kept: u0, last-commit-time: u0, shame-score: u0 }
        (map-get? developer-stats { developer: tx-sender })
      ))
    )
    ;; Check if promise already exists
    (asserts! (is-none (map-get? debugging-promises { promise-id: promise-id })) ERR-ALREADY-EXISTS)
    
    ;; Store promise
    (map-set debugging-promises
      { promise-id: promise-id }
      {
        developer: tx-sender,
        promise-text: promise-text,
        made-at: current-time,
        fulfilled: false,
        broken-count: u0
      }
    )
    
    ;; Update developer stats
    (map-set developer-stats
      { developer: tx-sender }
      (merge dev-stats { promises-made: (+ (get promises-made dev-stats) u1) })
    )
    
    ;; Update global counter
    (var-set total-promises-made (+ (var-get total-promises-made) u1))
    
    (ok promise-id)
  )
)

;; Mark a promise as broken (called when developer commits another console.log)
(define-public (break-promise (promise-id uint))
  (let
    (
      (promise-data (unwrap! (map-get? debugging-promises { promise-id: promise-id }) ERR-NOT-FOUND))
      (dev-stats (unwrap! (map-get? developer-stats { developer: (get developer promise-data) }) ERR-NOT-FOUND))
    )
    ;; Only the promise maker can break their own promise
    (asserts! (is-eq tx-sender (get developer promise-data)) ERR-NOT-AUTHORIZED)
    
    ;; Update promise
    (map-set debugging-promises
      { promise-id: promise-id }
      (merge promise-data { 
        fulfilled: false,
        broken-count: (+ (get broken-count promise-data) u1)
      })
    )
    
    ;; Update global counter
    (var-set total-promises-broken (+ (var-get total-promises-broken) u1))
    
    ;; Increase shame score
    (map-set developer-stats
      { developer: tx-sender }
      (merge dev-stats { shame-score: (+ (get shame-score dev-stats) u25) })
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Get commit details
(define-read-only (get-commit-details (commit-id uint))
  (map-get? debug-commits { commit-id: commit-id })
)

;; Get developer statistics
(define-read-only (get-developer-stats (developer principal))
  (map-get? developer-stats { developer: developer })
)

;; Get promise details
(define-read-only (get-promise-details (promise-id uint))
  (map-get? debugging-promises { promise-id: promise-id })
)

;; Get statement type frequency
(define-read-only (get-statement-frequency (statement (string-ascii 50)))
  (map-get? statement-types { statement: statement })
)

;; Get total debug commits
(define-read-only (get-total-debug-commits)
  (ok (var-get total-debug-commits))
)

;; Get total promises made
(define-read-only (get-total-promises-made)
  (ok (var-get total-promises-made))
)

;; Get total promises broken
(define-read-only (get-total-promises-broken)
  (ok (var-get total-promises-broken))
)

;; Get registered developers count
(define-read-only (get-registered-developers)
  (ok (var-get registered-developers))
)

;; Calculate shame ratio for a developer
(define-read-only (calculate-shame-ratio (developer principal))
  (let
    (
      (stats (unwrap! (map-get? developer-stats { developer: developer }) ERR-NOT-FOUND))
      (commits (get total-commits stats))
      (promises (get promises-made stats))
    )
    (if (is-eq promises u0)
      (ok u100)
      (ok (/ (* commits u100) promises))
    )
  )
)

