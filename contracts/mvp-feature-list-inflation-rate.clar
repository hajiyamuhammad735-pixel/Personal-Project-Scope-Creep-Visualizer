;; MVP Feature List Inflation Rate Contract
;; Tracks how "minimum" viable products grow exponentially before implementation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-calculation (err u105))

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var feature-counter uint u0)

;; Data Maps

;; Store project information
(define-map projects
  { project-id: uint }
  {
    project-name: (string-ascii 100),
    project-description: (string-ascii 500),
    creator: principal,
    initial-feature-count: uint,
    current-feature-count: uint,
    created-at: uint,
    last-updated: uint,
    status: (string-ascii 20)
  }
)

;; Store individual features
(define-map features
  { feature-id: uint }
  {
    project-id: uint,
    feature-name: (string-ascii 200),
    added-by: principal,
    added-at: uint,
    priority: uint,
    is-original-mvp: bool
  }
)

;; Map project to feature IDs
(define-map project-features
  { project-id: uint, feature-index: uint }
  { feature-id: uint }
)

;; Track feature count per project
(define-map project-feature-counts
  { project-id: uint }
  { count: uint }
)

;; Store inflation rate snapshots
(define-map inflation-snapshots
  { project-id: uint, snapshot-id: uint }
  {
    feature-count: uint,
    inflation-rate: uint,
    timestamp: uint
  }
)

;; Track snapshot count per project
(define-map project-snapshot-counts
  { project-id: uint }
  { count: uint }
)

;; Private Functions

;; Calculate inflation rate as percentage (multiplied by 100 to avoid decimals)
(define-private (calculate-inflation-rate (initial uint) (current uint))
  (if (is-eq initial u0)
    u0
    (/ (* (- current initial) u10000) initial)
  )
)

;; Get project feature count
(define-private (get-feature-count (project-id uint))
  (default-to 
    u0 
    (get count (map-get? project-feature-counts { project-id: project-id }))
  )
)

;; Get snapshot count for project
(define-private (get-snapshot-count (project-id uint))
  (default-to 
    u0 
    (get count (map-get? project-snapshot-counts { project-id: project-id }))
  )
)

;; Public Functions

;; Register a new project with initial MVP features
(define-public (register-project 
    (project-name (string-ascii 100))
    (project-description (string-ascii 500))
    (initial-feature-count uint)
  )
  (let
    (
      (new-project-id (+ (var-get project-counter) u1))
      (current-block stacks-block-height)
    )
    ;; Validate input
    (asserts! (> (len project-name) u0) err-invalid-input)
    (asserts! (> initial-feature-count u0) err-invalid-input)
    
    ;; Store project
    (map-set projects
      { project-id: new-project-id }
      {
        project-name: project-name,
        project-description: project-description,
        creator: tx-sender,
        initial-feature-count: initial-feature-count,
        current-feature-count: initial-feature-count,
        created-at: current-block,
        last-updated: current-block,
        status: "active"
      }
    )
    
    ;; Initialize feature count
    (map-set project-feature-counts
      { project-id: new-project-id }
      { count: u0 }
    )
    
    ;; Initialize snapshot count
    (map-set project-snapshot-counts
      { project-id: new-project-id }
      { count: u0 }
    )
    
    ;; Update counter
    (var-set project-counter new-project-id)
    
    (ok new-project-id)
  )
)

;; Add a new feature to a project
(define-public (add-feature
    (project-id uint)
    (feature-name (string-ascii 200))
    (priority uint)
    (is-original-mvp bool)
  )
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (new-feature-id (+ (var-get feature-counter) u1))
      (current-feature-count (get-feature-count project-id))
      (new-feature-count (+ current-feature-count u1))
      (current-block stacks-block-height)
    )
    ;; Validate input
    (asserts! (> (len feature-name) u0) err-invalid-input)
    
    ;; Store feature
    (map-set features
      { feature-id: new-feature-id }
      {
        project-id: project-id,
        feature-name: feature-name,
        added-by: tx-sender,
        added-at: current-block,
        priority: priority,
        is-original-mvp: is-original-mvp
      }
    )
    
    ;; Link feature to project
    (map-set project-features
      { project-id: project-id, feature-index: current-feature-count }
      { feature-id: new-feature-id }
    )
    
    ;; Update feature count
    (map-set project-feature-counts
      { project-id: project-id }
      { count: new-feature-count }
    )
    
    ;; Update project current feature count
    (map-set projects
      { project-id: project-id }
      (merge project {
        current-feature-count: (+ (get current-feature-count project) u1),
        last-updated: current-block
      })
    )
    
    ;; Update feature counter
    (var-set feature-counter new-feature-id)
    
    (ok new-feature-id)
  )
)

;; Create inflation snapshot
(define-public (create-inflation-snapshot (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (snapshot-count (get-snapshot-count project-id))
      (new-snapshot-id (+ snapshot-count u1))
      (initial-count (get initial-feature-count project))
      (current-count (get current-feature-count project))
      (inflation-rate (calculate-inflation-rate initial-count current-count))
      (current-block stacks-block-height)
    )
    ;; Store snapshot
    (map-set inflation-snapshots
      { project-id: project-id, snapshot-id: new-snapshot-id }
      {
        feature-count: current-count,
        inflation-rate: inflation-rate,
        timestamp: current-block
      }
    )
    
    ;; Update snapshot count
    (map-set project-snapshot-counts
      { project-id: project-id }
      { count: new-snapshot-id }
    )
    
    (ok { 
      snapshot-id: new-snapshot-id,
      inflation-rate: inflation-rate,
      feature-count: current-count
    })
  )
)

;; Update project status
(define-public (update-project-status
    (project-id uint)
    (new-status (string-ascii 20))
  )
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    ;; Only creator can update
    (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
    
    ;; Update status
    (map-set projects
      { project-id: project-id }
      (merge project {
        status: new-status,
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get feature details
(define-read-only (get-feature (feature-id uint))
  (map-get? features { feature-id: feature-id })
)

;; Get current inflation rate for a project
(define-read-only (get-current-inflation-rate (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project
      (ok (calculate-inflation-rate 
        (get initial-feature-count project)
        (get current-feature-count project)
      ))
    err-not-found
  )
)

;; Get inflation snapshot
(define-read-only (get-inflation-snapshot (project-id uint) (snapshot-id uint))
  (map-get? inflation-snapshots { project-id: project-id, snapshot-id: snapshot-id })
)

;; Get project feature by index
(define-read-only (get-project-feature (project-id uint) (feature-index uint))
  (match (map-get? project-features { project-id: project-id, feature-index: feature-index })
    feature-ref
      (map-get? features { feature-id: (get feature-id feature-ref) })
    none
  )
)

;; Get total project count
(define-read-only (get-project-count)
  (ok (var-get project-counter))
)

;; Get total feature count
(define-read-only (get-total-feature-count)
  (ok (var-get feature-counter))
)

;; Get project's feature count
(define-read-only (get-project-feature-count (project-id uint))
  (ok (get-feature-count project-id))
)

;; Get project's snapshot count
(define-read-only (get-project-snapshot-count (project-id uint))
  (ok (get-snapshot-count project-id))
)

;; title: mvp-feature-list-inflation-rate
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

