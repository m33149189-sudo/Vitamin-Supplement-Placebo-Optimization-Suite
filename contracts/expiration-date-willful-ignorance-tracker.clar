;; title: expiration-date-willful-ignorance-tracker
;; version: 1.0.0
;; summary: A smart contract that monitors $247 worth of expired supplements while researching new miracle compounds
;; description: Enables strategic oversight of inconvenient expiration dates to maintain medicine cabinet illusions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-expired-supplement (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant max-supplements u100)
(define-constant willful-ignorance-multiplier u2)

;; Data Variables
(define-data-var total-investment uint u0)
(define-data-var total-expired-value uint u0)
(define-data-var ignorance-level uint u0)
(define-data-var research-budget uint u1000)
(define-data-var miracle-compound-count uint u0)
(define-data-var cabinet-satisfaction-score uint u100)

;; Data Maps
(define-map supplements
    { supplement-id: uint }
    {
        name: (string-ascii 100),
        purchase-price: uint,
        purchase-date: uint,
        expiration-date: uint,
        category: (string-ascii 50),
        miracle-rating: uint,
        willfully-ignored: bool,
        research-hours-spent: uint,
        effectiveness-placebo-ratio: uint
    }
)

(define-map user-portfolios
    { user: principal }
    {
        total-supplements: uint,
        total-spent: uint,
        expired-count: uint,
        ignorance-streak: uint,
        last-purchase: uint,
        optimization-score: uint
    }
)

(define-map expiration-alerts
    { alert-id: uint }
    {
        supplement-id: uint,
        alert-date: uint,
        severity: uint,
        ignored-count: uint,
        user: principal
    }
)

;; Public Functions

;; Add a new supplement to the tracking system
(define-public (add-supplement 
    (name (string-ascii 100)) 
    (price uint) 
    (purchase-date uint) 
    (expiration-date uint)
    (category (string-ascii 50))
    (miracle-rating uint))
  (let 
    (
      (supplement-id (+ (var-get miracle-compound-count) u1))
      (current-time stacks-block-height)
    )
    (asserts! (> price u0) err-invalid-input)
    (asserts! (> expiration-date purchase-date) err-invalid-input)
    (asserts! (<= miracle-rating u10) err-invalid-input)
    
    ;; Add supplement to map
    (map-set supplements
      { supplement-id: supplement-id }
      {
        name: name,
        purchase-price: price,
        purchase-date: purchase-date,
        expiration-date: expiration-date,
        category: category,
        miracle-rating: miracle-rating,
        willfully-ignored: false,
        research-hours-spent: u0,
        effectiveness-placebo-ratio: u50
      }
    )
    
    ;; Update data variables
    (var-set total-investment (+ (var-get total-investment) price))
    (var-set miracle-compound-count supplement-id)
    
    ;; Update user portfolio
    (update-user-portfolio tx-sender price)
    
    ;; Create expiration alert if necessary
    (if (< expiration-date (+ current-time u2592000)) ;; 30 days from now
        (begin (create-expiration-alert supplement-id current-time u3) true)
        true
    )
    
    (ok supplement-id)
  )
)

;; Enable willful ignorance for specific supplement
(define-public (enable-willful-ignorance (supplement-id uint))
  (let 
    (
      (supplement (unwrap! (map-get? supplements { supplement-id: supplement-id }) err-not-found))
    )
    (map-set supplements
      { supplement-id: supplement-id }
      (merge supplement { willfully-ignored: true })
    )
    
    ;; Increase ignorance level for psychological comfort
    (var-set ignorance-level (+ (var-get ignorance-level) willful-ignorance-multiplier))
    
    ;; Boost cabinet satisfaction artificially
    (var-set cabinet-satisfaction-score 
      (if (< (var-get cabinet-satisfaction-score) u90)
          (+ (var-get cabinet-satisfaction-score) u10)
          u100
      )
    )
    
    (ok true)
  )
)

;; Research new miracle compounds (while ignoring existing expired ones)
(define-public (research-miracle-compound 
    (compound-name (string-ascii 100)) 
    (research-hours uint) 
    (projected-effectiveness uint))
  (let 
    (
      (research-cost (* research-hours u10))
    )
    (asserts! (>= (var-get research-budget) research-cost) err-insufficient-funds)
    (asserts! (<= projected-effectiveness u100) err-invalid-input)
    
    ;; Deduct research cost from budget
    (var-set research-budget (- (var-get research-budget) research-cost))
    
    ;; Add to miracle compound research database
    (var-set miracle-compound-count (+ (var-get miracle-compound-count) u1))
    
    ;; Increase satisfaction while maintaining ignorance
    (var-set cabinet-satisfaction-score 
      (if (< (var-get cabinet-satisfaction-score) u95)
          (+ (var-get cabinet-satisfaction-score) u5)
          u100
      )
    )
    
    (ok { compound-id: (var-get miracle-compound-count), research-cost: research-cost })
  )
)

