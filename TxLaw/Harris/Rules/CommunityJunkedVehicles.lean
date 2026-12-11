import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 11, Subchapter 11D: junked vehicle abatement and removal

The procedures the Commissioners Court adopted on 8-24-1993 for abating and
removing junked vehicles as public nuisances in unincorporated Harris County,
under former Tex. Rev. Civ. Stat. art. 4477-9a §§ 5.09–5.12 (recodified as
Transportation Code ch. 683, subch. E). Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the vehicle, the notice, the hearing, the appeal.
2. **The text, clause by clause** – scope and staffing (Sec 1), the definitions
   that decide what is a junked vehicle and a public nuisance (Sec 2), the
   prohibition (Sec 3), investigation and the 10-day reinspection (Sec 4), the
   notice and its service (Secs 5, 6), the no-hearing route (Sec 7), the hearing
   (Sec 8), the post-hearing, appeal and post-appellate clocks (Secs 9–11),
   disposal (Sec 12) and the effective date (Sec 13).
3. **Statements and proofs**, including where the text disagrees with itself
   or with Transportation Code §§ 683.071–683.078 as they now read.

Money is in cents; periods in days (hours for the statute's public-property
clock); dates as `yyyymmdd` numbers or day counts as each clause needs.

Findings stated as theorems rather than settled silently:
* "does not have lawfully affixed to it either an unexpired license plate or a
  valid motor vehicle safety inspection certificate" can mean *neither* or *not
  both*; the readings differ for an inoperative car with a current plate and an
  expired sticker (`plate_inspection_readings_differ`). `junkedVehicle` takes
  *neither*.
* The county definition and TN § 683.071 cross: a wrecked, inoperative car with
  a current plate is a county junked vehicle and outside the statute
  (`county_reaches_plated_wreck`); a wrecked but operable car with no plate is a
  statutory junked vehicle and not a county one, since the county demands
  "inoperative" in every case (`state_reaches_operable_wreck`). An inoperable,
  unplated car on private property is junked under the statute after 30 days,
  under the county text at once (`county_needs_no_waiting`).
* Exemptions: the statute's antique is 25 years old, the county's 35 (or built
  in 1925 or before), so a 30-year-old screened collector's car is exempt only
  under the statute (`antique_age_gap`); the statute exempts a dealer's or
  junkyard's vehicle only if orderly, not a health hazard and screened, the
  county text only if lawfully stored (`dealer_exemption_wider`).
* Returned mail: Sec 6.4 continues the matter to "a date not less than 10 days
  after the date of return"; TN § 683.075(d) now says "not earlier than the 11th
  day" (`returned_notice_one_day_short`).
* Hearing date: Sec 8.3 requires the Notice of Hearing at least 10 days before
  the hearing; TN § 683.076(b) requires a hearing requested by the premises
  owner or occupant to be held "not earlier than the 11th day after the date of
  the service of notice". A request and Notice of Hearing on the day of service
  allows a hearing on the 10th day (`hearing_can_precede_state_floor`), and the
  written waiver of Sec 8.3 allows any day.
* Hearing request clock: Sec 5(f) "before the expiration of the 10-day period
  after service"; Sec 8.1 "within 10 days of receipt" (`request_windows_differ`).
* Sec 4.7 reinspects "after the expiration of 10 days" from service; Sec 5(c)
  allows abatement "within 10 days after" service. Both end on day 10, so the
  reinspection on day 10 itself is premature by Sec 4.7 and the owner is still
  in time (`reinspection_after_deadline`).
