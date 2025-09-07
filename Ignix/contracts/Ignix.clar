;; Ignix Fuel Management Contract
;; A fuel depot system for handling fuel deposits, consumption, and crew operations

;; Constants
(define-constant STATION_COMMANDER tx-sender)
(define-constant ERR_CLEARANCE_DENIED (err u300))
(define-constant ERR_FUEL_SHORTAGE (err u301))
(define-constant ERR_INVALID_FUEL_AMOUNT (err u302))
(define-constant ERR_STATION_LOCKDOWN (err u303))
(define-constant ERR_CREW_ALREADY_CERTIFIED (err u304))
(define-constant ERR_CREW_NOT_CERTIFIED (err u305))

;; Data Variables
(define-data-var fuel-storage uint u0)
(define-data-var station-in-lockdown bool false)
(define-data-var total-fuel-deliveries uint u0)
(define-data-var total-fuel-consumed uint u0)

;; Data Maps
(define-map certified-crew principal bool)
(define-map crew-fuel-deliveries principal uint)
(define-map fuel-consumption-log principal uint)

;; Private Functions
(define-private (is-crew-certified (crew-member principal))
  (default-to false (map-get? certified-crew crew-member)))

(define-private (is-station-commander (crew-member principal))
  (is-eq crew-member STATION_COMMANDER))

;; Public Functions

;; Initialize fuel depot (can only be called once by station commander)
(define-public (activate-fuel-depot)
  (begin
    (asserts! (is-station-commander tx-sender) ERR_CLEARANCE_DENIED)
    (map-set certified-crew STATION_COMMANDER true)
    (ok true)))

;; Deliver fuel to station
(define-public (deliver-fuel (fuel-units uint))
  (begin
    (asserts! (> fuel-units u0) ERR_INVALID_FUEL_AMOUNT)
    (asserts! (not (var-get station-in-lockdown)) ERR_STATION_LOCKDOWN)
    (try! (stx-transfer? fuel-units tx-sender (as-contract tx-sender)))
    (var-set fuel-storage (+ (var-get fuel-storage) fuel-units))
    (var-set total-fuel-deliveries (+ (var-get total-fuel-deliveries) fuel-units))
    (map-set crew-fuel-deliveries tx-sender 
      (+ (default-to u0 (map-get? crew-fuel-deliveries tx-sender)) fuel-units))
    (ok fuel-units)))

;; Consume fuel from station (certified crew only)
(define-public (consume-fuel (fuel-units uint))
  (begin
    (asserts! (> fuel-units u0) ERR_INVALID_FUEL_AMOUNT)
    (asserts! (or (is-crew-certified tx-sender) (is-station-commander tx-sender)) ERR_CLEARANCE_DENIED)
    (asserts! (not (var-get station-in-lockdown)) ERR_STATION_LOCKDOWN)
    (asserts! (>= (var-get fuel-storage) fuel-units) ERR_FUEL_SHORTAGE)
    (try! (as-contract (stx-transfer? fuel-units tx-sender tx-sender)))
    (var-set fuel-storage (- (var-get fuel-storage) fuel-units))
    (var-set total-fuel-consumed (+ (var-get total-fuel-consumed) fuel-units))
    (map-set fuel-consumption-log tx-sender 
      (+ (default-to u0 (map-get? fuel-consumption-log tx-sender)) fuel-units))
    (ok fuel-units)))

;; Emergency fuel transfer (station commander only)
(define-public (emergency-fuel-transfer (fuel-units uint) (destination principal))
  (begin
    (asserts! (is-station-commander tx-sender) ERR_CLEARANCE_DENIED)
    (asserts! (> fuel-units u0) ERR_INVALID_FUEL_AMOUNT)
    (asserts! (>= (var-get fuel-storage) fuel-units) ERR_FUEL_SHORTAGE)
    (try! (as-contract (stx-transfer? fuel-units tx-sender destination)))
    (var-set fuel-storage (- (var-get fuel-storage) fuel-units))
    (var-set total-fuel-consumed (+ (var-get total-fuel-consumed) fuel-units))
    (ok fuel-units)))

;; Certify crew member for fuel operations
(define-public (certify-crew-member (crew-member principal))
  (begin
    (asserts! (is-station-commander tx-sender) ERR_CLEARANCE_DENIED)
    (asserts! (not (is-crew-certified crew-member)) ERR_CREW_ALREADY_CERTIFIED)
    (map-set certified-crew crew-member true)
    (ok true)))

;; Revoke crew certification
(define-public (revoke-crew-certification (crew-member principal))
  (begin
    (asserts! (is-station-commander tx-sender) ERR_CLEARANCE_DENIED)
    (asserts! (is-crew-certified crew-member) ERR_CREW_NOT_CERTIFIED)
    (map-delete certified-crew crew-member)
    (ok true)))

;; Initiate/end station lockdown
(define-public (set-station-lockdown (lockdown-active bool))
  (begin
    (asserts! (is-station-commander tx-sender) ERR_CLEARANCE_DENIED)
    (var-set station-in-lockdown lockdown-active)
    (ok lockdown-active)))

;; Read-only Functions

;; Get fuel storage levels
(define-read-only (get-fuel-storage)
  (var-get fuel-storage))

;; Get station status report
(define-read-only (get-station-status)
  {
    fuel-storage: (var-get fuel-storage),
    lockdown: (var-get station-in-lockdown),
    total-deliveries: (var-get total-fuel-deliveries),
    total-consumed: (var-get total-fuel-consumed)
  })

;; Check crew certification status
(define-read-only (check-crew-certification (crew-member principal))
  (is-crew-certified crew-member))

;; Get crew fuel delivery record
(define-read-only (get-crew-deliveries (crew-member principal))
  (default-to u0 (map-get? crew-fuel-deliveries crew-member)))

;; Get crew fuel consumption record
(define-read-only (get-crew-consumption (crew-member principal))
  (default-to u0 (map-get? fuel-consumption-log crew-member)))

;; Get station commander
(define-read-only (get-station-commander)
  STATION_COMMANDER)

;; Check lockdown status
(define-read-only (is-in-lockdown)
  (var-get station-in-lockdown))