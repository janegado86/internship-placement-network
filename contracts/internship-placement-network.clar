;; Internship Placement Network Smart Contract
;; A decentralized platform connecting students with verified companies through on-chain credential validation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-position-closed (err u105))
(define-constant err-position-filled (err u106))
(define-constant err-invalid-params (err u107))
(define-constant err-not-verified (err u108))
(define-constant err-already-applied (err u109))
(define-constant err-deadline-passed (err u110))
(define-constant err-credential-expired (err u111))
(define-constant err-not-authorized-issuer (err u112))

;; Data Variables
(define-data-var student-count uint u0)
(define-data-var company-count uint u0)
(define-data-var position-count uint u0)
(define-data-var application-count uint u0)
(define-data-var credential-count uint u0)

;; Data Maps

;; Student profiles
(define-map students
  principal
  {
    name: (string-ascii 100),
    registered-at: uint,
    total-applications: uint,
    completed-internships: uint,
    active: bool
  }
)

;; Company profiles
(define-map companies
  principal
  {
    name: (string-ascii 100),
    verified: bool,
    registered-at: uint,
    reputation-score: uint,
    total-positions: uint,
    completed-internships: uint,
    active: bool
  }
)

;; Internship positions
(define-map positions
  uint
  {
    company: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    duration-weeks: uint,
    compensation: uint,
    required-skills: (string-ascii 200),
    deadline: uint,
    status: (string-ascii 20),
    created-at: uint,
    filled-by: (optional principal)
  }
)

;; Applications
(define-map applications
  uint
  {
    student: principal,
    position-id: uint,
    cover-letter: (string-ascii 500),
    applied-at: uint,
    status: (string-ascii 20),
    company-feedback: (optional (string-ascii 300))
  }
)

;; Credentials
(define-map credentials
  uint
  {
    student: principal,
    issuer: principal,
    credential-type: (string-ascii 50),
    credential-data: (string-ascii 200),
    issued-at: uint,
    expires-at: uint,
    verified: bool
  }
)

;; Student credentials mapping (student -> list of credential IDs)
(define-map student-credentials
  principal
  (list 50 uint)
)

;; Position applications mapping (position-id -> list of application IDs)
(define-map position-applications
  uint
  (list 100 uint)
)

;; Student applications mapping (student -> list of application IDs)
(define-map student-applications-list
  principal
  (list 50 uint)
)

;; Authorized credential issuers
(define-map authorized-issuers
  principal
  bool
)

;; Company positions mapping (company -> list of position IDs)
(define-map company-positions
  principal
  (list 50 uint)
)

;; Read-only functions

(define-read-only (get-student (student principal))
  (map-get? students student)
)

(define-read-only (get-company (company principal))
  (map-get? companies company)
)

(define-read-only (get-position (position-id uint))
  (map-get? positions position-id)
)

(define-read-only (get-application (application-id uint))
  (map-get? applications application-id)
)

(define-read-only (get-credential (credential-id uint))
  (map-get? credentials credential-id)
)

(define-read-only (get-student-credentials (student principal))
  (default-to (list) (map-get? student-credentials student))
)

(define-read-only (get-position-applications (position-id uint))
  (default-to (list) (map-get? position-applications position-id))
)

(define-read-only (get-student-applications (student principal))
  (default-to (list) (map-get? student-applications-list student))
)

(define-read-only (get-company-positions (company principal))
  (default-to (list) (map-get? company-positions company))
)

(define-read-only (is-authorized-issuer (issuer principal))
  (default-to false (map-get? authorized-issuers issuer))
)

(define-read-only (get-student-count)
  (var-get student-count)
)

(define-read-only (get-company-count)
  (var-get company-count)
)

(define-read-only (get-position-count)
  (var-get position-count)
)

(define-read-only (get-application-count)
  (var-get application-count)
)

(define-read-only (get-credential-count)
  (var-get credential-count)
)

;; Private functions

(define-private (add-credential-to-student (student principal) (credential-id uint))
  (let
    (
      (current-credentials (get-student-credentials student))
    )
    (map-set student-credentials student (unwrap-panic (as-max-len? (append current-credentials credential-id) u50)))
  )
)

(define-private (add-application-to-position (position-id uint) (application-id uint))
  (let
    (
      (current-applications (get-position-applications position-id))
    )
    (map-set position-applications position-id (unwrap-panic (as-max-len? (append current-applications application-id) u100)))
  )
)

(define-private (add-application-to-student (student principal) (application-id uint))
  (let
    (
      (current-applications (get-student-applications student))
    )
    (map-set student-applications-list student (unwrap-panic (as-max-len? (append current-applications application-id) u50)))
  )
)

