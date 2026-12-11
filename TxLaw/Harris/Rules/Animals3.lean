import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 5, Subchapter 5B: wild animal regulations (part 3)

Harris County's regulations on keeping wild animals in the unincorporated
county (Order of 12-21-2010, effective Jan. 30, 2011). `TxLaw.Harris.Rules.Animals`
reads only the holding period (§ 9J); this file reads the rest: authority and
reach (§ 1), construction (§ 2), definitions (§ 3), where animals may be kept
(§ 4), registration (§ 5), denial, revocation and appeal (§ 6), display and
signs (§ 7), enclosures, care and transport (§ 8), restraint and impoundment
(§ 9), attacks and escapes (§ 10), enforcement (§ 11), Animal Welfare Act
duties (§ 12), the effective date (§ 14) and Appendix A.

Layout as in `TxLaw/Rules/Theft.lean`: 1. Types, 2. the text clause by clause,
3. statements and proofs. Distances in feet; periods in days, weeks or hours as
named; money in cents.

**Values pointed to but not stated**, kept as parameters: the Board of
Health's enclosure standards under H&S Code § 822.111, which supersede the
county's on conflict (§ 8U) – `boardStandard`; the Animal Welfare Act standards
(§ 12) – `awaCompliant`; the exempt entities of H&S Code § 822.102 (§ 1F) –
`exemptUnder822_102`; the Texas Department of Health filing fee "if any"
(§ 7C) – `tdhFee`.

Findings stated as theorems or comments:
* § 4B bars keeping an animal "at or within 1000 feet" of another residence;
  the § 5D sworn statement only says "not within 1000 feet". At exactly
  1,000 ft the oath can be true while § 4B is broken (`thousand_feet_gap`).
* Cross-references to the wrong section: "Registered Animal" points to § 6
  (registration is § 5); "Secure Enclosure" to § 9 (enclosures are § 8);
  § 11A(4) to "Section 9" for sanitation (it is § 8J); § 9I redeems an
  unregistered animal "by licensing" it, though 5B has registration, not
  licences (`wrong_section_refs`).
* "Exotic Animal Facility" is used in §§ 8C and 11A but never defined.
* § 8G says enclosures "should" give six times the animal's floor area, while
  § 2B makes only "shall" mandatory, so the floor-space rule is hortatory
  (`floor_space_hortatory`); § 9C and § 9G also say "should".
* § 8I(1) requires "not less than nine gauge chain link"; a smaller gauge number
  is a thicker wire, so "not less than nine" literally allows only thinner
  wire. Read here as "at least as strong as nine gauge" – a choice.
* § 5F caps the registration fee at $500 per person: the eleventh animal and
  later are free (`fee_cap`).
* § 4G exempts a "dangerous animal" in a vet's custody for "less than one
  month", while § 10 counts hours and § 4C weeks; "one month" is read as 30
  days, a choice.
* § 7D only *recommends* snake signs and imposes nothing.
* § 11A says "An offense under this section", but § 11 states the offenses
  itself, listing eleven.
-/

namespace TxLaw.Harris.Rules.Animals3

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Appendix A: the named wild animals and categories. -/
inductive Species where
  | ape | bear | cheetah | cougar | elephant | hyena | jaguar | leopard | lion | ocelot
  | rhinoceros | tiger | wolf | binturong | lesserPanda | bobcat | lynx | serval | coyote | jackal
  | nonDomesticCanid | nonDomesticFelid | nonDomesticUngulate | nonHumanPrimate
  | llama | camel | domesticDog | other
  deriving DecidableEq, Repr

/-- A proposed keeping site (§§ 4, 5D). Distances in feet. -/
structure Site where
  feetToSchoolOrChildCare : Nat
  /-- To the nearest residence other than the owner's. -/
  feetToOtherResidence : Nat
  deedRestricted : Bool
  hoaLetter : Bool
  ownsLocation : Bool
  ownerLetter : Bool
  /-- Liability insurance per occurrence, cents. -/
  insuranceCents : Nat
  deriving DecidableEq, Repr

