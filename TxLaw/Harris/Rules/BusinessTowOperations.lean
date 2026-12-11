import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28G: tow truck operations

What the county's tow truck ordinance for law enforcement towing (Order of
6-9-2020, amended 1-4-2022) says outside its fee schedule: jurisdiction and
construction (Art. I(B)–(C)), the definitions (Art. I(D)), surrender of
county property (Art. I(E)), the Towing Company's Permit and Chip, application,
issuance, transfer, insurance, truck markings and records (Art. II(A)–(K)),
the Operator's ID card (Art. III(A)–(F)), and the operating rules: equipment
and safety, Law Enforcement Scenes, Evidentiary Crime Scenes, Matching and
Dispatching (Art. IV(A)–(F)). The fee schedule, permit clocks and freeway
rates are in `TxLaw.Harris.Rules.Towing`; this block restates the two figures
of Art. II(A) that repeat Art. VI(I) and checks they agree. Written from
`data/derived/harris/text.jsonl` in the three passes of `TxLaw.Rules.Theft`:
types, the text clause by clause, statements and proofs.

Units: money in cents, weights in pounds, lengths in inches unless a name
says feet or yards, chain and rope diameters in sixteenths of an inch, times
of day in minutes after midnight, dates as `yyyymmdd` numbers.

Findings stated rather than settled silently:
* Art. II(A) exempts Heavy Duty Tow Trucks from carrying a Chip, but Art.
  IV(B) lets "Only Tow Truck Operators with a Permit, Chip and ID card" match
  or load for a Law Enforcement Tow, with no heavy duty exception
  (`heavy_duty_chip_conflict`).
* Art. I(A) says the Ordinance "does not apply to a tow conducted pursuant to
  a contract with the County", yet Art. IV(C) requires a Towing Company towing
  from an Evidentiary Crime Scene "by contract with a Law Enforcement Agency"
  to hold a Permit, and the definition of Contract Tow Truck (I(D)(10)) builds
  the Permit in. For an HCSO contract the two collide (`contract_tow_overlap`).
* Art. IV(D)(4) admits to a Match any truck with a Permit and Chip; Art. IV(B)
  also requires the Operator's ID card. The Match rule alone is too weak
  (`match_rule_weaker_than_scene_rule`).
* Art. IV(A)'s high mounted stop lamp clause ("if its overall width is less
  than 80 inches, or its GVWR is 10,000 pounds or less and is manufactured on
  or after September 1, 1993") parses two ways (`stop_lamp_readings_differ`).
* Art. IV(A) bans "a two-way radio or scanner or ... any two-way radio that can
  transmit on any law enforcement frequency": the first branch already bans
  every two-way radio, so the second adds nothing (`radio_ban_subsumes`).
* Art. IV(D)(1) allows "Only three Tow Trucks" on scene, while (3) requires a
  Match whenever "two or more" are present on the officer's arrival and says
  nothing of which three may stay (`more_present_than_allowed`).
* Art. III(A) lets a changed employer stand on the ID card until it is "next
  issued", while III(E) requires an application to change employer; and
  III(F) refuses an application if the applicant "has violated Article VII",
  which is a procedure article, not a list of duties (comments at
  `employerMayLag`, `applicationAccepted`).
* Art. I(D)(22) cites "Texas Code Criminal Procedure Article 2.12"; the corpus
  has no Art. 2.12 (peace officers are now listed in Art. 2A.001), checked by
  `#guard` below.
* Art. IV(A) asks for "3/8-inch highest steel chains" (presumably "high test")
  and "NFPA 10 2010 edition" fire extinguishers; the words are kept as given.

Not modelled: the content of Article VII (hearings and sanctions), the
Tow Management Company's dispatch algorithm ("conducted by the tow management
company", Art. IV(E)), 16 TAC §§ 86.711 and 86.715 (standards of conduct,
named but not in the corpus), and federal lamp standard 49 C.F.R. § 571.108.
A reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BusinessTowOperations

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Art. I(D)(23): the kinds of Law Enforcement Scene, "the scene of a crime,
collision, or arrest, or the location of a vehicle which is a traffic hazard, a
recovered stolen vehicle, or an abandoned vehicle". -/
inductive SceneKind where
  | crime | collision | arrest | trafficHazard | recoveredStolen | abandoned
  deriving DecidableEq, Repr

/-- Who summoned or initiated a tow, for Art. I(D)(9), (24), (28). -/
inductive Summoner where
  /-- A Law Enforcement Officer, I(D)(22). -/
  | officer
  /-- The owner or operator, or a person with "possession, custody, or
  control of the vehicle". -/
  | ownerOrOperator
  /-- An incident management or private property tow, excluded from Consent
  Tow by I(D)(9). -/
  | incidentManagement
  | privateProperty
  deriving DecidableEq, Repr

/-- Art. I(D)(22): Law Enforcement Officers. -/
inductive OfficerKind where
  | sheriff | fireMarshal | constable | deputy
  /-- "other Peace Officers ... commissioned by Harris County or Harris County
  officials". -/
  | countyCommissionedPeaceOfficer
  /-- A peace officer commissioned by someone else (a city, the state). -/
  | otherPeaceOfficer
  deriving DecidableEq, Repr

/-- HCSO ranks, for Arts. I(E), II(A), IV(B): "rank of Sergeant or above". -/
inductive Rank where
  | deputy | corporal | sergeant | lieutenant | captain | major | chief
  deriving DecidableEq, Repr

/-- Rank order, lowest first. -/
def Rank.level : Rank → Nat
  | .deputy => 0 | .corporal => 1 | .sergeant => 2 | .lieutenant => 3
  | .captain => 4 | .major => 5 | .chief => 6

/-- HCSO personnel as the ordinance sorts them. -/
structure Personnel where
  rank : Rank
  /-- Works in the Vehicular Crimes Division (VCD), I(D)(46). -/
  inVCD : Bool
  /-- "personnel designated as Tow Truck Inspector", I(D)(41). -/
  designatedInspector : Bool
  deriving DecidableEq, Repr

/-- Items of HCSO property, Art. I(E). -/
inductive Instrument where
  | permit | chip | idCard
  deriving DecidableEq, Repr

/-- How an application is delivered, Art. II(B). -/
inductive Delivery where
  | hand | usps | privateCourier | fax | email
  deriving DecidableEq, Repr

/-- Where the Ordinance sends a question it does not answer itself. -/
inductive Procedure where
  /-- Article VII: denial, refusal to renew, suspension, revocation. -/
  | articleVII
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Art. I(B): jurisdiction -/

/-- A removal or storage the Ordinance might reach. -/
structure Removal where
  /-- Authorized by Texas Transportation Code § 545.305. -/
  authorizedBy545_305 : Bool
  unincorporated : Bool
  deriving DecidableEq, Repr

/-- Art. I(B): "These rules apply to all removals or storage of Motor
Vehicles authorized by Texas Transportation Code Section 545.305 ... in the
unincorporated areas of Harris County." -/
def inJurisdiction (r : Removal) : Bool := r.authorizedBy545_305 && r.unincorporated

/-! ### Art. I(C): construction -/

/-- The modal words the ordinance uses. -/
inductive Modal where
  | shall | may
  deriving DecidableEq, Repr

