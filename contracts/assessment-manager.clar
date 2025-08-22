;; Assessment Manager Contract
;; Manages cybersecurity assessments, user roles, and system orchestration

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ASSESSMENT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-ASSESSMENT-ALREADY-EXISTS (err u103))
(define-constant ERR-INVALID-ROLE (err u104))
(define-constant ERR-ASSESSMENT-COMPLETED (err u105))

;; Role constants
(define-constant ROLE-ADMIN u1)
(define-constant ROLE-AUDITOR u2)
(define-constant ROLE-ANALYST u3)

;; Assessment status constants
(define-constant STATUS-PLANNING u1)
(define-constant STATUS-IN-PROGRESS u2)
(define-constant STATUS-REVIEW u3)
(define-constant STATUS-COMPLETED u4)

;; Data Variables
(define-data-var next-assessment-id uint u1)
(define-data-var total-assessments uint u0)
(define-data-var active-assessments uint u0)

;; Data Maps
(define-map user-roles principal uint)
(define-map assessments uint {
    id: uint,
    name: (string-ascii 100),
    description: (string-ascii 500),
    scope: (string-ascii 200),
    status: uint,
    priority: uint,
    created-by: principal,
    created-at: uint,
    updated-at: uint,
    target-completion: uint,
    compliance-frameworks: (list 10 (string-ascii 20))
})

(define-map assessment-stats uint {
    vulnerabilities-found: uint,
    critical-vulnerabilities: uint,
    high-vulnerabilities: uint,
    medium-vulnerabilities: uint,
    low-vulnerabilities: uint,
    penetration-tests: uint,
    remediation-plans: uint,
    compliance-score: uint
})

;; Initialize contract owner as admin
(map-set user-roles CONTRACT-OWNER ROLE-ADMIN)

;; Private Functions
(define-private (is-authorized (user principal) (required-role uint))
    (let ((user-role (default-to u0 (map-get? user-roles user))))
        (<= required-role user-role)))

(define-private (is-valid-status (status uint))
    (and (>= status STATUS-PLANNING) (<= status STATUS-COMPLETED)))

(define-private (is-valid-priority (priority uint))
    (and (>= priority u1) (<= priority u5)))

(define-private (is-valid-role (role uint))
    (and (>= role ROLE-ANALYST) (<= role ROLE-ADMIN)))

;; Public Functions

;; Role Management
(define-public (assign-role (user principal) (role uint))
    (begin
        (asserts! (is-authorized tx-sender ROLE-ADMIN) ERR-NOT-AUTHORIZED)
        (asserts! (is-valid-role role) ERR-INVALID-ROLE)
        (ok (map-set user-roles user role))))

(define-public (revoke-role (user principal))
    (begin
        (asserts! (is-authorized tx-sender ROLE-ADMIN) ERR-NOT-AUTHORIZED)
        (ok (map-delete user-roles user))))

;; Assessment Management
(define-public (create-assessment
    (name (string-ascii 100))
    (description (string-ascii 500))
    (scope (string-ascii 200))
    (priority uint)
    (target-completion uint)
    (frameworks (list 10 (string-ascii 20))))
    (let ((assessment-id (var-get next-assessment-id)))
        (begin
            (asserts! (is-authorized tx-sender ROLE-AUDITOR) ERR-NOT-AUTHORIZED)
            (asserts! (> (len name) u0) ERR-INVALID-INPUT)
            (asserts! (is-valid-priority priority) ERR-INVALID-INPUT)
            (asserts! (> target-completion block-height) ERR-INVALID-INPUT)

            (map-set assessments assessment-id {
                id: assessment-id,
                name: name,
                description: description,
                scope: scope,
                status: STATUS-PLANNING,
                priority: priority,
                created-by: tx-sender,
                created-at: block-height,
                updated-at: block-height,
                target-completion: target-completion,
                compliance-frameworks: frameworks
            })

            (map-set assessment-stats assessment-id {
                vulnerabilities-found: u0,
                critical-vulnerabilities: u0,
                high-vulnerabilities: u0,
                medium-vulnerabilities: u0,
                low-vulnerabilities: u0,
                penetration-tests: u0,
                remediation-plans: u0,
                compliance-score: u0
            })

            (var-set next-assessment-id (+ assessment-id u1))
            (var-set total-assessments (+ (var-get total-assessments) u1))
            (var-set active-assessments (+ (var-get active-assessments) u1))

            (print {event: "assessment-created", assessment-id: assessment-id, created-by: tx-sender})
            (ok assessment-id))))

(define-public (update-assessment-status (assessment-id uint) (new-status uint))
    (let ((assessment (unwrap! (map-get? assessments assessment-id) ERR-ASSESSMENT-NOT-FOUND)))
        (begin
            (asserts! (is-authorized tx-sender ROLE-AUDITOR) ERR-NOT-AUTHORIZED)
            (asserts! (is-valid-status new-status) ERR-INVALID-INPUT)
            (asserts! (not (is-eq (get status assessment) STATUS-COMPLETED)) ERR-ASSESSMENT-COMPLETED)

            (map-set assessments assessment-id
                (merge assessment {
                    status: new-status,
                    updated-at: block-height
                }))

            (if (is-eq new-status STATUS-COMPLETED)
                (var-set active-assessments (- (var-get active-assessments) u1))
                true)

            (print {event: "assessment-status-updated", assessment-id: assessment-id, new-status: new-status})
            (ok true))))

(define-public (update-assessment-stats
    (assessment-id uint)
    (vulnerabilities uint)
    (critical uint)
    (high uint)
    (medium uint)
    (low uint)
    (pen-tests uint)
    (remediation-plans uint)
    (compliance-score uint))
    (begin
        (asserts! (is-authorized tx-sender ROLE-ANALYST) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? assessments assessment-id)) ERR-ASSESSMENT-NOT-FOUND)
        (asserts! (<= compliance-score u100) ERR-INVALID-INPUT)

        (map-set assessment-stats assessment-id {
            vulnerabilities-found: vulnerabilities,
            critical-vulnerabilities: critical,
            high-vulnerabilities: high,
            medium-vulnerabilities: medium,
            low-vulnerabilities: low,
            penetration-tests: pen-tests,
            remediation-plans: remediation-plans,
            compliance-score: compliance-score
        })

        (print {event: "assessment-stats-updated", assessment-id: assessment-id})
        (ok true)))

;; Read-only Functions
(define-read-only (get-user-role (user principal))
    (default-to u0 (map-get? user-roles user)))

(define-read-only (get-assessment (assessment-id uint))
    (map-get? assessments assessment-id))

(define-read-only (get-assessment-stats (assessment-id uint))
    (map-get? assessment-stats assessment-id))

(define-read-only (get-system-stats)
    {
        total-assessments: (var-get total-assessments),
        active-assessments: (var-get active-assessments),
        next-assessment-id: (var-get next-assessment-id)
    })

(define-read-only (is-assessment-owner (assessment-id uint) (user principal))
    (match (map-get? assessments assessment-id)
        assessment (is-eq (get created-by assessment) user)
        false))

(define-read-only (can-access-assessment (assessment-id uint) (user principal))
    (or
        (is-authorized user ROLE-ADMIN)
        (is-assessment-owner assessment-id user)
        (is-authorized user ROLE-AUDITOR)))