/-- A primary enclosure (§ 8). -/
structure Enclosure where
  /-- Perimeter fence height and distance from the enclosure, feet. -/
  fenceHeightFt : Nat
  fenceDistanceFt : Nat
  fenceLocked : Bool
  /-- Inside a building secure enough to waive the fence (§ 8C). -/
  secureBuilding : Bool
  locks : Bool
  topCovered : Bool
  /-- High enough to prevent escape without a top (not for primates). -/
  tallEnough : Bool
  lighted : Bool
  powerAndWater : Bool
  clean : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### §§ 1–2 -/

/-- § 1A, 1D: statutes relied on. -/
def cites : List (Code × String) :=
  [(.LG, "240.002"), (.LG, "240.003"), (.HS, "822.101"), (.HS, "822.102"), (.HS, "822.111"),
   (.HS, "121.003")]

/-- § 1C: other remedies are neither limited nor expanded; nothing prohibited
is legalized. -/
def legalizes (_prohibited : Bool) : Bool := false

/-- § 1D: HCPH VPH enforces and cites. § 1E: the rules apply in the
unincorporated county and in cities that adopt them **and** sign an
enforcement agreement. § 1F: § 822.102 exempt entities are outside. -/
def applies (unincorporated cityAdopted cityAgreement exemptUnder822_102 : Bool) : Bool :=
  (unincorporated || (cityAdopted && cityAgreement)) && !exemptUnder822_102

/-- § 2B: only "shall" is mandatory; "should" is not. -/
inductive Modal where
  | shall | should | may
  deriving DecidableEq, Repr

def mandatory : Modal → Bool
  | .shall => true
  | _ => false

/-- § 2C: "regulation" includes rule, ordinance, order. § 2A, 2D: Code
Construction Act; liberal construction. -/
def regulationSynonyms : List String := ["rule", "ordinance", "order"]

/-! ### § 3 and Appendix A: definitions -/

/-- § 3 "Dangerous Wild Animal" (H&S Code § 822.101) and its hybrids. -/
def dangerousWild : Species → Bool
  | .lion | .tiger | .ocelot | .cougar | .leopard | .cheetah | .jaguar | .bobcat | .lynx
  | .serval | .hyena | .bear | .coyote | .jackal | .ape => true
  | _ => false

/-- Appendix A: the animals and categories found "wild". Llamas and camels are
domesticated ungulates (note 2). -/
def wildAppendixA : Species → Bool
  | .llama | .camel | .domesticDog | .other => false
  | _ => true

/-- An animal is regulated if dangerous wild or wild (§ 3; Appendix A). -/
def regulated (s : Species) : Bool := dangerousWild s || wildAppendixA s

/-- § 3 "Owner": a rebuttable presumption that the occupant of premises where an
animal remains seven days harbors it; a minor's parent or guardian is the
owner. -/
def presumedOwner (daysOnPremises : Nat) : Bool := 7 ≤ daysOnPremises

/-- § 3 "Child Care Facility": care of children under fifteen, licensed under
Human Resources Code ch. 42. -/
def childCareFacility (maxChildAge : Nat) (licensed : Bool) : Bool := maxChildAge < 15 && licensed

/-- § 3 "Stray": any animal not under restraint. -/
def stray (underRestraint : Bool) : Bool := !underRestraint

/-- § 3 "Non-transferable": not between owners, animals or locations. -/
def transferable : Bool := false

/-- The sections the § 3 definitions and § 9I/§ 11A cite, and the sections
that actually hold the matter. -/
structure CrossRef where
  term : String
  cited : Nat
  actual : Nat
  deriving DecidableEq, Repr

def crossRefs : List CrossRef :=
  [⟨"Registered Animal", 6, 5⟩, ⟨"Secure Enclosure", 9, 8⟩, ⟨"11A(4) sanitation", 9, 8⟩]

/-! ### § 4: where and how -/

/-- § 4A: not within 1,000 ft of a school or child care facility (wherever
that is). § 4B: not "at or within" 1,000 ft of any residence but the owner's. -/
def locationOk (s : Site) : Bool :=
  1000 < s.feetToSchoolOrChildCare && 1000 < s.feetToOtherResidence

/-- § 5D(1)–(2): the sworn statement "not within 1000 feet". -/
def swornLocation (s : Site) : Bool :=
  1000 ≤ s.feetToSchoolOrChildCare && 1000 ≤ s.feetToOtherResidence

/-- § 4C: number of young reported within 30 days; location and ownership of
survivors, under oath, within 12 weeks; offspring kept past 12 weeks registered. -/
def birthReportDays : Nat := 30
def survivorReportWeeks : Nat := 12