/-- Art. I(C): "The word 'shall' is mandatory and not discretionary". The
Code Construction Act (Gov't Code ch. 311) gives "may" its permissive sense. -/
def Modal.mandatory : Modal → Bool
  | .shall => true
  | .may => false

/-- Art. I(C): "The word 'rule' includes 'regulation,' 'ordinance' or 'order'
and all have the same meaning". -/
def meansRule (w : String) : Bool :=
  w ∈ ["rule", "regulation", "ordinance", "order"]

/-- Art. I(C): the Code Construction Act applies "unless an alternative
instruction, definition, or application is contained herein": the
ordinance's own reading wins when it has one. -/
def construe (ordinanceReading : Option α) (codeConstructionAct : α) : α :=
  ordinanceReading.getD codeConstructionAct

/-! ### Art. I(D): definitions the rules use -/

/-- I(D)(9), (24), (28): the facts that classify a tow. -/
structure TowFacts where
  summoner : Summoner
  atLawEnforcementScene : Bool
  atEvidentiaryCrimeScene : Bool
  /-- "the vehicle owner is unwilling or unable to designate a tow operator" -/
  ownerDesignates : Bool
  deriving DecidableEq, Repr

/-- I(D)(24) Law Enforcement Tow: "Any tow conducted at a Law Enforcement
Scene or Evidentiary Crime Scene initiated by a Law Enforcement Officer." -/
def isLawEnforcementTow (t : TowFacts) : Bool :=
  (t.atLawEnforcementScene || t.atEvidentiaryCrimeScene) && t.summoner == .officer

/-- I(D)(9) Consent Tow: summoned by the owner or operator or a person in
control; "does not include an incident management tow or a private property
tow". -/
def isConsentTow (t : TowFacts) : Bool := t.summoner == .ownerOrOperator

/-- I(D)(28) Nonconsent Tow: "every instance in which the vehicle owner is
unwilling or unable to designate a tow operator". -/
def isNonconsentTow (t : TowFacts) : Bool := !t.ownerDesignates

/-- I(D)(23): every listed kind is a Law Enforcement Scene. -/
def isLawEnforcementScene (_ : SceneKind) : Bool := true

/-- I(D)(22): who is a Law Enforcement Officer. -/
def isLawEnforcementOfficer : OfficerKind → Bool
  | .otherPeaceOfficer => false
  | _ => true

/-- I(D)(10) Contract Tow Truck. -/
structure ContractTruck where
  underContractWithLEAgency : Bool
  hasValidPermit : Bool
  ownedByLEAgency : Bool
  deriving DecidableEq, Repr

/-- I(D)(10): under contract with a Law Enforcement Agency, "also possesses a
valid Permit under this Ordinance", and not owned and operated by the agency. -/
def isContractTowTruck (c : ContractTruck) : Bool :=
  c.underContractWithLEAgency && c.hasValidPermit && !c.ownedByLEAgency

/-- One winch on a heavy duty truck, I(D)(18). -/
structure Winch where
  ratingLb : Nat
  ropeFeet : Nat
  /-- Wire rope diameter in sixteenths of an inch (¾ inch = 12). -/
  ropeSixteenths : Nat
  swaged : Bool
  deriving DecidableEq, Repr

/-- I(D)(18) Heavy Duty Tow Truck specification. -/
structure HeavyDutySpec where
  tdlrApproved : Bool
  extendableBoom : Bool
  tandemAxle : Bool
  boomTons : Nat
  winches : List Winch
  deriving DecidableEq, Repr

/-- I(D)(18): a winch meets "a minimum of 30,000 pound manufacturer rating
with a minimum of 200 feet of ¾ inch diameter wire rope", rope end swaged.
Choice: "¾ inch diameter" read as at least ¾ inch. -/
def Winch.ok (w : Winch) : Bool :=
  30_000 ≤ w.ratingLb && 200 ≤ w.ropeFeet && 12 ≤ w.ropeSixteenths && w.swaged

/-- I(D)(18): "minimum boom manufacturer rating of 30 Tons", "a minimum of two
winches" meeting the winch test. -/
def isHeavyDuty (h : HeavyDutySpec) : Bool :=
  h.tdlrApproved && h.extendableBoom && h.tandemAxle && 30 ≤ h.boomTons
    && 2 ≤ (h.winches.filter Winch.ok).length

/-- I(D)(20) Hooked Up. -/
structure HookUp where
  attached : Bool
  lifted : Bool
  towLights : Bool
  safetyChains : Bool
  /-- `none` when no dolly is needed; otherwise whether it is raised. -/
  dollyRaised : Option Bool
  deriving DecidableEq, Repr

/-- I(D)(20): attached, lifted, tow lights and safety chains, dolly raised "if
necessary", "such that the only act remaining ... is to drive away". -/
def isHookedUp (h : HookUp) : Bool :=
  h.attached && h.lifted && h.towLights && h.safetyChains && h.dollyRaised.getD true

/-- I(D)(27): the night period "between 10:00 P.M. and 6:00 A.M.", minutes
after midnight. -/
def isNight (t : Nat) : Bool := 22 * 60 ≤ t || t < 6 * 60

/-- A place a vehicle might be taken, I(D)(27), (33). -/
structure Place where
  permittedVSF : Bool
  licensedStorage : Bool
  lighted : Bool
  manned24h : Bool
  phoneAccess : Bool
  /-- A Safe Place under I(D)(33)'s criteria (age and condition of the owner,
  children, remoteness, aid nearby, time, weather, neighborhood, familiarity);
  the weighing is left to judgement, so it is a fact here. -/
  safePlace : Bool
  deriving DecidableEq, Repr

/-- I(D)(27) Nearest Place Of Safety: at night a permitted VSF that is
lighted, manned 24 hours and gives phone access, "or other safe place"; at
other times "the nearest licensed storage facility or other safe place".
(Nearness is not modelled: this is the test a candidate must pass.) -/
def qualifiesAsPlaceOfSafety (t : Nat) (p : Place) : Bool :=
  if isNight t then (p.permittedVSF && p.lighted && p.manned24h && p.phoneAccess) || p.safePlace
  else p.licensedStorage || p.safePlace

/-- Why a vehicle cannot be driven, I(D)(34), (51). -/
inductive Disability where
  | flatTire | mechanical | outOfGas | collisionDamage | otherNonCollision
  deriving DecidableEq, Repr

/-- I(D)(34) Stalled Vehicle: "due to other factors other than physical damage
from a collision". -/
def isStalled (d : Disability) : Bool := d != .collisionDamage

/-- I(D)(51) Wrecked Vehicle: "due to a collision, is incapable of being driven
or moved". -/
def isWrecked (d : Disability) : Bool := d == .collisionDamage

/-- I(D)(16) Freeway: the right-of-way of a divided, controlled-access
highway, "excluding frontage or service roads". -/
inductive RoadPart where
  | lane | ramp | shoulder | unimproved | frontage
  deriving DecidableEq, Repr

def isFreewayPart (controlledAccessDivided : Bool) : RoadPart → Bool
  | .frontage => false
  | _ => controlledAccessDivided

/-- I(D)(37) Tow: removal of a vehicle "by means of a Tow Truck only". -/
def isTow (byTowTruck : Bool) : Bool := byTowTruck

/-- I(D)(50) Working Day: weekdays (`weekday` 0 = Monday) that are not county
holidays. -/
def isWorkingDay (weekday : Nat) (countyHoliday : Bool) : Bool :=
  weekday % 7 < 5 && !countyHoliday

/-- I(D)(11) Conviction: a finding of guilt or plea of guilty or nolo
contendere, unless held invalid or dismissed and discharged. -/
structure Disposition where
  guiltyFinding : Bool
  guiltyOrNoloPlea : Bool
  heldInvalid : Bool
  dismissedAndDischarged : Bool
  deriving DecidableEq, Repr

def isConviction (d : Disposition) : Bool :=
  (d.guiltyFinding || d.guiltyOrNoloPlea) && !d.heldInvalid && !d.dismissedAndDischarged

/-- I(D)(47) Vehicle Owner: the legal or registered owner, or an authorized
representative "who is physically present at the Law Enforcement Scene". -/
def isVehicleOwner (registeredOwner representative presentAtScene : Bool) : Bool :=
  registeredOwner || (representative && presentAtScene)

/-- I(D)(1) Adverse Action: a permit, chip or ID "collected by or surrendered
to a Tow Truck Inspector or HCSO VCD supervisor". -/
def isAdverseAction (collectedByInspectorOrVCDSupervisor : Bool) : Bool :=
  collectedByInspectorOrVCDSupervisor

/-- I(D)(25) Match: "utilized only when the Towing Management System is
unavailable". -/
def matchUsed (tmsAvailable : Bool) : Bool := !tmsAvailable

/-! ### Art. I(E): surrender of department property -/

/-- I(E): "All ID Cards, Chips and Permits are the property of the HCSO." -/
def ownedByHCSO (_ : Instrument) : Bool := true

/-- I(E): "Any HCSO VCD supervisor with rank of Sergeant or above, or other
personnel designated as Tow Truck Inspector" may require surrender. -/
def mayRequireSurrender (p : Personnel) : Bool :=
  (p.inVCD && Rank.sergeant.level ≤ p.rank.level) || p.designatedInspector

/-- I(E): refusing to surrender when properly required is a violation. -/
def refusalViolation (requiredBy : Personnel) (refused : Bool) : Bool :=
  mayRequireSurrender requiredBy && refused

/-- I(E): surrendered property is held "pending any appeal under Article
VII", and the appeal lies "to the HCSO pursuant to Article VII". -/
def surrenderAppeal : Procedure := .articleVII

/-! ### Art. II(A): Permit and Chip required -/

/-- A Towing Company's standing for one truck. -/
structure TruckStanding where
  currentPermit : Bool
  chip : Bool
  tmsAccountActive : Bool
  heavyDuty : Bool
  permitAffixedRearVisible : Bool
  deriving DecidableEq, Repr

/-- II(A): Law Enforcement Tows need "a current and valid Permit, Chip and
where utilized, an active TMS account". -/
def mayPerformLETows (s : TruckStanding) (tmsArea : Bool) : Bool :=
  s.currentPermit && s.chip && (!tmsArea || s.tmsAccountActive)

/-- II(A): "The Permit shall be affixed to the rear of the Tow Truck and be
clearly visible at all times." -/
def permitDisplayViolation (s : TruckStanding) : Bool := !s.permitAffixedRearVisible

/-- II(A): "possess more than one Chip with the same number or ... a Chip that
does not match a Tow Truck's Permit number". `chips` are the numbers held for
the truck whose permit number is `permitNo`. -/
def chipPossessionViolation (chips : List Nat) (permitNo : Nat) : Bool :=
  chips.any (fun c => 2 ≤ chips.count c) || chips.any (· != permitNo)

