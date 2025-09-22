;; CyberSpace Guild Matrix - Decentralized Digital Asset Succession Protocol
;; A sophisticated smart contract system for managing succession protocols 
;; and resource allocation in virtual guild operations on the Stacks blockchain

;; Error codes
(define-constant ERR-ACCESS-DENIED (err u100))
(define-constant ERR-NODE-ALREADY-ONLINE (err u101))
(define-constant ERR-NODE-NOT-FOUND (err u102))
(define-constant ERR-INVALID-ADMIN (err u103))
(define-constant ERR-PROTOCOL-BOOTED (err u104))
(define-constant ERR-INSUFFICIENT-BANDWIDTH (err u105))
(define-constant ERR-INVALID-SESSION-DURATION (err u106))
(define-constant ERR-ZERO-DATA-FLOW (err u107))
(define-constant ERR-INVALID-MODERATOR (err u108))
(define-constant ERR-INVALID-DATA-TYPE (err u109))
(define-constant ERR-INVALID-ACCESS-LOG (err u110))
(define-constant ERR-INVALID-DATA-RATIO (err u111))

;; Constants for validation
(define-constant VALID-DATA-TYPES (list 
    "NEURAL-INTERFACES"
    "QUANTUM-PROCESSORS"
    "DIGITAL-ARTIFACTS"
    "CYBER-TECH"
    "DATA-STREAMS"
    "NETWORK-PROTOCOLS"
))

(define-constant MAX-DATA-RATIO u100)
(define-constant MIN-DATA-RATIO u1)
(define-constant MAX-SESSION-DURATION u31536000) ;; 365 days in seconds
(define-constant MIN-SESSION-DURATION u2592000) ;; 30 days in seconds

;; Data Maps - Core storage structures for CyberSpace operations
(define-map cyberspace-nodes
    principal
    {
        online: bool,
        moderator: principal,
        last-protocol-update: uint,
        protocol-booted: bool,
        total-data-flow: uint
    }
)

(define-map cyberspace-inheritors
    { node-admin: principal, inheritor: principal }
    {
        data-allocation: uint,
        data-type: (string-ascii 14),
        access-log: (optional (string-utf8 256))
    }
)

(define-map cyberspace-admin-records
    principal
    {
        last-logout-time: uint,
        session-cycle: uint
    }
)

;; Define data variables
(define-data-var guild-master principal tx-sender)
(define-data-var minimum-session-cycle uint MIN-SESSION-DURATION)
(define-data-var maximum-session-cycle uint MAX-SESSION-DURATION)

;; Private validation functions
(define-private (validate-access-log (log (optional (string-utf8 256))))
    (match log
        access-entry (and 
            (is-some log)
            (< (len access-entry) u256)
            (> (len access-entry) u0)
            (not (is-eq access-entry u""))
        )
        true
    )
)

(define-private (validate-data-type (data (string-ascii 14)))
    (and
        (not (is-eq data ""))
        (is-some (index-of VALID-DATA-TYPES data))
    )
)

(define-private (validate-data-ratio (flow uint))
    (and 
        (>= flow MIN-DATA-RATIO)
        (<= flow MAX-DATA-RATIO)
    )
)

(define-private (validate-session-duration (session uint))
    (and 
        (>= session MIN-SESSION-DURATION)
        (<= session MAX-SESSION-DURATION)
        (> session u0)
    )
)

(define-private (sanitize-log (input (string-utf8 256)))
    (let 
        (
            (default-log u"INVALID")
        )
        (if (> (len input) u0)
            input
            default-log
        )
    )
)

(define-private (sanitize-cycle (cycle uint))
    (if (and (>= cycle MIN-SESSION-DURATION) (<= cycle MAX-SESSION-DURATION))
        cycle
        MIN-SESSION-DURATION
    )
)

(define-private (sanitize-flow (flow uint))
    (if (and (>= flow MIN-DATA-RATIO) (<= flow MAX-DATA-RATIO))
        flow
        MIN-DATA-RATIO
    )
)

;; Public functions - Core CyberSpace functionality

;; Initialize new guild node with matrix protocol
(define-public (initialize-node (moderator principal))
    (let
        (
            (admin tx-sender)
        )
        (asserts! (not (is-eq moderator admin)) ERR-INVALID-MODERATOR)
        (asserts! (is-none (map-get? cyberspace-nodes admin)) ERR-NODE-ALREADY-ONLINE)
        (ok (map-set cyberspace-nodes
            admin
            {
                online: true,
                moderator: moderator,
                last-protocol-update: block-height,
                protocol-booted: false,
                total-data-flow: u0
            }
        ))
    )
)

