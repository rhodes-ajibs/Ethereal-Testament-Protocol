;; Ethereal Testament Protocol
;; Enables users to establish and manage posthumous asset distribution on the Stacks blockchain

;; Error codes
(define-constant ERR-FORBIDDEN-INVOCATION (err u100))
(define-constant ERR-TESTAMENT-PREEXISTS (err u101))
(define-constant ERR-TESTAMENT-ABSENT (err u102))
(define-constant ERR-INVALID-BENEFICIARY (err u103))
(define-constant ERR-TESTAMENT-CRYSTALLIZED (err u104))
(define-constant ERR-INADEQUATE-RESERVES (err u105))
(define-constant ERR-INVALID-CHRONOLOGY (err u106))
(define-constant ERR-VOID-APPORTIONMENT (err u107))
(define-constant ERR-INVALID-CUSTODIAN (err u108))
(define-constant ERR-INVALID-ARTIFACT-CATEGORY (err u109))
(define-constant ERR-INVALID-ANNOTATION (err u110))
(define-constant ERR-INVALID-DISTRIBUTION-QUANTUM (err u111))

;; Constants for validation
(define-constant RECOGNIZED-ARTIFACT-CATEGORIES (list 
    "STX"
    "BTC"
    "NFT"
    "DIGITAL-ASSET"
    "PHYSICAL-ASSET"
    "OTHER"
))

(define-constant MAXIMUM-DISTRIBUTION-QUANTUM u100)
(define-constant MINIMUM-DISTRIBUTION-QUANTUM u1)
(define-constant MAXIMUM-CHRONOLOGY-QUANTUM u31536000) ;; 365 days in seconds
(define-constant MINIMUM-CHRONOLOGY-QUANTUM u2592000) ;; 30 days in seconds

;; Data Maps
(define-map testaments
    principal
    {
        activated: bool,
        custodian: principal,
        final-modification: uint,
        crystallized: bool,
        aggregate-distributions: uint
    }
)

(define-map beneficiaries
    { testament-architect: principal, beneficiary-identity: principal }
    {
        apportionment: uint,
        artifact-category: (string-ascii 14),
        annotation: (optional (string-utf8 256))
    }
)

(define-map vitality-beacons
    principal
    {
        final-pulse: uint,
        pulse-cadence: uint
    }
)

;; Define data variables
(define-data-var protocol-sovereign principal tx-sender)
(define-data-var minimum-pulse-cadence uint MINIMUM-CHRONOLOGY-QUANTUM)
(define-data-var maximum-pulse-cadence uint MAXIMUM-CHRONOLOGY-QUANTUM)

;; Private validation functions
(define-private (validate-annotation (datum (optional (string-utf8 256))))
    (match datum
        annotation-string (and 
            (is-some datum)
            (< (len annotation-string) u256)
            (> (len annotation-string) u0)
            (not (is-eq annotation-string u""))
        )
        true
    )
)

(define-private (validate-artifact-category (artifact-category (string-ascii 14)))
    (and
        (not (is-eq artifact-category ""))
        (is-some (index-of RECOGNIZED-ARTIFACT-CATEGORIES artifact-category))
    )
)

(define-private (validate-distribution-quantum (apportionment uint))
    (and 
        (>= apportionment MINIMUM-DISTRIBUTION-QUANTUM)
        (<= apportionment MAXIMUM-DISTRIBUTION-QUANTUM)
    )
)

(define-private (validate-pulse-cadence (cadence uint))
    (and 
        (>= cadence MINIMUM-CHRONOLOGY-QUANTUM)
        (<= cadence MAXIMUM-CHRONOLOGY-QUANTUM)
        (> cadence u0)
    )
)

(define-private (sanitize-string (input (string-utf8 256)))
    (let 
        (
            (default-value u"INVALID")
        )
        (if (> (len input) u0)
            input
            default-value
        )
    )
)

(define-private (sanitize-cadence (cadence uint))
    (if (and (>= cadence MINIMUM-CHRONOLOGY-QUANTUM) (<= cadence MAXIMUM-CHRONOLOGY-QUANTUM))
        cadence
        MINIMUM-CHRONOLOGY-QUANTUM
    )
)

(define-private (sanitize-apportionment (apportionment uint))
    (if (and (>= apportionment MINIMUM-DISTRIBUTION-QUANTUM) (<= apportionment MAXIMUM-DISTRIBUTION-QUANTUM))
        apportionment
        MINIMUM-DISTRIBUTION-QUANTUM
    )
)

;; Public functions

;; Initialize a new testament
(define-public (inaugurate-testament (custodian principal))
    (let
        (
            (architect tx-sender)
        )
        (asserts! (not (is-eq custodian architect)) ERR-INVALID-CUSTODIAN)
        (asserts! (is-none (map-get? testaments architect)) ERR-TESTAMENT-PREEXISTS)
        (ok (map-set testaments
            architect
            {
                activated: true,
                custodian: custodian,
                final-modification: block-height,
                crystallized: false,
                aggregate-distributions: u0
            }
        ))
    )
)