def birthDutiesMet (daysToCountReport weeksToSurvivorReport : Nat) : Bool :=
  daysToCountReport ≤ birthReportDays && weeksToSurvivorReport ≤ survivorReportWeeks

/-- § 4D: an animal over 12 weeks needs a certificate. -/
def needsCertificate (ageWeeks : Nat) : Bool := 12 < ageWeeks

/-- § 4E: an escape raises a presumption that the enclosure was not secure. -/
def presumedSecure (escaped : Bool) : Bool := !escaped

/-- § 4F: compliance within 30 days after the amendments took effect. -/
def complianceDays : Nat := 30

/-- § 4G: an animal in a Texas vet's custody, owned by another, for treatment
or temporary housing under a month (30 days, a choice) is outside the rules. -/
def vetException (ownedByAnother forTreatment : Bool) (days : Nat) : Bool :=
  ownedByAnother && forTreatment && days < 30

/-! ### § 5: registration -/

/-- § 5C: application contents (four groups), § 5D: six sworn items, § 5E:
documentation. -/
structure Application where
  ownerCustodianEmergencyContacts : Bool
  photoAndDescription : Bool
  breedingStatement : Bool
  enclosurePhotoAndDescription : Bool
  sworn : Bool
  insuranceProof : Bool
  /-- A USDA A/B dealer or C exhibitor licence, if held, is copied. -/
  usdaCopyIfHeld : Bool
  /-- For a renewal: days before filing that a Texas vet inspected the animal. -/
  vetInspectionDaysBefore : Option Nat
  renewal : Bool
  infoRequestSatisfied : Bool
  deriving DecidableEq, Repr

/-- § 5D(3)–(5): deed restrictions cleared, right to use the land, $100,000
insurance per occurrence. -/
def siteSwornOk (s : Site) : Bool :=
  swornLocation s && (!s.deedRestricted || s.hoaLetter) && (s.ownsLocation || s.ownerLetter) &&
    100_000_00 ≤ s.insuranceCents

def applicationComplete (a : Application) : Bool :=
  a.ownerCustodianEmergencyContacts && a.photoAndDescription && a.breedingStatement &&
    a.enclosurePhotoAndDescription && a.sworn && a.insuranceProof && a.usdaCopyIfHeld &&
    a.infoRequestSatisfied &&
    (!a.renewal || match a.vetInspectionDaysBefore with
      | some d => d ≤ 30
      | none => false)

/-- § 5F: $50 per animal, at most $500 per person, nonrefundable. -/
def registrationFee (animals : Nat) : Nat := min (50_00 * animals) 500_00

/-- § 5G: valid 12 months unless revoked. -/
def validMonths : Nat := 12

/-- § 5A: no transport to a registration-requiring location before the number
and tag are issued. § 5B: the tag stays on the enclosure. -/
def mayTransportIn (tagIssued : Bool) : Bool := tagIssued

/-- § 5J: a transfer needs notice, a new application by the new owner, and
approval **before** the transfer; the old number is reissued. -/
def transferOk (noticeGiven newApproved : Bool) (approvalDay transferDay : Nat) : Bool :=
  noticeGiven && newApproved && approvalDay < transferDay

/-- § 5I: the records HCPH VPH keeps: names and addresses, number of receipts,
dates, sex and description. -/
def recordFields : Nat := 4

/-- § 5H: a lost tag may be replaced by a duplicate from HCPH VPH. -/
def duplicateTagAvailable : Bool := true

/-! ### § 6: decision, revocation, appeal -/

/-- § 6A: HCPH VPH acts within 30 days, extendable by 10 for an inspection or
information. -/
inductive Decision where
  | issue | extend | deny
  deriving DecidableEq, Repr

def decisionDeadline (extended : Bool) : Nat := if extended then 40 else 30

/-- § 6A: issue only on approval **and** a compliant primary enclosure. -/
def mayIssue (approved enclosureCompliant : Bool) : Bool := approved && enclosureCompliant

/-- § 6B: may revoke for false information or non-compliance found on inspection,
with written notice of the reasons. -/
def mayRevoke (falseInfo noncompliant writtenNotice : Bool) : Bool :=
  (falseInfo || noncompliant) && writtenNotice

/-- § 6C: appeal to the justice court within 15 days; then to county court,
whose decision is final. -/
def appealDays : Nat := 15

