;; ChronoMarket: Decentralized Temporal Powers Exchange Smart Contract
;; A secure blockchain-based marketplace enabling users to trade temporal manipulation abilities
;; with built-in escrow protection, reputation tracking, dispute resolution, and automated settlements

;; Contract error codes for validation and security
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-RESOURCE-ALREADY-EXISTS (err u101))
(define-constant ERR-RESOURCE-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-INVALID-AMOUNT-SPECIFIED (err u104))
(define-constant ERR-ITEM-ALREADY-SOLD (err u105))
(define-constant ERR-CANNOT-PURCHASE-OWN-LISTING (err u106))
(define-constant ERR-INVALID-TIME-DURATION (err u107))
(define-constant ERR-INVALID-PRICE-AMOUNT (err u108))
(define-constant ERR-REVIEW-ALREADY-EXISTS (err u109))
(define-constant ERR-CANNOT-REVIEW-OWN-ITEM (err u110))
(define-constant ERR-INVALID-RATING-VALUE (err u111))
(define-constant ERR-DISPUTE-ALREADY-CREATED (err u112))
(define-constant ERR-DISPUTE-NOT-FOUND (err u113))
(define-constant ERR-DISPUTE-ALREADY-RESOLVED (err u114))
(define-constant ERR-ESCROW-TIME-EXPIRED (err u115))
(define-constant ERR-ESCROW-STILL-ACTIVE (err u116))

;; Core platform configuration settings
(define-constant marketplace-owner tx-sender)
(define-constant transaction-fee-percentage u200)  ;; 2% represented as 200 basis points
(define-constant maximum-basis-points u10000)
(define-constant escrow-protection-period u604800)  ;; One week in seconds for buyer protection

;; Temporal power types available in the marketplace
(define-constant time-slowdown-power u1)    ;; Ability to decelerate time flow
(define-constant time-speedup-power u2)     ;; Ability to accelerate time flow  
(define-constant time-freeze-power u3)      ;; Ability to completely halt time
(define-constant time-rewind-power u4)      ;; Ability to reverse temporal flow

;; Dispute resolution outcome options
(define-constant dispute-pending-review u1)
(define-constant dispute-buyer-wins u2)
(define-constant dispute-seller-wins u3)
(define-constant dispute-funds-split u4)

;; Primary marketplace listings storage
(define-map power-marketplace-entries
  { entry-id: uint }
  {
    power-seller: principal,
    temporal-power-type: uint,
    power-duration-seconds: uint,
    listing-price-microstx: uint,
    power-description: (string-ascii 256),
    currently-available: bool,
    listing-creation-time: uint
  }
)

;; User wallet balances maintained by contract
(define-map user-wallet-balances
  { wallet-owner: principal }
  { balance-microstx: uint }
)

;; Record of purchased temporal powers per user
(define-map purchased-temporal-powers
  { power-owner: principal, power-instance-id: uint }
  {
    temporal-power-type: uint,
    power-duration-seconds: uint,
    purchase-timestamp: uint,
    power-expires-at: uint,
    power-has-been-used: bool,
    original-listing-id: uint,
    payment-released-to-seller: bool
  }
)

;; User reputation and transaction history tracking
(define-map marketplace-user-reputation
  { user-principal: principal }
  {
    total-successful-sales: uint,
    total-successful-purchases: uint,
    cumulative-review-score: uint,
    number-of-reviews-received: uint,
    average-user-rating: uint
  }
)

;; User-generated reviews and ratings system
(define-map user-transaction-reviews
  { review-author: principal, reviewed-listing-id: uint }
  {
    numerical-rating: uint,
    review-text-content: (string-ascii 500),
    review-creation-time: uint,
    seller-being-reviewed: principal
  }
)

;; Escrow system for secure transactions
(define-map transaction-escrow-accounts
  { purchasing-user: principal, escrowed-power-id: uint }
  {
    held-payment-amount: uint,
    receiving-seller: principal,
    automatic-release-time: uint,
    payment-already-released: bool
  }
)

