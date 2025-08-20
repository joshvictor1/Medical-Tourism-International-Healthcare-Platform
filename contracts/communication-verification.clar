;; Communication and Verification Contract
;; Manages secure messaging, document verification, and medical visa support

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-MESSAGE-NOT-FOUND (err u501))
(define-constant ERR-DOCUMENT-NOT-FOUND (err u502))
(define-constant ERR-INVALID-INPUT (err u503))
(define-constant ERR-VERIFICATION-FAILED (err u504))
(define-constant ERR-VISA-REQUEST-NOT-FOUND (err u505))
(define-constant ERR-CONTACT-NOT-FOUND (err u506))
(define-constant ERR-INVALID-STATUS (err u507))

;; Data Variables
(define-data-var next-message-id uint u1)
(define-data-var next-document-id uint u1)
(define-data-var next-visa-request-id uint u1)
(define-data-var next-contact-id uint u1)

;; Secure Messages Data Structure
(define-map secure-messages
  { message-id: uint }
  {
    sender: principal,
    recipient: principal,
    treatment-id: uint,
    message-type: (string-ascii 30),
    subject: (string-ascii 100),
    message-hash: (string-ascii 64),
    encryption-key-hash: (string-ascii 64),
    timestamp: uint,
    priority: (string-ascii 20),
    read-status: bool,
    reply-to: (optional uint),
    expiry-date: (optional uint),
    delivery-confirmation: bool
  }
)

;; Document Verification Data Structure
(define-map document-verifications
  { document-id: uint }
  {
    document-type: (string-ascii 50),
    document-hash: (string-ascii 64),
    issuer: (string-ascii 100),
    patient-id: principal,
    verification-status: (string-ascii 20),
    verification-date: (optional uint),
    verifier: (optional principal),
    expiry-date: uint,
    attestation-hash: (string-ascii 64),
    metadata: (string-ascii 300),
    country-code: (string-ascii 10)
  }
)

;; Medical Visa Requests Data Structure
(define-map medical-visa-requests
  { visa-request-id: uint }
  {
    patient-id: principal,
    treatment-id: uint,
    destination-country: (string-ascii 50),
    origin-country: (string-ascii 50),
    visa-type: (string-ascii 30),
    request-date: uint,
    approval-date: (optional uint),
    status: (string-ascii 20),
    supporting-documents: (list 10 uint),
    embassy-reference: (string-ascii 50),
    validity-period: uint,
    sponsor-provider: uint
  }
)

;; Emergency Contacts Data Structure
(define-map emergency-contacts
  { contact-id: uint }
  {
    patient-id: principal,
    contact-type: (string-ascii 30),
    name: (string-ascii 100),
    relationship: (string-ascii 50),
    phone-hash: (string-ascii 64),
    email-hash: (string-ascii 64),
    address-hash: (string-ascii 64),
    country: (string-ascii 50),
    primary-contact: bool,
    medical-authority: bool,
    active: bool
  }
)

;; Travel Coordination Data Structure
(define-map travel-coordination
  { treatment-id: uint }
  {
    patient-id: principal,
    departure-date: uint,
    return-date: uint,
    departure-location: (string-ascii 100),
    destination-location: (string-ascii 100),
    accommodation-details: (string-ascii 200),
    transport-arrangements: (string-ascii 200),
    local-coordinator: (optional uint),
    emergency-plan: (string-ascii 300),
    insurance-coverage: bool,
    status: (string-ascii 20)
  }
)

;; Attestation Records Data Structure
(define-map attestation-records
  { document-id: uint, attester: principal }
  {
    attestation-type: (string-ascii 30),
    attestation-date: uint,
    validity-period: uint,
    attestation-authority: (string-ascii 100),
    digital-signature: (string-ascii 128),
    verification-method: (string-ascii 50),
    confidence-level: uint,
    notes: (string-ascii 200)
  }
)

;; Communication Channels Data Structure
(define-map communication-channels
  { treatment-id: uint }
  {
    participants: (list 10 principal),
    channel-type: (string-ascii 30),
    encryption-level: (string-ascii 20),
    creation-date: uint,
    last-activity: uint,
    status: (string-ascii 20),
    moderator: (optional principal),
    archive-date: (optional uint)
  }
)

;; Notification Preferences Data Structure
(define-map notification-preferences
  { user-id: principal }
  {
    email-notifications: bool,
    sms-notifications: bool,
    push-notifications: bool,
    emergency-only: bool,
    language-preference: (string-ascii 10),
    timezone: (string-ascii 20),
    quiet-hours-start: uint,
    quiet-hours-end: uint
  }
)

