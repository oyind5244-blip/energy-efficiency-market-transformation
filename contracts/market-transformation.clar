(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1001))
(define-constant ERR_INVALID_ID (err u1002))
(define-constant ERR_PROGRAM_FAILED (err u1003))

(define-map market-research-projects
  { project-id: uint }
  {
    research-topic: (string-ascii 128),
    target-market-segment: (string-ascii 64),
    data-collected: uint,
    completion-percentage: uint
  }
)

(define-map stakeholder-engagement-records
  { engagement-id: uint }
  {
    organization: (string-ascii 128),
    engagement-type: (string-ascii 64),
    participants-count: uint,
    impact-score: uint
  }
)

(define-map program-designs
  { program-id: uint }
  {
    program-name: (string-ascii 128),
    target-efficiency-gain: uint,
    estimated-budget: uint,
    status: (string-ascii 32)
  }
)

(define-map impact-measurements
  { measurement-id: uint }
  {
    program-id: uint,
    energy-saved-kwh: uint,
    co2-reduced-tons: uint,
    cost-saved: uint
  }
)

(define-data-var next-project-id uint u0)
(define-data-var next-engagement-id uint u0)
(define-data-var next-program-id uint u0)
(define-data-var next-measurement-id uint u0)
(define-data-var total-research-projects uint u0)
(define-data-var total-energy-saved uint u0)
(define-data-var total-co2-reduced uint u0)

(define-public (initiate-market-research (topic (string-ascii 128)) (segment (string-ascii 64)) (data-points uint))
  (begin
    (asserts! (> data-points u0) (err u1004))
    (let ((project-id (var-get next-project-id)))
      (map-set market-research-projects
        { project-id: project-id }
        {
          research-topic: topic,
          target-market-segment: segment,
          data-collected: data-points,
          completion-percentage: u0
        }
      )
      (var-set next-project-id (+ project-id u1))
      (var-set total-research-projects (+ (var-get total-research-projects) u1))
      (ok project-id)
    )
  )
)

(define-public (record-stakeholder-engagement (organization (string-ascii 128)) (eng-type (string-ascii 64)) (participant-count uint) (impact-score uint))
  (begin
    (asserts! (and (> participant-count u0) (<= impact-score u100)) (err u1005))
    (let ((engagement-id (var-get next-engagement-id)))
      (map-set stakeholder-engagement-records
        { engagement-id: engagement-id }
        {
          organization: organization,
          engagement-type: eng-type,
          participants-count: participant-count,
          impact-score: impact-score
        }
      )
      (var-set next-engagement-id (+ engagement-id u1))
      (ok engagement-id)
    )
  )
)

(define-public (create-program-design (prog-name (string-ascii 128)) (eff-gain-target uint) (budget uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (and (> eff-gain-target u0) (> budget u0)) (err u1006))
    (let ((program-id (var-get next-program-id)))
      (map-set program-designs
        { program-id: program-id }
        {
          program-name: prog-name,
          target-efficiency-gain: eff-gain-target,
          estimated-budget: budget,
          status: "design"
        }
      )
      (var-set next-program-id (+ program-id u1))
      (ok program-id)
    )
  )
)

(define-public (record-program-impact (program-id uint) (energy-saved uint) (co2-reduced uint) (cost-saved uint))
  (begin
    (asserts! (is-some (map-get? program-designs { program-id: program-id })) ERR_INVALID_ID)
    (let ((measurement-id (var-get next-measurement-id)))
      (map-set impact-measurements
        { measurement-id: measurement-id }
        {
          program-id: program-id,
          energy-saved-kwh: energy-saved,
          co2-reduced-tons: co2-reduced,
          cost-saved: cost-saved
        }
      )
      (var-set next-measurement-id (+ measurement-id u1))
      (var-set total-energy-saved (+ (var-get total-energy-saved) energy-saved))
      (var-set total-co2-reduced (+ (var-get total-co2-reduced) co2-reduced))
      (ok measurement-id)
    )
  )
)

(define-read-only (get-market-research-project (project-id uint))
  (map-get? market-research-projects { project-id: project-id })
)

(define-read-only (get-stakeholder-engagement (engagement-id uint))
  (map-get? stakeholder-engagement-records { engagement-id: engagement-id })
)

(define-read-only (get-program-design (program-id uint))
  (map-get? program-designs { program-id: program-id })
)

(define-read-only (get-impact-measurement (measurement-id uint))
  (map-get? impact-measurements { measurement-id: measurement-id })
)

(define-read-only (get-transformation-metrics)
  {
    total-research-projects: (var-get total-research-projects),
    total-stakeholder-engagements: (var-get next-engagement-id),
    total-programs-designed: (var-get next-program-id),
    total-impact-measurements: (var-get next-measurement-id),
    total-energy-saved-kwh: (var-get total-energy-saved),
    total-co2-reduced-tons: (var-get total-co2-reduced)
  }
)