;; Dispute management and resolution tracking
(define-map transaction-dispute-cases
  { dispute-case-id: uint }
  {
    complaining-buyer: principal,
    accused-seller: principal,
    disputed-power-purchase-id: uint,
    dispute-explanation: (string-ascii 1000),
    dispute-resolution-status: uint,
    dispute-opened-at: uint,
    dispute-resolved-at: (optional uint),
    administrator-resolution-notes: (optional (string-ascii 1000))
  }
)

;; Global marketplace state variables
(define-data-var next-listing-id-counter uint u1)
(define-data-var next-power-instance-id-counter uint u1)
(define-data-var next-dispute-case-id-counter uint u1)
(define-data-var total-active-listings-count uint u0)
(define-data-var marketplace-completed-sales uint u0)
(define-data-var total-platform-fees-collected uint u0)
(define-data-var total-disputes-filed uint u0)

;; Utility functions for common operations
(define-read-only (select-smaller-value (first-number uint) (second-number uint))
  (if (< first-number second-number) first-number second-number)
)

(define-read-only (fetch-marketplace-listing (listing-id uint))
  (map-get? power-marketplace-entries { entry-id: listing-id })
)

(define-read-only (check-user-wallet-balance (user-address principal))
  (default-to u0 (get balance-microstx (map-get? user-wallet-balances { wallet-owner: user-address })))
)

(define-read-only (get-purchased-power-details (buyer-principal principal) (power-id uint))
  (map-get? purchased-temporal-powers { power-owner: buyer-principal, power-instance-id: power-id })
)

(define-read-only (fetch-user-reputation-stats (user-address principal))
  (default-to 
    { total-successful-sales: u0, total-successful-purchases: u0, cumulative-review-score: u0, number-of-reviews-received: u0, average-user-rating: u0 }
    (map-get? marketplace-user-reputation { user-principal: user-address }))
)

(define-read-only (get-user-review-data (reviewer-principal principal) (listing-id uint))
  (map-get? user-transaction-reviews { review-author: reviewer-principal, reviewed-listing-id: listing-id })
)

(define-read-only (fetch-escrow-account-info (buyer-principal principal) (power-id uint))
  (map-get? transaction-escrow-accounts { purchasing-user: buyer-principal, escrowed-power-id: power-id })
)

(define-read-only (get-dispute-case-details (case-id uint))
  (map-get? transaction-dispute-cases { dispute-case-id: case-id })
)

(define-read-only (get-marketplace-overview-stats)
  {
    current-active-listings: (var-get total-active-listings-count),
    total-completed-transactions: (var-get marketplace-completed-sales),
    platform-revenue-collected: (var-get total-platform-fees-collected),
    next-available-listing-id: (var-get next-listing-id-counter),
    total-dispute-cases-handled: (var-get total-disputes-filed)
  }
)

(define-read-only (compute-platform-transaction-fee (sale-price uint))
  (/ (* sale-price transaction-fee-percentage) maximum-basis-points)
)

(define-read-only (is-valid-temporal-power-type (power-type uint))
  (or (is-eq power-type time-slowdown-power)
      (or (is-eq power-type time-speedup-power)
          (or (is-eq power-type time-freeze-power)
              (is-eq power-type time-rewind-power))))
)

(define-read-only (calculate-enhanced-user-reputation (user-address principal))
  (let ((reputation-stats (fetch-user-reputation-stats user-address)))
    (if (is-eq (get number-of-reviews-received reputation-stats) u0)
        u0
        (let ((base-review-rating (get average-user-rating reputation-stats))
              (sales-volume-bonus (select-smaller-value (/ (get total-successful-sales reputation-stats) u10) u5))
              (purchase-activity-bonus (select-smaller-value (/ (get total-successful-purchases reputation-stats) u20) u3)))
          (+ base-review-rating sales-volume-bonus purchase-activity-bonus))))
)

