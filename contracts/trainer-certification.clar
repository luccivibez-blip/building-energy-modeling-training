(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u1))
(define-constant ERR-INVALID-PROGRAM (err u2))
(define-constant ERR-ALREADY-ENROLLED (err u3))
(define-constant ERR-NOT-ENROLLED (err u4))
(define-constant ERR-INSUFFICIENT-PROGRESS (err u5))

(define-map programs
  { program-id: uint }
  {
    title: (string-ascii 256),
    description: (string-ascii 512),
    required-modules: uint,
    created-by: principal,
    active: bool
  }
)

(define-map enrollments
  { trainer: principal, program-id: uint }
  {
    enrolled-at: uint,
    modules-completed: uint,
    certified: bool
  }
)

(define-map modules
  { program-id: uint, module-num: uint }
  {
    title: (string-ascii 256),
    duration-hours: uint,
    sequence: uint
  }
)

(define-data-var next-program-id uint u1)

(define-public (create-program (title (string-ascii 256)) (description (string-ascii 512)) (required-modules uint))
  (let ((program-id (var-get next-program-id)))
    (map-set programs { program-id: program-id }
      {
        title: title,
        description: description,
        required-modules: required-modules,
        created-by: tx-sender,
        active: true
      }
    )
    (var-set next-program-id (+ program-id u1))
    (ok program-id)
  )
)

(define-public (enroll-trainer (program-id uint))
  (let ((program (map-get? programs { program-id: program-id })))
    (if (is-none program)
      ERR-INVALID-PROGRAM
      (let ((existing (map-get? enrollments { trainer: tx-sender, program-id: program-id })))
        (if (is-some existing)
          ERR-ALREADY-ENROLLED
          (begin
            (map-set enrollments { trainer: tx-sender, program-id: program-id }
              {
                enrolled-at: burn-block-height,
                modules-completed: u0,
                certified: false
              }
            )
            (ok true)
          )
        )
      )
    )
  )
)

(define-public (complete-module (program-id uint))
  (let ((enrollment (map-get? enrollments { trainer: tx-sender, program-id: program-id })))
    (if (is-none enrollment)
      ERR-NOT-ENROLLED
      (let ((current (unwrap-panic enrollment))
            (program (unwrap-panic (map-get? programs { program-id: program-id })))
            (new-completed (+ (get modules-completed current) u1)))
        (map-set enrollments { trainer: tx-sender, program-id: program-id }
          (merge current { modules-completed: new-completed })
        )
        (ok new-completed)
      )
    )
  )
)

(define-public (grant-certification (program-id uint) (trainer principal))
  (if (not (is-eq tx-sender CONTRACT-OWNER))
    ERR-UNAUTHORIZED
    (let ((enrollment (map-get? enrollments { trainer: trainer, program-id: program-id })))
      (if (is-none enrollment)
        ERR-NOT-ENROLLED
        (let ((current (unwrap-panic enrollment))
              (program (unwrap-panic (map-get? programs { program-id: program-id }))))
          (if (< (get modules-completed current) (get required-modules program))
            ERR-INSUFFICIENT-PROGRESS
            (begin
              (map-set enrollments { trainer: trainer, program-id: program-id }
                (merge current { certified: true })
              )
              (ok true)
            )
          )
        )
      )
    )
  )
)

(define-read-only (get-program (program-id uint))
  (map-get? programs { program-id: program-id })
)

(define-read-only (get-enrollment (trainer principal) (program-id uint))
  (map-get? enrollments { trainer: trainer, program-id: program-id })
)

(define-read-only (is-certified (trainer principal) (program-id uint))
  (match (map-get? enrollments { trainer: trainer, program-id: program-id })
    enrollment (get certified enrollment)
    false
  )
)


;; title: trainer-certification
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