/-- II(A): the Operator must carry the Chip "at all times when operating",
"Except as to Heavy Duty Tow Trucks". -/
def chipCarryViolation (s : TruckStanding) (carrying : Bool) : Bool :=
  !s.heavyDuty && !carrying

/-- II(A): "The HCSO shall only issue one metal Chip per Tow Truck." -/
def chipsIssuable (alreadyIssued : Nat) : Bool := alreadyIssued == 0

/-- II(A): "An altered or mutilated Chip shall not be used in the Matching
process." -/
def chipUsableInMatch (alteredOrMutilated : Bool) : Bool := !alteredOrMutilated

/-- II(A): a lost or stolen Permit or Chip needs "a police report" and the
company pays for the replacement. -/
def replacementAllowed (policeReport paid : Bool) : Bool := policeReport && paid

/-- II(A): the Law Enforcement Administrative Fee, $27.50 (same figure as
Art. VI(I) in `TxLaw.Harris.Rules.Towing.administrativeFee`). -/
def adminFee : Nat := 27_50

/-- II(A): "the Harris County rate of $145.50" a VSF collects with the fee. -/
def countyTowRate : Nat := 145_50

/-- II(A): remitted to the TMC per vehicle, $22.00 (Art. VI(I) repeats it). -/
def remitPerVehicle : Nat := 22_00

/-- II(A): collected from the owner before a VSF releases a vehicle. -/
def vsfCollects : Nat := adminFee + countyTowRate

/-- II(A): the remittance is due "within the first 10 days of the following
month, through ACH". `day` is the day of the following month. -/
def remitTimely (day : Nat) (viaACH : Bool) : Bool := 1 ≤ day && day ≤ 10 && viaACH

/-! ### Art. II(B): application -/

/-- II(B): what the written Application must contain and carry. -/
structure TruckApplication where
  yearMake : Bool
  vin : Bool
  permitPlate : Bool
  ownerContact : Bool
  operatorLicense : Bool
  insuranceDetails : Bool
  storageLots : Bool
  originalSignature : Bool
  cabCard : Bool
  registrationReceipt : Bool
  inspectionProof : Bool
  recentInvoice : Bool
  businessCard : Bool
  /-- Original certificate naming HCSO VCD/Towing and Storage Unit as holder. -/
  insuranceCertificate : Bool
  delivery : Delivery
  deriving DecidableEq, Repr

/-- II(B): "No Application, or supporting documentation, may be submitted by
facsimile or electronic mail." -/
def deliveryAllowed : Delivery → Bool
  | .hand | .usps | .privateCourier => true
  | .fax | .email => false

/-- II(B): the eight items, the six attachments and an allowed delivery. -/
def applicationComplete (a : TruckApplication) : Bool :=
  a.yearMake && a.vin && a.permitPlate && a.ownerContact && a.operatorLicense
    && a.insuranceDetails && a.storageLots && a.originalSignature
    && a.cabCard && a.registrationReceipt && a.inspectionProof && a.recentInvoice
    && a.businessCard && a.insuranceCertificate && deliveryAllowed a.delivery

/-! ### Art. II(D): issuance -/

/-- II(D): "If the HCSO determines that the applicant has satisfied all
requirements ... it shall issue a Permit and Chip." Read with II(C) (in
`Towing`): no permit takes effect until the permit fee is paid. -/
def mustIssue (allRequirementsMet : Bool) : Bool := allRequirementsMet

/-- II(D): "shall not approve an Application for a replacement Chip unless
the applicant already possesses a valid Tow Truck Permit." -/
def replacementChipApprovable (validPermit : Bool) : Bool := validPermit

/-! ### Art. II(G): nontransferable -/

/-- II(G): the four conditions for moving a Permit or Chip to a replacement truck. -/
structure Transfer where
  toReplacementTruck : Bool
  sameCompany : Bool
  writtenPermission : Bool
  passesInspection : Bool
  insuranceProof : Bool
  deriving DecidableEq, Repr

/-- II(G): "not assignable or transferable, except" to a replacement truck
meeting all four conditions. -/
def transferAllowed (t : Transfer) : Bool :=
  t.toReplacementTruck && t.sameCompany && t.writtenPermission && t.passesInspection
    && t.insuranceProof

/-- II(G): "Failure to utilize the TMS to receive and process Dispatched tow
requests from the HCSO in an area utilizing the TMS is a violation". -/
def tmsUseViolation (tmsArea usedTMS : Bool) : Bool := tmsArea && !usedTMS

/-! ### Art. II(H): insurance -/

/-- II(H): one truck's insurance as certified. -/
structure Insurance where
  /-- Combined single limit per truck per incident, cents. -/
  liability : Nat
  /-- On hook / cargo coverage, cents. -/
  onHook : Nat
  /-- Days of notice to HCSO of cancellation or material change. -/
  noticeDays : Nat
  authorizedTexasCarrier : Bool
  /-- Certificate states the truck is covered, identifies it by year, make
  and VIN and lists the drivers, and states compliance with the limits. -/
  certificateStatements : Bool
  carriedInTruck : Bool
  meetsOtherStatutes : Bool
  deriving DecidableEq, Repr

/-- II(H): "A minimum of $500,000 liability insurance per tow truck per incident". -/
def minLiability : Nat := 500_000_00

/-- II(H): "an on hook/ cargo insurance policy of at least $100,000.00". -/
def minOnHook : Nat := 100_000_00

/-- II(H): the certificate must "provide for 30 days notice". Read as at least 30. -/
def minNoticeDays : Nat := 30

/-- II(H): the policy terms that are conditions of issuing a Permit. -/
def insuranceSufficient (i : Insurance) : Bool :=
  minLiability ≤ i.liability && minOnHook ≤ i.onHook && minNoticeDays ≤ i.noticeDays
    && i.authorizedTexasCarrier && i.certificateStatements && i.meetsOtherStatutes

/-- II(H): "A Towing Company shall not participate in any Law Enforcement Tows
if it fails to provide the required insurance limits." -/
def insuranceAllowsLETows (i : Insurance) : Bool := insuranceSufficient i

/-- II(H): "Proof of insurance shall be carried in the Tow Truck at all times." -/
def proofCarriedViolation (i : Insurance) : Bool := !i.carriedInTruck

/-! ### Art. II(I): markings -/

/-- One painted marking; sizes in eighths of an inch. -/
structure Lettering where
  heightEighths : Nat
  widthEighths : Nat
  deriving DecidableEq, Repr

/-- II(I): the company name and phone on the doors: "at least three inches
high and 1/2 inch wide", contrasting, "clearly visible at 50 feet". -/
def doorLetteringOK (l : Lettering) (contrasting : Bool) (visibleFeet : Nat) : Bool :=
  24 ≤ l.heightEighths && 4 ≤ l.widthEighths && contrasting && 50 ≤ visibleFeet

/-- II(I): "All other required markings shall be at least two inches high and
1/2 inch wide". -/
def otherLetteringOK (l : Lettering) : Bool := 16 ≤ l.heightEighths && 4 ≤ l.widthEighths

/-- II(I): the markings a permitted truck carries. -/
structure Markings where
  legalNameAsOnCabCard : Bool
  officeCityState : Bool
  doorNamePhone : Option Lettering
  doorContrasting : Bool
  doorVisibleFeet : Nat
  ghostLettering : Bool
  tdlrPermitPlate : Bool
  /-- "HCW" followed by the permit number on each side of the front fenders. -/
  hcwOnBothFenders : Bool
  /-- VSF address on the bed, or both sides of the rollback or storage box. -/
  vsfAddress : Option Lettering
  ownerNameBothSides : Option Lettering
  magneticOrRemovable : Bool
  unrelatedStickers : Bool
  deriving DecidableEq, Repr

/-- II(I): "It is a violation of this Ordinance if a Permitted Towing Company:
Fails to satisfy any requirements ...; or Uses magnetic or removable signs; or
Has additional stickers or logos that are not related to ... towing". -/
def markingsViolation (m : Markings) : Bool :=
  let door := match m.doorNamePhone with
    | some l => doorLetteringOK l m.doorContrasting m.doorVisibleFeet
    | none => false
  let other (o : Option Lettering) := match o with
    | some l => otherLetteringOK l
    | none => false
  !(m.legalNameAsOnCabCard && m.officeCityState && door && !m.ghostLettering
      && m.tdlrPermitPlate && m.hcwOnBothFenders && other m.vsfAddress
      && other m.ownerNameBothSides)
    || m.magneticOrRemovable || m.unrelatedStickers

/-! ### Art. II(J): records -/

/-- II(J): Law Enforcement Tow records kept "for a minimum period of three
years". May a record `ageYears` old be discarded? -/
def mayDiscardRecord (ageYears : Nat) : Bool := 3 ≤ ageYears

/-- II(J): failure to give access or requested records is a violation. -/
def recordsViolation (accessGiven recordsProvided : Bool) : Bool :=
  !accessGiven || !recordsProvided

/-! ### Arts. II(K), III(F), IV(F): adverse actions -/

