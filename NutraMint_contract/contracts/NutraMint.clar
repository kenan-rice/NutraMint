;; title: NutraMint
;; version: 1.0.0
;; summary: Nutrition biotech protocol for minting synthetic assets
;; description: A protocol for tracking personalized diet technology, nutrigenomics,
;;              and health food innovation through tokenized synthetic nutrition assets

;; traits
;;

;; token definitions
(define-fungible-token nutra-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-ASSET-NOT-FOUND (err u102))
(define-constant ERR-ASSET-ALREADY-EXISTS (err u103))
(define-constant ERR-INSUFFICIENT-BALANCE (err u104))
(define-constant ERR-INVALID-PROFILE (err u105))
(define-constant ERR-PROFILE-EXISTS (err u106))
(define-constant ERR-PROFILE-NOT-FOUND (err u107))
(define-constant ERR-INVALID-PARAMETERS (err u108))

;; Asset categories for nutrition tracking
(define-constant CATEGORY-VITAMIN u1)
(define-constant CATEGORY-MINERAL u2)
(define-constant CATEGORY-PROTEIN u3)
(define-constant CATEGORY-NUTRIGENOMIC u4)
(define-constant CATEGORY-SUPERFOOD u5)

;; data vars
(define-data-var total-assets-minted uint u0)
(define-data-var total-profiles uint u0)
(define-data-var protocol-paused bool false)
(define-data-var mint-fee uint u1000000) ;; 1 STX in microSTX

;; data maps

;; Synthetic nutrition asset registry
(define-map nutrition-assets
    { asset-id: uint }
    {
        name: (string-ascii 64),
        category: uint,
        creator: principal,
        total-supply: uint,
        metadata-uri: (string-ascii 256),
        active: bool,
        created-at: uint
    }
)

;; User nutrition profiles for personalized tracking
(define-map user-profiles
    { user: principal }
    {
        profile-id: uint,
        dietary-type: (string-ascii 32),
        health-goals: (string-ascii 128),
        genomic-hash: (buff 32),
        created-at: uint,
        updated-at: uint
    }
)

;; User asset holdings
(define-map user-asset-balances
    { user: principal, asset-id: uint }
    { balance: uint }
)

;; Nutrigenomic data records
(define-map nutrigenomic-records
    { user: principal, record-id: uint }
    {
        marker-type: (string-ascii 64),
        data-hash: (buff 32),
        timestamp: uint,
        verified: bool
    }
)

;; User record counter
(define-map user-record-count
    { user: principal }
    { count: uint }
)

;; Protocol administrators
(define-map administrators
    { admin: principal }
    { active: bool }
)

;; public functions

;; Initialize an admin
(define-public (add-administrator (new-admin principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (map-set administrators { admin: new-admin } { active: true }))
    )
)

;; Remove an admin
(define-public (remove-administrator (admin principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (map-set administrators { admin: admin } { active: false }))
    )
)

;; Create a new user nutrition profile
(define-public (create-profile
    (dietary-type (string-ascii 32))
    (health-goals (string-ascii 128))
    (genomic-hash (buff 32)))
    (let
        (
            (profile-id (+ (var-get total-profiles) u1))
            (current-time stacks-block-height)
        )
        (asserts! (is-none (map-get? user-profiles { user: tx-sender })) ERR-PROFILE-EXISTS)
        (asserts! (> (len dietary-type) u0) ERR-INVALID-PARAMETERS)
        (map-set user-profiles
            { user: tx-sender }
            {
                profile-id: profile-id,
                dietary-type: dietary-type,
                health-goals: health-goals,
                genomic-hash: genomic-hash,
                created-at: current-time,
                updated-at: current-time
            }
        )
        (var-set total-profiles profile-id)
        (ok profile-id)
    )
)

