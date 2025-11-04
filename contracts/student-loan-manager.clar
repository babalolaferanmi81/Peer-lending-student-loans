;; Student Loan Manager Contract
;; Manages peer-to-peer student lending between alumni and current students
;; with creditworthiness assessment, loan matching, and repayment tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-verified (err u105))
(define-constant err-insufficient-funds (err u106))
(define-constant err-loan-active (err u107))
(define-constant err-loan-defaulted (err u108))
(define-constant err-payment-overdue (err u109))

;; Loan Status
(define-constant status-pending u0)
(define-constant status-active u1)
(define-constant status-completed u2)
(define-constant status-defaulted u3)
(define-constant status-cancelled u4)

;; Credit Tiers
(define-constant tier-excellent u1)
(define-constant tier-good u2)
(define-constant tier-fair u3)
(define-constant tier-poor u4)

;; Data Variables
(define-data-var student-id-nonce uint u0)
(define-data-var lender-id-nonce uint u0)
(define-data-var loan-id-nonce uint u0)
(define-data-var payment-id-nonce uint u0)
(define-data-var total-loans-issued uint u0)
(define-data-var total-defaults uint u0)

;; Student Profile Data Structure
(define-map students
  { student-id: uint }
  {
    owner: principal,
    university-hash: (buff 32),
    graduation-year: uint,
    verified: bool,
    credit-score: uint,
    total-borrowed: uint,
    total-repaid: uint,
    active-loans: uint,
    defaults: uint,
    registration-height: uint
  }
)

;; Lender Profile Data Structure
(define-map lenders
  { lender-id: uint }
  {
    owner: principal,
    university-hash: (buff 32),
    verified: bool,
    total-lent: uint,
    total-recovered: uint,
    active-loans: uint,
    defaults-experienced: uint,
    available-capital: uint,
    registration-height: uint
  }
)

;; Loan Data Structure
(define-map loans
  { loan-id: uint }
  {
    student-id: uint,
    lender-id: uint,
    principal: uint,
    interest-rate: uint,
    term-months: uint,
    monthly-payment: uint,
    balance: uint,
    payments-made: uint,
    status: uint,
    origination-height: uint,
    maturity-height: uint,
    last-payment-height: uint
  }
)

;; Payment History Data Structure
(define-map payments
  { payment-id: uint }
  {
    loan-id: uint,
    amount: uint,
    payment-height: uint,
    principal-portion: uint,
    interest-portion: uint
  }
)

;; Student lookup by principal
(define-map student-principals
  { owner: principal }
  { student-id: uint }
)

;; Lender lookup by principal
(define-map lender-principals
  { owner: principal }
  { lender-id: uint }
)

;; Admin list
(define-map admins
  { admin: principal }
  { authorized: bool }
)

;; Initialize contract owner as admin
(map-set admins { admin: contract-owner } { authorized: true })

;; Read-only functions

(define-read-only (get-student (student-id uint))
  (map-get? students { student-id: student-id })
)

(define-read-only (get-student-by-principal (owner principal))
  (match (map-get? student-principals { owner: owner })
    student-data (map-get? students { student-id: (get student-id student-data) })
    none
  )
)

(define-read-only (get-lender (lender-id uint))
  (map-get? lenders { lender-id: lender-id })
)

(define-read-only (get-lender-by-principal (owner principal))
  (match (map-get? lender-principals { owner: owner })
    lender-data (map-get? lenders { lender-id: (get lender-id lender-data) })
    none
  )
)

(define-read-only (get-loan (loan-id uint))
  (map-get? loans { loan-id: loan-id })
)

(define-read-only (get-payment (payment-id uint))
  (map-get? payments { payment-id: payment-id })
)

(define-read-only (is-admin (address principal))
  (default-to false (get authorized (map-get? admins { admin: address })))
)

(define-read-only (calculate-credit-tier (credit-score uint))
  (if (>= credit-score u750)
    tier-excellent
    (if (>= credit-score u650)
      tier-good
      (if (>= credit-score u550)
        tier-fair
        tier-poor
      )
    )
  )
)

(define-read-only (get-default-rate)
  (let
    (
      (total (var-get total-loans-issued))
      (defaults (var-get total-defaults))
    )
    (if (> total u0)
      (ok (/ (* defaults u10000) total))
      (ok u0)
    )
  )
)

(define-read-only (calculate-monthly-payment (principal uint) (interest-rate uint) (term-months uint))
  (if (is-eq interest-rate u0)
    (ok (/ principal term-months))
    (let
      (
        (monthly-rate (/ interest-rate u1200))
        (numerator (* principal monthly-rate))
        (denominator (- u10000 (/ u10000 (+ u10000 (* monthly-rate term-months)))))
      )
      (ok (/ (* numerator u10000) denominator))
    )
  )
)

;; Public functions

;; Student Management