/-- II(K) (Permit, Chip), III(F) (ID card), IV(F) (ID card or Permit for
Article IV violations): the HCSO "shall deny, refuse to renew, suspend, or
revoke ... in accordance with Article VII". -/
def adverseActionProcedure : Instrument → Procedure
  | _ => .articleVII

/-- III(F): "An application will not be accepted if the Applicant has violated
Article VII." Article VII sets out how the HCSO acts, so what it would mean
for an applicant to violate it is not stated; it is a fact here. -/
def applicationAccepted (violatedArticleVII : Bool) : Bool := !violatedArticleVII

/-! ### Art. III: Operators and ID cards -/

/-- An Operator at work. -/
structure Operator where
  currentIdCard : Bool
  idDisplayedOnPerson : Bool
  employerOnCard : Bool
  deriving DecidableEq, Repr

/-- III(A): an Operator "must have a current ID card(s) issued by the HCSO to
participate in Law Enforcement Tows". -/
def operatorMayParticipate (o : Operator) : Bool := o.currentIdCard

/-- III(A): nobody shall let anyone drive a Permitted Tow Truck at a Law
Enforcement or Evidentiary Crime Scene without a current ID card. -/
def allowingViolation (o : Operator) (atScene : Bool) : Bool := atScene && !o.currentIdCard

/-- III(A): at a Law Enforcement Scene the ID card is "clearly display[ed] ...
on his/her person". -/
def displayViolation (o : Operator) (atScene : Bool) : Bool := atScene && !o.idDisplayedOnPerson

/-- III(A): "Changes in employer must be corrected on the Operator's ID card
when Operator's ID card(s) are next issued". Until then the card may show a
former employer; III(E) separately makes a change of employer an occasion to
file an application, without a deadline. -/
def employerMayLag (cardNextIssued : Bool) : Bool := !cardNextIssued

/-- III(B): what the ID card application asks. -/
structure IdApplication where
  nameAddress : Bool
  dateOfBirth : Bool
  description : Bool
  employer : Bool
  /-- Disclosed felony convictions (with probation or deferred adjudication)
  in the 5 years preceding the application. -/
  felonyDisclosure : Bool
  /-- Disclosed crimes of moral turpitude within the last 10 years. -/
  turpitudeDisclosure : Bool
  signature : Bool
  deriving DecidableEq, Repr

/-- III(B): felonies are asked about for the past five years. -/
def felonyLookbackYears : Nat := 5

/-- III(B): crimes of moral turpitude for the last ten. -/
def turpitudeLookbackYears : Nat := 10

/-- III(B): must a conviction `yearsAgo` old be disclosed? -/
def mustDisclose (felony turpitude : Bool) (yearsAgo : Nat) : Bool :=
  (felony && yearsAgo < felonyLookbackYears) || (turpitude && yearsAgo < turpitudeLookbackYears)

def idApplicationComplete (a : IdApplication) : Bool :=
  a.nameAddress && a.dateOfBirth && a.description && a.employer && a.felonyDisclosure
    && a.turpitudeDisclosure && a.signature

/-- III(D): "The HCSO shall issue an ID card after the applicant satisfies the
requirements of this Article"; III(C) (in `Towing`) adds the fee. -/
def mustIssueIdCard (a : IdApplication) (feePaid : Bool) : Bool :=
  idApplicationComplete a && feePaid

/-- III(D): after issue the Operator "shall register with the Tow management
company and download their app". -/
def postIssueDuties : List String := ["register with the TMC", "download the TMS app"]

/-! ### Art. IV(A): equipment -/

/-- IV(A): the truck's equipment as measured. -/
structure Equipment where
  brakesOK : Bool
  /-- Winch/boom factory-rated single-line capacity, lb (0 if none). -/
  winchLb : Nat
  /-- Hydraulic wheel lift capacity, lb (0 if none). -/
  wheelLiftLb : Nat
  antiSwayLift : Bool
  slingTruck : Bool
  /-- Safety chain link size in sixteenths of an inch. -/
  chainSixteenths : Nat
  manufacturerTons : Nat
  dualRearWheels : Bool
  dolliesAsAppropriate : Bool
  /-- Pound ratings of the BC extinguishers carried, each NFPA 10 compliant,
  filled, operable, accessible and labeled. -/
  extinguishers : List Nat
  absorbentGallons : Nat
  crowbarInches : Nat
  broomHeadInches : Nat
  broomHandleInches : Nat
  shovelInches : Nat
  shovelHandleInches : Nat
  debrisBox : Bool
  ropeOrWire : Bool
  light : Bool
  mirrorsBothSides : Bool
  emergencyLights : Bool
  /-- Triangles, cones (with their height) or flares: count and cone height. -/
  warningDevices : Nat
  coneInches : Option Nat
  auxTowLights : Bool
  highMountedStopLamp : Bool
  workLightsSeparateSwitch : Bool
  deriving DecidableEq, Repr

/-- The truck's build, for the conditional items. -/
structure Build where
  gvwrLb : Nat
  widthInches : Nat
  /-- Manufacture date, `yyyymmdd`. -/
  manufactured : Nat
  rollback : Bool
  /-- Wheels of a towed vehicle on the ground (for a rollback). -/
  wheelsOnGround : Bool
  deriving DecidableEq, Repr

/-- IV(A)(2): winch of "not less than 8,000 pounds" or "a hydraulic wheel lift
with a lifting capacity of not less than 2,500 pounds". -/
def liftOK (e : Equipment) : Bool := 8_000 ≤ e.winchLb || 2_500 ≤ e.wheelLiftLb

/-- IV(A)(4): "5/16-inch ... for Tow Trucks with a gross vehicle weight of
10,000 pounds or less and 3/8-inch ... over 10,000 pounds", in sixteenths. -/
def minChainSixteenths (gvwrLb : Nat) : Nat := if gvwrLb ≤ 10_000 then 5 else 6

/-- IV(A)(7): "A 10 pound BC fire extinguisher or two five pound BC fire
extinguishers". -/
def extinguishersOK (l : List Nat) : Bool :=
  l.any (10 ≤ ·) || 2 ≤ (l.filter (5 ≤ ·)).length

/-- IV(A)(3): the anti-sway hydraulic lift is not required of "a vehicle
carrier or rollback unless the wheels of a vehicle being towed are in contact
with the ground"; sling trucks are never allowed. -/
def antiSwayRequired (b : Build) : Bool := !b.rollback || b.wheelsOnGround

/-- IV(A)(19), reading 1: "if its overall width is less than 80 inches, or
[(its GVWR is 10,000 pounds or less) and is manufactured on or after September
1, 1993]". -/
def stopLampRequired (b : Build) : Bool :=
  b.widthInches < 80 || (b.gvwrLb ≤ 10_000 && 19930901 ≤ b.manufactured)

/-- IV(A)(19), reading 2: the 1993 date governs both branches. -/
def stopLampRequiredAlt (b : Build) : Bool :=
  (b.widthInches < 80 || b.gvwrLb ≤ 10_000) && 19930901 ≤ b.manufactured

/-- IV(A): the equipment list as a whole. Warning devices: "Three portable
red emergency triangle reflectors, orange cones at least 18 inches tall, or
flares". -/
def equipped (b : Build) (e : Equipment) : Bool :=
  e.brakesOK && liftOK e && (!antiSwayRequired b || e.antiSwayLift) && !e.slingTruck
    && minChainSixteenths b.gvwrLb ≤ e.chainSixteenths
    && 1 ≤ e.manufacturerTons && e.dualRearWheels && e.dolliesAsAppropriate
    && extinguishersOK e.extinguishers && 5 ≤ e.absorbentGallons
    && 36 ≤ e.crowbarInches && 18 ≤ e.broomHeadInches && 36 ≤ e.broomHandleInches
    && 9 ≤ e.shovelInches && 36 ≤ e.shovelHandleInches && e.debrisBox && e.ropeOrWire
    && e.light && e.mirrorsBothSides && e.emergencyLights && 3 ≤ e.warningDevices
    && (e.coneInches.all (18 ≤ ·)) && e.auxTowLights
    && (!stopLampRequired b || e.highMountedStopLamp) && e.workLightsSeparateSwitch

/-- IV(A): "No person shall participate in a Law Enforcement Tow unless the
Tow Truck being used is equipped" as listed. -/
def mayParticipateEquipment (b : Build) (e : Equipment) : Bool := equipped b e

/-- IV(A): no towing "without using Auxiliary Tow Lights unless the towed
vehicle is loaded on a rollback". -/
def auxLightsViolation (b : Build) (lightsUsed : Bool) : Bool := !b.rollback && !lightsUsed

/-- A truck's radios and detectors, IV(A). -/
structure Radios where
  twoWayRadio : Bool
  scanner : Bool
  transmitsOnLEFrequency : Bool
  radarDetector : Bool
  deriving DecidableEq, Repr

/-- IV(A), first branch: "a two-way radio or scanner". -/
def radioBanBroad (r : Radios) : Bool := r.twoWayRadio || r.scanner

