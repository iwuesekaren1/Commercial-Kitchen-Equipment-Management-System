;; Maintenance Scheduler Contract
;; Manages maintenance scheduling and service provider coordination

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-MAINTENANCE-NOT-FOUND (err u201))
(define-constant ERR-INVALID-INPUT (err u202))
(define-constant ERR-EQUIPMENT-NOT-FOUND (err u203))
(define-constant ERR-ALREADY-COMPLETED (err u204))

;; Data Variables
(define-data-var next-maintenance-id uint u1)

;; Data Maps
(define-map maintenance-records
  { maintenance-id: uint }
  {
    equipment-id: (string-ascii 50),
    maintenance-type: (string-ascii 50),
    scheduled-date: uint,
    completed-date: (optional uint),
    service-provider: principal,
    cost: uint,
    parts-used: (string-ascii 200),
    notes: (string-ascii 500),
    status: (string-ascii 20),
    next-maintenance-due: (optional uint),
    created-by: principal,
    created-at: uint
  }
)

(define-map equipment-maintenance-history
  { equipment-id: (string-ascii 50) }
  { maintenance-ids: (list 100 uint) }
)

(define-map service-provider-ratings
  { provider: principal }
  {
    total-jobs: uint,
    completed-jobs: uint,
    average-rating: uint,
    total-rating-points: uint
  }
)

(define-map maintenance-schedules
  { equipment-id: (string-ascii 50) }
  {
    last-maintenance: (optional uint),
    next-maintenance: (optional uint),
    maintenance-interval: uint,
    maintenance-type: (string-ascii 50)
  }
)

;; Public Functions

;; Schedule maintenance
(define-public (schedule-maintenance
  (equipment-id (string-ascii 50))
  (maintenance-type (string-ascii 50))
  (scheduled-date uint)
  (service-provider principal)
  (estimated-cost uint))
  (let ((maintenance-id (var-get next-maintenance-id)))
    (asserts! (> (len equipment-id) u0) ERR-INVALID-INPUT)
    (asserts! (> (len maintenance-type) u0) ERR-INVALID-INPUT)
    (asserts! (> scheduled-date block-height) ERR-INVALID-INPUT)

    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      {
        equipment-id: equipment-id,
        maintenance-type: maintenance-type,
        scheduled-date: scheduled-date,
        completed-date: none,
        service-provider: service-provider,
        cost: estimated-cost,
        parts-used: "",
        notes: "",
        status: "scheduled",
        next-maintenance-due: none,
        created-by: tx-sender,
        created-at: block-height
      }
    )

    ;; Add to equipment maintenance history
    (let ((current-history (default-to (list) (get maintenance-ids (map-get? equipment-maintenance-history { equipment-id: equipment-id })))))
      (map-set equipment-maintenance-history
        { equipment-id: equipment-id }
        { maintenance-ids: (unwrap! (as-max-len? (append current-history maintenance-id) u100) ERR-INVALID-INPUT) }
      )
    )

    (var-set next-maintenance-id (+ maintenance-id u1))
    (ok maintenance-id)
  )
)