;; Read-only functions

;; Get secure message
(define-read-only (get-secure-message (message-id uint))
  (map-get? secure-messages { message-id: message-id })
)

;; Get document verification
(define-read-only (get-document-verification (document-id uint))
  (map-get? document-verifications { document-id: document-id })
)

;; Get medical visa request
(define-read-only (get-medical-visa-request (visa-request-id uint))
  (map-get? medical-visa-requests { visa-request-id: visa-request-id })
)

;; Get emergency contact
(define-read-only (get-emergency-contact (contact-id uint))
  (map-get? emergency-contacts { contact-id: contact-id })
)

;; Get travel coordination
(define-read-only (get-travel-coordination (treatment-id uint))
  (map-get? travel-coordination { treatment-id: treatment-id })
)

;; Get attestation record
(define-read-only (get-attestation-record (document-id uint) (attester principal))
  (map-get? attestation-records { document-id: document-id, attester: attester })
)

;; Get communication channel
(define-read-only (get-communication-channel (treatment-id uint))
  (map-get? communication-channels { treatment-id: treatment-id })
)

;; Get notification preferences
(define-read-only (get-notification-preferences (user-id principal))
  (map-get? notification-preferences { user-id: user-id })
)

;; Check message authorization
(define-read-only (can-access-message (message-id uint) (user principal))
  (match (get-secure-message message-id)
    message-data
      (or
        (is-eq user (get sender message-data))
        (is-eq user (get recipient message-data))
      )
    false
  )
)

;; Get next IDs
(define-read-only (get-next-message-id) (var-get next-message-id))
(define-read-only (get-next-document-id) (var-get next-document-id))
(define-read-only (get-next-visa-request-id) (var-get next-visa-request-id))
(define-read-only (get-next-contact-id) (var-get next-contact-id))

;; Public functions

;; Send secure message
(define-public (send-secure-message
  (recipient principal)
  (treatment-id uint)
  (message-type (string-ascii 30))
  (subject (string-ascii 100))
  (message-hash (string-ascii 64))
  (encryption-key-hash (string-ascii 64))
  (priority (string-ascii 20))
  (expiry-blocks (optional uint))
  (reply-to (optional uint))
)
  (let
    (
      (message-id (var-get next-message-id))
      (current-block block-height)
    )
    ;; Validate input
    (asserts! (> treatment-id u0) ERR-INVALID-INPUT)
    (asserts! (> (len subject) u0) ERR-INVALID-INPUT)
    (asserts! (> (len message-hash) u0) ERR-INVALID-INPUT)

    ;; Create message
    (map-set secure-messages
      { message-id: message-id }
      {
        sender: tx-sender,
        recipient: recipient,
        treatment-id: treatment-id,
        message-type: message-type,
        subject: subject,
        message-hash: message-hash,
        encryption-key-hash: encryption-key-hash,
        timestamp: current-block,
        priority: priority,
        read-status: false,
        reply-to: reply-to,
        expiry-date: (match expiry-blocks
          blocks (some (+ current-block blocks))
          none
        ),
        delivery-confirmation: false
      }
    )

    ;; Increment message ID
    (var-set next-message-id (+ message-id u1))

    (ok message-id)
  )
)

;; Mark message as read
(define-public (mark-message-read (message-id uint))
  (let
    (
      (message-data (unwrap! (get-secure-message message-id) ERR-MESSAGE-NOT-FOUND))
    )
    ;; Check authorization (recipient only)
    (asserts! (is-eq tx-sender (get recipient message-data)) ERR-NOT-AUTHORIZED)

    ;; Mark as read
    (map-set secure-messages
      { message-id: message-id }
      (merge message-data { read-status: true })
    )

    (ok true)
  )
)

;; Submit document for verification
(define-public (submit-document-for-verification
  (document-type (string-ascii 50))
  (document-hash (string-ascii 64))
  (issuer (string-ascii 100))
  (expiry-blocks uint)
  (metadata (string-ascii 300))
  (country-code (string-ascii 10))
)
  (let
    (
      (document-id (var-get next-document-id))
      (current-block block-height)
    )
    ;; Validate input
    (asserts! (> (len document-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len document-hash) u0) ERR-INVALID-INPUT)
    (asserts! (> (len issuer) u0) ERR-INVALID-INPUT)
    (asserts! (> expiry-blocks u0) ERR-INVALID-INPUT)

    ;; Submit document
    (map-set document-verifications
      { document-id: document-id }
      {
        document-type: document-type,
        document-hash: document-hash,
        issuer: issuer,
        patient-id: tx-sender,
        verification-status: "pending",
        verification-date: none,
        verifier: none,
        expiry-date: (+ current-block expiry-blocks),
        attestation-hash: "",
        metadata: metadata,
        country-code: country-code
      }
    )

    ;; Increment document ID
    (var-set next-document-id (+ document-id u1))

    (ok document-id)
  )
)