/-- IV(A), second branch: "any two-way radio that can transmit on any law
enforcement frequency". -/
def radioBanNarrow (r : Radios) : Bool := r.twoWayRadio && r.transmitsOnLEFrequency

/-- IV(A): equipping or towing with a banned radio or a radar/laser detector. -/
def radioViolation (r : Radios) : Bool := radioBanBroad r || radioBanNarrow r || r.radarDetector

/-- IV(A): "No person shall perform a Law Enforcement Tow without using safety
chains", nor "lift more than its factory-rated lifting capacity allows". -/
def liftingViolation (chainsUsed : Bool) (loadLb ratedLb : Nat) : Bool :=
  !chainsUsed || ratedLb < loadLb

/-- What an Operator has in or around the truck, IV(A). -/
inductive Item where
  | prohibitedWeapon | firearm | illegalSubstance | alcohol
  deriving DecidableEq, Repr

/-- The carrying Operator's position, IV(A). -/
structure Carrier where
  hasLTC : Bool
  ltcOnFile : Bool
  onActiveScene : Bool
  authorizedByDeputy : Bool
  deriving DecidableEq, Repr

/-- IV(A): none of the items "in or around a Tow Truck when operating"; a
firearm is allowed with a License to Carry, but "the actual carrying of a
weapon ... on an active Harris County Law Enforcement Scene is strictly
prohibited unless otherwise authorized by the investigating deputy". "LTC
information shall be on file" is a separate duty (`ltcFilingViolation`). -/
def itemAllowed (c : Carrier) : Item → Bool
  | .firearm => c.hasLTC && (!c.onActiveScene || c.authorizedByDeputy)
  | _ => false

def ltcFilingViolation (c : Carrier) : Bool := c.hasLTC && !c.ltcOnFile

/-- IV(A): the safe distance for bystanders while lifting: "at least twice the
distance between the end of the boom and the point of hook-up ... or twice the
distance the Motor Vehicle is being lifted, whichever is greater"; with a
hydraulic lift, "twice the distance to which the lift arm is extended". -/
def safeDistance (hydraulic : Bool) (boomToHook lifted armExtension : Nat) : Nat :=
  if hydraulic then 2 * armExtension else max (2 * boomToHook) (2 * lifted)

/-- IV(A): no cable across a lane "unless the traffic is stopped or diverted
by a Law Enforcement Officer". -/
def cableViolation (cableAcrossLane trafficStoppedByOfficer : Bool) : Bool :=
  cableAcrossLane && !trafficStoppedByOfficer

/-- IV(A): where a Law Enforcement Tow may go. -/
inductive Destination where
  | directiveLocation
  | vsfInDistrict
  | ownerDesignated
  /-- A VSF "in close proximity" under the same ownership as the truck. -/
  | nearbySameOwnerVSF
  | other
  deriving DecidableEq, Repr

/-- IV(A): "only to the location identified in the Written Directive ... or,
if no location is identified ..., to either an approved Vehicle Storage
Facility within the District ... or a location designated by the Vehicle
Owner or Operator. However, a vehicle may be towed to a [nearby, same
ownership VSF]." The "However" clause is read as available in either case. -/
def destinationAllowed (directiveNamesLocation : Bool) : Destination → Bool
  | .directiveLocation => directiveNamesLocation
  | .vsfInDistrict | .ownerDesignated => !directiveNamesLocation
  | .nearbySameOwnerVSF => true
  | .other => false

/-- IV(A): "The Tow Operator must complete the tow prior to participating in
another Match or loading any other vehicle." -/
def mayTakeNext (currentTowComplete : Bool) : Bool := currentTowComplete

/-- A complaint by a license holder, IV(A). -/
structure Complaint where
  postedOnSocialMedia : Bool
  writtenToVCD : Bool
  anonymous : Bool
  sufficientAllegations : Bool
  deriving DecidableEq, Repr

/-- IV(A): "license holders are prohibited from posting complaints on social
media. All complaints shall be made in writing and submitted to the Vehicular
Crimes Division." -/
def complaintViolation (c : Complaint) : Bool := c.postedOnSocialMedia

/-- IV(A): "Anonymous complaints that do not present sufficient allegations
... will be dismissed without investigation." -/
def complaintInvestigated (c : Complaint) : Bool :=
  c.writtenToVCD && (!c.anonymous || c.sufficientAllegations)

/-- IV(A): harassment, discrimination or intimidation exposes the Operator to
suspension or revocation (procedure: Article VII). -/
def conductExposesToSanction (harassment discrimination intimidation : Bool) : Bool :=
  harassment || discrimination || intimidation

/-- IV(A) and IV(E): the app kept active "during the duration of the
transport", and photographs taken on scene ("of all sides of the towed vehicle
prior to leaving the scene", uploaded to the TMS). -/
def appAndPhotoViolation (tmsArea appActiveThroughTransport photosAllSidesUploaded : Bool) :
    Bool :=
  (tmsArea && !appActiveThroughTransport) || !photosAllSidesUploaded

/-! ### Art. IV(B): Law Enforcement Scenes -/

/-- IV(B): park "at least 200 yards or another distance at the determination
of the Law Enforcement on scene", except "in an emergency or at the direction
of a Law Enforcement Officer". In feet. -/
def defaultParkingFeet : Nat := 200 * 3

def parkingOK (emergencyOrDirected : Bool) (officerDistanceFeet : Option Nat)
    (sameSide : Bool) (feet : Nat) : Bool :=
  emergencyOrDirected || (officerDistanceFeet.getD defaultParkingFeet ≤ feet && sameSide)

/-- IV(B): a truck may stop at a collision or disabled vehicle only if
"summoned to the scene, requested to stop, or flagged down". -/
def mayStop (summoned requested flaggedDown : Bool) : Bool :=
  summoned || requested || flaggedDown

/-- The owner's request for a tow at a scene, IV(B). -/
structure OwnerRequest where
  ownerUnderArrest : Bool
  immediateHazard : Bool
  byTelephone : Bool
  /-- The owner called the Law Enforcement Agency and it was verified. -/
  phoneVerifiedViaAgency : Bool
  /-- The owner's truck is on scene or arrives before law enforcement is ready. -/
  arrivesInTime : Bool
  /-- Off freeway/tollway and out of the roadway, "in no form or fashion a
  traffic hazard": the owner may wait. -/
  offRoadwayNotFreeway : Bool
  deriving DecidableEq, Repr

/-- IV(B): the owner chooses who removes the vehicle, "except if the owner is
under arrest or the vehicle is an immediate traffic hazard"; telephone
requests count only through the agency and if verified; the chosen truck must
arrive in time unless the vehicle is off the roadway and not on a freeway. -/
def ownerChoiceHonored (r : OwnerRequest) : Bool :=
  !r.ownerUnderArrest && !r.immediateHazard
    && (!r.byTelephone || r.phoneVerifiedViaAgency)
    && (r.arrivesInTime || r.offRoadwayNotFreeway)

/-- IV(B): no one operates a Tow Truck at a scene without a valid Permit and
Chip "unless specifically requested to do so by the Vehicle Owner or
Operator", who must be "physically present at the time of the authorization". -/
def mayOperateAtScene (permitAndChip ownerRequested ownerPresent : Bool) : Bool :=
  permitAndChip || (ownerRequested && ownerPresent)

/-- An Operator's dress at a scene, IV(B). -/
structure Dress where
  sleeveless : Bool
  enclosedShoes : Bool
  /-- `some n`: shorts whose hem is `n` inches above the knee, worn at the waist. -/
  shortsHemAboveKnee : Option Nat
  /-- Reflective vest, shirt or jacket meeting ANSI/ISEA high visibility. -/
  ansiReflective : Bool
  deriving DecidableEq, Repr

/-- IV(B): no "muscle shirts, tank tops, or sleeveless shirts", "enclosed
shoes or boots", shorts reaching at least to two inches above the knee, and a
reflective garment "at all times while working outside the tow truck". -/
def dressOK (d : Dress) (outsideTruck : Bool) : Bool :=
  !d.sleeveless && d.enclosedShoes && d.shortsHemAboveKnee.all (· ≤ 2)
    && (!outsideTruck || d.ansiReflective)

/-- IV(B): "Only Tow Truck Operators with a Permit, Chip and ID card shall be
allowed to Match or otherwise load a vehicle for a Law Enforcement Tow. This
section does not apply to a government-owned Tow Truck." -/
def mayLoadAtScene (permit chip idCard governmentOwned : Bool) : Bool :=
  governmentOwned || (permit && chip && idCard)

/-- IV(B): no removal or attaching "until a Law Enforcement Officer
responsible for the Law Enforcement scene authorizes"; that no officer is
present "shall not constitute an exception". -/
def mayAttach (officerAuthorized _officerPresent : Bool) : Bool := officerAuthorized

/-- IV(B): the scene rules do not apply "to vehicles held for Law Enforcement
investigation ... or tows on freeways". -/
def sceneRulesApply (heldForInvestigation onFreeway : Bool) : Bool :=
  !heldForInvestigation && !onFreeway