;; Complete maintenance
(define-public (complete-maintenance
  (maintenance-id uint)
  (actual-cost uint)
  (parts-used (string-ascii 200))
  (notes (string-ascii 500))
  (rating uint)
  (next-maintenance-due (optional uint)))
  (let ((maintenance-data (unwrap! (map-get? maintenance-records { maintenance-id: maintenance-id }) ERR-MAINTENANCE-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get service-provider maintenance-data))
                  (is-eq tx-sender (get created-by maintenance-data))) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status maintenance-data) "scheduled") ERR-ALREADY-COMPLETED)
    (asserts! (<= rating u5) ERR-INVALID-INPUT)
    (asserts! (>= rating u1) ERR-INVALID-INPUT)

    ;; Update maintenance record
    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      (merge maintenance-data {
        completed-date: (some block-height),
        cost: actual-cost,
        parts-used: parts-used,
        notes: notes,
        status: "completed",
        next-maintenance-due: next-maintenance-due
      })
    )

    ;; Update service provider rating
    (let ((provider (get service-provider maintenance-data))
          (current-rating (default-to { total-jobs: u0, completed-jobs: u0, average-rating: u0, total-rating-points: u0 }
                                     (map-get? service-provider-ratings { provider: provider }))))
      (map-set service-provider-ratings
        { provider: provider }
        {
          total-jobs: (+ (get total-jobs current-rating) u1),
          completed-jobs: (+ (get completed-jobs current-rating) u1),
          average-rating: (/ (+ (get total-rating-points current-rating) rating) (+ (get completed-jobs current-rating) u1)),
          total-rating-points: (+ (get total-rating-points current-rating) rating)
        }
      )
    )

    ;; Update maintenance schedule if next maintenance is due
    (match next-maintenance-due
      next-due (map-set maintenance-schedules
                 { equipment-id: (get equipment-id maintenance-data) }
                 {
                   last-maintenance: (some block-height),
                   next-maintenance: (some next-due),
                   maintenance-interval: (- next-due block-height),
                   maintenance-type: (get maintenance-type maintenance-data)
                 })
      (map-set maintenance-schedules
        { equipment-id: (get equipment-id maintenance-data) }
        {
          last-maintenance: (some block-height),
          next-maintenance: none,
          maintenance-interval: u0,
          maintenance-type: (get maintenance-type maintenance-data)
        })
    )

    (ok true)
  )
)

;; Cancel maintenance
(define-public (cancel-maintenance (maintenance-id uint))
  (let ((maintenance-data (unwrap! (map-get? maintenance-records { maintenance-id: maintenance-id }) ERR-MAINTENANCE-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get service-provider maintenance-data))
                  (is-eq tx-sender (get created-by maintenance-data))) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status maintenance-data) "scheduled") ERR-ALREADY-COMPLETED)

    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      (merge maintenance-data { status: "cancelled" })
    )
    (ok true)
  )
)

;; Set maintenance schedule for equipment
(define-public (set-maintenance-schedule
  (equipment-id (string-ascii 50))
  (maintenance-interval uint)
  (maintenance-type (string-ascii 50)))
  (begin
    (asserts! (> maintenance-interval u0) ERR-INVALID-INPUT)
    (asserts! (> (len maintenance-type) u0) ERR-INVALID-INPUT)

    (map-set maintenance-schedules
      { equipment-id: equipment-id }
      {
        last-maintenance: none,
        next-maintenance: (some (+ block-height maintenance-interval)),
        maintenance-interval: maintenance-interval,
        maintenance-type: maintenance-type
      }
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get maintenance record
(define-read-only (get-maintenance-record (maintenance-id uint))
  (map-get? maintenance-records { maintenance-id: maintenance-id })
)

;; Get equipment maintenance history
(define-read-only (get-equipment-maintenance-history (equipment-id (string-ascii 50)))
  (map-get? equipment-maintenance-history { equipment-id: equipment-id })
)

;; Get service provider rating
(define-read-only (get-service-provider-rating (provider principal))
  (map-get? service-provider-ratings { provider: provider })
)

;; Get maintenance schedule
(define-read-only (get-maintenance-schedule (equipment-id (string-ascii 50)))
  (map-get? maintenance-schedules { equipment-id: equipment-id })
)

;; Get next maintenance ID
(define-read-only (get-next-maintenance-id)
  (var-get next-maintenance-id)
)

;; Check if maintenance is overdue
(define-read-only (is-maintenance-overdue (equipment-id (string-ascii 50)))
  (match (map-get? maintenance-schedules { equipment-id: equipment-id })
    schedule (match (get next-maintenance schedule)
               next-due (> block-height next-due)
               false)
    false)
)