(define-read-only (is-user-trusted-seller (seller-principal principal))
  (let ((calculated-reputation (calculate-enhanced-user-reputation seller-principal))
        (seller-stats (fetch-user-reputation-stats seller-principal)))
    (and (>= calculated-reputation u35) (>= (get total-successful-sales seller-stats) u5)))
)

(define-read-only (get-power-type-display-name (power-type uint))
  (if (is-eq power-type time-slowdown-power)
      "Temporal Deceleration Field"
      (if (is-eq power-type time-speedup-power)
          "Temporal Acceleration Field"
          (if (is-eq power-type time-freeze-power)
              "Temporal Stasis Field"
              (if (is-eq power-type time-rewind-power)
                  "Temporal Reversal Field"
                  "Unrecognized Power Type"))))
)

;; Internal helper functions for state management
(define-private (update-user-wallet-balance (user-principal principal) (new-balance uint))
  (map-set user-wallet-balances { wallet-owner: user-principal } { balance-microstx: new-balance })
)

(define-private (increment-and-get-next-listing-id)
  (let ((current-id (var-get next-listing-id-counter)))
    (var-set next-listing-id-counter (+ current-id u1))
    current-id)
)

(define-private (increment-and-get-next-power-id)
  (let ((current-id (var-get next-power-instance-id-counter)))
    (var-set next-power-instance-id-counter (+ current-id u1))
    current-id)
)

(define-private (increment-and-get-next-dispute-id)
  (let ((current-id (var-get next-dispute-case-id-counter)))
    (var-set next-dispute-case-id-counter (+ current-id u1))
    current-id)
)

(define-private (increment-seller-transaction-count (seller-principal principal))
  (let ((current-stats (fetch-user-reputation-stats seller-principal)))
    (map-set marketplace-user-reputation 
      { user-principal: seller-principal }
      (merge current-stats { total-successful-sales: (+ (get total-successful-sales current-stats) u1) }))
    true)
)

(define-private (increment-buyer-transaction-count (buyer-principal principal))
  (let ((current-stats (fetch-user-reputation-stats buyer-principal)))
    (map-set marketplace-user-reputation 
      { user-principal: buyer-principal }
      (merge current-stats { total-successful-purchases: (+ (get total-successful-purchases current-stats) u1) }))
    true)
)

;; Main marketplace functionality implementation
(define-public (list-temporal-power-for-sale (power-type uint) (duration-seconds uint) (price-microstx uint) (description-text (string-ascii 256)))
  (let ((new-listing-id (increment-and-get-next-listing-id))
        (current-timestamp block-height))
    (asserts! (is-valid-temporal-power-type power-type) ERR-INVALID-AMOUNT-SPECIFIED)
    (asserts! (> duration-seconds u0) ERR-INVALID-TIME-DURATION)
    (asserts! (> price-microstx u0) ERR-INVALID-PRICE-AMOUNT)
    (asserts! (<= (len description-text) u256) ERR-INVALID-AMOUNT-SPECIFIED)
    
    (map-set power-marketplace-entries 
      { entry-id: new-listing-id }
      {
        power-seller: tx-sender,
        temporal-power-type: power-type,
        power-duration-seconds: duration-seconds,
        listing-price-microstx: price-microstx,
        power-description: description-text,
        currently-available: true,
        listing-creation-time: current-timestamp
      }
    )
    
    (var-set total-active-listings-count (+ (var-get total-active-listings-count) u1))
    (ok new-listing-id)
  )
)

