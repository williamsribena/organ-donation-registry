;; Organ Donor Registry Smart Contract
;; Manages donor registry, organ availability, recipient matching, and transplant tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-not-available (err u104))
(define-constant err-already-matched (err u105))

;; Data Variables
(define-data-var donor-nonce uint u0)
(define-data-var recipient-nonce uint u0)
(define-data-var match-nonce uint u0)
(define-data-var total-donors uint u0)
(define-data-var total-recipients uint u0)
(define-data-var total-successful-transplants uint u0)

;; Data Maps
(define-map donors
  { donor-id: uint }
  {
    name: (string-ascii 100),
    age: uint,
    blood-type: (string-ascii 3),
    organ-types: (list 10 (string-ascii 20)),
    registered-at: uint,
    is-active: bool,
    wallet: principal
  }
)

(define-map recipients
  { recipient-id: uint }
  {
    name: (string-ascii 100),
    age: uint,
    blood-type: (string-ascii 3),
    organ-needed: (string-ascii 20),
    priority-level: uint,
    registered-at: uint,
    is-matched: bool,
    wallet: principal
  }
)

(define-map matches
  { match-id: uint }
  {
    donor-id: uint,
    recipient-id: uint,
    organ-type: (string-ascii 20),
    matched-at: uint,
    transplant-completed: bool,
    outcome: (string-ascii 50)
  }
)

(define-map donor-wallet-to-id
  { wallet: principal }
  { donor-id: uint }
)

(define-map recipient-wallet-to-id
  { wallet: principal }
  { recipient-id: uint }
)

(define-map organ-availability
  { organ-type: (string-ascii 20) }
  { available-count: uint }
)

;; Private Functions
(define-private (increment-organ-count (organ (string-ascii 20)))
  (let
    (
      (current (default-to u0 (get available-count (map-get? organ-availability { organ-type: organ }))))
    )
    (map-set organ-availability
      { organ-type: organ }
      { available-count: (+ current u1) }
    )
  )
)

(define-private (decrement-organ-count (organ (string-ascii 20)))
  (let
    (
      (current (default-to u0 (get available-count (map-get? organ-availability { organ-type: organ }))))
    )
    (if (> current u0)
      (map-set organ-availability
        { organ-type: organ }
        { available-count: (- current u1) }
      )
      false
    )
  )
)

;; Public Functions

;; Register a new donor
(define-public (register-donor (name (string-ascii 100)) (age uint) (blood-type (string-ascii 3)) (organ-types (list 10 (string-ascii 20))))
  (let
    (
      (new-donor-id (+ (var-get donor-nonce) u1))
    )
    (asserts! (is-none (map-get? donor-wallet-to-id { wallet: tx-sender })) err-already-exists)
    (asserts! (> age u0) err-invalid-input)
    (asserts! (> (len organ-types) u0) err-invalid-input)
    
    (map-set donors
      { donor-id: new-donor-id }
      {
        name: name,
        age: age,
        blood-type: blood-type,
        organ-types: organ-types,
        registered-at: block-height,
        is-active: true,
        wallet: tx-sender
      }
    )
    
    (map-set donor-wallet-to-id
      { wallet: tx-sender }
      { donor-id: new-donor-id }
    )
    
    (var-set donor-nonce new-donor-id)
    (var-set total-donors (+ (var-get total-donors) u1))
    
    ;; Update organ availability
    (map increment-organ-count organ-types)
    
    (ok new-donor-id)
  )
)

;; Update donor status
(define-public (update-donor-status (donor-id uint) (is-active bool))
  (let
    (
      (donor (unwrap! (map-get? donors { donor-id: donor-id }) err-not-found))
    )
    (asserts! (is-eq (get wallet donor) tx-sender) err-unauthorized)
    
    (map-set donors
      { donor-id: donor-id }
      (merge donor { is-active: is-active })
    )
    
    (ok true)
  )
)