inductive Court where
  | justice | county | none
  deriving DecidableEq, Repr

def nextCourt : Court → Court
  | .justice => .county
  | _ => .none

/-- § 6D: an appeal stays the denial or revocation until the court rules. -/
def inEffectPendingAppeal (appealed ruled : Bool) : Bool := !appealed || ruled

/-- § 6E: cancellation on signed written notice of death or transfer, with the
cause, date and disposition (death) or new owner and location (transfer). -/
def cancellationNoticeOk (signed : Bool) (died : Bool) (deathDetails transferDetails : Bool) : Bool :=
  signed && if died then deathDetails else transferDetails

/-! ### § 7: display, signs, state filing -/

/-- § 7A display; § 7B signs at every building entrance with a diagram; § 7C
copy to the Texas Department of Health within 10 days (fee `tdhFee`, if any). -/
def tdhFilingDays : Nat := 10

def displayOk (certificateDisplayed signsAtAllEntrances diagram : Bool) (daysToFile : Nat) : Bool :=
  certificateDisplayed && signsAtAllEntrances && diagram && daysToFile ≤ tdhFilingDays

/-- § 7D: snake signs recommended, not required. -/
def snakeSignRequired : Bool := false

/-! ### § 8: enclosures, care, transport -/

/-- § 8C: an outdoor perimeter fence at least 8 ft high, at least 3 ft from
each enclosure, locked – unless waived for a secure building. -/
def fenceOk (e : Enclosure) : Bool :=
  e.secureBuilding || (8 ≤ e.fenceHeightFt && 3 ≤ e.fenceDistanceFt && e.fenceLocked)

/-- § 8H: primates always covered; others covered unless tall enough. -/
def topOk (primate : Bool) (e : Enclosure) : Bool :=
  e.topCovered || (!primate && e.tallEnough)

/-- §§ 8C–8J taken together (with the Board's § 822.111 standards, a parameter,
superseding on conflict, § 8U). -/
def enclosureOk (primate : Bool) (e : Enclosure) (boardStandard : Option Bool) : Bool :=
  match boardStandard with
  | some b => b
  | none => fenceOk e && topOk primate e && e.locks && e.lighted && e.powerAndWater && e.clean

/-- § 8G ("should"): floor space at least six times the animal's footprint. -/
def floorSpaceModal : Modal := .should

def floorSpaceAdvised (enclosureSqFt footprintSqFt : Nat) : Bool := 6 * footprintSqFt ≤ enclosureSqFt

/-- § 8I: material by group. -/
inductive Material where
  | nineGaugeChainLinkOrEquivalent | steelBarsMasonryOrEquivalent | any
  deriving DecidableEq, Repr

def requiredMaterial : Species → Material
  | .bear | .nonDomesticCanid | .wolf | .coyote | .jackal | .hyena | .ape | .nonHumanPrimate
  | .nonDomesticUngulate => .nineGaugeChainLinkOrEquivalent
  | .rhinoceros | .elephant => .steelBarsMasonryOrEquivalent
  | _ => .any

/-- § 8N: a Penal Code § 42.09/42.092 or H&S Code ch. 821 subch. A cruelty
violation is prima facie evidence of a § 8 violation. -/
def primaFacieS8Violation (crueltyViolation : Bool) : Bool := crueltyViolation

/-- §§ 8O, 12B: the veterinary log for each animal: animal, date, treatment,
veterinarian (if any). -/
structure LogEntry where
  animal : Bool
  date : Bool
  treatment : Bool
  vetNamedIfAny : Bool
  deriving DecidableEq, Repr

def logOk (l : LogEntry) : Bool := l.animal && l.date && l.treatment && l.vetNamedIfAny

/-- §§ 8P–8T: transport enclosure – escape-proof, no sharp interior, nothing
protruding, quick emergency removal, secure doors, ventilation and temperature,
room to turn and sit (large species may be restricted). An escape raises a
presumption of non-compliance. -/
def transportOk (escapeProof noSharp contained quickRemoval secureDoors ventilated roomOrRestricted
    escaped : Bool) : Bool :=
  escapeProof && noSharp && contained && quickRemoval && secureDoors && ventilated &&
    roomOrRestricted && !escaped

/-! ### § 9: restraint and impoundment -/