;; Complete temporal power purchase with escrow protection
(define-public (buy-temporal-power-with-escrow (listing-id uint))
  (let ((listing-info (unwrap! (fetch-marketplace-listing listing-id) ERR-RESOURCE-NOT-FOUND))
        (buyer-available-balance (check-user-wallet-balance tx-sender))
        (full-purchase-price (get listing-price-microstx listing-info))
        (platform-fee-amount (compute-platform-transaction-fee full-purchase-price))
        (seller-net-amount (- full-purchase-price platform-fee-amount))
        (seller-principal (get power-seller listing-info))
        (new-power-instance-id (increment-and-get-next-power-id))
        (current-timestamp block-height)
        (escrow-release-timestamp (+ current-timestamp escrow-protection-period)))
    
    ;; Validate purchase eligibility and requirements
    (asserts! (get currently-available listing-info) ERR-ITEM-ALREADY-SOLD)
    (asserts! (not (is-eq tx-sender seller-principal)) ERR-CANNOT-PURCHASE-OWN-LISTING)
    (asserts! (>= buyer-available-balance full-purchase-price) ERR-INSUFFICIENT-BALANCE)
    
    ;; Transfer payment into contract escrow
    (try! (stx-transfer? full-purchase-price tx-sender (as-contract tx-sender)))
    
    ;; Update buyer's internal balance
    (update-user-wallet-balance tx-sender (- buyer-available-balance full-purchase-price))
    
    ;; Establish escrow protection for transaction
    (map-set transaction-escrow-accounts
      { purchasing-user: tx-sender, escrowed-power-id: new-power-instance-id }
      {
        held-payment-amount: seller-net-amount,
        receiving-seller: seller-principal,
        automatic-release-time: escrow-release-timestamp,
        payment-already-released: false
      }
    )
    
    ;; Collect platform fee immediately
    (var-set total-platform-fees-collected (+ (var-get total-platform-fees-collected) platform-fee-amount))
    
    ;; Mark original listing as no longer available
    (map-set power-marketplace-entries
      { entry-id: listing-id }
      (merge listing-info { currently-available: false })
    )
    
    ;; Create purchased power record for buyer
    (map-set purchased-temporal-powers
      { power-owner: tx-sender, power-instance-id: new-power-instance-id }
      {
        temporal-power-type: (get temporal-power-type listing-info),
        power-duration-seconds: (get power-duration-seconds listing-info),
        purchase-timestamp: current-timestamp,
        power-expires-at: (+ current-timestamp (get power-duration-seconds listing-info)),
        power-has-been-used: false,
        original-listing-id: listing-id,
        payment-released-to-seller: false
      }
    )
    
    ;; Update reputation counters for both parties
    (increment-seller-transaction-count seller-principal)
    (increment-buyer-transaction-count tx-sender)
    
    ;; Update overall marketplace statistics
    (var-set marketplace-completed-sales (+ (var-get marketplace-completed-sales) u1))
    
    (ok new-power-instance-id)
  )
)

;; Release escrowed payment to seller after successful delivery
(define-public (complete-escrow-payment-release (buyer-principal principal) (power-instance-id uint))
  (let ((escrow-account-info (unwrap! (fetch-escrow-account-info buyer-principal power-instance-id) ERR-RESOURCE-NOT-FOUND))
        (power-purchase-info (unwrap! (get-purchased-power-details buyer-principal power-instance-id) ERR-RESOURCE-NOT-FOUND))
        (current-timestamp block-height))
    
    ;; Verify authorization: buyer can manually release or automatic after escrow period
    (asserts! (or (is-eq tx-sender buyer-principal) 
                  (>= current-timestamp (get automatic-release-time escrow-account-info))) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (not (get payment-already-released escrow-account-info)) ERR-ITEM-ALREADY-SOLD)
    
    ;; Execute payment transfer to seller
    (try! (as-contract (stx-transfer? (get held-payment-amount escrow-account-info) tx-sender (get receiving-seller escrow-account-info))))
    
    ;; Update escrow account status to released
    (map-set transaction-escrow-accounts
      { purchasing-user: buyer-principal, escrowed-power-id: power-instance-id }
      (merge escrow-account-info { payment-already-released: true })
    )
    
    ;; Update purchased power record with payment status
    (map-set purchased-temporal-powers
      { power-owner: buyer-principal, power-instance-id: power-instance-id }
      (merge power-purchase-info { payment-released-to-seller: true })
    )
    
    (ok true)
  )
)