/-- IV(B): the officer affords a present, able and willing Vehicle Operator a
reasonable time to arrange a consent tow; otherwise orders a law enforcement
tow. "Reasonable" is left to the officer; here it is whether the time has run. -/
def officerOrdersTow (operatorPresentAbleWilling reasonableTimeElapsed arranged : Bool) :
    Bool :=
  !operatorPresentAbleWilling || (reasonableTimeElapsed && !arranged)

/-- IV(B): "Once a Motor Vehicle has been fully hooked up and a Law
Enforcement Tow has been initiated, the Towing Company may charge only as
authorized by this Ordinance". -/
def chargeRestricted (h : HookUp) (initiated : Bool) : Bool := isHookedUp h && initiated

/-- IV(B): may HCSO personnel inspect a Tow Truck? A VCD supervisor of
Sergeant or above, a designated Tow Truck Inspector, or "a HCSO designee". -/
def mayInspect (p : Personnel) (hcsoDesignee : Bool) : Bool :=
  mayRequireSurrender p || hcsoDesignee

/-! ### Art. IV(C): Evidentiary Crime Scenes -/

/-- How the truck at an Evidentiary Crime Scene was chosen. -/
inductive Selection where
  | dispatchOrMatch | contract
  deriving DecidableEq, Repr

/-- IV(C): after evidentiary processing the vehicle goes to the VSF named in
the Written Directive by "the Tow Truck that conducted the initial tow ... if
selected through the Dispatch or Match process. Otherwise, the Law Enforcement
Agency ... is required to use its Contract Tow Truck." -/
inductive SecondLeg where
  | initialTruckToDirectiveVSF | agencyContractTruck
  deriving DecidableEq, Repr

def secondLeg : Selection → SecondLeg
  | .dispatchOrMatch => .initialTruckToDirectiveVSF
  | .contract => .agencyContractTruck

/-- IV(C): the directing officer must be "assigned to a specialized
investigative division within a Law Enforcement Agency". -/
def mayDirectToProcessing (specializedDivision : Bool) : Bool := specializedDivision

/-- IV(C): "A Towing Company that performs Law Enforcement Tows under this
section, whether selected through a Dispatch or Match ... or by contract with a
Law Enforcement Agency, must possess a valid Permit". -/
def evidentiaryPermitRequired (_ : Selection) : Bool := true

/-- IV(C): no fee "that exceeds those authorized under this Ordinance";
`authorized` is the Ordinance's cap (a parameter: Article VIII gives no
amount, see `TxLaw.Harris.Rules.Towing.lawEnforcementTowCapInTable`). -/
def evidentiaryFeeOK (authorized charged : Nat) : Bool := charged ≤ authorized

/-- Art. I(A): the Ordinance "does not apply to a tow conducted pursuant to a
contract with the County". -/
def ordinanceApplies (countyContract : Bool) : Bool := !countyContract

/-! ### Art. IV(D): Matching -/

/-- IV(D)(1): "Only three Tow Trucks will be allowed on the scene", more if
"there are more than three disabled vehicles" and the officer asks. -/
def trucksAllowed (disabledVehicles : Nat) (moreRequested : Bool) : Nat :=
  if 3 < disabledVehicles && moreRequested then disabledVehicles else 3

/-- What happens when the officer arrives, IV(D)(2)–(3). -/
inductive MatchOutcome where
  /-- (3): a truck that called in an apparently stolen or abandoned vehicle
  to be loaded at the officer's request tows it. -/
  | callerTows
  /-- (2): one truck present: authorize it, no Match. -/
  | authorizeOnly
  /-- (3): two or more: a Match. -/
  | drawChips
  /-- (3): none: broadcast; the first to arrive tows, then "No more wreckers". -/
  | broadcastFirstArrives
  deriving DecidableEq, Repr

/-- IV(D)(2)–(3), when the TMS is unavailable (I(D)(25)). Reading: the
call-in rule of (3) takes precedence over the count. -/
def matchOutcome (present : Nat) (calledInStolenOrAbandoned : Bool) : MatchOutcome :=
  if calledInStolenOrAbandoned then .callerTows
  else if present = 0 then .broadcastFirstArrives
  else if present = 1 then .authorizeOnly
  else .drawChips

/-- IV(D)(4): "Only Tow Trucks possessing a HCSO issued Permit and Chip will
be allowed to participate in the Match." -/
def mayEnterMatch (permit chip : Bool) : Bool := permit && chip

/-- IV(D)(5) and IV(E): interfering with another's loading is a violation. -/
def interferenceViolation (interfered : Bool) : Bool := interfered

/-- IV(D)(6): "After the broadcast, no additional Tow Trucks shall arrive on
scene." -/
def arrivalViolation (afterNoMoreWreckers : Bool) : Bool := afterNoMoreWreckers

/-- IV(D)(7): the draw. Chips are collected in a hat; the drawn Operator may
load; if the drawn Operator refuses or cannot, it says so and another Match is
held. The result of a draw from `pool` given the refusals. -/
def drawResult (pool : List Nat) (refused : Nat → Bool) (drawn : Nat) : Option Nat :=
  if drawn ∈ pool && !refused drawn then some drawn else none

/-- IV(D)(7), IV(E): "A Tow Operator may not under any circumstances assign
the Tow to another Tow Operator"; both the assignor and the assignee violate. -/
def assignmentViolators (assignor assignee : String) : List String := [assignor, assignee]

/-! ### Art. IV(E): Dispatching -/

/-- IV(E): "One tow request will be requested for each vehicle needing to be towed." -/
def towRequests (vehicles : Nat) : Nat := vehicles

/-- IV(E): Dispatch is open to Operators with "a HCSO issued Permit, Chip and
active account with the Tow Management Company". -/
def mayEnterDispatch (permit chip tmcAccount : Bool) : Bool := permit && chip && tmcAccount

/-- IV(E): a dispatched Operator on scene "shall not refuse the tow unless the
Tow Operator does not have the proper equipment". -/
def refusalAllowed (hasProperEquipment : Bool) : Bool := !hasProperEquipment

/-- IV(E): "Only one electronic dispatching app can be activated in the Tow
Truck"; the passenger may not activate one. -/
def appViolation (activeDevices : Nat) (passengerActivated : Bool) : Bool :=
  1 < activeDevices || passengerActivated

/-- IV(E): the violation "will cause both devices/accounts to be suspended for
a minimum of seven days". -/
def minAppSuspensionDays : Nat := 7

def suspensionOK (days : Nat) : Bool := minAppSuspensionDays ≤ days

/-! ## 3. Statements and proofs -/

/-! ### Definitions -/

/-- A Law Enforcement Tow is never a Consent Tow: the summoner differs. -/
theorem le_tow_not_consent (t : TowFacts) (h : isLawEnforcementTow t = true) :
    isConsentTow t = false := by
  cases t with
  | mk s a b c => cases s <;> simp_all [isLawEnforcementTow, isConsentTow]

/-- No vehicle is both Stalled and Wrecked: I(D)(34) and (51) partition. -/
theorem stalled_xor_wrecked (d : Disability) : isStalled d = !isWrecked d := by
  cases d <;> rfl

/-- The night window runs 8 hours: 22:00 to 06:00. -/
theorem night_examples : isNight (22 * 60) = true ∧ isNight (6 * 60) = false ∧
    isNight (21 * 60 + 59) = false ∧ isNight (5 * 60 + 59) = true := by decide

/-- By day, a permitted, lighted, manned VSF that is not licensed storage and
not otherwise safe does not qualify; at night it does. -/
theorem night_vsf_rule :
    let p : Place := { permittedVSF := true, licensedStorage := false, lighted := true,
                       manned24h := true, phoneAccess := true, safePlace := false }
    qualifiesAsPlaceOfSafety (23 * 60) p = true ∧ qualifiesAsPlaceOfSafety (12 * 60) p = false := by
  decide

/-- A Safe Place always qualifies, day or night. -/
theorem safe_place_always (t : Nat) (p : Place) (h : p.safePlace = true) :
    qualifiesAsPlaceOfSafety t p = true := by
  unfold qualifiesAsPlaceOfSafety; split <;> simp [h]

/-- A heavy duty truck has at least two winches. -/
theorem heavy_duty_two_winches (h : HeavyDutySpec) (hh : isHeavyDuty h = true) :
    2 ≤ h.winches.length := by
  simp only [isHeavyDuty, Bool.and_eq_true, decide_eq_true_eq] at hh
  exact Nat.le_trans hh.2 (List.length_filter_le _ _)

/-- A frontage road is never part of a Freeway. -/
theorem frontage_not_freeway (b : Bool) : isFreewayPart b .frontage = false := rfl

/-- Saturdays and Sundays are never Working Days. -/
theorem weekend_not_working (h : Bool) : isWorkingDay 5 h = false ∧ isWorkingDay 6 h = false := by
  cases h <;> decide

/-- A plea later held invalid is not a Conviction. -/
theorem invalid_plea_not_conviction (d : Disposition) (h : d.heldInvalid = true) :
    isConviction d = false := by simp [isConviction, h]

