;; EcycleX - Blockchain E-Waste Recycling Rewards
;; A decentralized platform incentivizing proper electronic waste disposal

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-not-registered (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-invalid-weight (err u105))
(define-constant err-ewaste-not-found (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-not-verified (err u108))
(define-constant err-already-completed (err u109))
(define-constant err-insufficient-rewards (err u110))
(define-constant err-invalid-status (err u111))
(define-constant err-invalid-category (err u112))
(define-constant err-invalid-condition (err u113))
(define-constant err-center-not-authorized (err u114))
(define-constant err-self-verification (err u115))

;; Device categories (1-10)
(define-constant category-smartphone u1)
(define-constant category-laptop u2)
(define-constant category-tablet u3)
(define-constant category-desktop u4)
(define-constant category-monitor u5)
(define-constant category-keyboard u6)
(define-constant category-mouse u7)
(define-constant category-printer u8)
(define-constant category-battery u9)
(define-constant category-other u10)

;; Device conditions (1-3)
(define-constant condition-working u1)
(define-constant condition-damaged u2)
(define-constant condition-broken u3)

;; Recycling status (1-4)
(define-constant status-submitted u1)
(define-constant status-verified u2)
(define-constant status-completed u3)
(define-constant status-cancelled u4)

;; Reward multipliers (in basis points, 10000 = 1x)
(define-constant base-reward-per-kg u10000)
(define-constant multiplier-working u15000)
(define-constant multiplier-damaged u10000)
(define-constant multiplier-broken u5000)

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-recycling-centers uint u0)
(define-data-var total-ewaste-items uint u0)
(define-data-var total-recycled-weight uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var platform-active bool true)

;; Data Maps

;; User registration and tracking
(define-map users
    principal
    {
        registered-at: uint,
        total-items-recycled: uint,
        total-weight-recycled: uint,
        total-rewards-earned: uint,
        reward-balance: uint,
        is-active: bool
    }
)

;; Recycling center registration
(define-map recycling-centers
    principal
    {
        name: (string-ascii 50),
        location: (string-ascii 100),
        registered-at: uint,
        authorized: bool,
        total-processed: uint,
        total-weight-processed: uint
    }
)

;; E-waste item tracking
(define-map ewaste-items
    uint
    {
        owner: principal,
        category: uint,
        condition: uint,
        weight: uint,
        description: (string-ascii 200),
        submitted-at: uint,
        verified-by: (optional principal),
        verified-at: (optional uint),
        completed-at: (optional uint),
        status: uint,
        reward-amount: uint
    }
)

;; User's e-waste history
(define-map user-ewaste-list
    { user: principal, index: uint }
    uint
)

;; Track user's total items count
(define-map user-item-count
    principal
    uint
)

;; Recycling center processing history
(define-map center-processing-list
    { center: principal, index: uint }
    uint
)

;; Track center's total processing count
(define-map center-processing-count
    principal
    uint
)

;; Private Functions

;; Calculate reward based on category, condition, and weight
(define-private (calculate-reward (category uint) (condition uint) (weight uint))
    (let
        (
            (base-reward (* weight base-reward-per-kg))
            (condition-multiplier 
                (if (is-eq condition condition-working)
                    multiplier-working
                    (if (is-eq condition condition-damaged)
                        multiplier-damaged
                        multiplier-broken
                    )
                )
            )
            (category-bonus 
                (if (is-eq category category-battery)
                    u12000
                    (if (is-eq category category-laptop)
                        u11000
                        (if (is-eq category category-desktop)
                            u11000
                            u10000
                        )
                    )
                )
            )
        )
        (/ (* (* base-reward condition-multiplier) category-bonus) u100000000)
    )
)

;; Validate category
(define-private (is-valid-category (category uint))
    (and (>= category u1) (<= category u10))
)

;; Validate condition
(define-private (is-valid-condition (condition uint))
    (and (>= condition u1) (<= condition u3))
)

;; Public Functions

;; Register as a user
(define-public (register-user)
    (let
        (
            (caller tx-sender)
            (existing-user (map-get? users caller))
        )
        (asserts! (var-get platform-active) err-not-authorized)
        (asserts! (is-none existing-user) err-already-registered)
        (map-set users caller {
            registered-at: stacks-block-height,
            total-items-recycled: u0,
            total-weight-recycled: u0,
            total-rewards-earned: u0,
            reward-balance: u0,
            is-active: true
        })
        (var-set total-users (+ (var-get total-users) u1))
        (ok true)
    )
)