(define-public (register-student (university-hash (buff 32)) (graduation-year uint))
  (let
    (
      (new-student-id (+ (var-get student-id-nonce) u1))
    )
    (asserts! (is-none (map-get? student-principals { owner: tx-sender })) err-already-exists)
    (asserts! (> graduation-year u2020) err-invalid-input)
    (asserts! (<= graduation-year u2035) err-invalid-input)
    
    (map-set students
      { student-id: new-student-id }
      {
        owner: tx-sender,
        university-hash: university-hash,
        graduation-year: graduation-year,
        verified: false,
        credit-score: u600,
        total-borrowed: u0,
        total-repaid: u0,
        active-loans: u0,
        defaults: u0,
        registration-height: block-height
      }
    )
    
    (map-set student-principals
      { owner: tx-sender }
      { student-id: new-student-id }
    )
    
    (var-set student-id-nonce new-student-id)
    (ok new-student-id)
  )
)

(define-public (verify-student (student-id uint))
  (let
    (
      (student (unwrap! (map-get? students { student-id: student-id }) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-owner-only)
    (asserts! (not (get verified student)) err-already-exists)
    
    (map-set students
      { student-id: student-id }
      (merge student { verified: true })
    )
    (ok true)
  )
)

;; Lender Management

(define-public (register-lender (university-hash (buff 32)) (initial-capital uint))
  (let
    (
      (new-lender-id (+ (var-get lender-id-nonce) u1))
    )
    (asserts! (is-none (map-get? lender-principals { owner: tx-sender })) err-already-exists)
    (asserts! (> initial-capital u0) err-invalid-input)
    
    (map-set lenders
      { lender-id: new-lender-id }
      {
        owner: tx-sender,
        university-hash: university-hash,
        verified: false,
        total-lent: u0,
        total-recovered: u0,
        active-loans: u0,
        defaults-experienced: u0,
        available-capital: initial-capital,
        registration-height: block-height
      }
    )
    
    (map-set lender-principals
      { owner: tx-sender }
      { lender-id: new-lender-id }
    )
    
    (var-set lender-id-nonce new-lender-id)
    (ok new-lender-id)
  )
)

(define-public (verify-lender (lender-id uint))
  (let
    (
      (lender (unwrap! (map-get? lenders { lender-id: lender-id }) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-owner-only)
    (asserts! (not (get verified lender)) err-already-exists)
    
    (map-set lenders
      { lender-id: lender-id }
      (merge lender { verified: true })
    )
    (ok true)
  )
)

(define-public (add-lender-capital (lender-id uint) (amount uint))
  (let
    (
      (lender (unwrap! (map-get? lenders { lender-id: lender-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner lender)) err-unauthorized)
    (asserts! (> amount u0) err-invalid-input)
    
    (map-set lenders
      { lender-id: lender-id }
      (merge lender { available-capital: (+ (get available-capital lender) amount) })
    )
    (ok true)
  )
)

;; Loan Management

(define-public (create-loan (student-id uint) (lender-id uint) (principal uint) (interest-rate uint) (term-months uint))
  (let
    (
      (student (unwrap! (map-get? students { student-id: student-id }) err-not-found))
      (lender (unwrap! (map-get? lenders { lender-id: lender-id }) err-not-found))
      (new-loan-id (+ (var-get loan-id-nonce) u1))
      (monthly-payment (unwrap! (calculate-monthly-payment principal interest-rate term-months) err-invalid-input))
    )
    (asserts! (or (is-eq tx-sender (get owner lender)) (is-admin tx-sender)) err-unauthorized)
    (asserts! (get verified student) err-not-verified)
    (asserts! (get verified lender) err-not-verified)
    (asserts! (>= (get available-capital lender) principal) err-insufficient-funds)
    (asserts! (> principal u0) err-invalid-input)
    (asserts! (> term-months u0) err-invalid-input)
    (asserts! (<= term-months u360) err-invalid-input)
    (asserts! (<= interest-rate u2000) err-invalid-input)
    
    (map-set loans
      { loan-id: new-loan-id }
      {
        student-id: student-id,
        lender-id: lender-id,
        principal: principal,
        interest-rate: interest-rate,
        term-months: term-months,
        monthly-payment: monthly-payment,
        balance: principal,
        payments-made: u0,
        status: status-active,
        origination-height: block-height,
        maturity-height: (+ block-height (* term-months u144)),
        last-payment-height: block-height
      }
    )
    
    (map-set students
      { student-id: student-id }
      (merge student {
        total-borrowed: (+ (get total-borrowed student) principal),
        active-loans: (+ (get active-loans student) u1)
      })
    )
    
    (map-set lenders
      { lender-id: lender-id }
      (merge lender {
        total-lent: (+ (get total-lent lender) principal),
        active-loans: (+ (get active-loans lender) u1),
        available-capital: (- (get available-capital lender) principal)
      })
    )
    
    (var-set loan-id-nonce new-loan-id)
    (var-set total-loans-issued (+ (var-get total-loans-issued) u1))
    (ok new-loan-id)
  )
)

(define-public (make-payment (loan-id uint) (amount uint))
  (let
    (
      (loan (unwrap! (map-get? loans { loan-id: loan-id }) err-not-found))
      (student (unwrap! (map-get? students { student-id: (get student-id loan) }) err-not-found))
      (lender (unwrap! (map-get? lenders { lender-id: (get lender-id loan) }) err-not-found))
      (new-payment-id (+ (var-get payment-id-nonce) u1))
      (interest-portion (/ (* (get balance loan) (get interest-rate loan)) u120000))
      (principal-portion (if (> amount interest-portion) (- amount interest-portion) u0))
      (new-balance (if (> (get balance loan) principal-portion) (- (get balance loan) principal-portion) u0))
    )
    (asserts! (is-eq tx-sender (get owner student)) err-unauthorized)
    (asserts! (is-eq (get status loan) status-active) err-loan-active)
    (asserts! (> amount u0) err-invalid-input)
    (asserts! (<= amount (get balance loan)) err-invalid-input)
    
    (map-set payments
      { payment-id: new-payment-id }
      {
        loan-id: loan-id,
        amount: amount,
        payment-height: block-height,
        principal-portion: principal-portion,
        interest-portion: interest-portion
      }
    )
    
    (map-set loans
      { loan-id: loan-id }
      (merge loan {
        balance: new-balance,
        payments-made: (+ (get payments-made loan) u1),
        last-payment-height: block-height,
        status: (if (is-eq new-balance u0) status-completed status-active)
      })
    )
    
    (if (is-eq new-balance u0)
      (begin
        (map-set students
          { student-id: (get student-id loan) }
          (merge student {
            total-repaid: (+ (get total-repaid student) amount),
            active-loans: (- (get active-loans student) u1),
            credit-score: (+ (get credit-score student) u20)
          })
        )
        (map-set lenders
          { lender-id: (get lender-id loan) }
          (merge lender {
            total-recovered: (+ (get total-recovered lender) amount),
            active-loans: (- (get active-loans lender) u1),
            available-capital: (+ (get available-capital lender) amount)
          })
        )
      )
      (begin
        (map-set students
          { student-id: (get student-id loan) }
          (merge student {
            total-repaid: (+ (get total-repaid student) amount),
            credit-score: (+ (get credit-score student) u5)
          })
        )
        (map-set lenders
          { lender-id: (get lender-id loan) }
          (merge lender {
            total-recovered: (+ (get total-recovered lender) amount),
            available-capital: (+ (get available-capital lender) amount)
          })
        )
      )
    )
    
    (var-set payment-id-nonce new-payment-id)
    (ok new-payment-id)
  )
)

(define-public (mark-default (loan-id uint))
  (let
    (
      (loan (unwrap! (map-get? loans { loan-id: loan-id }) err-not-found))
      (student (unwrap! (map-get? students { student-id: (get student-id loan) }) err-not-found))
      (lender (unwrap! (map-get? lenders { lender-id: (get lender-id loan) }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get owner lender)) (is-admin tx-sender)) err-unauthorized)
    (asserts! (is-eq (get status loan) status-active) err-loan-active)
    (asserts! (> (- block-height (get last-payment-height loan)) u4320) err-payment-overdue)
    
    (map-set loans
      { loan-id: loan-id }
      (merge loan { status: status-defaulted })
    )
    
    (map-set students
      { student-id: (get student-id loan) }
      (merge student {
        defaults: (+ (get defaults student) u1),
        active-loans: (- (get active-loans student) u1),
        credit-score: (if (> (get credit-score student) u100) (- (get credit-score student) u100) u300)
      })
    )
    
    (map-set lenders
      { lender-id: (get lender-id loan) }
      (merge lender {
        defaults-experienced: (+ (get defaults-experienced lender) u1),
        active-loans: (- (get active-loans lender) u1)
      })
    )
    
    (var-set total-defaults (+ (var-get total-defaults) u1))
    (ok true)
  )
)

;; Admin functions

(define-public (add-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set admins { admin: new-admin } { authorized: true }))
  )
)

(define-public (remove-admin (admin-to-remove principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq admin-to-remove contract-owner)) err-unauthorized)
    (ok (map-set admins { admin: admin-to-remove } { authorized: false }))
  )
)

(define-public (update-student-credit-score (student-id uint) (new-score uint))
  (let
    (
      (student (unwrap! (map-get? students { student-id: student-id }) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-owner-only)
    (asserts! (>= new-score u300) err-invalid-input)
    (asserts! (<= new-score u850) err-invalid-input)
    
    (map-set students
      { student-id: student-id }
      (merge student { credit-score: new-score })
    )
    (ok true)
  )
)

