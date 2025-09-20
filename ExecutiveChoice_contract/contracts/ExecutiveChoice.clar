
;; title: ExecutiveChoice
;; version: 1.0.0
;; summary: A transparent voting mechanism for C-suite appointments and strategic decisions
;; description: This contract enables stakeholders to propose candidates for executive positions
;;              and vote on strategic decisions in a transparent, blockchain-based manner.

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-PROPOSAL-EXPIRED (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-INVALID-POSITION (err u104))
(define-constant ERR-PROPOSAL-NOT-ACTIVE (err u105))
(define-constant ERR-INSUFFICIENT-VOTING-POWER (err u106))

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant VOTING-PERIOD u144) ;; ~24 hours in blocks (assuming 10 min blocks)
(define-constant MIN-VOTING-POWER u1)

;; Executive positions
(define-constant POSITION-CEO u1)
(define-constant POSITION-CTO u2)
(define-constant POSITION-CFO u3)
(define-constant POSITION-COO u4)

;; Data variables
(define-data-var proposal-counter uint u0)
(define-data-var voting-enabled bool true)

;; Data maps
(define-map proposals
  { proposal-id: uint }
  {
    proposer: principal,
    candidate: principal,
    position: uint,
    title: (string-ascii 100),
    description: (string-ascii 500),
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    is-active: bool,
    is-executed: bool
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, voting-power: uint }
)

(define-map voting-power
  { address: principal }
  { power: uint }
)

(define-map executives
  { position: uint }
  { current-holder: principal, appointed-at: uint }
)

;; Public functions

;; Initialize voting power for stakeholders
(define-public (set-voting-power (address principal) (power uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set voting-power { address: address } { power: power }))
  )
)

;; Create a new proposal for executive appointment
(define-public (create-proposal
  (candidate principal)
  (position uint)
  (title (string-ascii 100))
  (description (string-ascii 500))
)
  (let
    (
      (proposal-id (+ (var-get proposal-counter) u1))
      (start-block block-height)
      (end-block (+ block-height VOTING-PERIOD))
    )
    (asserts! (var-get voting-enabled) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-position position) ERR-INVALID-POSITION)
    (asserts! (>= (get-voting-power tx-sender) MIN-VOTING-POWER) ERR-INSUFFICIENT-VOTING-POWER)

    (map-set proposals
      { proposal-id: proposal-id }
      {
        proposer: tx-sender,
        candidate: candidate,
        position: position,
        title: title,
        description: description,
        votes-for: u0,
        votes-against: u0,
        start-block: start-block,
        end-block: end-block,
        is-active: true,
        is-executed: false
      }
    )
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
      (voter-power (get-voting-power tx-sender))
    )
    (asserts! (>= voter-power MIN-VOTING-POWER) ERR-INSUFFICIENT-VOTING-POWER)
    (asserts! (get is-active proposal) ERR-PROPOSAL-NOT-ACTIVE)
    (asserts! (<= block-height (get end-block proposal)) ERR-PROPOSAL-EXPIRED)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) ERR-ALREADY-VOTED)

    ;; Record the vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-for, voting-power: voter-power }
    )

    ;; Update proposal vote counts
    (if vote-for
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) voter-power) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) voter-power) })
      )
    )
    (ok true)
  )
)

;; Execute a proposal (appoint candidate to position)
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
    )
    (asserts! (get is-active proposal) ERR-PROPOSAL-NOT-ACTIVE)
    (asserts! (> block-height (get end-block proposal)) ERR-PROPOSAL-EXPIRED)
    (asserts! (not (get is-executed proposal)) ERR-NOT-AUTHORIZED)
    (asserts! (> (get votes-for proposal) (get votes-against proposal)) ERR-NOT-AUTHORIZED)

    ;; Appoint the candidate to the position
    (map-set executives
      { position: (get position proposal) }
      { current-holder: (get candidate proposal), appointed-at: block-height }
    )

    ;; Mark proposal as executed
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { is-executed: true, is-active: false })
    )

    (ok true)
  )
)

;; Close a proposal (only by contract owner or proposer)
(define-public (close-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
    )
    (asserts!
      (or
        (is-eq tx-sender CONTRACT-OWNER)
        (is-eq tx-sender (get proposer proposal))
      )
      ERR-NOT-AUTHORIZED
    )
    (asserts! (get is-active proposal) ERR-PROPOSAL-NOT-ACTIVE)

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { is-active: false })
    )
    (ok true)
  )
)

;; Toggle voting (only contract owner)
(define-public (toggle-voting)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set voting-enabled (not (var-get voting-enabled)))
    (ok (var-get voting-enabled))
  )
)

;; Read-only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get voting power of an address
(define-read-only (get-voting-power (address principal))
  (default-to u0 (get power (map-get? voting-power { address: address })))
)

;; Get vote details for a specific voter and proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get current executive for a position
(define-read-only (get-executive (position uint))
  (map-get? executives { position: position })
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)

;; Check if voting is enabled
(define-read-only (is-voting-enabled)
  (var-get voting-enabled)
)

;; Get position name
(define-read-only (get-position-name (position uint))
  (if (is-eq position POSITION-CEO)
    (some "CEO")
    (if (is-eq position POSITION-CTO)
      (some "CTO")
      (if (is-eq position POSITION-CFO)
        (some "CFO")
        (if (is-eq position POSITION-COO)
          (some "COO")
          none
        )
      )
    )
  )
)

;; Check if a proposal has passed
(define-read-only (has-proposal-passed (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (> (get votes-for proposal) (get votes-against proposal))
    false
  )
)

;; Private functions

;; Validate executive position
(define-private (is-valid-position (position uint))
  (or
    (is-eq position POSITION-CEO)
    (is-eq position POSITION-CTO)
    (is-eq position POSITION-CFO)
    (is-eq position POSITION-COO)
  )
)