;; Request medical visa support
(define-public (request-medical-visa-support
  (treatment-id uint)
  (destination-country (string-ascii 50))
  (origin-country (string-ascii 50))
  (visa-type (string-ascii 30))
  (supporting-documents (list 10 uint))
  (validity-period uint)
  (sponsor-provider uint)
)
  (let
    (
      (visa-request-id (var-get next-visa-request-id))
      (current-block block-height)
    )
    ;; Validate input
    (asserts! (> treatment-id u0) ERR-INVALID-INPUT)
    (asserts! (> (len destination-country) u0) ERR-INVALID-INPUT)
    (asserts! (> (len visa-type) u0) ERR-INVALID-INPUT)
    (asserts! (> validity-period u0) ERR-INVALID-INPUT)

    ;; Create visa request
    (map-set medical-visa-requests
      { visa-request-id: visa-request-id }
      {
        patient-id: tx-sender,
        treatment-id: treatment-id,
        destination-country: destination-country,
        origin-country: origin-country,
        visa-type: visa-type,
        request-date: current-block,
        approval-date: none,
        status: "submitted",
        supporting-documents: supporting-documents,
        embassy-reference: "",
        validity-period: validity-period,
        sponsor-provider: sponsor-provider
      }
    )

    ;; Increment visa request ID
    (var-set next-visa-request-id (+ visa-request-id u1))

    (ok visa-request-id)
  )
)

;; Add emergency contact
(define-public (add-emergency-contact
  (contact-type (string-ascii 30))
  (name (string-ascii 100))
  (relationship (string-ascii 50))
  (phone-hash (string-ascii 64))
  (email-hash (string-ascii 64))
  (address-hash (string-ascii 64))
  (country (string-ascii 50))
  (primary-contact bool)
  (medical-authority bool)
)
  (let
    (
      (contact-id (var-get next-contact-id))
    )
    ;; Validate input
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len relationship) u0) ERR-INVALID-INPUT)
    (asserts! (> (len phone-hash) u0) ERR-INVALID-INPUT)

    ;; Add contact
    (map-set emergency-contacts
      { contact-id: contact-id }
      {
        patient-id: tx-sender,
        contact-type: contact-type,
        name: name,
        relationship: relationship,
        phone-hash: phone-hash,
        email-hash: email-hash,
        address-hash: address-hash,
        country: country,
        primary-contact: primary-contact,
        medical-authority: medical-authority,
        active: true
      }
    )

    ;; Increment contact ID
    (var-set next-contact-id (+ contact-id u1))

    (ok contact-id)
  )
)

;; Setup travel coordination
(define-public (setup-travel-coordination
  (treatment-id uint)
  (departure-date uint)
  (return-date uint)
  (departure-location (string-ascii 100))
  (destination-location (string-ascii 100))
  (accommodation-details (string-ascii 200))
  (transport-arrangements (string-ascii 200))
  (emergency-plan (string-ascii 300))
  (local-coordinator (optional uint))
)
  (let
    (
      (current-block block-height)
    )
    ;; Validate input
    (asserts! (> treatment-id u0) ERR-INVALID-INPUT)
    (asserts! (> departure-date current-block) ERR-INVALID-INPUT)
    (asserts! (> return-date departure-date) ERR-INVALID-INPUT)

    ;; Setup coordination
    (map-set travel-coordination
      { treatment-id: treatment-id }
      {
        patient-id: tx-sender,
        departure-date: departure-date,
        return-date: return-date,
        departure-location: departure-location,
        destination-location: destination-location,
        accommodation-details: accommodation-details,
        transport-arrangements: transport-arrangements,
        local-coordinator: local-coordinator,
        emergency-plan: emergency-plan,
        insurance-coverage: false,
        status: "planning"
      }
    )

    (ok true)
  )
)

