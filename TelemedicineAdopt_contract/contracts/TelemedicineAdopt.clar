
;; title: TelemedicineAdopt
;; version: 1.0.0
;; summary: A synthetic assets smart contract providing remote healthcare and digital health platform exposure
;; description: This contract enables users to mint, trade, and manage synthetic telemedicine assets while tracking platform metrics

;; traits
(define-trait sip-010-trait
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 32) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
  )
)

;; token definitions
(define-fungible-token telemedicine-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-platform-not-found (err u104))
(define-constant err-already-registered (err u105))
(define-constant err-invalid-platform (err u106))
(define-constant err-transfer-failed (err u107))

;; Token metadata
(define-constant token-name "TelemedicineAdopt")
(define-constant token-symbol "TMED")
(define-constant token-decimals u6)
(define-constant token-uri u"https://telemedicineadopt.com/metadata")

;; data vars
(define-data-var total-platforms uint u0)
(define-data-var total-consultations uint u0)
(define-data-var platform-fee uint u100) ;; 1% fee (100 basis points)
(define-data-var paused bool false)

;; data maps
(define-map platforms
  { platform-id: uint }
  {
    name: (string-ascii 50),
    owner: principal,
    consultation-rate: uint,
    total-consultations: uint,
    active: bool,
    created-at: uint
  }
)

(define-map user-balances
  { user: principal, platform-id: uint }
  { balance: uint }
)

(define-map consultations
  { consultation-id: uint }
  {
    platform-id: uint,
    patient: principal,
    provider: principal,
    amount: uint,
    completed: bool,
    timestamp: uint
  }
)

(define-map platform-owners
  { owner: principal }
  { platform-ids: (list 10 uint) }
)

;; public functions

;; Initialize the contract (mint initial supply to contract owner)
(define-public (initialize (initial-supply uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (try! (ft-mint? telemedicine-token initial-supply contract-owner))
    (ok true)
  )
)

;; Register a new telemedicine platform
(define-public (register-platform (name (string-ascii 50)) (consultation-rate uint))
  (let ((platform-id (+ (var-get total-platforms) u1)))
    (asserts! (> consultation-rate u0) err-invalid-amount)
    (asserts! (is-none (map-get? platforms { platform-id: platform-id })) err-already-registered)

    (map-set platforms
      { platform-id: platform-id }
      {
        name: name,
        owner: tx-sender,
        consultation-rate: consultation-rate,
        total-consultations: u0,
        active: true,
        created-at: block-height
      }
    )

    ;; Update platform owner mapping
    (let ((current-platforms (default-to (list) (get platform-ids (map-get? platform-owners { owner: tx-sender })))))
      (map-set platform-owners
        { owner: tx-sender }
        { platform-ids: (unwrap! (as-max-len? (append current-platforms platform-id) u10) err-invalid-platform) }
      )
    )

    (var-set total-platforms platform-id)
    (ok platform-id)
  )
)

;; Purchase synthetic telemedicine tokens for a specific platform
(define-public (purchase-tokens (platform-id uint) (amount uint))
  (let ((platform (unwrap! (map-get? platforms { platform-id: platform-id }) err-platform-not-found)))
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (get active platform) err-invalid-platform)
    (asserts! (not (var-get paused)) err-invalid-platform)

    ;; Calculate cost based on consultation rate
    (let ((cost (* amount (get consultation-rate platform))))
      (try! (stx-transfer? cost tx-sender contract-owner))
      (try! (ft-mint? telemedicine-token amount tx-sender))

      ;; Update user balance for this platform
      (let ((current-balance (default-to u0 (get balance (map-get? user-balances { user: tx-sender, platform-id: platform-id })))))
        (map-set user-balances
          { user: tx-sender, platform-id: platform-id }
          { balance: (+ current-balance amount) }
        )
      )

      (ok amount)
    )
  )
)