/-- § 9B: what may be impounded. -/
def mayImpound (strayAnimal bitOrScratched keptInViolation : Bool) : Bool :=
  strayAnimal || bitOrScratched || keptInViolation

/-- § 9D: officers may enter unfenced land for strays; a building only with
consent, a warrant or exigent circumstances. -/
def mayEnterBuilding (consent warrant exigent : Bool) : Bool := consent || warrant || exigent

/-- § 9F: with ownership known, the officer chooses to impound, cite, or both. -/
inductive Response where
  | impound | cite | both
  deriving DecidableEq, Repr

/-- § 9H, 9I: redemption during shelter business hours, before disposition. -/
def mayRedeem (businessHours disposed requirementsMet : Bool) : Bool :=
  businessHours && !disposed && requirementsMet

/-- § 9K: after 10 working days unredeemed, placement with an approved facility;
§ 9L: otherwise humane destruction may follow. -/
def mayPlace (workingDaysUnredeemed : Nat) : Bool := 10 ≤ workingDaysUnredeemed

/-- § 9M: interfering with an officer or releasing an impounded animal is
prohibited. -/
def interferenceProhibited : Bool := true

/-! ### § 10: attack and escape -/

/-- § 10A: an attack on a human reported within 48 hours. § 10B: an escape
reported immediately to HCPH VPH and to the Sheriff or constable; the owner
pays the costs of capture. -/
def attackReportHours : Nat := 48

def escapeReportOk (toVPH toSheriffOrConstable immediate : Bool) : Bool :=
  toVPH && toSheriffOrConstable && immediate

/-- § 10C: neither HCPH VPH nor the notified agency is liable for escape damages. -/
def agencyLiable : Bool := false

/-- § 10D: an escape or an injury is keeping in an unsafe manner. -/
def unsafeKeeping (escaped injuredPerson : Bool) : Bool := escaped || injuredPerson

/-! ### § 11: enforcement -/

/-- § 11A: the eleven listed offenses; each one and each day is separate;
Class C; an unauthorized release is no defense to the enclosure offense. -/
def listedOffenses : Nat := 11

def s11Grade : Grade := .classC

def maxCriminalTotal (offenses days : Nat) : Nat := offenses * days * maxFine .classC * 100

/-- § 11B: civil penalty for the registration requirement: $200–$2,000 for each
animal and each day. -/
def civilRange : Nat × Nat := (200_00, 2_000_00)

def civilMax (animals days : Nat) : Nat := animals * days * civilRange.2
def civilMin (animals days : Nat) : Nat := animals * days * civilRange.1

/-- § 11C: on an immediate threat from caging or sanitation failures, the
County Attorney may seek placement at an approved facility. -/
def mayRequestPlacement (immediateThreat cagingOrSanitationFailure : Bool) : Bool :=
  immediateThreat && cagingOrSanitationFailure

/-! ### § 12: Animal Welfare Act -/

/-- § 12A–12C: a dangerous wild animal's owner meets the AWA standards
(`awaCompliant`, external); § 12D exempts USDA A/B dealers and C exhibitors. -/
def s12Ok (dangerous usdaLicensee awaCompliant logKept : Bool) : Bool :=
  !dangerous || usdaLicensee || (awaCompliant && logKept)