;; Register as a recycling center
(define-public (register-recycling-center (name (string-ascii 50)) (location (string-ascii 100)))
    (let
        (
            (caller tx-sender)
            (existing-center (map-get? recycling-centers caller))
        )
        (asserts! (var-get platform-active) err-not-authorized)
        (asserts! (is-none existing-center) err-already-registered)
        (asserts! (> (len name) u0) err-invalid-amount)
        (asserts! (> (len location) u0) err-invalid-amount)
        (map-set recycling-centers caller {
            name: name,
            location: location,
            registered-at: stacks-block-height,
            authorized: false,
            total-processed: u0,
            total-weight-processed: u0
        })
        (var-set total-recycling-centers (+ (var-get total-recycling-centers) u1))
        (ok true)
    )
)

;; Authorize a recycling center (owner only)
(define-public (authorize-recycling-center (center principal))
    (let
        (
            (center-data (unwrap! (map-get? recycling-centers center) err-not-registered))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set recycling-centers center (merge center-data { authorized: true }))
        (ok true)
    )
)

;; Register e-waste for recycling
(define-public (register-ewaste 
    (category uint) 
    (condition uint) 
    (weight uint) 
    (description (string-ascii 200))
)
    (let
        (
            (caller tx-sender)
            (user-data (unwrap! (map-get? users caller) err-not-registered))
            (item-id (+ (var-get total-ewaste-items) u1))
            (reward (calculate-reward category condition weight))
            (user-item-index (default-to u0 (map-get? user-item-count caller)))
        )
        (asserts! (var-get platform-active) err-not-authorized)
        (asserts! (get is-active user-data) err-not-authorized)
        (asserts! (is-valid-category category) err-invalid-category)
        (asserts! (is-valid-condition condition) err-invalid-condition)
        (asserts! (> weight u0) err-invalid-weight)
        
        ;; Create e-waste item
        (map-set ewaste-items item-id {
            owner: caller,
            category: category,
            condition: condition,
            weight: weight,
            description: description,
            submitted-at: stacks-block-height,
            verified-by: none,
            verified-at: none,
            completed-at: none,
            status: status-submitted,
            reward-amount: reward
        })
        
        ;; Add to user's list
        (map-set user-ewaste-list { user: caller, index: user-item-index } item-id)
        (map-set user-item-count caller (+ user-item-index u1))
        
        ;; Update counters
        (var-set total-ewaste-items item-id)
        
        (ok item-id)
    )
)

;; Verify e-waste (recycling center only)
(define-public (verify-ewaste (item-id uint))
    (let
        (
            (caller tx-sender)
            (center-data (unwrap! (map-get? recycling-centers caller) err-not-registered))
            (item-data (unwrap! (map-get? ewaste-items item-id) err-ewaste-not-found))
            (center-proc-index (default-to u0 (map-get? center-processing-count caller)))
        )
        (asserts! (var-get platform-active) err-not-authorized)
        (asserts! (get authorized center-data) err-center-not-authorized)
        (asserts! (is-eq (get status item-data) status-submitted) err-already-verified)
        (asserts! (not (is-eq caller (get owner item-data))) err-self-verification)
        
        ;; Update item status
        (map-set ewaste-items item-id (merge item-data {
            verified-by: (some caller),
            verified-at: (some stacks-block-height),
            status: status-verified
        }))
        
        ;; Add to center's processing list
        (map-set center-processing-list { center: caller, index: center-proc-index } item-id)
        (map-set center-processing-count caller (+ center-proc-index u1))
        
        (ok true)
    )
)

;; Complete recycling and distribute rewards
(define-public (complete-recycling (item-id uint))
    (let
        (
            (caller tx-sender)
            (center-data (unwrap! (map-get? recycling-centers caller) err-not-registered))
            (item-data (unwrap! (map-get? ewaste-items item-id) err-ewaste-not-found))
            (owner (get owner item-data))
            (user-data (unwrap! (map-get? users owner) err-not-registered))
            (reward-amount (get reward-amount item-data))
            (item-weight (get weight item-data))
        )
        (asserts! (var-get platform-active) err-not-authorized)
        (asserts! (get authorized center-data) err-center-not-authorized)
        (asserts! (is-eq (get status item-data) status-verified) err-not-verified)
        (asserts! (is-eq (some caller) (get verified-by item-data)) err-not-authorized)
        
        ;; Update item status
        (map-set ewaste-items item-id (merge item-data {
            completed-at: (some stacks-block-height),
            status: status-completed
        }))
        
        ;; Update user rewards
        (map-set users owner (merge user-data {
            total-items-recycled: (+ (get total-items-recycled user-data) u1),
            total-weight-recycled: (+ (get total-weight-recycled user-data) item-weight),
            total-rewards-earned: (+ (get total-rewards-earned user-data) reward-amount),
            reward-balance: (+ (get reward-balance user-data) reward-amount)
        }))
        
        ;; Update center stats
        (map-set recycling-centers caller (merge center-data {
            total-processed: (+ (get total-processed center-data) u1),
            total-weight-processed: (+ (get total-weight-processed center-data) item-weight)
        }))
        
        ;; Update platform stats
        (var-set total-recycled-weight (+ (var-get total-recycled-weight) item-weight))
        (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) reward-amount))
        
        (ok reward-amount)
    )
)