;; Create communication channel
(define-public (create-communication-channel
  (treatment-id uint)
  (participants (list 10 principal))
  (channel-type (string-ascii 30))
  (encryption-level (string-ascii 20))
  (moderator (optional principal))
)
  (let
    (
      (current-block block-height)
    )
    ;; Validate input
    (asserts! (> treatment-id u0) ERR-INVALID-INPUT)
    (asserts! (> (len participants) u0) ERR-INVALID-INPUT)

    ;; Create channel
    (map-set communication-channels
      { treatment-id: treatment-id }
      {
        participants: participants,
        channel-type: channel-type,
        encryption-level: encryption-level,
        creation-date: current-block,
        last-activity: current-block,
        status: "active",
        moderator: moderator,
        archive-date: none
      }
    )

    (ok true)
  )
)

;; Set notification preferences
(define-public (set-notification-preferences
  (email-notifications bool)
  (sms-notifications bool)
  (push-notifications bool)
  (emergency-only bool)
  (language-preference (string-ascii 10))
  (timezone (string-ascii 20))
  (quiet-hours-start uint)
  (quiet-hours-end uint)
)
  (begin
    ;; Validate input
    (asserts! (< quiet-hours-start u24) ERR-INVALID-INPUT)
    (asserts! (< quiet-hours-end u24) ERR-INVALID-INPUT)

    ;; Set preferences
    (map-set notification-preferences
      { user-id: tx-sender }
      {
        email-notifications: email-notifications,
        sms-notifications: sms-notifications,
        push-notifications: push-notifications,
        emergency-only: emergency-only,
        language-preference: language-preference,
        timezone: timezone,
        quiet-hours-start: quiet-hours-start,
        quiet-hours-end: quiet-hours-end
      }
    )

    (ok true)
  )
)

;; Admin functions

;; Verify document
(define-public (verify-document
  (document-id uint)
  (verification-status (string-ascii 20))
  (attestation-hash (string-ascii 64))
)
  (let
    (
      (document-data (unwrap! (get-document-verification document-id) ERR-DOCUMENT-NOT-FOUND))
      (current-block block-height)
    )
    ;; Check authorization (contract owner only)
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Verify document
    (map-set document-verifications
      { document-id: document-id }
      (merge document-data {
        verification-status: verification-status,
        verification-date: (some current-block),
        verifier: (some tx-sender),
        attestation-hash: attestation-hash
      })
    )

    (ok true)
  )
)

;; Process visa request
(define-public (process-visa-request
  (visa-request-id uint)
  (status (string-ascii 20))
  (embassy-reference (string-ascii 50))
)
  (let
    (
      (visa-data (unwrap! (get-medical-visa-request visa-request-id) ERR-VISA-REQUEST-NOT-FOUND))
      (current-block block-height)
    )
    ;; Check authorization (contract owner only)
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Process request
    (map-set medical-visa-requests
      { visa-request-id: visa-request-id }
      (merge visa-data {
        status: status,
        approval-date: (if (is-eq status "approved") (some current-block) none),
        embassy-reference: embassy-reference
      })
    )

    (ok true)
  )
)

;; Add attestation
(define-public (add-attestation
  (document-id uint)
  (attestation-type (string-ascii 30))
  (validity-blocks uint)
  (attestation-authority (string-ascii 100))
  (digital-signature (string-ascii 128))
  (verification-method (string-ascii 50))
  (confidence-level uint)
  (notes (string-ascii 200))
)
  (let
    (
      (current-block block-height)
    )
    ;; Check authorization (contract owner only)
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Validate input
    (asserts! (> validity-blocks u0) ERR-INVALID-INPUT)
    (asserts! (<= confidence-level u100) ERR-INVALID-INPUT)

    ;; Add attestation
    (map-set attestation-records
      { document-id: document-id, attester: tx-sender }
      {
        attestation-type: attestation-type,
        attestation-date: current-block,
        validity-period: validity-blocks,
        attestation-authority: attestation-authority,
        digital-signature: digital-signature,
        verification-method: verification-method,
        confidence-level: confidence-level,
        notes: notes
      }
    )

    (ok true)
  )
)

;; Update travel status
(define-public (update-travel-status (treatment-id uint) (new-status (string-ascii 20)))
  (let
    (
      (travel-data (unwrap! (get-travel-coordination treatment-id) ERR-INVALID-INPUT))
    )
    ;; Check authorization (patient or contract owner)
    (asserts! (or
      (is-eq tx-sender (get patient-id travel-data))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-NOT-AUTHORIZED)

    ;; Update status
    (map-set travel-coordination
      { treatment-id: treatment-id }
      (merge travel-data { status: new-status })
    )

    (ok true)
  )
)
