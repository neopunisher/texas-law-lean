import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28G: heavy duty tow trucks, storage lots, adverse actions, freeway towing

The parts of the county's tow truck ordinance for law enforcement towing
(Order of 6-9-2020, amended 1-4-2022) that `TxLaw.Harris.Rules.Towing` (the
fee schedule and the clocks it hangs on) does not model:

* Article V: the Heavy Duty Tow Truck permit, application, dispatch clock and
  equipment standard.
* Article VI: the Vehicle Storage Facility permit, application, insurance and
  duties (VI(A), (B), (E), (H), (J)), and the remaining clauses of VI(G).
* Article VII: grounds to deny, refuse to renew, suspend or revoke; notice;
  the appeal and hearing process; sanctions and reinstatement; affirmative
  defenses.
* Article IX: cooperation with tow rate studies.
* Article X: when the freeway towing article applies (A), the motorist
  handout (E), drug testing (F), riders (H), obedience to officers (I), and the
  terms every freeway towing agreement must contain (J).

Written from `data/derived/harris/text.jsonl` in the three passes of
`TxLaw.Rules.Theft`: 1. types, 2. the text clause by clause, 3. statements
and proofs with worked examples. Money is in cents, weights in pounds or
tons as named, rope diameters in sixteenths of an inch, lengths in feet or
miles as named, times of day in minutes after midnight, durations in minutes,
hours, working days or calendar days as named.

Findings stated rather than settled silently:
* Art. VII(D) lets the Disciplinary Hearing Committee continue a suspension
  for up to 90 *working* days, while the same subsection caps any suspension
  at 90 *calendar* days. Ninety working days span at least 124 calendar days,
  so the continuation can break the cap (`continued_suspension_breaks_cap`).
* Art. VII(A)(1)(d) makes any violation within three years a mandatory
  ground to deny renewal, while Art. VII(A)(3) makes revocation mandatory only
  after more than three violations in two years: one violation blocks renewal
  but compels nothing during the permit's term
  (`one_violation_blocks_renewal_not_permit`). Art. VII(A)(3) also speaks of
  the Company's "license"; the ordinance issues Permits and ID Cards.
* Art. VII(A)(1)(e) says the HCSO "shall temporarily deny on a case by case
  basis" when a moral-turpitude case is pending: mandatory and discretionary
  at once. Modelled as a separate outcome `temporaryDenial`.
* Art. VI(B)(5)(a) asks a storage lot applicant to list only convictions from
  the last five years, but Art. VII(A)(1)(c) requires denial for a
  moral-turpitude conviction within ten years, so the application can be
  complete and still not reveal a mandatory ground
  (`disclosure_window_shorter_than_denial_window`).
* Art. V(E) allows wire rope of ¾ inch "(or larger)"; the definition of
  Heavy Duty Tow Truck in Art. I(D) says "¾ inch diameter wire rope", and
  drops the five-ton, air brake and phone/radio tests
  (`definition_and_ve_differ`).
* Art. V(D)(4) times the 45-minute arrival from accepting the tow "from the
  TMC" (the Tow Management Company); everywhere else the tow is accepted
  through the TMS (the Tow Management System). Read as the TMS.
* Art. VII(C) refers to "adverse action as defined in Section VII(B)"; the
  term is defined in Art. I(D) item 1, and VII(B) only says what notice of it
  contains. Art. VII(B) requires written notice only for a denial; nothing
  requires one for a refusal to renew, suspension or revocation, though
  VII(C)(2) runs the appeal clock "from the date of the HCSO's adverse action"
  (`no_written_notice_for_revocation`).
* Art. X(J)(2)–(3) tie the freeway rates to "current Harris County rates"
  and, in (3), a Consumer Price Index adjustment, while Art. X(G) fixes $60.00
  per tow (in `Towing.freewayRate`); the CPI figure is a parameter here
  (`cpi_adjusted_rate_can_leave_60`).
* Art. X(D) defence (ii) refers to "Article V, Section D", which is the Heavy
  Duty dispatch provision: that cross-reference is correct.

Not modelled: the content of the TMS records and auction relocation (VI(H)
items 6–12) beyond who records what, the "Tow and Go Motorist Guidelines"
handout itself, the contents of agreements beyond the terms X(J) requires,
and the state Vehicle Storage Facility Act (Occupations Code ch. 2303) to
which VI(B) and VI(H) defer. A reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BusinessTowStorage

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- A winch on a Heavy Duty Tow Truck, Art. V(E). -/
structure Winch where
  /-- Manufacturer rating, in pounds. -/
  ratingLbs : Nat
  /-- Length of wire rope, in feet. -/
  ropeFeet : Nat
  /-- Rope diameter, in sixteenths of an inch (¾ inch = 12). -/
  ropeSixteenths : Nat
  /-- "The end of each rope shall be swaged." -/
  swaged : Bool
  deriving DecidableEq, Repr

/-- A Heavy Duty Tow Truck as Art. V(E) describes it. -/
structure HeavyTruck where
  /-- Vehicle size, in tons. -/
  tons : Nat
  airBrakes : Bool
  tandemAxles : Bool
  /-- "a 24-hour telephone service" -/
  phone24h : Bool
  /-- "two-way radio communication with a 24-hour dispatch service" -/
  radio24h : Bool
  /-- "a TDLR approved extendable boom" -/
  tdlrBoom : Bool
  /-- Boom manufacturer rating, in tons. -/
  boomTons : Nat
  winches : List Winch
  deriving DecidableEq, Repr

/-- Who may be the subject of Article VII. -/
inductive Holder where
  | towTruck | heavyDuty | storageLot | idCard
  deriving DecidableEq, Repr

/-- The adverse actions of Article VII. -/
inductive Adverse where
  | denial | refusalToRenew | suspension | revocation
  deriving DecidableEq, Repr

/-- The grounds in Art. VII(A)(2), in the order printed (a)–(g). -/
inductive Ground2 where
  /-- (a) Violation of this Ordinance -/
  | ordinance
  /-- (b) Violation of Federal, State or County laws classified as Class B
  Misdemeanors or higher -/
  | classBOrHigher
  /-- (c) Suspension of Texas Operators license -/
  | licenseSuspended
  /-- (d) Falsifying records -/
  | falsifiedRecords
  /-- (e) Charging more than Article VIII authorizes -/
  | overcharge
  /-- (f) Performing or attempting a Law Enforcement Tow without authorization -/
  | unauthorizedTow
  /-- (g) Towing a vehicle reported stolen without first contacting a Law
  Enforcement Agency -/
  | stolenWithoutContact
  /-- Art. IX: "Willful failure to cooperate with tow rate studies". -/
  | rateStudyRefusal
  deriving DecidableEq, Repr

