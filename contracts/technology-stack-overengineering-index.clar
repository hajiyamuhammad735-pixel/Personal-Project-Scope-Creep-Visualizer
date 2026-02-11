;; Technology Stack Overengineering Index Contract
;; Tracks buzzword accumulation: GraphQL, Redis, Kafka, ML, edge computing...

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-duplicate-tech (err u106))

;; Complexity weights for common buzzwords
(define-constant weight-graphql u8)
(define-constant weight-redis u6)
(define-constant weight-kafka u10)
(define-constant weight-ml u12)
(define-constant weight-edge u9)
(define-constant weight-blockchain u15)
(define-constant weight-microservices u11)
(define-constant weight-kubernetes u13)
(define-constant weight-docker u5)
(define-constant weight-default u3)

;; Data Variables
(define-data-var stack-counter uint u0)
(define-data-var technology-counter uint u0)

;; Data Maps

;; Store technology stack information
(define-map stacks
  { stack-id: uint }
  {
    stack-name: (string-ascii 100),
    project-name: (string-ascii 100),
    creator: principal,
    initial-tech-count: uint,
    current-tech-count: uint,
    total-complexity-score: uint,
    created-at: uint,
    last-updated: uint,
    overengineering-level: (string-ascii 20)
  }
)

;; Store individual technologies
(define-map technologies
  { technology-id: uint }
  {
    stack-id: uint,
    tech-name: (string-ascii 100),
    complexity-weight: uint,
    added-by: principal,
    added-at: uint,
    is-buzzword: bool,
    justification: (string-ascii 300)
  }
)

;; Map stack to technology IDs
(define-map stack-technologies
  { stack-id: uint, tech-index: uint }
  { technology-id: uint }
)

;; Track technology count per stack
(define-map stack-tech-counts
  { stack-id: uint }
  { count: uint }
)

;; Prevent duplicate technologies in same stack
(define-map stack-tech-names
  { stack-id: uint, tech-name: (string-ascii 100) }
  { exists: bool }
)

;; Store overengineering index snapshots
(define-map index-snapshots
  { stack-id: uint, snapshot-id: uint }
  {
    tech-count: uint,
    complexity-score: uint,
    overengineering-index: uint,
    timestamp: uint
  }
)

;; Track snapshot count per stack
(define-map stack-snapshot-counts
  { stack-id: uint }
  { count: uint }
)

;; Private Functions

