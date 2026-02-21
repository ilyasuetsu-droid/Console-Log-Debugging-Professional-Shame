;; title: temporary-log-permanence-paradox
;; version: 1.0.0
;; summary: Tracks lifespan of temporary console.log statements
;; description: Measures duration of temporary logs in production, average lifespan: 6 months

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-ALREADY-EXISTS (err u201))
(define-constant ERR-NOT-FOUND (err u202))
(define-constant ERR-INVALID-INPUT (err u203))
(define-constant ERR-STILL-ACTIVE (err u204))
(define-constant ERR-ALREADY-REMOVED (err u205))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Constants for time calculations (blocks)
(define-constant BLOCKS-PER-DAY u144)
(define-constant BLOCKS-PER-MONTH u4320)
(define-constant AVERAGE-LIFESPAN-BLOCKS u25920) ;; ~6 months

;; Data variables
(define-data-var total-logs-tracked uint u0)
(define-data-var total-logs-removed uint u0)
(define-data-var total-logs-still-active uint u0)
(define-data-var cumulative-lifespan uint u0)
(define-data-var longest-lived-log-id uint u0)
(define-data-var longest-lifespan uint u0)

;; Data maps
;; Track temporary log entries
(define-map temporary-logs
  { log-id: uint }
  {
    developer: principal,
    log-text: (string-ascii 200),
    file-path: (string-ascii 200),
    introduced-at: uint,
    removed-at: (optional uint),
    lifespan: uint,
    was-temporary: bool,
    excuse-text: (string-ascii 150)
  }
)

;; Track developer log statistics
(define-map developer-log-stats
  { developer: principal }
  {
    total-temp-logs: uint,
    logs-removed: uint,
    logs-still-active: uint,
    average-lifespan: uint,
    longest-lifespan: uint,
    credibility-score: uint
  }
)

;; Track excuses given for temporary logs
(define-map excuse-frequency
  { excuse: (string-ascii 150) }
  { count: uint }
)

;; Track monthly statistics
(define-map monthly-stats
  { month-id: uint }
  {
    logs-added: uint,
    logs-removed: uint,
    average-lifespan: uint
  }
)

;; Helper function to check if caller is contract owner
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Helper function to calculate current month
(define-private (get-current-month)
  (/ stacks-block-height BLOCKS-PER-MONTH)
)

;; Track a new temporary log
(define-public (track-temporary-log
  (log-id uint)
  (log-text (string-ascii 200))
  (file-path (string-ascii 200))
  (excuse (string-ascii 150)))
  (let
    (
      (current-time stacks-block-height)
      (current-month (get-current-month))
      (dev-stats (default-to
        { total-temp-logs: u0, logs-removed: u0, logs-still-active: u0, 
          average-lifespan: u0, longest-lifespan: u0, credibility-score: u100 }
        (map-get? developer-log-stats { developer: tx-sender })
      ))
      (excuse-count (default-to { count: u0 } (map-get? excuse-frequency { excuse: excuse })))
      (month-data (default-to 
        { logs-added: u0, logs-removed: u0, average-lifespan: u0 }
        (map-get? monthly-stats { month-id: current-month })
      ))
    )
    ;; Check if log ID already exists
    (asserts! (is-none (map-get? temporary-logs { log-id: log-id })) ERR-ALREADY-EXISTS)
    
    ;; Store log data
    (map-set temporary-logs
      { log-id: log-id }
      {
        developer: tx-sender,
        log-text: log-text,
        file-path: file-path,
        introduced-at: current-time,
        removed-at: none,
        lifespan: u0,
        was-temporary: true,
        excuse-text: excuse
      }
    )
    
    ;; Update developer stats
    (map-set developer-log-stats
      { developer: tx-sender }
      (merge dev-stats {
        total-temp-logs: (+ (get total-temp-logs dev-stats) u1),
        logs-still-active: (+ (get logs-still-active dev-stats) u1)
      })
    )
    
    ;; Update excuse frequency
    (map-set excuse-frequency
      { excuse: excuse }
      { count: (+ (get count excuse-count) u1) }
    )
    
    ;; Update monthly stats
    (map-set monthly-stats
      { month-id: current-month }
      (merge month-data { logs-added: (+ (get logs-added month-data) u1) })
    )
    
    ;; Update global counters
    (var-set total-logs-tracked (+ (var-get total-logs-tracked) u1))
    (var-set total-logs-still-active (+ (var-get total-logs-still-active) u1))
    
    (ok log-id)
  )
)