;; Book a consultation using synthetic tokens
(define-public (book-consultation (platform-id uint) (provider principal) (amount uint))
  (let (
    (platform (unwrap! (map-get? platforms { platform-id: platform-id }) err-platform-not-found))
    (user-balance (default-to u0 (get balance (map-get? user-balances { user: tx-sender, platform-id: platform-id }))))
    (consultation-id (+ (var-get total-consultations) u1))
  )
    (asserts! (>= user-balance amount) err-insufficient-balance)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (get active platform) err-invalid-platform)

    ;; Deduct tokens from user balance
    (map-set user-balances
      { user: tx-sender, platform-id: platform-id }
      { balance: (- user-balance amount) }
    )

    ;; Create consultation record
    (map-set consultations
      { consultation-id: consultation-id }
      {
        platform-id: platform-id,
        patient: tx-sender,
        provider: provider,
        amount: amount,
        completed: false,
        timestamp: block-height
      }
    )

    ;; Update platform consultation count
    (map-set platforms
      { platform-id: platform-id }
      (merge platform { total-consultations: (+ (get total-consultations platform) u1) })
    )

    (var-set total-consultations consultation-id)
    (ok consultation-id)
  )
)

;; Complete a consultation (only callable by platform owner or provider)
(define-public (complete-consultation (consultation-id uint))
  (let ((consultation (unwrap! (map-get? consultations { consultation-id: consultation-id }) err-platform-not-found)))
    (let (
      (platform (unwrap! (map-get? platforms { platform-id: (get platform-id consultation) }) err-platform-not-found))
      (platform-owner (get owner platform))
      (provider (get provider consultation))
    )
      (asserts! (or (is-eq tx-sender platform-owner) (is-eq tx-sender provider)) err-not-token-owner)
      (asserts! (not (get completed consultation)) err-invalid-platform)

      ;; Mark consultation as completed
      (map-set consultations
        { consultation-id: consultation-id }
        (merge consultation { completed: true })
      )

      ;; Calculate and distribute fees
      (let (
        (amount (get amount consultation))
        (fee-amount (/ (* amount (var-get platform-fee)) u10000))
        (provider-amount (- amount fee-amount))
      )
        ;; Transfer tokens to provider
        (try! (ft-transfer? telemedicine-token provider-amount contract-owner provider))

        (ok true)
      )
    )
  )
)

;; Transfer tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (ft-transfer? telemedicine-token amount sender recipient)
  )
)

;; Admin functions

;; Update platform fee (only owner)
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-amount) ;; Max 10% fee
    (var-set platform-fee new-fee)
    (ok true)
  )
)

;; Pause/unpause the contract (only owner)
(define-public (set-paused (paused-state bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set paused paused-state)
    (ok true)
  )
)

;; Deactivate a platform (only platform owner)
(define-public (deactivate-platform (platform-id uint))
  (let ((platform (unwrap! (map-get? platforms { platform-id: platform-id }) err-platform-not-found)))
    (asserts! (is-eq tx-sender (get owner platform)) err-not-token-owner)

    (map-set platforms
      { platform-id: platform-id }
      (merge platform { active: false })
    )
    (ok true)
  )
)

;; read only functions

;; Get token metadata
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-token-uri (token-id uint))
  (ok (some token-uri))
)

;; Get token balance
(define-read-only (get-balance (owner principal))
  (ok (ft-get-balance telemedicine-token owner))
)

;; Get total supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply telemedicine-token))
)

;; Get platform information
(define-read-only (get-platform (platform-id uint))
  (map-get? platforms { platform-id: platform-id })
)

;; Get user balance for specific platform
(define-read-only (get-user-platform-balance (user principal) (platform-id uint))
  (default-to u0 (get balance (map-get? user-balances { user: user, platform-id: platform-id })))
)

;; Get consultation details
(define-read-only (get-consultation (consultation-id uint))
  (map-get? consultations { consultation-id: consultation-id })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-platforms: (var-get total-platforms),
    total-consultations: (var-get total-consultations),
    platform-fee: (var-get platform-fee),
    paused: (var-get paused)
  }
)

;; Get platforms owned by a user
(define-read-only (get-user-platforms (owner principal))
  (map-get? platform-owners { owner: owner })
)

;; Check if user can afford consultation
(define-read-only (can-afford-consultation (user principal) (platform-id uint) (amount uint))
  (>= (get-user-platform-balance user platform-id) amount)
)

;; private functions

;; Calculate consultation cost
(define-private (calculate-cost (platform-id uint) (amount uint))
  (match (map-get? platforms { platform-id: platform-id })
    platform (ok (* amount (get consultation-rate platform)))
    (err err-platform-not-found)
  )
)