/-- § 14: effective January 30, 2011. -/
def effective : Nat × Nat × Nat := (2011, 1, 30)

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(5, "Sec_1A_Statutory_Authority"), (5, "Sec_1C_Other_Remedy"),
   (5, "Sec_1D_Veterinary_Public_Health_Division"), (5, "Sec_1E_Area"),
   (5, "Sec_1F_Exempt_Entities"), (5, "Sec_2A_Code_Construction_Act"), (5, "Sec_2B_Shall"),
   (5, "Sec_2C_Regulation_Definition"), (5, "Sec_2D_Liberal_Construction"),
   (5, "Sec_3_Definitions_(Wild_Animal_Regulations}"),
   (5, "Sec_4A_School_Or_Child_Care_Facility."), (5, "Sec_4B_Residences"),
   (5, "Sec_4C_Birth_Of_Wild_Animals"), (5, "Sec_4D_Certificate_Of_Registration_Required"),
   (5, "Sec_4E_Secure_Enclosures"), (5, "Sec_4F_Date_For_Compliance"),
   (5, "Sec_4G_Veterinary_Exception"), (5, "Sec_5A_Form_Of_Application"),
   (5, "Sec_5B_Certificate_Of_Registration"),
   (5, "Sec_5C_Application_For_Certificate_Of_Registration"), (5, "Sec_5D_Sworn_Statement"),
   (5, "Sec_5E_Documentation"), (5, "Sec_5F_Fee"), (5, "Sec_5G_Annual_Renewals"),
   (5, "Sec_5H_Duplicate_Registration_Tag"), (5, "Sec_5I_Records"),
   (5, "Sec_5J_Certificates_Not_Transerable"), (5, "Sec_6A_Approval_Or_Denial"),
   (5, "Sec_6B_False_Information"), (5, "Sec_6C_Appeal"), (5, "Sec_6D_Stay"),
   (5, "Sec_6E_Cancellation"), (5, "Sec_7A_Display_Of_Certificate"), (5, "Sec_7B_Warning_Signs"),
   (5, "Sec_7C_Filing_With_Texas_Department_Of_Health"), (5, "Sec_7D_Snakes"),
   (5, "Sec_8A_Enclosures"), (5, "Sec_8B_Heating_And_Cooling"), (5, "Sec_8C_Perimeter_Fence"),
   (5, "Sec_8D_Lighting"), (5, "Sec_8E_Electrical_Power"), (5, "Sec_8F_Locks"),
   (5, "Sec_8G_Floor_Space"), (5, "Sec_8H_Top_Covers"), (5, "Sec_8I_Construction_Specifications"),
   (5, "Sec_8J_Sanitation"), (5, "Sec_8K_Inspections"), (5, "Sec_8L_Health_And_Diet"),
   (5, "Sec_8M_Waste"), (5, "Sec_8N_Cruelty_To_Animals"), (5, "Sec_8O_Veterinary_Care"),
   (5, "Sec_8P_Transportation"), (5, "Sec_8Q_Transportation_Enclosures"),
   (5, "Sec_8R_Transportation_Enclosure_Openings"), (5, "Sec_8S_Transportation_Enclosure_Size"),
   (5, "Sec_8T_Escape"), (5, "Sec_8U_Board_Regulations"), (5, "Sec_9A_Restraint"),
   (5, "Sec_9B_Authority_To_Impound"), (5, "Sec_9C_Impoundment_Facility"),
   (5, "Sec_9D_Officers'_Authority_To_Enter"), (5, "Sec_9E_Stray_Animals"),
   (5, "Sec_9F_Ownership_Known"), (5, "Sec_9G_Record_Of_Impounded_Animals"),
   (5, "Sec_9H_Redemption_Of_Registered_Animals"), (5, "Sec_9I_Redemption_Of_Unregistered_Animals"),
   (5, "Sec_9K_Unclaimed_Animals"), (5, "Sec_9L_Unclaimed_Animals"),
   (5, "Sec_9M_Interference_With_Officer"), (5, "Sec_10A_Notification_Of_Attack"),
   (5, "Sec_10B_Notification_Of_Escape"), (5, "Sec_10C_No_Governmental_Liability"),
   (5, "Sec_10D_Violation_Of_Regulations"), (5, "Sec_11A_Misdemeanor"),
   (5, "Sec_11B_Civil_Penalty"), (5, "Sec_11C_Injunction"), (5, "Sec_12A_Animal_Welfare_Act"),
   (5, "Sec_12B_Written_Log"), (5, "Sec_12C_Transportation_Standards"),
   (5, "Sec_12D_Exempt_Persons"), (5, "Sec_14_Effective_Date"),
   (5, "Appendix_A_Wild_Animals_That_Are_Dangerous_And_In_Need_Of_Control_In_Harris_County")]

#guard countyCitesExist countyCites

#guard citesExist cites

/-- The sample site used below: 1,000 ft from a neighbour, otherwise fine. -/
def edgeSite : Site :=
  { feetToSchoolOrChildCare := 5000, feetToOtherResidence := 1000, deedRestricted := false,
    hoaLetter := false, ownsLocation := true, ownerLetter := false, insuranceCents := 100_000_00 }

/-- **At exactly 1,000 ft** the sworn statement is true but § 4B is broken. -/
theorem thousand_feet_gap : siteSwornOk edgeSite = true ∧ locationOk edgeSite = false := by decide