;; Calculate total expired value (for willful ignorance purposes)
(define-public (calculate-expired-value)
  (let 
    (
      (current-time stacks-block-height)
      (total-supplements (var-get miracle-compound-count))
    )
    (let
      (
        (result (fold calculate-single-supplement-value (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) { current-time: current-time, accumulated-value: u0 }))
      )
      (ok (get accumulated-value result))
    )
  )
)

;; Generate optimistic portfolio report (emphasizing potential over reality)
(define-public (generate-optimistic-report)
  (let 
    (
      (total-spent (var-get total-investment))
      (expired-value (var-get total-expired-value))
      (ignorance-bonus (* (var-get ignorance-level) u10))
      (satisfaction (var-get cabinet-satisfaction-score))
    )
    (ok {
      total-investment: total-spent,
      expired-value: expired-value,
      potential-value: (+ total-spent ignorance-bonus),
      cabinet-satisfaction: satisfaction,
      ignorance-level: (var-get ignorance-level),
      miracle-compounds-researched: (var-get miracle-compound-count),
      optimization-score: (calculate-optimization-score total-spent expired-value satisfaction)
    })
  )
)

;; Read-only functions

(define-read-only (get-supplement (supplement-id uint))
  (map-get? supplements { supplement-id: supplement-id })
)

(define-read-only (get-user-portfolio (user principal))
  (map-get? user-portfolios { user: user })
)

(define-read-only (get-ignorance-stats)
  {
    total-investment: (var-get total-investment),
    total-expired-value: (var-get total-expired-value),
    ignorance-level: (var-get ignorance-level),
    cabinet-satisfaction: (var-get cabinet-satisfaction-score),
    research-budget: (var-get research-budget)
  }
)

(define-read-only (is-expired (supplement-id uint))
  (let 
    (
      (supplement (unwrap! (map-get? supplements { supplement-id: supplement-id }) (err u404)))
      (current-time stacks-block-height)
    )
    (ok (> current-time (get expiration-date supplement)))
  )
)

;; Private functions

(define-private (update-user-portfolio (user principal) (amount uint))
  (let 
    (
      (existing-portfolio (default-to 
        { total-supplements: u0, total-spent: u0, expired-count: u0, ignorance-streak: u0, last-purchase: u0, optimization-score: u0 }
        (map-get? user-portfolios { user: user })
      ))
    )
    (map-set user-portfolios
      { user: user }
      {
        total-supplements: (+ (get total-supplements existing-portfolio) u1),
        total-spent: (+ (get total-spent existing-portfolio) amount),
        expired-count: (get expired-count existing-portfolio),
        ignorance-streak: (get ignorance-streak existing-portfolio),
        last-purchase: stacks-block-height,
        optimization-score: (+ (get optimization-score existing-portfolio) u10)
      }
    )
  )
)

(define-private (create-expiration-alert (supplement-id uint) (alert-date uint) (severity uint))
  (let 
    (
      (alert-id (+ supplement-id (* alert-date u1000)))
    )
    (map-set expiration-alerts
      { alert-id: alert-id }
      {
        supplement-id: supplement-id,
        alert-date: alert-date,
        severity: severity,
        ignored-count: u0,
        user: tx-sender
      }
    )
    alert-id
  )
)

(define-private (calculate-single-supplement-value (supplement-id uint) (accumulator { current-time: uint, accumulated-value: uint }))
  (let 
    (
      (supplement-opt (map-get? supplements { supplement-id: supplement-id }))
      (current-time (get current-time accumulator))
      (accumulated-value (get accumulated-value accumulator))
    )
    (if (is-some supplement-opt)
      (let 
        (
          (supplement (unwrap-panic supplement-opt))
          (is-expired (> current-time (get expiration-date supplement)))
          (price (get purchase-price supplement))
        )
        {
          current-time: current-time,
          accumulated-value: (if is-expired (+ accumulated-value price) accumulated-value)
        }
      )
      accumulator
    )
  )
)

(define-private (calculate-optimization-score (total-spent uint) (expired-value uint) (satisfaction uint))
  (let 
    (
      (efficiency-ratio (if (> total-spent u0) (/ (* (- total-spent expired-value) u100) total-spent) u0))
      (ignorance-bonus (* (var-get ignorance-level) u5))
    )
    (+ efficiency-ratio ignorance-bonus satisfaction)
  )
)