;; Record removal of a temporary log
(define-public (record-log-removal (log-id uint))
  (let
    (
      (log-data (unwrap! (map-get? temporary-logs { log-id: log-id }) ERR-NOT-FOUND))
      (current-time stacks-block-height)
      (current-month (get-current-month))
      (lifespan (- current-time (get introduced-at log-data)))
      (dev-stats (unwrap! (map-get? developer-log-stats { developer: (get developer log-data) }) ERR-NOT-FOUND))
      (month-data (default-to 
        { logs-added: u0, logs-removed: u0, average-lifespan: u0 }
        (map-get? monthly-stats { month-id: current-month })
      ))
    )
    ;; Only the log creator can mark it as removed
    (asserts! (is-eq tx-sender (get developer log-data)) ERR-NOT-AUTHORIZED)
    
    ;; Check if already removed
    (asserts! (is-none (get removed-at log-data)) ERR-ALREADY-REMOVED)
    
    ;; Update log data
    (map-set temporary-logs
      { log-id: log-id }
      (merge log-data {
        removed-at: (some current-time),
        lifespan: lifespan
      })
    )
    
    ;; Update developer stats
    (let
      (
        (new-logs-removed (+ (get logs-removed dev-stats) u1))
        (new-still-active (- (get logs-still-active dev-stats) u1))
        (total-lifespan (+ (* (get average-lifespan dev-stats) (get logs-removed dev-stats)) lifespan))
        (new-avg-lifespan (/ total-lifespan new-logs-removed))
        (new-longest (if (> lifespan (get longest-lifespan dev-stats)) lifespan (get longest-lifespan dev-stats)))
      )
      (map-set developer-log-stats
        { developer: (get developer log-data) }
        {
          total-temp-logs: (get total-temp-logs dev-stats),
          logs-removed: new-logs-removed,
          logs-still-active: new-still-active,
          average-lifespan: new-avg-lifespan,
          longest-lifespan: new-longest,
          credibility-score: (if (> lifespan BLOCKS-PER-MONTH)
            (- (get credibility-score dev-stats) u10)
            (get credibility-score dev-stats)
          )
        }
      )
    )
    
    ;; Update monthly stats
    (map-set monthly-stats
      { month-id: current-month }
      (merge month-data { logs-removed: (+ (get logs-removed month-data) u1) })
    )
    
    ;; Update global counters
    (var-set total-logs-removed (+ (var-get total-logs-removed) u1))
    (var-set total-logs-still-active (- (var-get total-logs-still-active) u1))
    (var-set cumulative-lifespan (+ (var-get cumulative-lifespan) lifespan))
    
    ;; Check if this is the longest-lived log
    (if (> lifespan (var-get longest-lifespan))
      (begin
        (var-set longest-lifespan lifespan)
        (var-set longest-lived-log-id log-id)
      )
      true
    )
    
    (ok lifespan)
  )
)

;; Read-only functions

;; Get log details
(define-read-only (get-log-details (log-id uint))
  (map-get? temporary-logs { log-id: log-id })
)

;; Get developer log statistics
(define-read-only (get-developer-log-stats (developer principal))
  (map-get? developer-log-stats { developer: developer })
)

;; Get excuse frequency
(define-read-only (get-excuse-frequency (excuse (string-ascii 150)))
  (map-get? excuse-frequency { excuse: excuse })
)

;; Get monthly statistics
(define-read-only (get-monthly-stats (month-id uint))
  (map-get? monthly-stats { month-id: month-id })
)

;; Get total tracked logs
(define-read-only (get-total-logs-tracked)
  (ok (var-get total-logs-tracked))
)

;; Get total removed logs
(define-read-only (get-total-logs-removed)
  (ok (var-get total-logs-removed))
)

;; Get total still active logs
(define-read-only (get-total-logs-still-active)
  (ok (var-get total-logs-still-active))
)

;; Calculate average lifespan across all logs
(define-read-only (get-average-lifespan)
  (let
    (
      (removed (var-get total-logs-removed))
      (cumulative (var-get cumulative-lifespan))
    )
    (if (is-eq removed u0)
      (ok u0)
      (ok (/ cumulative removed))
    )
  )
)

;; Get longest-lived log information
(define-read-only (get-longest-lived-log)
  (ok {
    log-id: (var-get longest-lived-log-id),
    lifespan: (var-get longest-lifespan)
  })
)

;; Check if a log is overdue for removal (>30 days)
(define-read-only (is-log-overdue (log-id uint))
  (let
    (
      (log-data (unwrap! (map-get? temporary-logs { log-id: log-id }) ERR-NOT-FOUND))
      (current-time stacks-block-height)
      (age (- current-time (get introduced-at log-data)))
    )
    (ok (> age BLOCKS-PER-MONTH))
  )
)

;; Calculate credibility score based on promises vs reality
(define-read-only (calculate-credibility-score (developer principal))
  (let
    (
      (stats (unwrap! (map-get? developer-log-stats { developer: developer }) ERR-NOT-FOUND))
      (avg-life (get average-lifespan stats))
    )
    (if (> avg-life AVERAGE-LIFESPAN-BLOCKS)
      (ok u0)
      (ok (- u100 (/ (* avg-life u100) AVERAGE-LIFESPAN-BLOCKS)))
    )
  )
)