(define-private (add-position-to-company (company principal) (position-id uint))
  (let
    (
      (current-positions (get-company-positions company))
    )
    (map-set company-positions company (unwrap-panic (as-max-len? (append current-positions position-id) u50)))
  )
)

;; Public functions

;; Register a student
(define-public (register-student (name (string-ascii 100)))
  (let
    (
      (student tx-sender)
    )
    (asserts! (is-none (map-get? students student)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-params)
    (map-set students student
      {
        name: name,
        registered-at: burn-block-height,
        total-applications: u0,
        completed-internships: u0,
        active: true
      }
    )
    (var-set student-count (+ (var-get student-count) u1))
    (ok true)
  )
)

;; Register a company
(define-public (register-company (name (string-ascii 100)))
  (let
    (
      (company tx-sender)
    )
    (asserts! (is-none (map-get? companies company)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-params)
    (map-set companies company
      {
        name: name,
        verified: false,
        registered-at: burn-block-height,
        reputation-score: u50,
        total-positions: u0,
        completed-internships: u0,
        active: true
      }
    )
    (var-set company-count (+ (var-get company-count) u1))
    (ok true)
  )
)

;; Verify a company (only contract owner)
(define-public (verify-company (company principal))
  (let
    (
      (company-data (unwrap! (map-get? companies company) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set companies company (merge company-data { verified: true }))
    (ok true)
  )
)

;; Add authorized credential issuer (only contract owner)
(define-public (add-authorized-issuer (issuer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-issuers issuer true)
    (ok true)
  )
)

;; Remove authorized credential issuer (only contract owner)
(define-public (remove-authorized-issuer (issuer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-issuers issuer false)
    (ok true)
  )
)

;; Issue a credential to a student
(define-public (issue-credential 
  (student principal)
  (credential-type (string-ascii 50))
  (credential-data (string-ascii 200))
  (expires-at uint)
  )
  (let
    (
      (credential-id (+ (var-get credential-count) u1))
      (issuer tx-sender)
    )
    (asserts! (is-authorized-issuer issuer) err-not-authorized-issuer)
    (asserts! (is-some (map-get? students student)) err-not-found)
    (asserts! (> expires-at burn-block-height) err-invalid-params)
    (asserts! (> (len credential-type) u0) err-invalid-params)
    (map-set credentials credential-id
      {
        student: student,
        issuer: issuer,
        credential-type: credential-type,
        credential-data: credential-data,
        issued-at: burn-block-height,
        expires-at: expires-at,
        verified: true
      }
    )
    (add-credential-to-student student credential-id)
    (var-set credential-count credential-id)
    (ok credential-id)
  )
)

;; Create an internship position
(define-public (create-position
  (title (string-ascii 100))
  (description (string-ascii 500))
  (duration-weeks uint)
  (compensation uint)
  (required-skills (string-ascii 200))
  (deadline uint)
  )
  (let
    (
      (position-id (+ (var-get position-count) u1))
      (company tx-sender)
      (company-data (unwrap! (map-get? companies company) err-not-found))
    )
    (asserts! (get verified company-data) err-not-verified)
    (asserts! (get active company-data) err-unauthorized)
    (asserts! (> (len title) u0) err-invalid-params)
    (asserts! (> duration-weeks u0) err-invalid-params)
    (asserts! (> deadline burn-block-height) err-invalid-params)
    (map-set positions position-id
      {
        company: company,
        title: title,
        description: description,
        duration-weeks: duration-weeks,
        compensation: compensation,
        required-skills: required-skills,
        deadline: deadline,
        status: "open",
        created-at: burn-block-height,
        filled-by: none
      }
    )
    (add-position-to-company company position-id)
    (map-set companies company (merge company-data { total-positions: (+ (get total-positions company-data) u1) }))
    (var-set position-count position-id)
    (ok position-id)
  )
)

;; Apply for a position
(define-public (apply-for-position
  (position-id uint)
  (cover-letter (string-ascii 500))
  )
  (let
    (
      (application-id (+ (var-get application-count) u1))
      (student tx-sender)
      (student-data (unwrap! (map-get? students student) err-not-found))
      (position-data (unwrap! (map-get? positions position-id) err-not-found))
    )
    (asserts! (get active student-data) err-unauthorized)
    (asserts! (is-eq (get status position-data) "open") err-position-closed)
    (asserts! (<= burn-block-height (get deadline position-data)) err-deadline-passed)
    (asserts! (> (len cover-letter) u0) err-invalid-params)
    (map-set applications application-id
      {
        student: student,
        position-id: position-id,
        cover-letter: cover-letter,
        applied-at: burn-block-height,
        status: "pending",
        company-feedback: none
      }
    )
    (add-application-to-position position-id application-id)
    (add-application-to-student student application-id)
    (map-set students student (merge student-data { total-applications: (+ (get total-applications student-data) u1) }))
    (var-set application-count application-id)
    (ok application-id)
  )
)

;; Update application status (company only)
(define-public (update-application-status
  (application-id uint)
  (new-status (string-ascii 20))
  (feedback (optional (string-ascii 300)))
  )
  (let
    (
      (company tx-sender)
      (application-data (unwrap! (map-get? applications application-id) err-not-found))
      (position-data (unwrap! (map-get? positions (get position-id application-data)) err-not-found))
    )
    (asserts! (is-eq company (get company position-data)) err-unauthorized)
    (map-set applications application-id (merge application-data { status: new-status, company-feedback: feedback }))
    (ok true)
  )
)

;; Accept an application and fill position
(define-public (accept-application (application-id uint))
  (let
    (
      (company tx-sender)
      (application-data (unwrap! (map-get? applications application-id) err-not-found))
      (position-data (unwrap! (map-get? positions (get position-id application-data)) err-not-found))
      (student (get student application-data))
    )
    (asserts! (is-eq company (get company position-data)) err-unauthorized)
    (asserts! (is-eq (get status position-data) "open") err-position-closed)
    (map-set applications application-id (merge application-data { status: "accepted" }))
    (map-set positions (get position-id application-data) (merge position-data { status: "filled", filled-by: (some student) }))
    (ok true)
  )
)

;; Complete an internship
(define-public (complete-internship (application-id uint) (rating uint))
  (let
    (
      (company tx-sender)
      (application-data (unwrap! (map-get? applications application-id) err-not-found))
      (position-data (unwrap! (map-get? positions (get position-id application-data)) err-not-found))
      (student (get student application-data))
      (student-data (unwrap! (map-get? students student) err-not-found))
      (company-data (unwrap! (map-get? companies company) err-not-found))
    )
    (asserts! (is-eq company (get company position-data)) err-unauthorized)
    (asserts! (is-eq (get status application-data) "accepted") err-invalid-status)
    (asserts! (<= rating u100) err-invalid-params)
    (map-set applications application-id (merge application-data { status: "completed" }))
    (map-set positions (get position-id application-data) (merge position-data { status: "completed" }))
    (map-set students student (merge student-data { completed-internships: (+ (get completed-internships student-data) u1) }))
    (map-set companies company (merge company-data { 
      completed-internships: (+ (get completed-internships company-data) u1),
      reputation-score: (/ (+ (* (get reputation-score company-data) (get completed-internships company-data)) rating) (+ (get completed-internships company-data) u1))
    }))
    (ok true)
  )
)

;; Cancel a position (company only)
(define-public (cancel-position (position-id uint))
  (let
    (
      (company tx-sender)
      (position-data (unwrap! (map-get? positions position-id) err-not-found))
    )
    (asserts! (is-eq company (get company position-data)) err-unauthorized)
    (asserts! (is-eq (get status position-data) "open") err-invalid-status)
    (map-set positions position-id (merge position-data { status: "cancelled" }))
    (ok true)
  )
)

;; Update student profile
(define-public (update-student-profile (name (string-ascii 100)))
  (let
    (
      (student tx-sender)
      (student-data (unwrap! (map-get? students student) err-not-found))
    )
    (asserts! (> (len name) u0) err-invalid-params)
    (map-set students student (merge student-data { name: name }))
    (ok true)
  )
)

;; Update company profile
(define-public (update-company-profile (name (string-ascii 100)))
  (let
    (
      (company tx-sender)
      (company-data (unwrap! (map-get? companies company) err-not-found))
    )
    (asserts! (> (len name) u0) err-invalid-params)
    (map-set companies company (merge company-data { name: name }))
    (ok true)
  )
)

;; Deactivate student account
(define-public (deactivate-student-account)
  (let
    (
      (student tx-sender)
      (student-data (unwrap! (map-get? students student) err-not-found))
    )
    (map-set students student (merge student-data { active: false }))
    (ok true)
  )
)

;; Deactivate company account
(define-public (deactivate-company-account)
  (let
    (
      (company tx-sender)
      (company-data (unwrap! (map-get? companies company) err-not-found))
    )
    (map-set companies company (merge company-data { active: false }))
    (ok true)
  )
)

;; Initialize contract owner as authorized issuer
(map-set authorized-issuers contract-owner true)

;; title: internship-placement-network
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

