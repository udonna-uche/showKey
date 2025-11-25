;; title: showKey
;; version: 1.0.0
;; summary: Registers the IP of a podcast format and concept on-chain
;; description: Establishes ownership and manages licensing rights for synthetic spin-off content

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-license (err u104))
(define-constant err-license-expired (err u105))

;; data vars
;;
(define-data-var next-show-id uint u0)
(define-data-var next-license-id uint u0)

;; data maps
;;

;; Map to store podcast show IP registrations
(define-map shows
  uint
  {
    owner: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    format-concept: (string-utf8 500),
    registered-at: uint,
    active: bool
  }
)

;; Map to track shows owned by a principal
(define-map owner-shows
  principal
  (list 100 uint)
)

;; Map to store licenses for synthetic spin-off content
(define-map licenses
  uint
  {
    show-id: uint,
    licensee: principal,
    license-type: (string-ascii 50),
    granted-by: principal,
    granted-at: uint,
    expires-at: (optional uint),
    active: bool,
    terms: (string-utf8 500)
  }
)

;; Map to track licenses by show
(define-map show-licenses
  uint
  (list 100 uint)
)

;; Map to track licenses by licensee
(define-map licensee-licenses
  principal
  (list 100 uint)
)

;; public functions
;;

;; Register a new podcast show IP
(define-public (register-show (title (string-ascii 100)) (description (string-utf8 500)) (format-concept (string-utf8 500)))
  (let
    (
      (show-id (var-get next-show-id))
      (current-shows (default-to (list) (map-get? owner-shows tx-sender)))
    )
    ;; Create the show entry
    (map-set shows show-id
      {
        owner: tx-sender,
        title: title,
        description: description,
        format-concept: format-concept,
        registered-at: stacks-block-height,
        active: true
      }
    )
    ;; Update owner's show list
    (map-set owner-shows tx-sender (unwrap-panic (as-max-len? (append current-shows show-id) u100)))
    ;; Increment show counter
    (var-set next-show-id (+ show-id u1))
    (ok show-id)
  )
)

;; Update show details (owner only)
(define-public (update-show (show-id uint) (description (string-utf8 500)) (format-concept (string-utf8 500)))
  (let
    (
      (show (unwrap! (map-get? shows show-id) err-not-found))
    )
    (asserts! (is-eq (get owner show) tx-sender) err-unauthorized)
    (map-set shows show-id
      (merge show {
        description: description,
        format-concept: format-concept
      })
    )
    (ok true)
  )
)

;; Deactivate a show (owner only)
(define-public (deactivate-show (show-id uint))
  (let
    (
      (show (unwrap! (map-get? shows show-id) err-not-found))
    )
    (asserts! (is-eq (get owner show) tx-sender) err-unauthorized)
    (map-set shows show-id (merge show { active: false }))
    (ok true)
  )
)

;; Reactivate a show (owner only)
(define-public (reactivate-show (show-id uint))
  (let
    (
      (show (unwrap! (map-get? shows show-id) err-not-found))
    )
    (asserts! (is-eq (get owner show) tx-sender) err-unauthorized)
    (map-set shows show-id (merge show { active: true }))
    (ok true)
  )
)

;; Grant a license for synthetic spin-off content
(define-public (grant-license
  (show-id uint)
  (licensee principal)
  (license-type (string-ascii 50))
  (expires-at (optional uint))
  (terms (string-utf8 500))
)
  (let
    (
      (show (unwrap! (map-get? shows show-id) err-not-found))
      (license-id (var-get next-license-id))
      (current-show-licenses (default-to (list) (map-get? show-licenses show-id)))
      (current-licensee-licenses (default-to (list) (map-get? licensee-licenses licensee)))
    )
    ;; Verify the caller is the show owner
    (asserts! (is-eq (get owner show) tx-sender) err-unauthorized)
    ;; Verify the show is active
    (asserts! (get active show) err-invalid-license)
    ;; Create the license
    (map-set licenses license-id
      {
        show-id: show-id,
        licensee: licensee,
        license-type: license-type,
        granted-by: tx-sender,
        granted-at: stacks-block-height,
        expires-at: expires-at,
        active: true,
        terms: terms
      }
    )
    ;; Update show licenses list
    (map-set show-licenses show-id (unwrap-panic (as-max-len? (append current-show-licenses license-id) u100)))
    ;; Update licensee licenses list
    (map-set licensee-licenses licensee (unwrap-panic (as-max-len? (append current-licensee-licenses license-id) u100)))
    ;; Increment license counter
    (var-set next-license-id (+ license-id u1))
    (ok license-id)
  )
)

;; Revoke a license (show owner only)
(define-public (revoke-license (license-id uint))
  (let
    (
      (license (unwrap! (map-get? licenses license-id) err-not-found))
      (show (unwrap! (map-get? shows (get show-id license)) err-not-found))
    )
    ;; Verify the caller is the show owner
    (asserts! (is-eq (get owner show) tx-sender) err-unauthorized)
    ;; Deactivate the license
    (map-set licenses license-id (merge license { active: false }))
    (ok true)
  )
)

;; Transfer show ownership
(define-public (transfer-show (show-id uint) (new-owner principal))
  (let
    (
      (show (unwrap! (map-get? shows show-id) err-not-found))
      (old-owner-shows (default-to (list) (map-get? owner-shows tx-sender)))
      (new-owner-shows (default-to (list) (map-get? owner-shows new-owner)))
    )
    ;; Verify the caller is the current owner
    (asserts! (is-eq (get owner show) tx-sender) err-unauthorized)
    ;; Update show owner
    (map-set shows show-id (merge show { owner: new-owner }))
    ;; Update new owner's show list
    (map-set owner-shows new-owner (unwrap-panic (as-max-len? (append new-owner-shows show-id) u100)))
    ;; Note: We don't remove from old owner's list as it maintains historical record
    (ok true)
  )
)

;; read only functions
;;

;; Get show details
(define-read-only (get-show (show-id uint))
  (ok (map-get? shows show-id))
)

;; Get shows owned by a principal
(define-read-only (get-owner-shows (owner principal))
  (ok (map-get? owner-shows owner))
)

;; Get license details
(define-read-only (get-license (license-id uint))
  (ok (map-get? licenses license-id))
)

;; Check if a license is valid
(define-read-only (is-license-valid (license-id uint))
  (match (map-get? licenses license-id)
    license
      (if (get active license)
        (match (get expires-at license)
          expiry (ok (>= expiry stacks-block-height))
          (ok true)
        )
        (ok false)
      )
    (ok false)
  )
)

;; Get all licenses for a show
(define-read-only (get-show-licenses (show-id uint))
  (ok (map-get? show-licenses show-id))
)

;; Get all licenses for a licensee
(define-read-only (get-licensee-licenses (licensee principal))
  (ok (map-get? licensee-licenses licensee))
)

;; Get the next show ID
(define-read-only (get-next-show-id)
  (ok (var-get next-show-id))
)

;; Get the next license ID
(define-read-only (get-next-license-id)
  (ok (var-get next-license-id))
)

;; Check if a principal owns a specific show
(define-read-only (is-show-owner (show-id uint) (principal-check principal))
  (match (map-get? shows show-id)
    show (ok (is-eq (get owner show) principal-check))
    (ok false)
  )
)

;; private functions
;;