* After the appeal the Commissioners Court has already found a nuisance
  (Sec 10.9), yet Sec 11.5–11.6 has it decide again "whether or not" there is
  one; and Sec 11.1 (Administrator, 10 days from the appellant's receipt) and
  Sec 12.1 (Investigator, 10 days from receipt by the registered owner, lien
  holder *and* premises owner) each order a post-order inspection
  (`two_post_order_inspections`).
* Sec 11.4 is garbled: "shall determine whether or not a. Estimate the cost ...;
  b. Forward the estimate to the Commissioners Court" repeats Sec 11.3 as if
  the Court forwarded an estimate to itself; it is read as duplicating 11.3.
  Sec 7.4's "The Commissioners Court determining the final disposition shall be
  entered" is read as "The Commissioners Court Order determining ...", as in
  Sec 9.4.
* Unlike Subchapter 11C, Subchapter 11D provides no assessment of costs, no
  administrative fee and no lien (`no_cost_recovery`).

Not modelled: what "inoperative" means beyond a Bool, the bidding procedure of
Sec 12.3 (outside the data), the contractor's "specified time" of Sec 12.4,
which is a parameter. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.CommunityJunkedVehicles

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- What the Sec 2 definitions, and for comparison TN §§ 683.071, 683.077, ask
about a vehicle or part. -/
structure Vehicle where
  /-- Sec 2 Motor vehicle: subject to registration under the Certificate of Title
  Act, or a motorboat, outboard motor or vessel subject to registration. -/
  motorVehicle : Bool := true
  /-- TN § 683.071(a)(1). -/
  selfPropelled : Bool := true
  /-- Sec 2 Junked vehicle (1): inoperative. -/
  inoperative : Bool := false
  /-- Days it has remained inoperable without a break. -/
  inoperableDays : Nat := 0
  /-- Hours it has remained inoperable (TN § 683.071(a)(2)(B)(i)). -/
  inoperableHours : Nat := 0
  /-- An unexpired license plate lawfully affixed. -/
  unexpiredPlate : Bool := false
  /-- A valid safety inspection certificate lawfully affixed. -/
  validInspection : Bool := false
  /-- Wrecked, dismantled, partially dismantled or discarded. -/
  wrecked : Bool := false
  /-- On public property (TN § 683.071(a)(2)(B)(i)). -/
  onPublicProperty : Bool := false
  /-- Exclusion (1): completely enclosed in a building lawfully, not visible from
  the street or other property. -/
  enclosedNotVisible : Bool := false
  /-- Exclusion (2): stored lawfully on private property with the business of a
  licensed vehicle dealer or junkyard. -/
  dealerOrJunkyard : Bool := false
  /-- Model year. -/
  year : Nat := 2000
  /-- Age in years. -/
  age : Nat := 0
  /-- Sec 2 Special interest vehicle: unaltered, preserved by hobbyists for
  historic interest. -/
  specialInterest : Bool := false
  /-- Stored by a collector on the collector's own property. -/
  collectorOwnProperty : Bool := false
  /-- Exclusion (3): vehicle and storage area are a health hazard. -/
  healthHazard : Bool := false
  /-- Screened from ordinary public view by fence, trees, shrubbery or other means. -/
  screened : Bool := false
  /-- TN § 683.077(a)(2)(A): maintained in an orderly manner. -/
  orderly : Bool := false
  /-- Sec 2 Public nuisance: visible from a public place or public right-of-way. -/
  visibleFromPublic : Bool := true
  /-- Sec 1.1: in the unincorporated area. -/
  unincorporated : Bool := true
  deriving DecidableEq, Repr

/-- Those whom Sec 6.1 serves. -/
inductive Party where
  | registeredOwner | lienHolder | premisesOwnerOrOccupant
  deriving DecidableEq, Repr

/-- How a notice is delivered, Sec 6. -/
inductive Service where
  /-- 6.1: certified mail with a 5-day return requested. -/
  | certifiedFiveDay
  /-- 6.2: placed on the vehicle (owner's address unknown). -/
  | onVehicle
  /-- 6.3: hand delivered (owner physically located). -/
  | handDelivered
  | regularMail
  deriving DecidableEq, Repr

/-- The eight items of the Sec 5 notice. -/
structure NoticeContents where
  /-- (a) nature of the nuisance. -/
  nature : Bool
  /-- (b) street address or general description. -/
  address : Bool
  /-- (c) days after service within which it must be removed (the text: 10). -/
  abateWithinDays : Nat
  /-- (d) failure may bring removal by the County. -/
  consequences : Bool
  /-- (e) the offence, fine up to $200, court-ordered removal. -/
  offence : Bool
  /-- (f) right to request a hearing within the period (the text: 10 days after service). -/
  requestWithinDays : Nat
  /-- (g) how to deliver the request. -/
  howToRequest : Bool
  /-- (h) right to appear, present evidence, examine witnesses, argue. -/
  hearingRights : Bool
  deriving DecidableEq, Repr

/-- Officials the procedures name. -/
inductive Official where
  | administrator | hearingExaminer | investigator | peaceOfficer | commissionersCourt
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 1: scope, staffing -/

/-- Sec 1.1: unincorporated areas only. -/
def applies (v : Vehicle) : Bool := v.unincorporated

/-- Sec 1.2: the Order is not penal, but abatement does not preclude prosecution
under former art. 4477-9a § 5.08 (TN §§ 683.072–683.073), nor the reverse, and
leaves a peace officer's authority to remove a vehicle obstructing traffic on
public property. Modelled as independence: each remedy is available whatever
the state of the others. -/
structure Remedies where
  abatement : Bool
  prosecution : Bool
  trafficRemoval : Bool
  deriving DecidableEq, Repr

def remediesIndependent (r : Remedies) : Remedies := r

/-- Sec 1.2: "The provisions of this Order are not penal." -/
def orderIsPenal : Bool := false

/-- Sec 1.3: procedures administered by regularly salaried, full-time county
employees; removal itself may be by any duly authorized person. -/
inductive Task where
  | administer | removal
  deriving DecidableEq, Repr

def mayPerform (t : Task) (fullTimeCountyEmployee authorized : Bool) : Bool :=
  match t with
  | .administer => fullTimeCountyEmployee
  | .removal => authorized

/-- Sec 13: effective September 1, 1993; earlier procedures superseded. -/
def effectiveDate : Nat := 19930901

def inForce (date : Nat) : Bool := effectiveDate ≤ date

/-! ### Sec 2: definitions -/

/-- Sec 2, Antique auto: built in 1925 or before, or at least 35 years old. -/
def antique (v : Vehicle) : Bool := v.year ≤ 1925 || v.age ≥ 35

/-- Sec 2 Junked vehicle (2), plate clause, reading taken: has *neither* an
unexpired plate nor a valid inspection certificate. -/
def lacksPlateAndSticker (v : Vehicle) : Bool := !v.unexpiredPlate && !v.validInspection

/-- The other reading: lacks one or the other. -/
def lacksPlateOrSticker (v : Vehicle) : Bool := !v.unexpiredPlate || !v.validInspection

/-- Sec 2 Junked vehicle, the three exclusions. -/
def excluded (v : Vehicle) : Bool :=
  v.enclosedNotVisible || v.dealerOrJunkyard ||
    ((antique v || v.specialInterest) && v.collectorOwnProperty && !v.healthHazard && v.screened)

/-- Sec 2, Junked vehicle: a motor vehicle that is inoperative and (lacks plate
and sticker, or is wrecked etc., or has been inoperable more than 45 days),
unless excluded. -/
def junkedVehicleWith (plateTest : Vehicle → Bool) (v : Vehicle) : Bool :=
  v.motorVehicle && v.inoperative &&
    (plateTest v || v.wrecked || v.inoperableDays > 45) && !excluded v

def junkedVehicle : Vehicle → Bool := junkedVehicleWith lacksPlateAndSticker

/-- Sec 2, Public nuisance: a junked vehicle visible from a public place or
public right-of-way. -/
def publicNuisance (v : Vehicle) : Bool := junkedVehicle v && v.visibleFromPublic

/-- Sec 3: "A person may not maintain a public nuisance." -/
def violatesSec3 (v : Vehicle) : Bool := applies v && publicNuisance v

/-- TN § 683.071 with § 683.077, for comparison: self-propelled; expired or no
plate; wrecked etc., or inoperable more than 72 hours on public property or 30
days on private; not enclosed; and the dealer, junkyard and collector
exemptions only if orderly, not a health hazard and screened, an antique being
25 years old. -/
def stateJunked (v : Vehicle) : Bool :=
  let inop := v.inoperative &&
    (if v.onPublicProperty then v.inoperableHours > 72 else v.inoperableDays > 30)
  let kept := v.orderly && !v.healthHazard && v.screened
  let exempt := v.enclosedNotVisible ||
    ((v.dealerOrJunkyard || ((v.age ≥ 25 || v.specialInterest) && v.collectorOwnProperty)) && kept)
  v.selfPropelled && !v.unexpiredPlate && (v.wrecked || inop) && !exempt

/-! ### Sec 4: investigation -/

/-- Sec 4.1: Investigators give the Administrator a copy of each completed file;
Sec 4.2–4.3: any person may complain in writing; every complaint recorded. -/
def complaintValid (written filedWithAdministrator : Bool) : Bool :=
  written && filedWithAdministrator

/-- Sec 4.4: an Investigator may enter private land to examine the vehicle,
identify it, and remove or have removed a vehicle that is a public nuisance.
No identification or reasonable-time condition is stated (contrast
Subchapter 11C Sec 4.4). -/
inductive EntryPurpose where
  | examine | identify | remove
  deriving DecidableEq, Repr

def mayEnter (isInvestigator : Bool) (purpose : EntryPurpose) (v : Vehicle) : Bool :=
  isInvestigator && match purpose with
    | .remove => publicNuisance v
    | _ => true

/-- Sec 4.7: reinspection "after the expiration of 10 days" from service. -/
def reinspectAfterDays : Nat := 10

def mayReinspect (served day : Nat) : Bool := served + reinspectAfterDays < day

/-- Where the matter goes, Secs 4.5, 4.8–4.10. -/
inductive Next where
  | close | hearing | ownershipCheck
  deriving DecidableEq, Repr

def afterReinspection (abated hearingRequested : Bool) : Next :=
  if abated then .close else if hearingRequested then .hearing else .ownershipCheck

/-! ### Secs 5–6: notice -/

/-- Sec 5(c), (f): ten days after service. -/
def noticePeriod : Nat := 10

def NoticeContents.complete (n : NoticeContents) : Bool :=
  n.nature && n.address && n.abateWithinDays == noticePeriod && n.consequences && n.offence &&
    n.requestWithinDays == noticePeriod && n.howToRequest && n.hearingRights

/-- Sec 5(c): the owner is in time on any day up to service + 10. -/
def abatedInTime (served day : Nat) : Bool := day ≤ served + noticePeriod

/-- Sec 5(e) (TN § 683.073(b)): the offence is a fine of not more than $200 (cents). -/
def maxFine : Nat := 200_00

/-- Sec 6.1: all three are sent notice. -/
def servedParties : List Party := [.registeredOwner, .lienHolder, .premisesOwnerOrOccupant]

/-- Sec 6.1–6.3: certified mail with five-day return to everyone; for the
registered owner also placing on the vehicle if the address is unknown, or
hand delivery if the owner is physically located. -/
def serviceValid (p : Party) (ownerAddressKnown ownerLocated : Bool) : Service → Bool
  | .certifiedFiveDay => true
  | .onVehicle => p == .registeredOwner && !ownerAddressKnown
  | .handDelivered => p == .registeredOwner && ownerLocated
  | .regularMail => false

/-- Sec 6.4: if any notice comes back undelivered, official action continues to
a date "not less than 10 days after the date of return". -/
def mayResumeAfterReturn (returned day : Nat) : Bool := returned + 10 ≤ day

/-- TN § 683.075(d): "not earlier than the 11th day after the date of the return". -/
def stateMayResumeAfterReturn (returned day : Nat) : Bool := returned + 11 ≤ day

/-! ### Sec 7: no hearing requested -/

/-- Secs 7.1–7.3: a peace officer verifies ownership; if the title shows someone
other than those served, serve them and start again; otherwise the
Administrator estimates and forwards to the Court. -/
inductive Sec7 where
  | reserve | toCommissionersCourt
  deriving DecidableEq, Repr

def sec7 (titleMatchesServed : Bool) : Sec7 :=
  if titleMatchesServed then .toCommissionersCourt else .reserve

/-- Who verifies ownership, Sec 7.1. -/
def ownershipVerifiedBy : Official := .peaceOfficer

/-- Sec 2 Peace officer: sheriff, deputy sheriff, constable, deputy constable. -/
inductive Officer where
  | sheriff | deputySheriff | constable | deputyConstable | cityPolice
  deriving DecidableEq, Repr

def isPeaceOfficer : Officer → Bool
  | .cityPolice => false
  | _ => true

/-- Secs 7.4–7.6, 9.4–9.6, 11.5–11.7: the Court decides; no nuisance → closed;
nuisance and removal ordered → the order is sent by certified mail RRR to the
registered owner, lien holders and premises owner or occupant, and entered in
the minutes. Result: the parties who get the order. -/
def courtDecision (nuisance removalOrdered : Bool) : List Party :=
  if nuisance && removalOrdered then servedParties else []

/-! ### Sec 8: hearing -/

/-- Sec 5(f): request "before the expiration of the 10-day period after service". -/
def requestTimely5f (served day : Nat) : Bool := day ≤ served + noticePeriod

/-- Sec 8.1: request "within 10 days of receipt". -/
def requestTimely81 (received day : Nat) : Bool := day ≤ received + 10

/-- Sec 8.2: with no Hearing Examiner appointed, the Administrator asks the Court
to appoint one. Returns whether such a request is due. -/
def appointmentRequestDue (hearingRequested examinerAppointed : Bool) : Bool :=
  hearingRequested && !examinerAppointed

/-- Sec 8.3: the Hearing Examiner sets the date (contrast 11C Sec 7.2). -/
def hearingSetBy : Official := .hearingExaminer

/-- Secs 8.3, 10.5: ten-day notice, waivable in a signed writing. -/
def tenDayNotice : Nat := 10

def noticeOfHearingOk (noticeDay hearingDay : Nat) (writtenSignedWaiver : Bool) : Bool :=
  writtenSignedWaiver || noticeDay + tenDayNotice ≤ hearingDay

/-- TN § 683.076(b): when the premises owner or occupant requests it, a hearing
"not earlier than the 11th day after the date of the service of notice". -/
def stateHearingDayOk (served hearingDay : Nat) : Bool := served + 11 ≤ hearingDay

/-- Sec 8: the hearing record. -/
structure Hearing where
  noticeDay : Nat
  hearingDay : Nat
  writtenSignedWaiver : Bool := false
  noticeStatesWhenWhere : Bool := true
  /-- 8.4: registered owner, lien holder, premises owner or occupant and their
  representatives allowed to present, examine and argue. -/
  partiesHeard : Bool := true
  /-- 8.5 -/
  othersHeard : Bool := true
  /-- 8.6 -/
  underOath : Bool := true
  /-- 8.8 -/
  writtenSigned : Bool := true
  copyToAdministrator : Bool := true
  deriving DecidableEq, Repr

def Hearing.valid (h : Hearing) : Bool :=
  noticeOfHearingOk h.noticeDay h.hearingDay h.writtenSignedWaiver && h.noticeStatesWhenWhere &&
    h.partiesHeard && h.othersHeard && h.underOath && h.writtenSigned && h.copyToAdministrator

/-- Sec 8.9 (TN § 683.076(d)(1)): the removal order includes the description,
VIN and license number "if the information is available at the site". -/
structure RemovalOrder where
  description : Bool
  vin : Bool
  plate : Bool
  deriving DecidableEq, Repr

def RemovalOrder.ok (o : RemovalOrder) (descAvail vinAvail plateAvail : Bool) : Bool :=
  (!descAvail || o.description) && (!vinAvail || o.vin) && (!plateAvail || o.plate)

/-- Sec 8.9: the Investigator delivers the determination (contrast 11C Sec 7.7,
the Administrator). -/
def determinationDeliveredBy : Official := .investigator

/-! ### Secs 9–11: after the hearing, the appeal, after the appeal -/

/-- Sec 9.1: 10 days from the requester's receipt of the determination. -/
def postHearingWait : Nat := 10

def afterHearingCheck (receivedDetermination day : Nat) (abated : Bool) : Option Bool :=
  if receivedDetermination + postHearingWait ≤ day then some !abated else none

/-- Sec 10.1: appeal within 10 days of receipt of the determination. -/
def appealWindow : Nat := 10

/-- Secs 10.1–10.3. -/
structure AppealNotice where
  written : Bool := true
  signed : Bool := true
  statesNameAddress : Bool := true
  handOrCertified : Bool := true
  day : Nat
  deriving DecidableEq, Repr

def appealPerfected (receivedDetermination : Nat) (a : AppealNotice) : Bool :=
  a.written && a.signed && a.statesNameAddress && a.handOrCertified &&
    a.day ≤ receivedDetermination + appealWindow

/-- Sec 11.1: inspection 10 days after the appellant receives the Court's order,
by the Administrator. -/
def postAppealWait : Nat := 10

def afterAppealCheck (receivedOrder day : Nat) (abated : Bool) : Option Bool :=
  if receivedOrder + postAppealWait ≤ day then some !abated else none

/-- Sec 11.1 and Sec 12.1 each order an inspection after a Court order. -/
structure PostOrderInspection where
  by_ : Official
  /-- Whose receipt starts the clock. -/
  clockFrom : List Party
  waitDays : Nat
  deriving DecidableEq, Repr

def sec11Inspection : PostOrderInspection :=
  { by_ := .administrator, clockFrom := [], waitDays := 10 }

def sec12Inspection : PostOrderInspection :=
  { by_ := .investigator, clockFrom := servedParties, waitDays := 10 }

/-! ### Sec 12: disposal -/

/-- Sec 12.1: the inspection is due 10 days after the last of the three parties
receives the order. -/
def disposalInspectionDue (receipts : List Nat) (day : Nat) : Bool :=
  receipts.all fun r => r + 10 ≤ day

/-- Sec 12.3: where a removed vehicle may go. -/
inductive Destination where
  | disposalSite | scrapyard | demolisher | otherSuitableSite | resale
  deriving DecidableEq, Repr

def destinationOk : Destination → Bool
  | .resale => false
  | _ => true

/-- Sec 12.4: each removal contract requires the contractor to account for the
destruction of each vehicle within a time the contract specifies (a parameter)
and to keep and dispose of vehicles so they cannot be rebuilt or made operable. -/
structure Contract where
  /-- Let under county bidding procedures (Sec 12.3). -/
  bid : Bool
  accountsForDestruction : Bool
  /-- The "specified time", days; `none` if the contract names none. -/
  specifiedDays : Option Nat
  notReconstructable : Bool
  deriving DecidableEq, Repr

def Contract.ok (c : Contract) : Bool :=
  c.bid && c.accountsForDestruction && c.specifiedDays.isSome && c.notReconstructable

/-- Sec 12.5: unlawful to cause a removed junked vehicle to be reconstructed or
made operable. -/
def reconstructionLawful (removedUnderProcedures : Bool) : Bool := !removedUnderProcedures

/-- Sec 12.6 (TN § 683.074(b)(3)): notice identifying each removed vehicle to the
State Department of Highways and Public Transportation "not later than the
fifth day after the date of removal". -/
def stateNoticeTimely (removed noticeDay : Nat) : Bool := noticeDay ≤ removed + 5

/-! ## 3. Statements and proofs -/

/-- Antique: 1925 or before, or 35 years old. -/
theorem antique_edges :
    antique { year := 1925 } = true ∧ antique { year := 1990, age := 34 } = false ∧
    antique { year := 1990, age := 35 } = true := by decide

/-- The two readings of the plate clause differ for an inoperative car with a
current plate and an expired inspection sticker. -/
theorem plate_inspection_readings_differ :
    let v : Vehicle := { inoperative := true, unexpiredPlate := true }
    junkedVehicleWith lacksPlateAndSticker v = false ∧
    junkedVehicleWith lacksPlateOrSticker v = true := by decide

/-- The *neither* reading never finds more junked vehicles than *not both*. -/
theorem neither_reading_narrower (v : Vehicle) (h : junkedVehicle v = true) :
    junkedVehicleWith lacksPlateOrSticker v = true := by
  cases hp : v.unexpiredPlate <;> cases hi : v.validInspection <;>
    simp_all [junkedVehicle, junkedVehicleWith, lacksPlateAndSticker, lacksPlateOrSticker]

/-- An operable vehicle is never a county junked vehicle. -/
theorem operable_never_junked (v : Vehicle) (h : v.inoperative = false) :
    junkedVehicle v = false := by simp [junkedVehicle, junkedVehicleWith, h]

/-- A wrecked, inoperative car with a current plate: county yes, statute no. -/
theorem county_reaches_plated_wreck :
    let v : Vehicle := { inoperative := true, wrecked := true, unexpiredPlate := true }
    junkedVehicle v = true ∧ stateJunked v = false := by decide

/-- A wrecked but operable car with no plate: statute yes, county no. -/
theorem state_reaches_operable_wreck :
    let v : Vehicle := { wrecked := true }
    junkedVehicle v = false ∧ stateJunked v = true := by decide

/-- An inoperable unplated car on private property on its first day: county yes,
statute not until after 30 days. -/
theorem county_needs_no_waiting :
    let v : Vehicle := { inoperative := true, inoperableDays := 1 }
    junkedVehicle v = true ∧ stateJunked v = false ∧
    stateJunked { v with inoperableDays := 31 } = true := by decide

/-- A 30-year-old, unplated, inoperative collector's car, screened, orderly and
no hazard: exempt under the statute (25 years), junked under the county text
(35 years). -/
theorem antique_age_gap :
    let v : Vehicle := { inoperative := true, inoperableDays := 60, year := 1996, age := 30,
                         collectorOwnProperty := true, screened := true, orderly := true }
    junkedVehicle v = true ∧ stateJunked v = false := by decide

/-- A dealer's unscreened wreck: excluded under the county text, junked under
the statute. -/
theorem dealer_exemption_wider :
    let v : Vehicle := { inoperative := true, wrecked := true, dealerOrJunkyard := true }
    junkedVehicle v = false ∧ stateJunked v = true := by decide

/-- A junked vehicle out of public view is not a public nuisance. -/
theorem hidden_not_nuisance (v : Vehicle) (h : v.visibleFromPublic = false) :
    publicNuisance v = false := by simp [publicNuisance, h]

/-- Sec 1.1: nothing in a city violates Sec 3. -/
theorem incorporated_outside (v : Vehicle) (h : v.unincorporated = false) :
    violatesSec3 v = false := by simp [violatesSec3, applies, h]

/-- Sec 1.2: abatement leaves prosecution and traffic removal as they were. -/
theorem remedies_untouched (r : Remedies) : remediesIndependent r = r := rfl

/-- Sec 1.3: a non-employee may remove but not administer. -/
theorem contractor_may_remove_only :
    mayPerform .removal false true = true ∧ mayPerform .administer false true = false := by decide

/-- City police are not "peace officers" for Sec 7.1. -/
theorem city_police_not_peace_officer : isPeaceOfficer .cityPolice = false := rfl

/-- Sec 4.7 against Sec 5(c): the owner may abate on day 10; the reinspection may
come only on day 11. -/
theorem reinspection_after_deadline (s : Nat) :
    abatedInTime s (s + 10) = true ∧ mayReinspect s (s + 10) = false ∧
    mayReinspect s (s + 11) = true := by
  simp [abatedInTime, mayReinspect, noticePeriod, reinspectAfterDays]

/-- Sec 5(f) against Sec 8.1: with receipt after service the 8.1 window is longer. -/
theorem request_windows_differ :
    requestTimely81 3 12 = true ∧ requestTimely5f 0 12 = false := by decide

/-- 5(f) timely implies 8.1 timely once receipt is no earlier than service. -/
theorem request_5f_implies_81 (s r d : Nat) (h : s ≤ r) (h1 : requestTimely5f s d = true) :
    requestTimely81 r d = true := by
  simp only [requestTimely5f, requestTimely81, noticePeriod] at h1 ⊢
  have := of_decide_eq_true h1
  exact decide_eq_true (by omega)

/-- Sec 6.4 lets action resume on day 10 after return; TN § 683.075(d) not until day 11. -/
theorem returned_notice_one_day_short (r : Nat) :
    mayResumeAfterReturn r (r + 10) = true ∧ stateMayResumeAfterReturn r (r + 10) = false := by
  simp [mayResumeAfterReturn, stateMayResumeAfterReturn]

/-- With request and Notice of Hearing on the day of service, Sec 8.3 allows a
hearing on day 10; TN § 683.076(b) requires day 11 or later. -/
theorem hearing_can_precede_state_floor (s : Nat) :
    noticeOfHearingOk s (s + 10) false = true ∧ stateHearingDayOk s (s + 10) = false := by
  simp [noticeOfHearingOk, stateHearingDayOk, tenDayNotice]

/-- Without a waiver, the earliest county hearing is day 10 after service, one
day short of the statute, never more. -/
theorem county_hearing_floor (s req noticeDay hearing : Nat) (h1 : s ≤ req) (h2 : req ≤ noticeDay)
    (h : noticeOfHearingOk noticeDay hearing false = true) :
    s + 10 ≤ hearing := by
  simp only [noticeOfHearingOk, tenDayNotice, Bool.false_or] at h
  have := of_decide_eq_true h
  omega

/-- A written waiver allows a hearing on the day of the notice. -/
theorem waiver_any_day (d : Nat) : noticeOfHearingOk d d true = true := rfl

/-- Only the registered owner may be served on the vehicle or by hand. -/
theorem lien_holder_by_mail_only (k l : Bool) :
    serviceValid .lienHolder k l .onVehicle = false ∧
    serviceValid .lienHolder k l .handDelivered = false := by
  simp [serviceValid]

/-- A Court order of removal goes to all three parties; a finding of no
nuisance to none. -/
theorem order_goes_to_all : courtDecision true true = servedParties ∧ courtDecision false true = [] := by
  decide

/-- Two post-order inspections by different officials with different clocks. -/
theorem two_post_order_inspections :
    sec11Inspection.by_ ≠ sec12Inspection.by_ ∧
    sec11Inspection.clockFrom ≠ sec12Inspection.clockFrom := by decide

/-- Sec 12.1 waits for the last receipt. -/
theorem disposal_waits_for_last :
    disposalInspectionDue [0, 2, 5] 14 = false ∧ disposalInspectionDue [0, 2, 5] 15 = true := by decide

/-- A removal contract without a specified time does not comply with Sec 12.4. -/
theorem contract_needs_time :
    Contract.ok { bid := true, accountsForDestruction := true, specifiedDays := none,
                  notReconstructable := true } = false := by decide

/-- Sec 12.5: rebuilding a removed vehicle is never lawful. -/
theorem no_rebuild : reconstructionLawful true = false := rfl

/-- Sec 12.6: day 5 after removal is timely, day 6 not. -/
theorem state_notice_edge : stateNoticeTimely 0 5 = true ∧ stateNoticeTimely 0 6 = false := by decide

/-- The removal order may omit the VIN when it is not available at the site. -/
theorem vin_only_if_available :
    RemovalOrder.ok { description := true, vin := false, plate := true } true false true = true := by
  decide

/-- Appeal: day 10 after receipt timely, day 11 not. -/
theorem appeal_edge :
    appealPerfected 0 { day := 10 } = true ∧ appealPerfected 0 { day := 11 } = false := by decide

/-- The order is not penal; the offence lives in the statute, fine at most $200. -/
theorem not_penal : orderIsPenal = false ∧ maxFine = 200_00 := ⟨rfl, rfl⟩

/-- The procedures are not in force before September 1, 1993. -/
theorem effective_edge : inForce 19930831 = false ∧ inForce 19930901 = true := by decide

/-- Subchapter 11D provides no cost assessment, fee or lien: the only thing the
Court's decision yields is the list of parties sent its order. -/
theorem no_cost_recovery (n r : Bool) : courtDecision n r ⊆ servedParties := by
  unfold courtDecision; split <;> simp

example : publicNuisance { inoperative := true } = true := by decide
example : appointmentRequestDue true false = true := rfl
example : sec7 false = .reserve := rfl
example : afterReinspection false false = .ownershipCheck := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(11, "Sec_1_Scope_And_Purpose,_Junked_Vehicle_Abatement"),
   (11, "Sec_2_Definitions,_Junked_Vehicle_Abatement_And_Removal"),
   (11, "Sec_3_Junked_Vehicle_As_Public_Nuisance"),
   (11, "Sec_4_Investigation,_Junked_Vehicles"),
   (11, "Sec_5_Notice_Requirements"),
   (11, "Sec_6_Service_Of_Notice_To_Abate_Nuisance"),
   (11, "Sec_7_Procedures_When_No_Hearing_Is_Requested"),
   (11, "Sec_8_Public_Hearing_Before_Hearing_Examiner"),
   (11, "Sec_9_Post-Hearing_Procedures_When_No_Appeal_Filed"),
   (11, "Sec_10_Appeal_To_Commissioners_Court"),
   (11, "Sec_11_Post-Appellate_Procedures"),
   (11, "Sec_12_Disposal_Of_Junked_Vehicles"),
   (11, "Sec_13_Effective_Date")]

#guard countyCitesExist countyCites

/-- State sections the procedures rest on or cite. -/
def cites : List (Code × String) :=
  [(.TN, "683.071"), (.TN, "683.072"), (.TN, "683.073"), (.TN, "683.074"), (.TN, "683.075"),
   (.TN, "683.076"), (.TN, "683.077"), (.TN, "683.078"), (.GV, "311.005")]

#guard citesExist cites

end TxLaw.Harris.Rules.CommunityJunkedVehicles