;; Register node inheritor with comprehensive input validation
(define-public (register-inheritor (inheritor principal) (flow uint) (data (string-ascii 14)) (log (optional (string-utf8 256))))
    (let
        (
            (admin tx-sender)
            (node-data (unwrap! (map-get? cyberspace-nodes admin) ERR-NODE-NOT-FOUND))
            (current-inheritor-data (map-get? cyberspace-inheritors { node-admin: admin, inheritor: inheritor }))
            (current-flow (default-to u0 (get data-allocation current-inheritor-data)))
            (sanitized-flow (sanitize-flow flow))
            (is-valid-flow (validate-data-ratio sanitized-flow))
        )
        (asserts! (not (is-eq inheritor admin)) ERR-INVALID-ADMIN)
        (asserts! (not (get protocol-booted node-data)) ERR-PROTOCOL-BOOTED)
        (asserts! is-valid-flow ERR-ZERO-DATA-FLOW)
        (asserts! (validate-data-type data) ERR-INVALID-DATA-TYPE)
        (asserts! (validate-access-log log) ERR-INVALID-ACCESS-LOG)
        (asserts! (<= (- (+ (get total-data-flow node-data) sanitized-flow) current-flow) MAX-DATA-RATIO) ERR-INVALID-DATA-RATIO)
        
        ;; Update total data flow in node
        (map-set cyberspace-nodes
            admin
            (merge node-data { 
                total-data-flow: (- (+ (get total-data-flow node-data) sanitized-flow) current-flow), 
                last-protocol-update: block-height
            })
        )
        
        ;; Set inheritor data
        (ok (map-set cyberspace-inheritors
            { node-admin: admin, inheritor: inheritor }
            {
                data-allocation: sanitized-flow,
                data-type: data,
                access-log: log
            }
        ))
    )
)

;; Submit logout report with enhanced session validation
(define-public (submit-logout-report (optional-cycle (optional uint)))
    (let
        (
            (admin tx-sender)
            (current-time block-height)
            (raw-cycle (match optional-cycle
                cycle cycle
                (var-get minimum-session-cycle)
            ))
            (sanitized-cycle (sanitize-cycle raw-cycle))
        )
        (asserts! (validate-session-duration sanitized-cycle) ERR-INVALID-SESSION-DURATION)
        
        (ok (map-set cyberspace-admin-records
            admin
            {
                last-logout-time: current-time,
                session-cycle: sanitized-cycle
            }
        ))
    )
)

;; Execute CyberSpace succession protocol
(define-public (execute-succession-protocol (node-admin principal))
    (let
        (
            (moderator tx-sender)
            (node-data (unwrap! (map-get? cyberspace-nodes node-admin) ERR-NODE-NOT-FOUND))
            (records-data (unwrap! (map-get? cyberspace-admin-records node-admin) ERR-NODE-NOT-FOUND))
        )
        (asserts! (is-eq moderator (get moderator node-data)) ERR-ACCESS-DENIED)
        (asserts! (get online node-data) ERR-ACCESS-DENIED)
        (asserts! (not (get protocol-booted node-data)) ERR-PROTOCOL-BOOTED)
        (asserts! (> block-height (+ (get last-logout-time records-data) (get session-cycle records-data))) ERR-ACCESS-DENIED)
        (asserts! (> (get total-data-flow node-data) u0) ERR-INVALID-ADMIN)
        
        (ok (map-set cyberspace-nodes
            node-admin
            (merge node-data { 
                protocol-booted: true,
                online: false,
                last-protocol-update: block-height
            })
        ))
    )
)

;; Disconnect node from CyberSpace network
(define-public (disconnect-node)
    (let
        (
            (admin tx-sender)
            (node-data (unwrap! (map-get? cyberspace-nodes admin) ERR-NODE-NOT-FOUND))
        )
        (asserts! (not (get protocol-booted node-data)) ERR-PROTOCOL-BOOTED)
        (ok (map-set cyberspace-nodes
            admin
            (merge node-data { 
                online: false,
                last-protocol-update: block-height
            })
        ))
    )
)

;; Update moderator in CyberSpace system
(define-public (update-moderator (new-moderator principal))
    (let
        (
            (admin tx-sender)
            (node-data (unwrap! (map-get? cyberspace-nodes admin) ERR-NODE-NOT-FOUND))
        )
        (asserts! (not (is-eq new-moderator admin)) ERR-INVALID-MODERATOR)
        (asserts! (not (get protocol-booted node-data)) ERR-PROTOCOL-BOOTED)
        (ok (map-set cyberspace-nodes
            admin
            (merge node-data { 
                moderator: new-moderator,
                last-protocol-update: block-height
            })
        ))
    )
)

;; Read-only functions - CyberSpace data access

;; Get node details from CyberSpace registry
(define-read-only (get-node (admin principal))
    (map-get? cyberspace-nodes admin)
)

;; Get inheritor details from CyberSpace system
(define-read-only (get-inheritor (node-admin principal) (inheritor principal))
    (map-get? cyberspace-inheritors { node-admin: node-admin, inheritor: inheritor })
)

;; Check if node is online in CyberSpace network
(define-read-only (is-node-online (admin principal))
    (match (map-get? cyberspace-nodes admin)
        node-data (and (get online node-data) (not (get protocol-booted node-data)))
        false
    )
)

;; Get admin records from CyberSpace monitoring
(define-read-only (get-admin-records (admin principal))
    (map-get? cyberspace-admin-records admin)
)

;; Get valid data types supported by CyberSpace
(define-read-only (get-valid-data-types)
    VALID-DATA-TYPES
)

;; Calculate time since last logout
(define-private (time-since-last-logout (admin principal))
    (match (map-get? cyberspace-admin-records admin)
        records-data (- block-height  (get last-logout-time records-data))
        u0
    )
)