;; Claim rewards
(define-public (claim-rewards (amount uint))
    (let
        (
            (caller tx-sender)
            (user-data (unwrap! (map-get? users caller) err-not-registered))
        )
        (asserts! (var-get platform-active) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= (get reward-balance user-data) amount) err-insufficient-rewards)
        
        ;; Update user balance
        (map-set users caller (merge user-data {
            reward-balance: (- (get reward-balance user-data) amount)
        }))
        
        (ok amount)
    )
)

;; Cancel e-waste submission
(define-public (cancel-ewaste (item-id uint))
    (let
        (
            (caller tx-sender)
            (item-data (unwrap! (map-get? ewaste-items item-id) err-ewaste-not-found))
        )
        (asserts! (is-eq caller (get owner item-data)) err-not-authorized)
        (asserts! (is-eq (get status item-data) status-submitted) err-invalid-status)
        
        (map-set ewaste-items item-id (merge item-data {
            status: status-cancelled
        }))
        
        (ok true)
    )
)

;; Toggle platform status (owner only)
(define-public (toggle-platform-status)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set platform-active (not (var-get platform-active)))
        (ok (var-get platform-active))
    )
)

;; Read-Only Functions

;; Get user information
(define-read-only (get-user-info (user principal))
    (ok (map-get? users user))
)

;; Get recycling center information
(define-read-only (get-recycling-center-info (center principal))
    (ok (map-get? recycling-centers center))
)

;; Get e-waste item information
(define-read-only (get-ewaste-info (item-id uint))
    (ok (map-get? ewaste-items item-id))
)

;; Get user's reward balance
(define-read-only (get-user-rewards (user principal))
    (ok (get reward-balance (default-to 
        { 
            registered-at: u0, 
            total-items-recycled: u0, 
            total-weight-recycled: u0, 
            total-rewards-earned: u0, 
            reward-balance: u0, 
            is-active: false 
        } 
        (map-get? users user)
    )))
)

;; Get user's e-waste item by index
(define-read-only (get-user-ewaste-item (user principal) (index uint))
    (ok (map-get? user-ewaste-list { user: user, index: index }))
)

;; Get user's total item count
(define-read-only (get-user-item-count (user principal))
    (ok (default-to u0 (map-get? user-item-count user)))
)

;; Get center's processed item by index
(define-read-only (get-center-processed-item (center principal) (index uint))
    (ok (map-get? center-processing-list { center: center, index: index }))
)

;; Get center's total processing count
(define-read-only (get-center-processing-count (center principal))
    (ok (default-to u0 (map-get? center-processing-count center)))
)

;; Get total platform statistics
(define-read-only (get-platform-stats)
    (ok {
        total-users: (var-get total-users),
        total-recycling-centers: (var-get total-recycling-centers),
        total-ewaste-items: (var-get total-ewaste-items),
        total-recycled-weight: (var-get total-recycled-weight),
        total-rewards-distributed: (var-get total-rewards-distributed),
        platform-active: (var-get platform-active)
    })
)

;; Get reward calculation preview
(define-read-only (preview-reward (category uint) (condition uint) (weight uint))
    (begin
        (asserts! (is-valid-category category) err-invalid-category)
        (asserts! (is-valid-condition condition) err-invalid-condition)
        (asserts! (> weight u0) err-invalid-weight)
        (ok (calculate-reward category condition weight))
    )
)

;; Check if user is registered
(define-read-only (is-user-registered (user principal))
    (ok (is-some (map-get? users user)))
)

;; Check if recycling center is authorized
(define-read-only (is-center-authorized (center principal))
    (ok (get authorized (default-to 
        { 
            name: "", 
            location: "", 
            registered-at: u0, 
            authorized: false, 
            total-processed: u0, 
            total-weight-processed: u0 
        } 
        (map-get? recycling-centers center)
    )))
)