;; Register a new recipient
(define-public (register-recipient (name (string-ascii 100)) (age uint) (blood-type (string-ascii 3)) (organ-needed (string-ascii 20)) (priority-level uint))
  (let
    (
      (new-recipient-id (+ (var-get recipient-nonce) u1))
    )
    (asserts! (is-none (map-get? recipient-wallet-to-id { wallet: tx-sender })) err-already-exists)
    (asserts! (> age u0) err-invalid-input)
    (asserts! (<= priority-level u10) err-invalid-input)
    
    (map-set recipients
      { recipient-id: new-recipient-id }
      {
        name: name,
        age: age,
        blood-type: blood-type,
        organ-needed: organ-needed,
        priority-level: priority-level,
        registered-at: block-height,
        is-matched: false,
        wallet: tx-sender
      }
    )
    
    (map-set recipient-wallet-to-id
      { wallet: tx-sender }
      { recipient-id: new-recipient-id }
    )
    
    (var-set recipient-nonce new-recipient-id)
    (var-set total-recipients (+ (var-get total-recipients) u1))
    
    (ok new-recipient-id)
  )
)

;; Create a match between donor and recipient
(define-public (create-match (donor-id uint) (recipient-id uint) (organ-type (string-ascii 20)))
  (let
    (
      (donor (unwrap! (map-get? donors { donor-id: donor-id }) err-not-found))
      (recipient (unwrap! (map-get? recipients { recipient-id: recipient-id }) err-not-found))
      (new-match-id (+ (var-get match-nonce) u1))
    )
    (asserts! (get is-active donor) err-not-available)
    (asserts! (not (get is-matched recipient)) err-already-matched)
    (asserts! (is-eq (get blood-type donor) (get blood-type recipient)) err-invalid-input)
    
    (map-set matches
      { match-id: new-match-id }
      {
        donor-id: donor-id,
        recipient-id: recipient-id,
        organ-type: organ-type,
        matched-at: block-height,
        transplant-completed: false,
        outcome: ""
      }
    )
    
    (map-set recipients
      { recipient-id: recipient-id }
      (merge recipient { is-matched: true })
    )
    
    (decrement-organ-count organ-type)
    (var-set match-nonce new-match-id)
    
    (ok new-match-id)
  )
)

;; Record transplant outcome
(define-public (record-outcome (match-id uint) (outcome (string-ascii 50)) (successful bool))
  (let
    (
      (match-data (unwrap! (map-get? matches { match-id: match-id }) err-not-found))
    )
    (map-set matches
      { match-id: match-id }
      (merge match-data { 
        transplant-completed: true,
        outcome: outcome
      })
    )
    
    (if successful
      (var-set total-successful-transplants (+ (var-get total-successful-transplants) u1))
      true
    )
    
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-donor (donor-id uint))
  (ok (map-get? donors { donor-id: donor-id }))
)

(define-read-only (get-recipient (recipient-id uint))
  (ok (map-get? recipients { recipient-id: recipient-id }))
)

(define-read-only (get-match (match-id uint))
  (ok (map-get? matches { match-id: match-id }))
)

(define-read-only (get-donor-by-wallet (wallet principal))
  (match (map-get? donor-wallet-to-id { wallet: wallet })
    donor-data (map-get? donors { donor-id: (get donor-id donor-data) })
    none
  )
)

(define-read-only (get-recipient-by-wallet (wallet principal))
  (match (map-get? recipient-wallet-to-id { wallet: wallet })
    recipient-data (map-get? recipients { recipient-id: (get recipient-id recipient-data) })
    none
  )
)

(define-read-only (get-organ-availability (organ-type (string-ascii 20)))
  (ok (default-to u0 (get available-count (map-get? organ-availability { organ-type: organ-type }))))
)

(define-read-only (get-statistics)
  (ok {
    total-donors: (var-get total-donors),
    total-recipients: (var-get total-recipients),
    total-matches: (var-get match-nonce),
    successful-transplants: (var-get total-successful-transplants)
  })
)

(define-read-only (get-donor-count)
  (ok (var-get total-donors))
)

(define-read-only (get-recipient-count)
  (ok (var-get total-recipients))
)

(define-read-only (get-match-count)
  (ok (var-get match-nonce))
)


;; title: organ-donor-registry
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