/-- A Contract Tow Truck always holds a Permit, by definition. -/
theorem contract_truck_permitted (c : ContractTruck) (h : isContractTowTruck c = true) :
    c.hasValidPermit = true := by
  simp only [isContractTowTruck, Bool.and_eq_true] at h; exact h.1.2

/-- I(C): of the ordinance's modal words, only "shall" binds. -/
theorem shall_binds : Modal.mandatory .shall = true ∧ Modal.mandatory .may = false := ⟨rfl, rfl⟩

/-- I(C): the ordinance's own reading wins over the Code Construction Act. -/
theorem own_reading_wins (a b : α) : construe (some a) b = a := rfl

/-! ### Surrender and adverse action -/

/-- A deputy outside the inspector corps cannot demand surrender. -/
theorem deputy_cannot_demand :
    mayRequireSurrender { rank := .deputy, inVCD := true, designatedInspector := false } = false := by
  decide

/-- A designated Tow Truck Inspector can, whatever the rank or division. -/
theorem inspector_can_demand (r : Rank) (v : Bool) :
    mayRequireSurrender { rank := r, inVCD := v, designatedInspector := true } = true := by
  simp [mayRequireSurrender]

/-- A VCD lieutenant can (Sergeant "or above"). -/
theorem vcd_lieutenant_can_demand :
    mayRequireSurrender { rank := .lieutenant, inVCD := true, designatedInspector := false } = true := by
  decide

/-- Every adverse action on every instrument goes through Article VII
(II(K), III(F), IV(F)), as does the surrender appeal (I(E)). -/
theorem all_through_article_vii (i : Instrument) :
    adverseActionProcedure i = .articleVII ∧ surrenderAppeal = .articleVII := ⟨rfl, rfl⟩

/-! ### Permits, chips and fees -/

/-- Outside TMS areas the TMS account does not matter. -/
theorem tms_only_where_used (s : TruckStanding) :
    mayPerformLETows s false = (s.currentPermit && s.chip) := by
  simp [mayPerformLETows]

/-- Holding a Chip whose number is not the truck's permit number is a violation. -/
theorem mismatched_chip_violation (c p : Nat) (h : c ≠ p) :
    chipPossessionViolation [c] p = true := by
  simp [chipPossessionViolation, h]

/-- Two chips with the same number are a violation even if both match. -/
theorem duplicate_chip_violation (p : Nat) : chipPossessionViolation [p, p] p = true := by
  simp [chipPossessionViolation]

/-- One matching chip is fine. -/
theorem one_chip_fine (p : Nat) : chipPossessionViolation [p] p = false := by
  simp [chipPossessionViolation]

/-- II(A): a VSF collects $173.00 before release ($27.50 + $145.50). -/
theorem vsf_collects_173 : vsfCollects = 173_00 := rfl

/-- II(A): of the $27.50 the collector keeps $5.50 after remitting $22.00;
this agrees with Art. VI(I) as encoded in `TxLaw.Harris.Rules.Towing`
(`administrativeFee` = 27_50, `remittedToTMC` = 22_00). -/
theorem collector_keeps_550 : adminFee - remitPerVehicle = 5_50 := rfl

/-- II(A)'s county rate is the $145.50 that Art. X(G) names, the only tow
figure in the text (see `Towing`). -/
theorem county_rate_145_50 : countyTowRate = 145_50 := rfl

/-- A remittance on the 11th is late. -/
theorem remit_on_11th_late : remitTimely 11 true = false := rfl

/-- A faxed application is never complete, whatever it contains. -/
theorem fax_never_complete (a : TruckApplication) (h : a.delivery = .fax) :
    applicationComplete a = false := by
  simp [applicationComplete, h, deliveryAllowed]

/-- No replacement Chip without a valid Permit. -/
theorem no_permit_no_replacement_chip : replacementChipApprovable false = false := rfl

/-- A transfer to another company's truck is never allowed. -/
theorem no_cross_company_transfer (t : Transfer) (h : t.sameCompany = false) :
    transferAllowed t = false := by simp [transferAllowed, h]

/-! ### Insurance, markings, records -/

/-- Coverage under $500,000 bars Law Enforcement Tows whatever else is in order. -/
theorem low_liability_bars (i : Insurance) (h : i.liability < 500_000_00) :
    insuranceAllowsLETows i = false := by
  simp only [insuranceAllowsLETows, insuranceSufficient, minLiability]
  have : ¬ (500_000_00 ≤ i.liability) := by omega
  simp [this]