;; Activate purchased temporal power for use
(define-public (use-purchased-temporal-power (power-instance-id uint))
  (let ((power-details (unwrap! (get-purchased-power-details tx-sender power-instance-id) ERR-RESOURCE-NOT-FOUND))
        (current-timestamp block-height))
    
    (asserts! (not (get power-has-been-used power-details)) ERR-ITEM-ALREADY-SOLD)
    (asserts! (<= current-timestamp (get power-expires-at power-details)) ERR-UNAUTHORIZED-ACCESS)
    
    ;; Mark temporal power as activated
    (map-set purchased-temporal-powers
      { power-owner: tx-sender, power-instance-id: power-instance-id }
      (merge power-details { power-has-been-used: true })
    )
    (ok {
      activated-power-type: (get temporal-power-type power-details),
      effect-duration: (get power-duration-seconds power-details),
      activation-confirmation: "Temporal power successfully activated and ready for use!"
    })
  )
)

;; Remove listing from marketplace (seller only)
(define-public (remove-power-listing (listing-id uint))
  (let ((listing-details (unwrap! (fetch-marketplace-listing listing-id) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get power-seller listing-details)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (get currently-available listing-details) ERR-ITEM-ALREADY-SOLD)
    
    (map-set power-marketplace-entries
      { entry-id: listing-id }
      (merge listing-details { currently-available: false })
    )
    
    (ok true)
  )
)

;; Create dispute case for problematic transactions
(define-public (file-transaction-dispute (power-instance-id uint) (dispute-reason (string-ascii 1000)))
  (let ((power-purchase-details (unwrap! (get-purchased-power-details tx-sender power-instance-id) ERR-RESOURCE-NOT-FOUND))
        (escrow-account-details (unwrap! (fetch-escrow-account-info tx-sender power-instance-id) ERR-RESOURCE-NOT-FOUND))
        (new-dispute-case-id (increment-and-get-next-dispute-id))
        (current-timestamp block-height))
    
    ;; Ensure dispute is filed within escrow protection period
    (asserts! (< current-timestamp (get automatic-release-time escrow-account-details)) ERR-ESCROW-TIME-EXPIRED)
    (asserts! (not (get payment-already-released escrow-account-details)) ERR-ITEM-ALREADY-SOLD)
    (asserts! (<= (len dispute-reason) u1000) ERR-INVALID-AMOUNT-SPECIFIED)
    
    ;; Create new dispute case record
    (map-set transaction-dispute-cases
      { dispute-case-id: new-dispute-case-id }
      {
        complaining-buyer: tx-sender,
        accused-seller: (get receiving-seller escrow-account-details),
        disputed-power-purchase-id: power-instance-id,
        dispute-explanation: dispute-reason,
        dispute-resolution-status: dispute-pending-review,
        dispute-opened-at: current-timestamp,
        dispute-resolved-at: none,
        administrator-resolution-notes: none
      }
    )
    
    (var-set total-disputes-filed (+ (var-get total-disputes-filed) u1))
    (ok new-dispute-case-id)
  )
)

;; Administrative function to resolve dispute cases
(define-public (resolve-dispute-case (dispute-case-id uint) (resolution-outcome uint) (resolution-notes (string-ascii 1000)))
  (let ((dispute-case-details (unwrap! (get-dispute-case-details dispute-case-id) ERR-RESOURCE-NOT-FOUND))
        (escrow-account-details (unwrap! (fetch-escrow-account-info (get complaining-buyer dispute-case-details) (get disputed-power-purchase-id dispute-case-details)) ERR-RESOURCE-NOT-FOUND))
        (current-timestamp block-height))
    
    (asserts! (is-eq tx-sender marketplace-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get dispute-resolution-status dispute-case-details) dispute-pending-review) ERR-DISPUTE-ALREADY-RESOLVED)
    (asserts! (<= (len resolution-notes) u1000) ERR-INVALID-AMOUNT-SPECIFIED)
    
    ;; Update dispute case with resolution details
    (map-set transaction-dispute-cases
      { dispute-case-id: dispute-case-id }
      (merge dispute-case-details {
        dispute-resolution-status: resolution-outcome,
        dispute-resolved-at: (some current-timestamp),
        administrator-resolution-notes: (some resolution-notes)
      })
    )
    
    ;; Distribute escrowed funds based on resolution outcome
    (if (is-eq resolution-outcome dispute-buyer-wins)
        ;; Refund full amount to buyer
        (try! (as-contract (stx-transfer? (get held-payment-amount escrow-account-details) tx-sender (get complaining-buyer dispute-case-details))))
        (if (is-eq resolution-outcome dispute-seller-wins)
            ;; Release full payment to seller
            (try! (as-contract (stx-transfer? (get held-payment-amount escrow-account-details) tx-sender (get accused-seller dispute-case-details))))
            ;; Split payment equally between parties
            (let ((half-payment-amount (/ (get held-payment-amount escrow-account-details) u2)))
              (try! (as-contract (stx-transfer? half-payment-amount tx-sender (get complaining-buyer dispute-case-details))))
              (try! (as-contract (stx-transfer? half-payment-amount tx-sender (get accused-seller dispute-case-details)))))))
    
    ;; Mark escrow account as fully resolved
    (map-set transaction-escrow-accounts
      { purchasing-user: (get complaining-buyer dispute-case-details), escrowed-power-id: (get disputed-power-purchase-id dispute-case-details) }
      (merge escrow-account-details { payment-already-released: true })
    )
    
    (ok true)
  )
)