;; Add or update beneficiary with improved input validation
(define-public (designate-beneficiary (beneficiary-identity principal) (apportionment uint) (artifact-category (string-ascii 14)) (annotation (optional (string-utf8 256))))
    (let
        (
            (architect tx-sender)
            (testament-manifest (unwrap! (map-get? testaments architect) ERR-TESTAMENT-ABSENT))
            (current-beneficiary-manifest (map-get? beneficiaries { testament-architect: architect, beneficiary-identity: beneficiary-identity }))
            (current-apportionment (default-to u0 (get apportionment current-beneficiary-manifest)))
            (sanitized-apportionment (sanitize-apportionment apportionment))
            (is-valid-apportionment (validate-distribution-quantum sanitized-apportionment))
        )
        (asserts! (not (is-eq beneficiary-identity architect)) ERR-INVALID-BENEFICIARY)
        (asserts! (not (get crystallized testament-manifest)) ERR-TESTAMENT-CRYSTALLIZED)
        (asserts! is-valid-apportionment ERR-VOID-APPORTIONMENT)
        (asserts! (validate-artifact-category artifact-category) ERR-INVALID-ARTIFACT-CATEGORY)
        (asserts! (validate-annotation annotation) ERR-INVALID-ANNOTATION)
        (asserts! (<= (- (+ (get aggregate-distributions testament-manifest) sanitized-apportionment) current-apportionment) MAXIMUM-DISTRIBUTION-QUANTUM) ERR-INVALID-DISTRIBUTION-QUANTUM)
        
        ;; Update total distributions in testament
        (map-set testaments
            architect
            (merge testament-manifest { 
                aggregate-distributions: (- (+ (get aggregate-distributions testament-manifest) sanitized-apportionment) current-apportionment), 
                final-modification: block-height 
            })
        )
        
        ;; Set beneficiary data
        (ok (map-set beneficiaries
            { testament-architect: architect, beneficiary-identity: beneficiary-identity }
            {
                apportionment: sanitized-apportionment,
                artifact-category: artifact-category,
                annotation: annotation
            }
        ))
    )
)

;; Update vitality status with improved period validation
(define-public (transmit-pulse (optional-cadence (optional uint)))
    (let
        (
            (architect tx-sender)
            (current-temporal-marker block-height)
            (raw-cadence (match optional-cadence
                cadence cadence
                (var-get minimum-pulse-cadence)
            ))
            (sanitized-cadence (sanitize-cadence raw-cadence))
        )
        (asserts! (validate-pulse-cadence sanitized-cadence) ERR-INVALID-CHRONOLOGY)
        
        (ok (map-set vitality-beacons
            architect
            {
                final-pulse: current-temporal-marker,
                pulse-cadence: sanitized-cadence
            }
        ))
    )
)

;; Execute testament
(define-public (crystallize-testament (testament-architect principal))
    (let
        (
            (executor tx-sender)
            (testament-manifest (unwrap! (map-get? testaments testament-architect) ERR-TESTAMENT-ABSENT))
            (vitality-manifest (unwrap! (map-get? vitality-beacons testament-architect) ERR-TESTAMENT-ABSENT))
        )
        (asserts! (is-eq executor (get custodian testament-manifest)) ERR-FORBIDDEN-INVOCATION)
        (asserts! (get activated testament-manifest) ERR-FORBIDDEN-INVOCATION)
        (asserts! (not (get crystallized testament-manifest)) ERR-TESTAMENT-CRYSTALLIZED)
        (asserts! (> block-height (+ (get final-pulse vitality-manifest) (get pulse-cadence vitality-manifest))) ERR-FORBIDDEN-INVOCATION)
        (asserts! (> (get aggregate-distributions testament-manifest) u0) ERR-INVALID-BENEFICIARY)
        
        (ok (map-set testaments
            testament-architect
            (merge testament-manifest { 
                crystallized: true,
                activated: false,
                final-modification: block-height 
            })
        ))
    )
)

;; Deactivate testament
(define-public (nullify-testament)
    (let
        (
            (architect tx-sender)
            (testament-manifest (unwrap! (map-get? testaments architect) ERR-TESTAMENT-ABSENT))
        )
        (asserts! (not (get crystallized testament-manifest)) ERR-TESTAMENT-CRYSTALLIZED)
        (ok (map-set testaments
            architect
            (merge testament-manifest { 
                activated: false,
                final-modification: block-height 
            })
        ))
    )
)

;; Update custodian
(define-public (reassign-custodian (new-custodian principal))
    (let
        (
            (architect tx-sender)
            (testament-manifest (unwrap! (map-get? testaments architect) ERR-TESTAMENT-ABSENT))
        )
        (asserts! (not (is-eq new-custodian architect)) ERR-INVALID-CUSTODIAN)
        (asserts! (not (get crystallized testament-manifest)) ERR-TESTAMENT-CRYSTALLIZED)
        (ok (map-set testaments
            architect
            (merge testament-manifest { 
                custodian: new-custodian,
                final-modification: block-height 
            })
        ))
    )
)

;; Read-only functions

;; Get testament details
(define-read-only (retrieve-testament (architect principal))
    (map-get? testaments architect)
)

;; Get beneficiary details
(define-read-only (retrieve-beneficiary (testament-architect principal) (beneficiary-identity principal))
    (map-get? beneficiaries { testament-architect: testament-architect, beneficiary-identity: beneficiary-identity })
)

;; Check if testament is active
(define-read-only (is-testament-activated (architect principal))
    (match (map-get? testaments architect)
        testament-manifest (and (get activated testament-manifest) (not (get crystallized testament-manifest)))
        false
    )
)

;; Get vitality status
(define-read-only (retrieve-vitality-status (architect principal))
    (map-get? vitality-beacons architect)
)

;; Get valid artifact categories
(define-read-only (retrieve-recognized-artifact-categories)
    RECOGNIZED-ARTIFACT-CATEGORIES
)

;; Calculate time since last pulse
(define-private (chronology-since-final-pulse (architect principal))
    (match (map-get? vitality-beacons architect)
        vitality-manifest (- block-height (get final-pulse vitality-manifest))
        u0
    )
)