;; Update user profile
(define-public (update-profile
    (dietary-type (string-ascii 32))
    (health-goals (string-ascii 128)))
    (let
        (
            (existing-profile (unwrap! (map-get? user-profiles { user: tx-sender }) ERR-PROFILE-NOT-FOUND))
        )
        (map-set user-profiles
            { user: tx-sender }
            (merge existing-profile {
                dietary-type: dietary-type,
                health-goals: health-goals,
                updated-at: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Register a new synthetic nutrition asset
(define-public (register-asset
    (name (string-ascii 64))
    (category uint)
    (metadata-uri (string-ascii 256)))
    (let
        (
            (asset-id (+ (var-get total-assets-minted) u1))
            (current-time stacks-block-height)
        )
        (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)
        (asserts! (is-valid-category category) ERR-INVALID-PARAMETERS)
        (asserts! (> (len name) u0) ERR-INVALID-PARAMETERS)
        (map-set nutrition-assets
            { asset-id: asset-id }
            {
                name: name,
                category: category,
                creator: tx-sender,
                total-supply: u0,
                metadata-uri: metadata-uri,
                active: true,
                created-at: current-time
            }
        )
        (var-set total-assets-minted asset-id)
        (ok asset-id)
    )
)

;; Mint synthetic nutrition tokens for an asset
(define-public (mint-nutrition-tokens (asset-id uint) (amount uint))
    (let
        (
            (asset (unwrap! (map-get? nutrition-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
            (current-balance (default-to { balance: u0 } (map-get? user-asset-balances { user: tx-sender, asset-id: asset-id })))
        )
        (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)
        (asserts! (get active asset) ERR-ASSET-NOT-FOUND)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        ;; Pay mint fee
        (try! (stx-transfer? (var-get mint-fee) tx-sender CONTRACT-OWNER))
        ;; Mint NUTRA tokens
        (try! (ft-mint? nutra-token amount tx-sender))
        ;; Update asset supply
        (map-set nutrition-assets
            { asset-id: asset-id }
            (merge asset { total-supply: (+ (get total-supply asset) amount) })
        )
        ;; Update user balance
        (map-set user-asset-balances
            { user: tx-sender, asset-id: asset-id }
            { balance: (+ (get balance current-balance) amount) }
        )
        (ok amount)
    )
)

;; Transfer nutrition tokens between users
(define-public (transfer-tokens (amount uint) (recipient principal))
    (begin
        (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (ft-transfer? nutra-token amount tx-sender recipient)
    )
)

;; Transfer asset-specific balance
(define-public (transfer-asset-balance (asset-id uint) (amount uint) (recipient principal))
    (let
        (
            (sender-balance (unwrap! (map-get? user-asset-balances { user: tx-sender, asset-id: asset-id }) ERR-INSUFFICIENT-BALANCE))
            (recipient-balance (default-to { balance: u0 } (map-get? user-asset-balances { user: recipient, asset-id: asset-id })))
        )
        (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)
        (asserts! (>= (get balance sender-balance) amount) ERR-INSUFFICIENT-BALANCE)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        ;; Transfer fungible tokens
        (try! (ft-transfer? nutra-token amount tx-sender recipient))
        ;; Update sender balance
        (map-set user-asset-balances
            { user: tx-sender, asset-id: asset-id }
            { balance: (- (get balance sender-balance) amount) }
        )
        ;; Update recipient balance
        (map-set user-asset-balances
            { user: recipient, asset-id: asset-id }
            { balance: (+ (get balance recipient-balance) amount) }
        )
        (ok true)
    )
)

;; Record nutrigenomic data
(define-public (record-nutrigenomic-data
    (marker-type (string-ascii 64))
    (data-hash (buff 32)))
    (let
        (
            (user-count (default-to { count: u0 } (map-get? user-record-count { user: tx-sender })))
            (new-record-id (+ (get count user-count) u1))
        )
        (asserts! (is-some (map-get? user-profiles { user: tx-sender })) ERR-PROFILE-NOT-FOUND)
        (asserts! (> (len marker-type) u0) ERR-INVALID-PARAMETERS)
        (map-set nutrigenomic-records
            { user: tx-sender, record-id: new-record-id }
            {
                marker-type: marker-type,
                data-hash: data-hash,
                timestamp: stacks-block-height,
                verified: false
            }
        )
        (map-set user-record-count
            { user: tx-sender }
            { count: new-record-id }
        )
        (ok new-record-id)
    )
)

;; Verify nutrigenomic record (admin only)
(define-public (verify-nutrigenomic-record (user principal) (record-id uint))
    (let
        (
            (record (unwrap! (map-get? nutrigenomic-records { user: user, record-id: record-id }) ERR-ASSET-NOT-FOUND))
        )
        (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
        (map-set nutrigenomic-records
            { user: user, record-id: record-id }
            (merge record { verified: true })
        )
        (ok true)
    )
)

;; Burn tokens
(define-public (burn-tokens (amount uint))
    (begin
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (ft-burn? nutra-token amount tx-sender)
    )
)

;; Update mint fee (owner only)
(define-public (set-mint-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (var-set mint-fee new-fee)
        (ok true)
    )
)

;; Pause/unpause protocol (owner only)
(define-public (set-protocol-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (var-set protocol-paused paused)
        (ok true)
    )
)

;; Deactivate an asset (creator or admin only)
(define-public (deactivate-asset (asset-id uint))
    (let
        (
            (asset (unwrap! (map-get? nutrition-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
        )
        (asserts! (or (is-eq tx-sender (get creator asset)) (is-admin tx-sender)) ERR-NOT-AUTHORIZED)
        (map-set nutrition-assets
            { asset-id: asset-id }
            (merge asset { active: false })
        )
        (ok true)
    )
)

;; read only functions

;; Get nutrition asset details
(define-read-only (get-asset (asset-id uint))
    (map-get? nutrition-assets { asset-id: asset-id })
)

;; Get user profile
(define-read-only (get-profile (user principal))
    (map-get? user-profiles { user: user })
)

;; Get user asset balance
(define-read-only (get-user-asset-balance (user principal) (asset-id uint))
    (default-to { balance: u0 } (map-get? user-asset-balances { user: user, asset-id: asset-id }))
)

;; Get user token balance
(define-read-only (get-token-balance (user principal))
    (ft-get-balance nutra-token user)
)

;; Get total assets minted
(define-read-only (get-total-assets)
    (var-get total-assets-minted)
)

;; Get total profiles
(define-read-only (get-total-profiles)
    (var-get total-profiles)
)

;; Get mint fee
(define-read-only (get-mint-fee)
    (var-get mint-fee)
)

;; Check if protocol is paused
(define-read-only (is-protocol-paused)
    (var-get protocol-paused)
)

;; Get nutrigenomic record
(define-read-only (get-nutrigenomic-record (user principal) (record-id uint))
    (map-get? nutrigenomic-records { user: user, record-id: record-id })
)

;; Get user record count
(define-read-only (get-user-record-count (user principal))
    (default-to { count: u0 } (map-get? user-record-count { user: user }))
)

;; Get token name
(define-read-only (get-token-name)
    (ok "NutraMint Token")
)

;; Get token symbol
(define-read-only (get-token-symbol)
    (ok "NUTRA")
)

;; Get token decimals
(define-read-only (get-token-decimals)
    (ok u6)
)

;; Get total token supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply nutra-token))
)

;; private functions

;; Check if address is admin
(define-private (is-admin (address principal))
    (or
        (is-eq address CONTRACT-OWNER)
        (default-to false (get active (map-get? administrators { admin: address })))
    )
)

;; Validate category
(define-private (is-valid-category (category uint))
    (or
        (is-eq category CATEGORY-VITAMIN)
        (or
            (is-eq category CATEGORY-MINERAL)
            (or
                (is-eq category CATEGORY-PROTEIN)
                (or
                    (is-eq category CATEGORY-NUTRIGENOMIC)
                    (is-eq category CATEGORY-SUPERFOOD)
                )
            )
        )
    )
)