/-- The grounds in Art. VII(A)(1), (a)–(e). -/
inductive Ground1 where
  | falseInfo | felony | moralTurpitude | recentViolation | pendingMoralTurpitude
  deriving DecidableEq, Repr

/-- What an applicant's record shows, for Art. VII(A)(1). Years are whole years
elapsed before the application; `none` means no such event. -/
structure Record where
  /-- (a) "knowingly supplied false or incomplete information" -/
  knowinglyFalse : Bool := false
  /-- (b) "under indictment for a felony" -/
  felonyIndictment : Bool := false
  /-- (b) years since a felony conviction (a conviction on appeal counts) -/
  felonyYears : Option Nat := none
  /-- (b) "on community supervision or deferred adjudication for a felony" -/
  felonySupervision : Bool := false
  /-- (c) years since a conviction for a crime of moral turpitude, measured
  "from the date of the last Application" -/
  moralTurpitudeYears : Option Nat := none
  /-- (d) years since the applicant last violated this Ordinance -/
  violationYears : Option Nat := none
  /-- (e) "a pending case involving moral turpitude classified as Class B
  Misdemeanor or higher" -/
  pendingMoralTurpitudeClassB : Bool := false
  deriving DecidableEq, Repr

/-- The outcome of applying Art. VII(A)(1) to an application. -/
inductive Decision where
  | mayGrant | mustDeny | temporaryDenial
  deriving DecidableEq, Repr

/-- The affirmative defenses of Art. VII(E), (1)–(7). -/
inductive Defense where
  /-- (1) the tow truck was owned by the owner of the towed vehicle -/
  | ownTruck
  /-- (2) picked up outside the unincorporated area, or not at a Law
  Enforcement Scene, or not on a Public Road -/
  | outsideScope
  /-- (3) not a Law Enforcement Tow -/
  | notLawEnforcementTow
  /-- (4) incidental to a lawful repossession -/
  | repossession
  /-- (5) complied with every requirement that would apply if the lienholder
  were the owner -/
  | lienholderCompliance
  /-- (6) for a storage facility: the vehicle was not towed to the location -/
  | notTowedToLot
  /-- (7) not required to be permitted at the time -/
  | notRequiredToBePermitted
  deriving DecidableEq, Repr

/-- The rank of the HCSO person acting, Art. VII(A)(5). -/
inductive Rank where
  | deputy | sergeant | lieutenant | captainOrAbove | towTruckInspector
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Article V: Heavy Duty Tow Trucks -/

/-- Art. V(A): no Heavy Duty Law Enforcement Tow without a Heavy Duty Tow
Truck Permit, "unless that person is operating pursuant to a contract with
the County", in which case the contract governs instead. -/
def mayOperateHeavyDuty (hasPermit countyContract : Bool) : Bool :=
  hasPermit || countyContract

/-- Art. V(A): whether this ordinance (rather than a county contract)
governs the service. -/
def ordinanceGovernsHeavyDuty (countyContract : Bool) : Bool := !countyContract