/-- Whenever § 4 is met, the sworn location statement is true. -/
theorem location_implies_sworn (s : Site) (h : locationOk s = true) : swornLocation s = true := by
  simp [locationOk, swornLocation] at *; omega

/-- **Cross-references point to the wrong sections.** -/
theorem wrong_section_refs : crossRefs.all (fun c => c.cited != c.actual) = true := by decide

/-- **§ 8G is not mandatory** under § 2B. -/
theorem floor_space_hortatory : mandatory floorSpaceModal = false := rfl

/-- **The fee cap**: ten animals cost $500, and so do twenty. -/
theorem fee_cap : registrationFee 10 = 500_00 ∧ registrationFee 20 = 500_00 ∧
    registrationFee 3 = 150_00 := by decide

theorem fee_never_over_cap (n : Nat) : registrationFee n ≤ 500_00 := by
  simp [registrationFee]; omega

/-- A 12-week-old cub needs no certificate yet; a 13-week-old does. -/
theorem twelve_weeks : needsCertificate 12 = false ∧ needsCertificate 13 = true := by decide

/-- A renewal with a vet inspection 31 days old is incomplete. -/
theorem renewal_vet_window :
    applicationComplete ⟨true, true, true, true, true, true, true, some 31, true, true⟩ = false ∧
    applicationComplete ⟨true, true, true, true, true, true, true, some 30, true, true⟩ = true := by
  decide

/-- Primates always need a top cover, however tall the enclosure. -/
theorem primates_covered (e : Enclosure) (h : e.topCovered = false) : topOk true e = false := by
  simp [topOk, h]

/-- A 7 ft fence fails unless the building is secure. -/
theorem fence_height (e : Enclosure) (h : e.fenceHeightFt = 7) (hb : e.secureBuilding = false) :
    fenceOk e = false := by simp [fenceOk, h, hb]

/-- The Board's standard, when given, decides alone (§ 8U). -/
theorem board_supersedes (p : Bool) (e : Enclosure) (b : Bool) : enclosureOk p e (some b) = b := rfl

/-- The county court is the last stop (§ 6C). -/
theorem county_court_final : nextCourt (nextCourt .justice) = .none := rfl

/-- With an extension, HCPH VPH has 40 days. -/
theorem decision_days : decisionDeadline true = decisionDeadline false + 10 := rfl

/-- No transfer approved on the day of transfer itself. -/
theorem transfer_needs_prior_approval (d : Nat) : transferOk true true d d = false := by
  simp [transferOk]

/-- Civil penalties: three unregistered tigers for ten days, $6,000 to $60,000. -/
theorem civil_three_tigers : civilMin 3 10 = 6_000_00 ∧ civilMax 3 10 = 60_000_00 := by decide

/-- The civil floor never exceeds the ceiling. -/
theorem civil_floor_le_ceiling (a d : Nat) : civilMin a d ≤ civilMax a d := by
  simp [civilMin, civilMax, civilRange]
  exact Nat.mul_le_mul_left _ (by decide)

/-- An escape is unsafe keeping, and defeats the presumption of a secure enclosure. -/
theorem escape_consequences : unsafeKeeping true false = true ∧ presumedSecure true = false := by decide

/-- Every dangerous wild animal is also regulated. -/
theorem dangerous_regulated (s : Species) (h : dangerousWild s = true) : regulated s = true := by
  simp [regulated, h]

/-- Llamas and camels are not regulated (Appendix A note 2). -/
theorem llamas_free : regulated .llama = false ∧ regulated .camel = false := by decide

/-- A USDA exhibitor is outside § 12. -/
theorem usda_exempt (a l : Bool) : s12Ok true true a l = true := rfl

/-- A vet holding someone else's tiger for 29 days is outside the rules; 30 days
is not. -/
theorem vet_exception_month : vetException true true 29 = true ∧ vetException true true 30 = false := by
  decide

/-- No building entry without consent, warrant or exigency. -/
theorem building_entry : mayEnterBuilding false false false = false := rfl

/-- Snake signs are never required. -/
theorem snakes_optional : snakeSignRequired = false := rfl

/-- Eleven separate offenses on one day, Class C each: up to $5,500. -/
theorem eleven_offenses : maxCriminalTotal listedOffenses 1 = 5_500_00 := by decide

end TxLaw.Harris.Rules.Animals3