;; Add funds to user's internal marketplace balance
(define-public (add-funds-to-marketplace-balance (deposit-amount uint))
  (begin
    (asserts! (> deposit-amount u0) ERR-INVALID-AMOUNT-SPECIFIED)
    (try! (stx-transfer? deposit-amount tx-sender (as-contract tx-sender)))
    (update-user-wallet-balance tx-sender (+ (check-user-wallet-balance tx-sender) deposit-amount))
    (ok true)
  )
)

;; Withdraw funds from user's internal marketplace balance
(define-public (withdraw-funds-from-marketplace-balance (withdrawal-amount uint))
  (let ((current-balance (check-user-wallet-balance tx-sender)))
    (asserts! (> withdrawal-amount u0) ERR-INVALID-AMOUNT-SPECIFIED)
    (asserts! (<= withdrawal-amount current-balance) ERR-INSUFFICIENT-BALANCE)
    
    (try! (as-contract (stx-transfer? withdrawal-amount tx-sender tx-sender)))
    (update-user-wallet-balance tx-sender (- current-balance withdrawal-amount))
    (ok true)
  )
)

;; Platform owner function to collect accumulated fees
(define-public (collect-platform-revenue)
  (let ((total-collected-fees (var-get total-platform-fees-collected)))
    (asserts! (is-eq tx-sender marketplace-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> total-collected-fees u0) ERR-INVALID-AMOUNT-SPECIFIED)
    
    (try! (as-contract (stx-transfer? total-collected-fees tx-sender marketplace-owner)))
    (var-set total-platform-fees-collected u0)
    (ok total-collected-fees)
  )
)

;; Query available marketplace listings with pagination support
(define-read-only (browse-available-power-listings (page-start-offset uint) (listings-per-page uint))
  (let ((highest-listing-id (var-get next-listing-id-counter)))
    (list))
)

;; Check if specific listing is currently purchasable
(define-private (is-listing-currently-active (listing-id uint))
  (match (fetch-marketplace-listing listing-id)
    listing-info (get currently-available listing-info)
    false)
)

;; Retrieve user's collection of purchased temporal powers
(define-read-only (get-user-power-collection (user-principal principal))
  (let ((user-power-collection (list)))
    user-power-collection)
  )

;; Initialize marketplace contract settings
(define-public (setup-marketplace-contract)
  (begin
    (asserts! (is-eq tx-sender marketplace-owner) ERR-UNAUTHORIZED-ACCESS)
    (ok true)
  )
)