/-- Art. V(B): what a Heavy Duty application states and carries. -/
structure HeavyApplication where
  /-- (1)–(4): year and make, VIN, Texas permit plate number, owner's name,
  address and telephone number. -/
  yearMake : Bool
  vin : Bool
  plate : Bool
  ownerContact : Bool
  /-- Attachments: TDLR "Tow Truck Cab Card"; tax office registration receipt
  (or the home county's registration); proof of passage of inspection; most
  recent tow truck invoice; original business card listing every storage lot;
  original certificate of insurance naming the HCSO VCD/Towing and Storage
  Unit as holder. -/
  cabCard : Bool
  registration : Bool
  inspection : Bool
  invoice : Bool
  businessCard : Bool
  insuranceCertificate : Bool
  deriving DecidableEq, Repr

/-- Art. V(B): an application is complete when it states and carries everything. -/
def HeavyApplication.complete (a : HeavyApplication) : Bool :=
  a.yearMake && a.vin && a.plate && a.ownerContact && a.cabCard && a.registration
    && a.inspection && a.invoice && a.businessCard && a.insuranceCertificate

/-- Art. V(D)(2): an officer at the scene "may request that another Heavy Duty
Tow Truck be dispatched" if the owner/Operator's truck cannot arrive within
45 minutes. Argument: expected minutes to arrive. -/
def officerMayRequestAnother (expectedMinutes : Nat) : Bool := 45 < expectedMinutes

/-- Art. V(D)(4): failure to arrive "within 45 minutes of accepting the tow" is
a violation. Argument: minutes from acceptance to arrival. -/
def lateArrivalViolation (minutesAfterAcceptance : Nat) : Bool := 45 < minutesAfterAcceptance

/-- Art. V(D)(3): law enforcement may use only trucks on the official list, and
once one listed truck accepts, no other heavy duty truck may load the vehicle. -/
def mayLoadHeavy (onOfficialList isAcceptingTruck someoneAccepted : Bool) : Bool :=
  onOfficialList && (!someoneAccepted || isAcceptingTruck)

/-- Art. V(D)(5): operators must use the TMS mobile app where the TMS has been
implemented. -/
def mustUseTmsApp (tmsImplementedInArea : Bool) : Bool := tmsImplementedInArea

/-- Art. V(D)(6): the ordinance "does not regulate any separate fee for cargo
salvage" negotiated with the owner. -/
def cargoSalvageFeeRegulated : Bool := false

/-- Art. V(E): the minimum winch: 30,000 lb rating, 200 ft of ¾ inch (or
larger) wire rope, swaged end. -/
def Winch.meetsVE (w : Winch) : Bool :=
  30_000 ≤ w.ratingLbs && 200 ≤ w.ropeFeet && 12 ≤ w.ropeSixteenths && w.swaged

/-- Art. V(E): at least five tons, air brakes, tandem axles, 24-hour phone,
two-way radio with 24-hour dispatch, TDLR extendable boom rated 30 tons or
more, and at least two conforming winches. -/
def HeavyTruck.meetsVE (t : HeavyTruck) : Bool :=
  5 ≤ t.tons && t.airBrakes && t.tandemAxles && t.phone24h && t.radio24h
    && t.tdlrBoom && 30 ≤ t.boomTons && 2 ≤ (t.winches.filter Winch.meetsVE).length

/-- Art. I(D), definition of "Heavy Duty Tow Truck", read literally: TDLR
boom, tandem axle, boom rated 30 tons, two winches of 30,000 lb with 200 ft
of ¾ inch wire rope, swaged. -/
def HeavyTruck.meetsDefinition (t : HeavyTruck) : Bool :=
  t.tdlrBoom && t.tandemAxles && 30 ≤ t.boomTons
    && 2 ≤ (t.winches.filter fun w =>
      30_000 ≤ w.ratingLbs && 200 ≤ w.ropeFeet && w.ropeSixteenths == 12 && w.swaged).length

/-- Art. V(F) and VI(J): which article governs denial, refusal to renew,
suspension or revocation, for every holder: Article VII. -/
def governingArticle (_ : Holder) : String := "VII"

/-! ### Article VI: Vehicle Storage Facilities -/

/-- Art. VI(A)(1): who may store a vehicle subject to a Law Enforcement Tow.
Lawful with an agreement with the vehicle's Operator, when otherwise allowed,
or with both a valid HCSO permit and a state license; and an HCSO permit is
"valid only for the physical location indicated" (VI(A)(2)). The affirmative
defenses of Art. VII(E) are separate. -/
def mayStore (operatorAgreement otherwiseAllowed hcsoPermit stateLicense atPermitLocation : Bool) : Bool :=
  operatorAgreement || otherwiseAllowed || (hcsoPermit && stateLicense && atPermitLocation)

/-- Art. VI(A)(3): a permit is "nontransferable and not assignable": it is good
only for the holder it was issued to. -/
def permitGoodFor (issuedTo user : String) : Bool := issuedTo == user

/-- Art. VI(A)(4): no transport from a scene to a storage facility without a
permit, "unless authorized to do so by the Operator of the Motor Vehicle towed
and otherwise allowed by this Ordinance" (both needed). -/
def mayTransportToLot (hasPermit operatorAuthorized otherwiseAllowed : Bool) : Bool :=
  hasPermit || (operatorAuthorized && otherwiseAllowed)

/-- Art. VI(B)(1): the certificate each Storage Company files: licensed under
the state Vehicle Storage Facility Act, and agrees not to exceed the state and
Article VIII maximums. -/
def certificateOk (stateLicensed agreesToMaximums : Bool) : Bool :=
  stateLicensed && agreesToMaximums

/-- Art. VI(B)(2): a corporation's application is "signed and sworn to by its
president and secretary". -/
def corporateSignatureOk (isCorporation presidentSigned secretarySigned : Bool) : Bool :=
  !isCorporation || (presidentSigned && secretarySigned)

/-- A conviction as Art. VI(B)(4)(a) asks about. -/
structure Conviction where
  felony : Bool
  /-- maximum punishment includes confinement in jail -/
  jailable : Bool
  /-- maximum fine, in cents -/
  maxFine : Nat
  /-- whole years before the application -/
  yearsAgo : Nat
  /-- against the applicant, a partner, a principal, the general manager or a
  corporate officer -/
  coveredPerson : Bool
  deriving DecidableEq, Repr

/-- Art. VI(B)(4)(a): the list of "all felony convictions and misdemeanor
convictions for which the maximum punishment is confinement in jail or a
fine exceeding $200" during "the five years immediately preceding". -/
def mustDisclose (c : Conviction) : Bool :=
  c.coveredPerson && c.yearsAgo < 5 && (c.felony || c.jailable || 200_00 < c.maxFine)

/-- Art. VI(B)(4)(b)–(k): the rest of the sworn application. -/
structure LotApplication where
  underOath : Bool
  convictionsListed : Bool
  /-- partners' names and addresses (if a partnership) -/
  partners : Bool
  /-- corporate officers' names and addresses (if a corporation) -/
  officers : Bool
  /-- all owners and their percentage interests -/
  owners : Bool
  /-- the operator/manager if not an owner -/
  manager : Bool
  /-- physical and mailing address and all telephone numbers -/
  addresses : Bool
  capacity : Bool
  /-- fenced? fence height and installation date -/
  fence : Bool
  allWeatherSurface : Bool
  signs : Bool
  lighting : Bool
  deriving DecidableEq, Repr

/-- Art. VI(B)(3)–(4): a complete sworn application. The items are answers
("whether or not"), so completeness is that each is answered. -/
def LotApplication.complete (a : LotApplication) : Bool :=
  a.underOath && a.convictionsListed && a.partners && a.officers && a.owners && a.manager
    && a.addresses && a.capacity && a.fence && a.allWeatherSurface && a.signs && a.lighting

/-- Art. VI(B)(5): the first inspection of an initial application "is included
in the Application fee"; Art. VI(B)(6): an inspection after a denial, refusal,
suspension or revocation costs the additional inspection fee of Article VIII
($200.00, `Towing.fee .storageLot .additionalInspection`). In cents. -/
def inspectionCharge (afterAdverseAction : Bool) : Nat :=
  if afterAdverseAction then 200_00 else 0

/-- Art. VI(E)(3): minimum property damage coverage by storage capacity (number
of vehicles), in cents. -/
def requiredCoverage (capacity : Nat) : Nat :=
  if capacity ≤ 50 then 9_000_00
  else if capacity ≤ 99 then 18_000_00
  else 25_000_00

/-- Art. VI(E): an acceptable policy: insurer licensed in Texas, form
prescribed or approved by the State Board of Insurance, signed and
countersigned; at least the required coverage; at least 30 calendar days'
notice to the HCSO before cancellation or expiration; kept in force while
permitted. -/
def insuranceOk (capacity coverage noticeDays : Nat)
    (licensedInsurer approvedForm countersigned inForce : Bool) : Bool :=
  licensedInsurer && approvedForm && countersigned && inForce
    && requiredCoverage capacity ≤ coverage && 30 ≤ noticeDays

/-- Art. VI(G)(2): a tow must be in the Tow Management System within two
hours of acceptance (or, if the TMS is down, the HCSO notified within two
hours). Argument: hours after accepting the vehicle. -/
def tmsEntryTimely (hoursAfterAcceptance : Nat) : Bool := hoursAfterAcceptance ≤ 2

/-- Art. VI(G)(3): at an officer's request a storage facility "shall accept"
any vehicle towed from within the unincorporated area. -/
def mustAccept (officerRequest fromUnincorporated : Bool) : Bool :=
  officerRequest && fromUnincorporated

/-- Art. VI(G)(4): no disposal of an abandoned law enforcement tow except by
public auction (Transportation Code ch. 683). -/
def mayDispose (publicAuction : Bool) : Bool := publicAuction

/-- Where a law enforcement tow may be stored, Art. VI(G)(5). -/
inductive Place where
  /-- the facility named in the Written Directive -/
  | directiveLot
  /-- a place the owner or operator designates -/
  | ownerChoice
  /-- an approved facility within the District -/
  | districtLot
  /-- a nearby facility under the same ownership as the tow truck -/
  | nearbySameOwner
  | other
  deriving DecidableEq, Repr

/-- Art. VI(G)(5): with a Written Directive naming a lot, only that lot; with
none named, the owner's choice or an approved lot in the District. The last
sentence ("However, a vehicle may be towed to ... a Vehicle Storage Facility in
close proximity ... under the same ownership") is read as an exception to the
no-lot-named case only. -/
def storagePlaceOk (directiveNamesLot : Bool) : Place → Bool
  | .directiveLot => directiveNamesLot
  | .ownerChoice | .districtLot | .nearbySameOwner => !directiveNamesLot
  | .other => false

/-- Art. VI(G)(6): the sign shows the permit number, hours, maximum charges and
whom to contact about complaints, plainly visible at all times. -/
def signOk (permitNo hours maxCharges complaints visible : Bool) : Bool :=
  permitNo && hours && maxCharges && complaints && visible

/-- Art. VI(G)(8): personal property may be removed "prior to payment of any
fees", with a signed receipt kept. -/
def personalPropertyReleaseOk (feesPaid receiptKept : Bool) : Bool :=
  receiptKept && (feesPaid || true)

/-- Art. VI(H)(1): vehicles inside the fence or enclosure (a building counts),
secured: doors locked, windows and hatchbacks closed, convertible tops raised
or covered. -/
def storedProperly (insideEnclosure locked closed topSecured : Bool) : Bool :=
  insideEnclosure && locked && closed && topSecured

/-- Art. VI(H)(2): dismantling or demolishing in the storage area only with a
certificate of title, certificate of authority to demolish, police auction
sales receipt, or state transfer document. -/
def mayDismantle (title authorityToDemolish auctionReceipt transferDoc : Bool) : Bool :=
  title || authorityToDemolish || auctionReceipt || transferDoc

/-- Art. VI(H)(3): no one other than the owner may use a stored vehicle. -/
def mayUse (isOwner : Bool) : Bool := isOwner

/-- Art. VI(H)(4): repair, alteration or part removal only with the written
consent of the owner or authorized representative. -/
def mayRepair (writtenConsent : Bool) : Bool := writtenConsent

/-- Art. VI(H)(6)–(10): what the facility records in the TMS for an HCSO tow:
plate, VIN and prescribed fields; itemized fees; on release, to whom, payment
method and amount, with a TMS receipt; access passes for non-HCSO visitors. -/
structure TmsRecord where
  plateAndVin : Bool
  itemizedFees : Bool
  releasedTo : Bool
  paymentMethod : Bool
  amountCollected : Bool
  receiptGenerated : Bool
  accessPassesLogged : Bool
  deriving DecidableEq, Repr

/-- Art. VI(H)(6)–(10): a complete TMS record of a released vehicle. -/
def TmsRecord.complete (r : TmsRecord) : Bool :=
  r.plateAndVin && r.itemizedFees && r.releasedTo && r.paymentMethod && r.amountCollected
    && r.receiptGenerated && r.accessPassesLogged

/-! ### Article VII(A): grounds -/

/-- Art. VII(A)(1)(b): "under indictment for a felony or has a felony
conviction within the last five years ..., or is on community supervision or
deferred adjudication for a felony". Choice: "within the last five years" is
fewer than five whole years elapsed. -/
def felonyGround (r : Record) : Bool :=
  r.felonyIndictment || r.felonySupervision || (match r.felonyYears with
    | some y => y < 5
    | none => false)

/-- Art. VII(A)(1)(c): moral turpitude conviction "within the last 10 years". -/
def moralTurpitudeGround (r : Record) : Bool :=
  match r.moralTurpitudeYears with
  | some y => y < 10
  | none => false

/-- Art. VII(A)(1)(d): "violated this Ordinance within the last three years". -/
def violationGround (r : Record) : Bool :=
  match r.violationYears with
  | some y => y < 3
  | none => false

/-- Art. VII(A)(1): the HCSO "shall deny or refuse to renew" on (a)–(d), and
"shall temporarily deny on a case by case basis" on (e). -/
def decide1 (r : Record) : Decision :=
  if r.knowinglyFalse || felonyGround r || moralTurpitudeGround r || violationGround r then
    .mustDeny
  else if r.pendingMoralTurpitudeClassB then .temporaryDenial
  else .mayGrant

/-- Art. VII(A)(2) and IX: the HCSO "may also revoke or suspend" for any
ground in VII(A)(1) or (2)(a)–(g); Art. IX adds willful refusal to cooperate
with a tow rate study (also a ground to refuse an application). Every listed
ground is discretionary. -/
def mayRevokeOrSuspend (r : Record) (g2 : List Ground2) : Bool :=
  decide1 r != .mayGrant || !g2.isEmpty

/-- Art. VII(A)(3): "If a Company or any of its employees receive more than three
violations within a two year period, the Company's license shall be revoked."
Argument: violations in the two-year window. -/
def mandatoryRevocation (violationsIn2Years : Nat) : Bool := 3 < violationsIn2Years

/-- Art. VII(A)(4): an Operator's complaint against a Law Enforcement Officer is
referred to that officer's agency; if no referral is made, the HCSO investigates. -/
def hcsoInvestigates (againstOfficer referred : Bool) : Bool :=
  !againstOfficer || !referred

/-- Art. VII(A)(5): who may deny, refuse to renew, suspend or revoke: a VCD
supervisor "with the rank of Sergeant or above" or a Tow Truck Inspector. -/
def hasAuthority : Rank → Bool
  | .deputy => false
  | _ => true

/-- What Art. VII(A)(6) requires on the n-th Unethical Behavior. -/
inductive UnethicalResponse where
  | noticeInFile
  | noticeAndStatement
  | referToCountyAttorney
  | none
  deriving DecidableEq, Repr

/-- Art. VII(A)(6): 1st: written notice in the files; 2nd: notice and request
for a written statement; 3rd: notice that revocation will be requested of the
County Attorney's Office. The text stops at the third; later ones are read as
the third. -/
def unethicalResponse : Nat → UnethicalResponse
  | 0 => .none
  | 1 => .noticeInFile
  | 2 => .noticeAndStatement
  | _ => .referToCountyAttorney

/-! ### Article VII(B): notice of adverse action -/

/-- Art. VII(B)(1)–(2): a written notice is required on denial; it states the
specific grounds and/or the violations relied on, and goes by First Class Mail.
No notice requirement is stated for the other adverse actions. -/
def writtenNoticeRequired : Adverse → Bool
  | .denial => true
  | _ => false

/-- Art. VII(B)(2): the notice's contents ("and/or": at least one). -/
def noticeContentsOk (grounds violations firstClassMail : Bool) : Bool :=
  (grounds || violations) && firstClassMail

/-- Art. VII(B)(3)–(4): on refusal to renew, suspension or revocation, the HCSO
may take its property; the holder delivers the Permit, Chip and/or ID card
with a "Voluntary explanation of the incident" by the NEXT working day.
Argument: working days after the action. -/
def surrenderTimely (workingDaysAfter : Nat) : Bool := workingDaysAfter ≤ 1

/-! ### Article VII(C): appeals -/

/-- Art. VII(C): no appeal from an adverse action based on VII(A)(1)(b)
(felony), (c) (moral turpitude) or VII(A)(2)(c) (suspended driver's license);
those may only be reviewed by the VCD Commander on written notice. -/
def appealable (g1 : Option Ground1) (g2 : Option Ground2) : Bool :=
  (match g1 with
    | some .felony | some .moralTurpitude => false
    | _ => true) &&
  (match g2 with
    | some .licenseSuspended => false
    | _ => true)

/-- Art. VII(C)(1)–(2): a notice of appeal within five working days, counted
from when the HCSO informs the applicant (denial or refusal) or from the
adverse action (suspension or revocation). Argument: working days elapsed
from that starting point. -/
def appealTimely (workingDays : Nat) : Bool := workingDays ≤ 5

/-- Art. VII(C)(3): delivery is effective by hand or by first class mail,
return receipt requested, to the VCD Watch Commander. -/
def deliveryEffective (byHand certifiedFirstClass toWatchCommander : Bool) : Bool :=
  (byHand || certifiedFirstClass) && toWatchCommander

/-- Art. VII(C)(4): the Disciplinary Hearing Committee. -/
structure Committee where
  /-- VCD Supervisor or designee -/
  vcdSupervisor : Bool
  /-- Lieutenant of the district in which the violation occurred -/
  districtLieutenant : Bool
  /-- "Any other Patrol Supervisor designated by the VCD Watch Commander":
  read as zero or more. -/
  otherPatrolSupervisors : Nat
  deriving DecidableEq, Repr

/-- Art. VII(C)(4): the committee has the two named members. -/
def Committee.valid (c : Committee) : Bool := c.vcdSupervisor && c.districtLieutenant

/-- Art. VII(C)(4): number of members. -/
def Committee.size (c : Committee) : Nat :=
  (if c.vcdSupervisor then 1 else 0) + (if c.districtLieutenant then 1 else 0)
    + c.otherPatrolSupervisors

/-- Art. VII(C)(5): hearing held and decision rendered "no later than 15 working
days from receipt of the written notice of appeal". -/
def decisionTimely (workingDaysAfterReceipt : Nat) : Bool := workingDaysAfterReceipt ≤ 15

/-- Art. VII(C)(5)–(6): the path of an adverse action. A late appeal is
forfeited and nothing further is owed; a timely appeal is heard by the
committee, from which the VCD Commander's review "shall be final". -/
inductive Stage where
  | forfeited | commanderReviewOnly | committee
  deriving DecidableEq, Repr

/-- Art. VII(C): where an adverse action goes. -/
def stage (isAppealable : Bool) (workingDays : Nat) : Stage :=
  if !isAppealable then .commanderReviewOnly
  else if appealTimely workingDays then .committee
  else .forfeited

/-! ### Article VII(D): sanctions and reinstatement -/

/-- Art. VII(D)(1): the committee may continue a suspension for "not less than
seven working days nor more than 90 working days" from its decision. -/
def continuationOk (workingDays : Nat) : Bool := 7 ≤ workingDays && workingDays ≤ 90

/-- Art. VII(D)(4): "Suspension ... shall be for a period not less than seven
calendar days nor more than 90 calendar days." -/
def suspensionOk (calendarDays : Nat) : Bool := 7 ≤ calendarDays && calendarDays ≤ 90

/-- Calendar days covered by `w` working days in a Monday-to-Friday week with no
holidays, starting on a Monday: every five working days carry a weekend. This
is the fewest calendar days `w` working days can take when `w` is a multiple
of five plus one; it is the model used for comparing the two units. -/
def calendarSpan (w : Nat) : Nat := if w = 0 then 0 else w + 2 * ((w - 1) / 5)

/-- Art. VII(D)(1)–(2): after a denial, refusal or revocation a new application
may be filed 180 or more working days after the committee's final decision, or
90 or more working days after it with an additional Reinstatement Fee. -/
def mayReapply (workingDaysSinceDecision : Nat) (paysReinstatement : Bool) : Bool :=
  180 ≤ workingDaysSinceDecision || (90 ≤ workingDaysSinceDecision && paysReinstatement)

/-- Art. VII(D)(3): as a further condition the committee "may require" a new
application and the Article VIII fees; a Boolean parameter of each decision. -/
def reinstated (conditionsMet newApplicationRequired newApplicationFiled : Bool) : Bool :=
  conditionsMet && (!newApplicationRequired || newApplicationFiled)

/-! ### Article VII(E): affirmative defenses -/

/-- Art. VII(E): defense (6) is available only to a storage facility; the rest
to anyone. -/
def defenseAvailable (h : Holder) : Defense → Bool
  | .notTowedToLot => h == .storageLot
  | _ => true

/-- Art. VII(E): suspension or revocation is defeated when any available defense
is proved. -/
def defeated (h : Holder) (proved : List Defense) : Bool :=
  proved.any (defenseAvailable h)

/-! ### Article IX: tow rate studies -/

/-- Art. IX: willful failure to cooperate with a tow rate study is a ground
for "possible" suspension or revocation or for refusing an application. -/
def rateStudyGround (willfulRefusal : Bool) : List Ground2 :=
  if willfulRefusal then [.rateStudyRefusal] else []

/-! ### Article X: freeway towing -/

/-- Art. X(A): the article applies only while Commissioners Court "approves and
maintains an active program", and only on freeway segments designated in
agreements. -/
def articleXApplies (programActive designatedSegment : Bool) : Bool :=
  programActive && designatedSegment

/-- Art. X(A): Article IV.B is the default; in a conflict, Article X controls.
Given the two rules' answers on a point and whether Article X applies,
the governing answer. -/
def governing {α} (articleX : Option α) (articleIVB : α) (applies : Bool) : α :=
  if applies then articleX.getD articleIVB else articleIVB

/-- Art. X(E): the operator gives the vehicle's operator the "Tow and Go
Motorist Guidelines" handout. -/
def handoutGiven (handedOver : Bool) : Bool := handedOver

/-- Art. X(F): contract tow operators are subject to random drug testing; a
failure exposes the license, ID or permit to suspension or revocation at the
HCSO's discretion (never automatic). -/
def drugTestExposure (underFreewayContract failed : Bool) : Bool :=
  underFreewayContract && failed

/-- Art. X(H): who may ride in the cab during a Law Enforcement Tow: the
towed vehicle's driver or passengers, or a holder of a license under the
ordinance. -/
def mayRide (towedVehicleOccupant licensed : Bool) : Bool := towedVehicleOccupant || licensed

/-- Art. X(I): an operator at a scene obeys all lawful orders, does not
knowingly or intentionally interfere, and removes a vehicle only with the
permission of the officer in charge. -/
def obeysLawEnforcement (obeyedLawfulOrders interfered removedWithoutPermission : Bool) : Bool :=
  obeyedLawfulOrders && !interfered && !removedWithoutPermission

/-- Art. X(J): the County may take part only with adequate HGAC funding, unless
Commissioners Court funds all costs. -/
def programFunded (hgacAdequate courtFundsAll : Bool) : Bool := hgacAdequate || courtFundsAll

/-- Art. X(J)(2)–(3): who sets the freeway rate: "current Harris County rates"
while HGAC funds the program; the Budget Management Department if HGAC stops and
the Court funds it. -/
inductive RateSetter where
  | currentCountyRates | budgetManagement | noProgram
  deriving DecidableEq, Repr

/-- Art. X(J)(2)–(3). -/
def rateSetter (hgacFunding courtFunds : Bool) : RateSetter :=
  if hgacFunding then .currentCountyRates
  else if courtFunds then .budgetManagement
  else .noProgram

/-- Art. X(J)(3): the rate for removing a wreck or a stalled vehicle in a moving
lane "shall correspond to current Harris County rates and be adjusted based on
the Consumer Price Index". The index ratio is not in the text: a parameter,
given as the new index over the base index; rounded down to the cent. -/
def cpiAdjusted (base newIndex baseIndex : Nat) : Nat := base * newIndex / baseIndex

/-- The terms Art. X(J) requires in every freeway towing agreement. Times in
minutes, distances in miles. -/
structure Agreement where
  /-- (1) 24-hour removal from a designated segment -/
  around_the_clock : Bool
  /-- (6) response to an officer's call, in minutes -/
  responseMinutes : Nat
  /-- (4) safe place off the freeway within this many miles of the nearest exit -/
  safePlaceMiles : Nat
  /-- (4), (5) hours of free storage when towed to a lot -/
  freeStorageHours : Nat
  /-- (5) the night lot is lighted, manned 24 hours, and offers a telephone -/
  nightLotStandards : Bool
  /-- (7) cooperation, (8) no solicitation, (9) only qualified drivers -/
  cooperation : Bool
  noSolicitation : Bool
  qualifiedDrivers : Bool
  /-- (10) no more towing capacity than necessary -/
  minimalCapacity : Bool
  /-- (14) report hazards and remain until an officer arrives or removal is authorized -/
  reportAndRemain : Bool
  /-- (16) removals at an officer's direction documented -/
  documented : Bool
  deriving DecidableEq, Repr

/-- Art. X(J): an agreement contains the required terms. -/
def Agreement.ok (a : Agreement) : Bool :=
  a.around_the_clock && a.responseMinutes ≤ 6 && a.safePlaceMiles ≤ 1
    && 48 ≤ a.freeStorageHours && a.nightLotStandards && a.cooperation && a.noSolicitation
    && a.qualifiedDrivers && a.minimalCapacity && a.reportAndRemain && a.documented

/-- Art. X(J)(5): the night window "from 10:00 p.m. to 6:00 a.m.", in minutes
after midnight. -/
def nightWindow (minute : Nat) : Bool := 22 * 60 ≤ minute || minute < 6 * 60

/-- Art. X(J)(11): when the contract operator fails to respond in time, an
incident management supervisor or officer who has found a public emergency
may direct any permitted wrecker to clear the scene. -/
def mayDirectOtherWrecker (contractorLate publicEmergency otherHasPermit : Bool) : Bool :=
  contractorLate && publicEmergency && otherHasPermit

/-- Art. X(J)(12): emergency road service: towing, gasoline, tire changing, or
other services the agreement names. -/
inductive RoadService where
  | towing | gasoline | tireChange | otherNamedInAgreement
  deriving DecidableEq, Repr

/-- Art. X(J)(13): the Sheriff or designee may redirect patrols on a public
emergency or when public safety requires. -/
def mayRedirectPatrol (publicEmergency publicSafety : Bool) : Bool :=
  publicEmergency || publicSafety

/-! ## 3. Statements and proofs -/

/-- A county contract replaces the permit requirement. -/
theorem contract_suffices : mayOperateHeavyDuty false true = true := rfl

/-- The 45-minute standard is the same for the officer's request and the
violation: a truck late enough to be a violation would also justify a second. -/
theorem forty_five_aligned (m : Nat) : lateArrivalViolation m = officerMayRequestAnother m := rfl

/-- Once a truck has accepted, no other truck may load. -/
theorem only_acceptor_loads (listed : Bool) : mayLoadHeavy listed false true = false := by
  cases listed <;> rfl

/-- A sample conforming winch, ¾ inch rope. -/
def stdWinch : Winch := { ratingLbs := 30_000, ropeFeet := 200, ropeSixteenths := 12, swaged := true }

/-- A sample conforming truck. -/
def stdTruck : HeavyTruck :=
  { tons := 5, airBrakes := true, tandemAxles := true, phone24h := true, radio24h := true,
    tdlrBoom := true, boomTons := 30, winches := [stdWinch, stdWinch] }

/-- **Art. V(E) and the definition differ.** With one-inch rope a truck meets
V(E) ("or larger") but not the definition's "¾ inch"; and a truck of any
weight without air brakes or radio can meet the definition but not V(E). -/
theorem definition_and_ve_differ :
    let big := { stdWinch with ropeSixteenths := 16 }
    let t1 := { stdTruck with winches := [big, big] }
    let t2 := { stdTruck with tons := 1, airBrakes := false, radio24h := false }
    (t1.meetsVE = true ∧ t1.meetsDefinition = false)
      ∧ (t2.meetsVE = false ∧ t2.meetsDefinition = true) := by
  decide

/-- With exactly ¾ inch rope on every winch, V(E) implies the definition. -/
theorem ve_implies_definition_three_quarter (t : HeavyTruck)
    (h : t.winches.all (·.ropeSixteenths == 12)) (hv : t.meetsVE = true) :
    t.meetsDefinition = true := by
  simp only [HeavyTruck.meetsVE, HeavyTruck.meetsDefinition, Bool.and_eq_true,
    decide_eq_true_eq] at hv ⊢
  obtain ⟨⟨⟨⟨⟨⟨⟨_, _⟩, h2⟩, _⟩, _⟩, h5⟩, h6⟩, h7⟩ := hv
  refine ⟨⟨⟨h5, h2⟩, h6⟩, ?_⟩
  have : t.winches.filter Winch.meetsVE = t.winches.filter (fun w =>
      decide (30_000 ≤ w.ratingLbs) && decide (200 ≤ w.ropeFeet) && w.ropeSixteenths == 12
        && w.swaged) := by
    apply List.filter_congr
    intro w hw
    have := List.all_eq_true.mp h w hw
    simp only [beq_iff_eq] at this
    simp [Winch.meetsVE, this]
  rw [← this]; exact h7

/-- The sample truck meets both. -/
theorem std_truck_ok : stdTruck.meetsVE = true ∧ stdTruck.meetsDefinition = true := by decide

/-- Every permit holder answers to Article VII. -/
theorem all_under_vii (h : Holder) : governingArticle h = "VII" := rfl

/-- Insurance tiers never decrease with capacity. -/
theorem coverage_monotone (a b : Nat) (h : a ≤ b) : requiredCoverage a ≤ requiredCoverage b := by
  unfold requiredCoverage
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- The tiers: 50 vehicles, $9,000; 51, $18,000; 99, $18,000; 100, $25,000. -/
theorem coverage_tiers :
    requiredCoverage 50 = 9_000_00 ∧ requiredCoverage 51 = 18_000_00
      ∧ requiredCoverage 99 = 18_000_00 ∧ requiredCoverage 100 = 25_000_00 := by decide

/-- The tiers leave no gap: every capacity has a figure, at least $9,000. -/
theorem coverage_floor (c : Nat) : 9_000_00 ≤ requiredCoverage c := by
  unfold requiredCoverage; split <;> (try split) <;> omega

/-- A permit holder that moves its lot is not permitted at the new one. -/
theorem permit_location_bound : mayStore false false true true false = false := rfl

/-- Operator authorization alone does not let an unpermitted lot take a
vehicle from a scene: "and otherwise allowed" is needed too. -/
theorem operator_authorization_alone_insufficient :
    mayTransportToLot false true false = false := rfl

/-- With a Written Directive naming a lot, only that lot will do. -/
theorem directive_lot_only (p : Place) (h : storagePlaceOk true p = true) : p = .directiveLot := by
  cases p <;> simp_all [storagePlaceOk]

/-- Personal property comes out whether or not fees are paid. -/
theorem property_before_payment : personalPropertyReleaseOk false true = true := rfl

/-- **The disclosure window is shorter than the denial window.** A seven-year-old
moral turpitude misdemeanor need not be listed on a storage lot application,
yet requires denial. -/
theorem disclosure_window_shorter_than_denial_window :
    mustDisclose { felony := false, jailable := true, maxFine := 0, yearsAgo := 7,
                   coveredPerson := true } = false
      ∧ decide1 { moralTurpitudeYears := some 7 } = .mustDeny := by decide

/-- A misdemeanor punishable only by a $200 fine is not listed; $200.01 is. -/
theorem fine_threshold :
    mustDisclose { felony := false, jailable := false, maxFine := 200_00, yearsAgo := 0,
                   coveredPerson := true } = false
      ∧ mustDisclose { felony := false, jailable := false, maxFine := 200_01, yearsAgo := 0,
                       coveredPerson := true } = true := by decide

/-- A clean record may be granted. -/
theorem clean_record : decide1 {} = .mayGrant := rfl

/-- A pending case alone gives only a temporary denial; with a recent
violation it is a denial outright. -/
theorem pending_only_temporary :
    decide1 { pendingMoralTurpitudeClassB := true } = .temporaryDenial
      ∧ decide1 { pendingMoralTurpitudeClassB := true, violationYears := some 1 } = .mustDeny := by
  decide

/-- Felony look-back: four years ago, deny; five years ago, the ground is gone
(but an indictment or supervision is enough at any time). -/
theorem felony_lookback :
    decide1 { felonyYears := some 4 } = .mustDeny ∧ decide1 { felonyYears := some 5 } = .mayGrant
      ∧ decide1 { felonyYears := some 20, felonySupervision := true } = .mustDeny := by decide

/-- **One violation blocks renewal but compels no revocation.** A company with
a single violation last year must be refused renewal, but Art. VII(A)(3)
does not require revoking its current permit. -/
theorem one_violation_blocks_renewal_not_permit :
    decide1 { violationYears := some 1 } = .mustDeny ∧ mandatoryRevocation 1 = false := by decide

/-- Revocation becomes mandatory at the fourth violation in two years. -/
theorem fourth_violation_revokes (n : Nat) : mandatoryRevocation n = true ↔ 4 ≤ n := by
  simp [mandatoryRevocation]; omega

/-- Every mandatory denial ground is also a discretionary revocation ground. -/
theorem deny_ground_revoke_ground (r : Record) (h : decide1 r = .mustDeny) :
    mayRevokeOrSuspend r [] = true := by
  simp [mayRevokeOrSuspend, h]

/-- Art. IX's ground feeds Article VII. -/
theorem rate_study_revocable : mayRevokeOrSuspend {} (rateStudyGround true) = true := rfl

/-- A deputy without supervisory rank cannot take an adverse action. -/
theorem deputy_lacks_authority : hasAuthority .deputy = false := rfl

/-- The unethical-behavior ladder reaches the County Attorney at the third
instance and stays there. -/
theorem unethical_ladder (n : Nat) (h : 3 ≤ n) : unethicalResponse n = .referToCountyAttorney := by
  match n, h with
  | k + 3, _ => rfl

/-- **No written notice is required for a suspension or revocation**, though
the appeal clock still runs from the action. -/
theorem no_written_notice_for_revocation :
    writtenNoticeRequired .revocation = false ∧ writtenNoticeRequired .suspension = false
      ∧ writtenNoticeRequired .denial = true := by decide

/-- Felony, moral turpitude and suspended-license actions are not appealable;
others are. -/
theorem non_appealable :
    appealable (some .felony) none = false ∧ appealable (some .moralTurpitude) none = false
      ∧ appealable none (some .licenseSuspended) = false
      ∧ appealable (some .recentViolation) (some .overcharge) = true := by decide

/-- An appeal on the sixth working day is forfeited. -/
theorem sixth_day_forfeits : stage true 6 = .forfeited ∧ stage true 5 = .committee := by decide

/-- A non-appealable action goes to the Commander whatever the timing. -/
theorem nonappealable_to_commander (d : Nat) : stage false d = .commanderReviewOnly := rfl

/-- A valid committee has at least two members. -/
theorem committee_at_least_two (c : Committee) (h : c.valid = true) : 2 ≤ c.size := by
  simp [Committee.valid] at h
  simp [Committee.size, h.1, h.2]

/-- Ninety working days span 124 calendar days at the least, on this model. -/
theorem ninety_working_days : calendarSpan 90 = 124 := by decide

/-- **The continuation breaks the cap.** A continuation the committee may order
(90 working days) is a suspension longer than the 90 calendar days allowed. -/
theorem continued_suspension_breaks_cap :
    continuationOk 90 = true ∧ suspensionOk (calendarSpan 90) = false := by decide

/-- The working-day span is never shorter than the count. -/
theorem span_ge (w : Nat) : w ≤ calendarSpan w := by
  unfold calendarSpan; split <;> omega

/-- Waiting 90 working days needs the Reinstatement Fee; 180 does not. -/
theorem reapply_paths :
    mayReapply 90 false = false ∧ mayReapply 90 true = true ∧ mayReapply 180 false = true
      ∧ mayReapply 89 true = false := by decide

/-- Paying the fee never makes reapplication harder. -/
theorem fee_only_helps (d : Nat) (h : mayReapply d false = true) : mayReapply d true = true := by
  simp [mayReapply] at *; omega

/-- The not-towed-to-the-location defense is a storage lot's alone. -/
theorem lot_defense_only_for_lots :
    defeated .towTruck [.notTowedToLot] = false ∧ defeated .storageLot [.notTowedToLot] = true := by
  decide

/-- Every other defense is open to every holder. -/
theorem other_defenses_open (h : Holder) (d : Defense) (hd : d ≠ .notTowedToLot) :
    defeated h [d] = true := by
  cases d <;> simp_all [defeated, defenseAvailable]

/-- Outside an active program or off a designated segment, Article IV.B governs. -/
theorem iv_b_default {α} (x : Option α) (y : α) : governing x y (articleXApplies false true) = y := rfl

/-- Where Article X applies and speaks, it controls. -/
theorem x_controls {α} (x y : α) : governing (some x) y (articleXApplies true true) = x := rfl

/-- A passenger without a license may not ride unless from the towed vehicle. -/
theorem riders : mayRide false false = false ∧ mayRide true false = true := by decide

/-- Removing a vehicle without the officer's permission fails X(I) even if every
order was obeyed. -/
theorem removal_needs_permission : obeysLawEnforcement true false true = false := rfl

/-- **The CPI adjustment can move the rate off $60.** With the index up 10%,
the $60.00 of Art. X(G) becomes $66.00. -/
theorem cpi_adjusted_rate_can_leave_60 : cpiAdjusted 60_00 110 100 = 66_00 := by decide

/-- An unchanged index leaves any rate where it was. -/
theorem cpi_identity (r i : Nat) (h : 0 < i) : cpiAdjusted r i i = r := by
  simp [cpiAdjusted, Nat.mul_div_cancel _ h]

/-- Without HGAC or Court money there is no program and no rate setter. -/
theorem unfunded : programFunded false false = false ∧ rateSetter false false = .noProgram := by
  decide

/-- The night window covers 11 p.m. and 5:59 a.m. but not 6 a.m. or 9:59 p.m. -/
theorem night_window :
    nightWindow (23 * 60) = true ∧ nightWindow (5 * 60 + 59) = true
      ∧ nightWindow (6 * 60) = false ∧ nightWindow (21 * 60 + 59) = false := by decide

/-- A seven-minute response term fails X(J)(6). -/
theorem seven_minutes_fails (a : Agreement) (h : a.responseMinutes = 7) : a.ok = false := by
  simp [Agreement.ok, h]

/-- A drug test failure is only an exposure, and only under a freeway contract. -/
theorem drug_test_contract_only : drugTestExposure false true = false := rfl

/-! ### Worked cases -/

-- A storage lot for 75 vehicles with $20,000 cover and 30 days' notice passes;
-- with $15,000 it fails.
example : insuranceOk 75 20_000_00 30 true true true true = true
    ∧ insuranceOk 75 15_000_00 30 true true true true = false := by decide
-- 29 days' cancellation notice is not enough.
example : insuranceOk 10 9_000_00 29 true true true true = false := by decide
-- TMS entry three hours after acceptance is late.
example : tmsEntryTimely 3 = false ∧ tmsEntryTimely 2 = true := by decide
-- An unsworn application is incomplete however full.
example : LotApplication.complete
    { underOath := false, convictionsListed := true, partners := true, officers := true,
      owners := true, manager := true, addresses := true, capacity := true, fence := true,
      allWeatherSurface := true, signs := true, lighting := true } = false := by decide
-- A corporation signed by its president only fails VI(B)(2); a sole proprietor need not.
example : corporateSignatureOk true true false = false ∧ corporateSignatureOk false false false = true :=
  by decide
-- Re-inspection after a suspension costs $200; the first inspection is included.
example : inspectionCharge true = 200_00 ∧ inspectionCharge false = 0 := by decide
-- Dismantling with a police auction receipt is allowed; with nothing, not.
example : mayDismantle false false true false = true ∧ mayDismantle false false false false = false :=
  by decide
-- A heavy duty truck arriving 50 minutes after accepting violates V(D)(4).
example : lateArrivalViolation 50 = true ∧ lateArrivalViolation 45 = false := by decide
-- Surrendering the chip two working days later is late.
example : surrenderTimely 2 = false := by decide
-- A continued suspension of 5 working days is too short; 7 is the floor.
example : continuationOk 5 = false ∧ continuationOk 7 = true := by decide
-- A second unethical incident: notice plus a request for a statement.
example : unethicalResponse 2 = .noticeAndStatement := rfl
-- A complaint against an officer that was referred is not investigated by the HCSO.
example : hcsoInvestigates true true = false ∧ hcsoInvestigates false true = true := by decide
-- The VCD Supervisor, district Lieutenant and one more supervisor: three members.
example : ({ vcdSupervisor := true, districtLieutenant := true, otherPatrolSupervisors := 1 }
    : Committee).size = 3 := rfl

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(28, "A_Permit_Required"),
   (28, "B_Application_Process_(Heavy_Duty_Tow_Trucks)"),
   (28, "D_HCSO_Dispatch_Of_Heavy_Duty_Tow_Trucks"),
   (28, "E_Requirements"),
   (28, "F_Denial,_Refusal_To_Renew,_Suspension,_Or_Revocation_(Heavy_Duty_Tow_Trucks)"),
   (28, "A_Permit_Required_(Vehicle_Storage_Facilities)"),
   (28, "B_Application_Process_(Vehicle_Storage_Facilities)"),
   (28, "E_Insurance"),
   (28, "G_Storage_Lot_Operational_Rules_And_Regulations"),
   (28, "H_Duties_And_Responsibilities"),
   (28, "J_Denial,_Refusal_To_Renew,_Suspension,_Or_Revocation"),
   (28, "A_Denial_Or_Refusal_To_Renew_Permit_And_ID_Card"),
   (28, "B_Notice_Of_Adverse_Action_By_The_HCSO"),
   (28, "C_Hearing_Process"),
   (28, "D_Sanctions;_Reinstatement"),
   (28, "E_Affirmative_Defenses_To_Suspension_Or_Revocation"),
   (28, "IX_Revision_Of_Tow_Rates"),
   (28, "A_Applicability"),
   (28, "E_Motorist_Guidelines"),
   (28, "F_Drug_Testing"),
   (28, "H_Permitted_Riders"),
   (28, "I_Obedience_To_Law_Enforcement"),
   (28, "J_Towing_Agreements")]

#guard countyCitesExist countyCites

/-- State law the provisions refer to: Transportation Code § 545.306 (X(J)'s
state law reference) and ch. 683 (VI(G)(4), abandoned vehicles). -/
def cites : List (Code × String) := [(.TN, "545.306"), (.TN, "683.001")]

#guard citesExist cites

end TxLaw.Harris.Rules.BusinessTowStorage