;; Get complexity weight for known buzzwords
(define-private (get-buzzword-weight (tech-name (string-ascii 100)))
  (if (or (is-eq tech-name "GraphQL") (is-eq tech-name "graphql"))
    weight-graphql
    (if (or (is-eq tech-name "Redis") (is-eq tech-name "redis"))
      weight-redis
      (if (or (is-eq tech-name "Kafka") (is-eq tech-name "kafka"))
        weight-kafka
        (if (or (is-eq tech-name "ML") (is-eq tech-name "MachineLearning"))
          weight-ml
          (if (or (is-eq tech-name "EdgeComputing") (is-eq tech-name "edge"))
            weight-edge
            (if (or (is-eq tech-name "Blockchain") (is-eq tech-name "blockchain"))
              weight-blockchain
              (if (or (is-eq tech-name "Microservices") (is-eq tech-name "microservices"))
                weight-microservices
                (if (or (is-eq tech-name "Kubernetes") (is-eq tech-name "k8s"))
                  weight-kubernetes
                  (if (or (is-eq tech-name "Docker") (is-eq tech-name "docker"))
                    weight-docker
                    weight-default
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Check if technology name is a known buzzword
(define-private (is-known-buzzword (tech-name (string-ascii 100)))
  (or
    (or (is-eq tech-name "GraphQL") (is-eq tech-name "graphql"))
    (or (is-eq tech-name "Redis") (is-eq tech-name "redis"))
    (or (is-eq tech-name "Kafka") (is-eq tech-name "kafka"))
    (or (is-eq tech-name "ML") (is-eq tech-name "MachineLearning"))
    (or (is-eq tech-name "EdgeComputing") (is-eq tech-name "edge"))
    (or (is-eq tech-name "Blockchain") (is-eq tech-name "blockchain"))
    (or (is-eq tech-name "Microservices") (is-eq tech-name "microservices"))
    (or (is-eq tech-name "Kubernetes") (is-eq tech-name "k8s"))
    (or (is-eq tech-name "Docker") (is-eq tech-name "docker"))
  )
)

;; Calculate overengineering index based on complexity score and tech count
(define-private (calculate-overengineering-index (tech-count uint) (complexity-score uint))
  (if (is-eq tech-count u0)
    u0
    (* complexity-score tech-count)
  )
)

;; Get technology count for stack
(define-private (get-tech-count (stack-id uint))
  (default-to 
    u0 
    (get count (map-get? stack-tech-counts { stack-id: stack-id }))
  )
)

;; Get snapshot count for stack
(define-private (get-snapshot-count (stack-id uint))
  (default-to 
    u0 
    (get count (map-get? stack-snapshot-counts { stack-id: stack-id }))
  )
)

;; Determine overengineering level based on index
(define-private (determine-overengineering-level (index uint))
  (if (< index u50)
    "minimal"
    (if (< index u150)
      "moderate"
      (if (< index u300)
        "high"
        (if (< index u500)
          "severe"
          "critical"
        )
      )
    )
  )
)

;; Public Functions

;; Register a new technology stack
(define-public (register-stack
    (stack-name (string-ascii 100))
    (project-name (string-ascii 100))
    (initial-tech-count uint)
  )
  (let
    (
      (new-stack-id (+ (var-get stack-counter) u1))
      (current-block stacks-block-height)
    )
    ;; Validate input
    (asserts! (> (len stack-name) u0) err-invalid-input)
    (asserts! (> (len project-name) u0) err-invalid-input)
    (asserts! (> initial-tech-count u0) err-invalid-input)
    
    ;; Store stack
    (map-set stacks
      { stack-id: new-stack-id }
      {
        stack-name: stack-name,
        project-name: project-name,
        creator: tx-sender,
        initial-tech-count: initial-tech-count,
        current-tech-count: initial-tech-count,
        total-complexity-score: u0,
        created-at: current-block,
        last-updated: current-block,
        overengineering-level: "minimal"
      }
    )
    
    ;; Initialize tech count
    (map-set stack-tech-counts
      { stack-id: new-stack-id }
      { count: u0 }
    )
    
    ;; Initialize snapshot count
    (map-set stack-snapshot-counts
      { stack-id: new-stack-id }
      { count: u0 }
    )
    
    ;; Update counter
    (var-set stack-counter new-stack-id)
    
    (ok new-stack-id)
  )
)

;; Add a technology to a stack
(define-public (add-technology
    (stack-id uint)
    (tech-name (string-ascii 100))
    (justification (string-ascii 300))
  )
  (let
    (
      (stack (unwrap! (map-get? stacks { stack-id: stack-id }) err-not-found))
      (new-technology-id (+ (var-get technology-counter) u1))
      (current-tech-count (get-tech-count stack-id))
      (new-tech-count (+ current-tech-count u1))
      (complexity-weight (get-buzzword-weight tech-name))
      (is-buzzword (is-known-buzzword tech-name))
      (new-complexity-score (+ (get total-complexity-score stack) complexity-weight))
      (current-block stacks-block-height)
    )
    ;; Validate input
    (asserts! (> (len tech-name) u0) err-invalid-input)
    
    ;; Check for duplicate technology
    (asserts! 
      (is-none (map-get? stack-tech-names { stack-id: stack-id, tech-name: tech-name }))
      err-duplicate-tech
    )
    
    ;; Mark technology name as used
    (map-set stack-tech-names
      { stack-id: stack-id, tech-name: tech-name }
      { exists: true }
    )
    
    ;; Store technology
    (map-set technologies
      { technology-id: new-technology-id }
      {
        stack-id: stack-id,
        tech-name: tech-name,
        complexity-weight: complexity-weight,
        added-by: tx-sender,
        added-at: current-block,
        is-buzzword: is-buzzword,
        justification: justification
      }
    )
    
    ;; Link technology to stack
    (map-set stack-technologies
      { stack-id: stack-id, tech-index: current-tech-count }
      { technology-id: new-technology-id }
    )
    
    ;; Update tech count
    (map-set stack-tech-counts
      { stack-id: stack-id }
      { count: new-tech-count }
    )
    
    ;; Calculate new overengineering level
    (let
      (
        (new-index (calculate-overengineering-index new-tech-count new-complexity-score))
        (new-level (determine-overengineering-level new-index))
      )
      ;; Update stack
      (map-set stacks
        { stack-id: stack-id }
        (merge stack {
          current-tech-count: (+ (get current-tech-count stack) u1),
          total-complexity-score: new-complexity-score,
          last-updated: current-block,
          overengineering-level: new-level
        })
      )
    )
    
    ;; Update technology counter
    (var-set technology-counter new-technology-id)
    
    (ok new-technology-id)
  )
)

;; Create overengineering index snapshot
(define-public (create-index-snapshot (stack-id uint))
  (let
    (
      (stack (unwrap! (map-get? stacks { stack-id: stack-id }) err-not-found))
      (snapshot-count (get-snapshot-count stack-id))
      (new-snapshot-id (+ snapshot-count u1))
      (tech-count (get current-tech-count stack))
      (complexity-score (get total-complexity-score stack))
      (overengineering-index (calculate-overengineering-index tech-count complexity-score))
      (current-block stacks-block-height)
    )
    ;; Store snapshot
    (map-set index-snapshots
      { stack-id: stack-id, snapshot-id: new-snapshot-id }
      {
        tech-count: tech-count,
        complexity-score: complexity-score,
        overengineering-index: overengineering-index,
        timestamp: current-block
      }
    )
    
    ;; Update snapshot count
    (map-set stack-snapshot-counts
      { stack-id: stack-id }
      { count: new-snapshot-id }
    )
    
    (ok {
      snapshot-id: new-snapshot-id,
      overengineering-index: overengineering-index,
      tech-count: tech-count,
      complexity-score: complexity-score
    })
  )
)

;; Update stack overengineering level
(define-public (update-overengineering-level (stack-id uint))
  (let
    (
      (stack (unwrap! (map-get? stacks { stack-id: stack-id }) err-not-found))
      (tech-count (get current-tech-count stack))
      (complexity-score (get total-complexity-score stack))
      (new-index (calculate-overengineering-index tech-count complexity-score))
      (new-level (determine-overengineering-level new-index))
    )
    ;; Update level
    (map-set stacks
      { stack-id: stack-id }
      (merge stack {
        overengineering-level: new-level,
        last-updated: stacks-block-height
      })
    )
    
    (ok { level: new-level, index: new-index })
  )
)

;; Read-only Functions

;; Get stack details
(define-read-only (get-stack (stack-id uint))
  (map-get? stacks { stack-id: stack-id })
)

;; Get technology details
(define-read-only (get-technology (technology-id uint))
  (map-get? technologies { technology-id: technology-id })
)

;; Get current overengineering index for a stack
(define-read-only (get-current-overengineering-index (stack-id uint))
  (match (map-get? stacks { stack-id: stack-id })
    stack
      (ok (calculate-overengineering-index
        (get current-tech-count stack)
        (get total-complexity-score stack)
      ))
    err-not-found
  )
)

;; Get index snapshot
(define-read-only (get-index-snapshot (stack-id uint) (snapshot-id uint))
  (map-get? index-snapshots { stack-id: stack-id, snapshot-id: snapshot-id })
)

;; Get stack technology by index
(define-read-only (get-stack-technology (stack-id uint) (tech-index uint))
  (match (map-get? stack-technologies { stack-id: stack-id, tech-index: tech-index })
    tech-ref
      (map-get? technologies { technology-id: (get technology-id tech-ref) })
    none
  )
)

;; Get total stack count
(define-read-only (get-stack-count)
  (ok (var-get stack-counter))
)

;; Get total technology count
(define-read-only (get-total-technology-count)
  (ok (var-get technology-counter))
)

;; Get stack's technology count
(define-read-only (get-stack-tech-count (stack-id uint))
  (ok (get-tech-count stack-id))
)

;; Get stack's snapshot count
(define-read-only (get-stack-snapshot-count (stack-id uint))
  (ok (get-snapshot-count stack-id))
)

;; Check if technology exists in stack
(define-read-only (tech-exists-in-stack (stack-id uint) (tech-name (string-ascii 100)))
  (is-some (map-get? stack-tech-names { stack-id: stack-id, tech-name: tech-name }))
)

;; title: technology-stack-overengineering-index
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