/-- The door lettering standard is stricter than the general one. -/
theorem door_lettering_stricter (l : Lettering) (c : Bool) (f : Nat)
    (h : doorLetteringOK l c f = true) : otherLetteringOK l = true := by
  simp only [doorLetteringOK, otherLetteringOK, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- Magnetic signs are a violation even if every marking is otherwise right. -/
theorem magnetic_always_violation (m : Markings) (h : m.magneticOrRemovable = true) :
    markingsViolation m = true := by
  simp [markingsViolation, h]

/-- Records under three years old must be kept. -/
theorem keep_two_year_records : mayDiscardRecord 2 = false := rfl

/-! ### Operators -/

/-- III(B): a felony six years back need not be disclosed; a crime of moral
turpitude six years back must be. -/
theorem lookbacks_differ : mustDisclose true false 6 = false ∧ mustDisclose false true 6 = true :=
  ⟨rfl, rfl⟩

/-- No ID card while the fee is unpaid, however complete the application. -/
theorem no_card_unpaid (a : IdApplication) : mustIssueIdCard a false = false := by
  simp [mustIssueIdCard]

/-! ### Equipment and safety -/

/-- The chain size steps up at 10,000 pounds GVWR. -/
theorem chain_step (w : Nat) :
    (w ≤ 10_000 → minChainSixteenths w = 5) ∧ (10_000 < w → minChainSixteenths w = 6) := by
  constructor <;> intro h <;> unfold minChainSixteenths
  · simp [h]
  · have : ¬ w ≤ 10_000 := by omega
    simp [this]

/-- Two 5 lb extinguishers or one 10 lb satisfy IV(A)(7); one 5 lb does not. -/
theorem extinguisher_examples :
    extinguishersOK [10] = true ∧ extinguishersOK [5, 5] = true ∧ extinguishersOK [5] = false := by
  decide

/-- **IV(A)(19) can be read two ways.** A narrow truck built in 1990 needs a
high mounted stop lamp on the first reading and not on the second. -/
theorem stop_lamp_readings_differ :
    ∃ b : Build, stopLampRequired b = true ∧ stopLampRequiredAlt b = false :=
  ⟨{ gvwrLb := 9_000, widthInches := 78, manufactured := 19900101, rollback := false,
     wheelsOnGround := false }, by decide⟩

/-- The readings agree for trucks built on or after September 1, 1993 that
are 80 inches wide or more. -/
theorem stop_lamp_readings_agree_late (b : Build) (h : 19930901 ≤ b.manufactured) :
    stopLampRequired b = stopLampRequiredAlt b := by
  simp [stopLampRequired, stopLampRequiredAlt, h]

/-- **The broad radio ban subsumes the narrow one** (IV(A)): any radio the
second branch catches the first already does. -/
theorem radio_ban_subsumes (r : Radios) (h : radioBanNarrow r = true) :
    radioBanBroad r = true := by
  simp only [radioBanNarrow, radioBanBroad, Bool.and_eq_true, Bool.or_eq_true] at *
  exact Or.inl h.1

/-- A rollback need not have the anti-sway lift unless the towed wheels touch
the ground. -/
theorem rollback_antisway (b : Build) (h1 : b.rollback = true) (h2 : b.wheelsOnGround = false) :
    antiSwayRequired b = false := by simp [antiSwayRequired, h1, h2]

/-- An LTC does not license carrying on an active scene without the deputy's leave. -/
theorem ltc_not_enough_on_scene :
    itemAllowed { hasLTC := true, ltcOnFile := true, onActiveScene := true,
                  authorizedByDeputy := false } .firearm = false := rfl

/-- Alcohol is never allowed, licence or not. -/
theorem alcohol_never (c : Carrier) : itemAllowed c .alcohol = false := rfl

/-- The safe distance is at least twice each measured distance (no hydraulic
lift), and exactly twice the arm extension with one. -/
theorem safe_distance_bounds (a l x : Nat) :
    2 * a ≤ safeDistance false a l x ∧ 2 * l ≤ safeDistance false a l x ∧
      safeDistance true a l x = 2 * x := by
  exact ⟨Nat.le_max_left _ _, Nat.le_max_right _ _, rfl⟩

/-- When the Written Directive names a place, only it or a nearby
same-ownership VSF will do. -/
theorem directive_location_binds (d : Destination) (h : destinationAllowed true d = true) :
    d = .directiveLocation ∨ d = .nearbySameOwnerVSF := by
  cases d <;> simp_all [destinationAllowed]

/-- An anonymous complaint lacking sufficient allegations is not investigated. -/
theorem thin_anonymous_dismissed (c : Complaint) (h1 : c.anonymous = true)
    (h2 : c.sufficientAllegations = false) : complaintInvestigated c = false := by
  simp [complaintInvestigated, h1, h2]

/-! ### Scenes, evidentiary scenes, matching, dispatching -/

/-- The default parking distance is 600 feet. -/
theorem parking_600_feet : defaultParkingFeet = 600 := rfl

/-- An owner under arrest never chooses the tow truck. -/
theorem arrest_overrides_choice (r : OwnerRequest) (h : r.ownerUnderArrest = true) :
    ownerChoiceHonored r = false := by simp [ownerChoiceHonored, h]

/-- An unverified telephone request is never honored. -/
theorem phone_needs_verification (r : OwnerRequest) (h1 : r.byTelephone = true)
    (h2 : r.phoneVerifiedViaAgency = false) : ownerChoiceHonored r = false := by
  simp [ownerChoiceHonored, h1, h2]

/-- Shorts with a hem three inches above the knee break the dress code. -/
theorem short_shorts :
    dressOK { sleeveless := false, enclosedShoes := true, shortsHemAboveKnee := some 3,
              ansiReflective := true } true = false := rfl

/-- Absence of an officer is no licence to hook up (IV(B)). -/
theorem no_officer_no_hookup : mayAttach false false = false := rfl

/-- **Heavy duty trucks and the Chip** (II(A) vs IV(B)). II(A) excuses a heavy
duty Operator from carrying a Chip, but IV(B) still bars loading without one. -/
theorem heavy_duty_chip_conflict :
    let s : TruckStanding := { currentPermit := true, chip := false, tmsAccountActive := true,
                               heavyDuty := true, permitAffixedRearVisible := true }
    chipCarryViolation s false = false ∧ mayLoadAtScene true false true false = false := by
  decide

/-- **The Match rule is weaker than the scene rule** (IV(D)(4) vs IV(B)): an
Operator with Permit and Chip but no ID card may enter the Match but not load. -/
theorem match_rule_weaker_than_scene_rule :
    mayEnterMatch true true = true ∧ mayLoadAtScene true true false false = false := by decide

/-- Whoever may load at a scene (non-government) may enter a Match. -/
theorem scene_rule_implies_match (p c i : Bool) (h : mayLoadAtScene p c i false = true) :
    mayEnterMatch p c = true := by
  cases p <;> cases c <;> cases i <;> simp_all [mayLoadAtScene, mayEnterMatch]

/-- **Contract tows** (I(A) vs IV(C)): for a tow under a contract with the
County, I(A) says the Ordinance does not apply, while IV(C) requires a Permit
"under this Ordinance" of a contract Towing Company at an Evidentiary Crime
Scene. -/
theorem contract_tow_overlap :
    ordinanceApplies true = false ∧ evidentiaryPermitRequired .contract = true := ⟨rfl, rfl⟩

/-- After processing, a dispatched or matched truck finishes the tow; for a
contract selection the agency's contract truck does. -/
theorem second_leg_cases :
    secondLeg .dispatchOrMatch = .initialTruckToDirectiveVSF ∧
      secondLeg .contract = .agencyContractTruck := ⟨rfl, rfl⟩

/-- An evidentiary tow may not be charged above the Ordinance's cap,
whatever the cap is. -/
theorem evidentiary_cap (cap c : Nat) (h : cap < c) : evidentiaryFeeOK cap c = false := by
  simp [evidentiaryFeeOK]; omega

/-- **More trucks than allowed** (IV(D)(1) vs (3)): five trucks present on the
officer's arrival lead to a Match although only three are allowed on scene. -/
theorem more_present_than_allowed :
    matchOutcome 5 false = .drawChips ∧ trucksAllowed 1 false = 3 ∧ 3 < 5 := by decide

/-- One truck present: no Match. -/
theorem single_truck_authorized : matchOutcome 1 false = .authorizeOnly := rfl

/-- The trucks allowed never fall below three. -/
theorem at_least_three (v : Nat) (m : Bool) : 3 ≤ trucksAllowed v m := by
  unfold trucksAllowed; split <;> simp_all; omega

/-- The Match is used only when the TMS is down (I(D)(25)). -/
theorem match_only_without_tms : matchUsed true = false := rfl

/-- A refusing drawn Operator gets no tow. -/
theorem refused_draw_none (pool : List Nat) (n : Nat) :
    drawResult pool (fun _ => true) n = none := by simp [drawResult]

/-- A prohibited assignment puts both Operators in violation. -/
theorem assignment_two_violators (a b : String) : (assignmentViolators a b).length = 2 := rfl

/-- Dispatch requires everything the Match requires, plus a TMC account. -/
theorem dispatch_stricter (p c a : Bool) (h : mayEnterDispatch p c a = true) :
    mayEnterMatch p c = true := by
  cases p <;> cases c <;> cases a <;> simp_all [mayEnterDispatch, mayEnterMatch]

/-- Three wrecked cars mean three tow requests. -/
example : towRequests 3 = 3 := rfl

/-- A properly equipped Operator may not refuse a dispatched tow. -/
theorem equipped_cannot_refuse : refusalAllowed true = false := rfl

/-- Two active devices are a violation; a six-day suspension is too short. -/
theorem two_devices : appViolation 2 false = true ∧ suspensionOK 6 = false := ⟨rfl, rfl⟩

/-! ### Worked examples -/

/-- A fully equipped light truck. -/
def lightTruck : Build :=
  { gvwrLb := 10_000, widthInches := 90, manufactured := 20150601, rollback := false,
    wheelsOnGround := true }

def fullKit : Equipment :=
  { brakesOK := true, winchLb := 8_000, wheelLiftLb := 0, antiSwayLift := true,
    slingTruck := false, chainSixteenths := 5, manufacturerTons := 1, dualRearWheels := true,
    dolliesAsAppropriate := true, extinguishers := [5, 5], absorbentGallons := 5,
    crowbarInches := 36, broomHeadInches := 18, broomHandleInches := 36, shovelInches := 9,
    shovelHandleInches := 36, debrisBox := true, ropeOrWire := true, light := true,
    mirrorsBothSides := true, emergencyLights := true, warningDevices := 3,
    coneInches := some 18, auxTowLights := true, highMountedStopLamp := true,
    workLightsSeparateSwitch := true }

example : mayParticipateEquipment lightTruck fullKit = true := by decide

/-- The same kit on a heavier truck fails: 5/16-inch chain is too light. -/
example : mayParticipateEquipment { lightTruck with gvwrLb := 12_000 } fullKit = false := by decide

/-- A $1,000,000 policy with $100,000 on-hook and 30 days' notice passes. -/
example : insuranceAllowsLETows
    { liability := 1_000_000_00, onHook := 100_000_00, noticeDays := 30,
      authorizedTexasCarrier := true, certificateStatements := true, carriedInTruck := true,
      meetsOtherStatutes := true } = true := by decide

/-- Lifting a car 3 feet with the boom end 10 feet from the hook: bystanders
stay 20 feet (240 inches) back. -/
example : safeDistance false 120 36 0 = 240 := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(28, "B_Jurisdiction"),
   (28, "C_Construction"),
   (28, "D_Definitions"),
   (28, "E_Surrender_Of_Department_Property"),
   (28, "A_Permit_And_Chip_Required"),
   (28, "B_Application_Process"),
   (28, "D_Issuance"),
   (28, "G_Permits/Chips_Are_Nontransferable"),
   (28, "H_Insurance_Requirements"),
   (28, "I_Required_Identification_On_Tow_Trucks"),
   (28, "J_Required_Records"),
   (28, "K_Denial,_Refusal_To_Renew,_Suspension,_Or_Revocation"),
   (28, "A_Identification_Card(s)_Required_(ID_Card)"),
   (28, "B_Application_Process,_Operators"),
   (28, "D_Issuance_Of_ID_Card"),
   (28, "F_Denial,_Refusal_To_Renew,_Suspension,_Or_Revocation"),
   (28, "A_Safety_Requirements"),
   (28, "B_Law_Enforcement_Scenes"),
   (28, "C_Evidentiary_Crime_Scenes"),
   (28, "D_Matching"),
   (28, "E_Dispatching"),
   (28, "F_Denial,_Refusal_To_Renew,_Suspension,_Or_Revocation_(Operators)")]

#guard countyCitesExist countyCites

/-- State sections the ordinance names. -/
def cites : List (Code × String) :=
  [(.TN, "545.305"), (.TN, "545.306"), (.TN, "545.157"), (.TN, "547.305"), (.TN, "501.002"),
   (.GV, "311.001"), (.OC, "2303.001"), (.OC, "2308.109"), (.CR, "2A.001")]

#guard citesExist cites

-- I(D)(22) cites "Texas Code Criminal Procedure Article 2.12"; the corpus has
-- no Article 2.12 (the peace officer list is now Article 2A.001).
#guard !citesExist [(.CR, "2.12")]

end TxLaw.Harris.Rules.BusinessTowOperations
