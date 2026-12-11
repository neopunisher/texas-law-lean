import TxLaw.Rules.Core
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 4: ambulances

Written from the printed code (Supplement No. 92; Chapter 4 as amended by
Ord. No. 2025-722), in three passes:

1. **Types** – a trip (who drives, who is aboard, what kind of service), a
   driver's permit applicant, a fee event.
2. **The text, clause by clause** – the § 4-3 driver's permit, the § 4-4 crew,
   the § 4-5 vehicle conditions, the § 4-6 "more restrictive" equipment rule,
   § 4-7 inspection and decals, § 4-8 decals and name, the § 4-9 monopoly of
   emergency service and its four affirmative defenses, § 4-10 non-emergency
   service, § 4-11 lights, § 4-12 solicitation, the § 4-13 fees (mileage per
   mile "or any part of a mile", the lift response fee from the fourth
   response in twelve months), § 4-14 uncollectible accounts, § 4-15 insurance
   notice, § 4-16 permit terms, and the § 4-17 penalty.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **One year or two.** § 4-16 says "all permits issued under this chapter
  shall be valid for one year", but § 4-3(d) says a driver's permit "shall be
  valid for two years" (`driver_permit_terms_conflict`). Read with the usual
  rule that the specific provision controls the general (and § 4-3(d) is the
  later amendment, Ord. No. 2025-722), § 4-3(d) governs the driver's permit and
  § 4-16 the operator's permit. § 1-2's rule that the provision "imposing the
  greater restriction" controls points the other way, to one year; the conflict
  is recorded as an open question.
* **Whose drivers does § 4-9(a) reach?** As printed, the exempt class is
  "members of such fire department, or emergency ambulance service provided by
  a mobile stroke unit or other emergency ambulance operated by an ambulance
  operator pursuant to an agreement with the city, while driving emergency
  ambulances operated by the fire department". If the closing "while driving"
  clause qualifies the contract operators too, an operator under contract who
  drives its own ambulance is not exempt; if it qualifies only fire department
  members, it is (`agreement_operator_readings_differ`). Both readings are
  modelled.
* **The four defenses all need the dispatcher.** The paragraph after
  § 4-9(b)(4) requires, "in each instance set out in (1) through (4)",
  notice to and permission from the fire department dispatcher before each run;
  (1) and (3) already require that permission, so for them the paragraph adds
  only the notice, and for (2) it adds a condition its own text does not state
  (`out_of_city_defense_needs_dispatcher`).
* **Decal or medallion.** § 4-10 requires a "medallion issued in compliance
  with section 4-8", but § 4-8 issues decals and mentions no medallion. Read as
  the decals (`medallion_is_the_decals` records the reading).
* **The $2,000 ceiling needs the public-health reading.** Local Government
  Code § 54.001(b) caps a city fine at $500 unless the ordinance governs "fire
  safety, zoning, or public health and sanitation" ($2,000). § 4-17's $2,000 is
  within the cap only if ambulance regulation is public health
  (`fine_needs_public_health_reading`).
* **The lift response fee** reaches the fourth and later lift-only responses in
  any twelve months; the first three are free (`lift_fee_from_fourth`).

Choices, each marked "**A choice:**" where made: mileage is counted in tenths
of a mile and rounded up to whole miles, as "each mile or any part of a mile"
requires; "at least six months" is counted in whole months.

Not modelled: the committee's specifications (§ 4-2) beyond its meeting count;
the content of the Title 25 Texas Administrative Code equipment list and the
department's list (§ 4-6), which are only compared; charity-care eligibility
(§ 4-13(c)); the hearing of § 4-18, which states no deadline; the allocation of
fees (§ 4-19); the director's rules (§ 4-20); the dollar amounts, which are in
the city fee schedule. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch04Ambulances

open TxLaw.Rules

/-- Health and Safety Code ch. 773 (§ 4-5) and the state authority to enforce
municipal ordinances (§ 4-17's misdemeanor). -/
def cites : List (Code × String) := [(.HS, "773.003"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["4-2", "4-3", "4-4", "4-5", "4-6", "4-7", "4-8", "4-9", "4-10", "4-11", "4-12",
   "4-13", "4-14", "4-15", "4-16", "4-17"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- § 4-1: "ambulance service" is a non-emergency trip; "emergency ambulance
service" is a trip under emergency circumstances. -/
inductive Service where
  | routine | emergency
  deriving DecidableEq, Repr

/-- Who drives or runs an ambulance, for §§ 4-3 and 4-9(a). -/
inductive Operator where
  /-- a member of the fire department -/
  | fireDept
  /-- a mobile stroke unit or other emergency ambulance operated by an ambulance
  operator under an agreement with the city -/
  | agreementOperator
  /-- anyone else -/
  | other
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-! ### § 4-2: the advisory committee -/

/-- § 4-2: "The committee shall meet at least two times per year." -/
def committeeMeetsEnough (meetingsThisYear : Nat) : Bool := 2 ≤ meetingsThisYear

/-! ### § 4-3: the emergency ambulance driver's permit -/

/-- § 4-3(a): "It shall be unlawful for any person other than a member of the
fire department assigned to drive a fire department ambulance to operate or
drive an emergency ambulance upon the public streets of the city unless the
driver thereof shall first have obtained a city emergency ambulance driver's
permit." -/
def driverPermitViolation (fireDeptAssigned hasPermit : Bool) : Bool :=
  !fireDeptAssigned && !hasPermit

/-- § 4-3(b): "(1) The applicant must be 18 years of age or older; and (2) The
applicant must be the holder of a Class C Texas driver's license or an
equivalent driver's license issued by another state." The application must
also be "signed and sworn to before a notary public". -/
def driverQualified (age : Nat) (classCOrEquivalent sworn : Bool) : Bool :=
  18 ≤ age && classCOrEquivalent && sworn

/-- § 4-3(d): "A permit issued under this section shall be valid for two years
from the date of issuance." In years. -/
def driverPermitYears : Nat := 2

/-! ### § 4-4: the crew -/

/-- § 4-4: when furnishing emergency ambulance service, "at least two persons,
one of whom is currently a state certified Emergency Medical Technician (EMT).
The holder of such a certificate must be the person attending the patient". -/
def crewOk (aboard emts : Nat) (attendantIsEmt : Bool) : Bool :=
  2 ≤ aboard && 1 ≤ emts && emts ≤ aboard && attendantIsEmt

/-- § 4-4 applies on emergency trips only, "including emergency ambulances
operated by the fire department". -/
def crewViolation (svc : Service) (aboard emts : Nat) (attendantIsEmt : Bool) : Bool :=
  svc == .emergency && !crewOk aboard emts attendantIsEmt

/-! ### § 4-5: vehicle condition -/

/-- § 4-5: an emergency ambulance must be "free of structural defects" and have
"no serious impairment of any safety feature" on any public street; for
emergency service it must also comply with Health and Safety Code ch. 773 and
operate under a state emergency medical services provider license. Whether a
defect or impairment exists is an input. -/
def vehicleOk (svc : Service) (structuralDefect seriousImpairment ch773Ok stateLicensed : Bool) :
    Bool :=
  !structuralDefect && !seriousImpairment &&
    (svc != .emergency || (ch773Ok && stateLicensed))

/-! ### § 4-6: equipment -/

/-- § 4-6(b): "To the extent of any inconsistency between the minimum equipment
requirements stated in Title 25 of the Texas Administrative Code and the
department's medical equipment list, the more restrictive requirement shall
govern." For one item, the quantity required is the larger of the two. -/
def requiredQty (tac dept : Nat) : Nat := max tac dept

/-- § 4-6(a)–(b): an ambulance carrying `onBoard` units meets both lists. -/
def equipped (tac dept onBoard : Nat) : Bool := requiredQty tac dept ≤ onBoard

/-! ### §§ 4-7, 4-8: inspection and decals -/

/-- § 4-7: inspected "before being placed in service and thereafter annually".
Months since the last passed inspection, `none` if never inspected. -/
def inspectionCurrent (monthsSincePass : Option Nat) : Bool :=
  match monthsSincePass with
  | some m => m ≤ 12
  | none => false

/-- § 4-7: after a failed inspection and a reinspection at which "the defects
noted in the original inspection have not been corrected, the vehicle decals
shall be removed ... and shall only be replaced ... after the defects have been
corrected". -/
def decalsRemoved (failedFirst correctedAtReinspection : Bool) : Bool :=
  failedFirst && !correctedAtReinspection

/-- § 4-8(a): "the health officer will furnish the permittee two decals for
each ambulance which has been inspected". -/
def decalsIssued (ambulances : Nat) : Nat := 2 * ambulances

/-- § 4-8(b): "It shall be unlawful to operate an ambulance on the streets of
the city without having such decals affixed and, in the case of an emergency
ambulance, without having the name of the ambulance service displayed". -/
def decalViolation (isEmergencyAmbulance decalsAffixed nameOnBothSides : Bool) : Bool :=
  !decalsAffixed || (isEmergencyAmbulance && !nameOnBothSides)

/-! ### § 4-9: who may furnish emergency ambulance service -/

/-- § 4-9(a), reading the closing "while driving emergency ambulances operated
by the fire department" as qualifying every exempt person. -/
def exemptNarrow (op : Operator) (drivingFireDeptAmbulance : Bool) : Bool :=
  match op with
  | .fireDept | .agreementOperator => drivingFireDeptAmbulance
  | .other => false

/-- § 4-9(a), reading the closing clause as qualifying only fire department
members, so that a mobile stroke unit or other operator "pursuant to an
agreement with the city" is exempt in its own ambulance. -/
def exemptBroad (op : Operator) (drivingFireDeptAmbulance : Bool) : Bool :=
  match op with
  | .fireDept => drivingFireDeptAmbulance
  | .agreementOperator => true
  | .other => false

/-- The four affirmative defenses of § 4-9(b). -/
inductive Defense where
  /-- (1) responding to a direct call, found an emergency, "obtained permission
  ... from the fire department dispatcher" -/
  | directCall (permission : Bool)
  /-- (2) an ambulance based outside the city: picked up outside the city and
  taken to a hospital in the city, licensed and compliant, driver obeyed traffic law -/
  | outOfCity (pickedUpOutside toCityHospital licensed obeyedTraffic : Bool)
  /-- (3) under contract to stand by at a location or event, "obtained
  permission ... from the fire department dispatcher" -/
  | standby (permission : Bool)
  /-- (4) at the dispatcher's request because no city ambulance was available -/
  | dispatcherRequest
  deriving DecidableEq, Repr

/-- § 4-9(b)(1)–(4), each on its own terms. -/
def defenseOwnTerms : Defense → Bool
  | .directCall p => p
  | .outOfCity a b c d => a && b && c && d
  | .standby p => p
  | .dispatcherRequest => true

/-- § 4-9(b), closing paragraph: "In each instance set out in (1) through (4)
above, the driver or operator of such ambulance shall prior to commencement of
each emergency ambulance run, notify the fire department dispatcher ... and
obtain permission for such trip from the dispatcher." -/
def defenseApplies (d : Defense) (notifiedAndPermitted : Bool) : Bool :=
  defenseOwnTerms d && notifiedAndPermitted

/-- § 4-9(a) offense: furnishing emergency service while not exempt, unless a
§ 4-9(b) defense applies. `exempt` is one of the two readings above. -/
def unauthorizedEmergencyService (exempt : Bool) (defense : Option Defense)
    (notifiedAndPermitted : Bool) : Bool :=
  !exempt && match defense with
    | some d => !defenseApplies d notifiedAndPermitted
    | none => true

/-- § 4-9(b), last sentence: "it shall be unlawful for such driver or operator
to so respond when instructed not to do so by the fire department ambulance
dispatcher." -/
def respondedAgainstInstruction (instructedNotToRespond responded : Bool) : Bool :=
  instructedNotToRespond && responded

/-! ### §§ 4-10, 4-11, 4-12: routine service, lights, solicitation -/

/-- § 4-10: routine "ambulance service only" is allowed to an owner who has an
operator's permit (§§ 4-15, 4-16), an inspection, and "a medallion issued in
compliance with section 4-8". **A choice:** the medallion is the § 4-8 decals. -/
def routineServiceAllowed (stateLicensed operatorPermit inspected decals : Bool) : Bool :=
  stateLicensed && operatorPermit && inspected && decals

/-- § 4-11: "The use of signs or flashing emergency lights on an ambulance upon
the public streets of the city shall be unlawful except when furnishing
emergency ambulance service". -/
def lightsViolation (lightsOn : Bool) (svc : Service) : Bool :=
  lightsOn && svc != .emergency

/-- § 4-12(a): the transport decision may not consider that the patient "is or
appears to be indigent"; (b) no soliciting from an emergency ambulance. -/
def section4_12Violation (indigencyConsidered solicited : Bool) : Bool :=
  indigencyConsidered || solicited

/-! ### § 4-13: fees -/

/-- § 4-13(a)(2): "Mileage fee ... shall be charged for each mile or any part
of a mile a patient is transported." **A choice:** distance in tenths of a
mile; billed miles are rounded up. -/
def billedMiles (tenths : Nat) : Nat := (tenths + 9) / 10

/-- What happened on a call, for § 4-13(a). -/
inductive Call where
  /-- (1)–(2) transported to a hospital, with the distance in tenths of a mile -/
  | transported (tenths : Nat)
  /-- (3) death after an unsuccessful resuscitation attempt -/
  | fieldTermination
  /-- (4) assessment and therapeutic intervention, not transported -/
  | treatedNotTransported
  /-- (5) only lifting the patient upright, no emergency; the count of such
  responses to the same patient in the twelve months, this one included -/
  | lift (countIn12Months : Nat)
  deriving DecidableEq, Repr

/-- The fee schedule's amounts, in cents. -/
structure Schedule where
  transport : Cents
  perMile : Cents
  fieldTermination : Cents
  treatNoTransport : Cents
  lift : Cents

/-- § 4-13(a): the fee for one call. (5) "shall be charged for the fourth and
each successive response for the same patient in any period of twelve months". -/
def fee (s : Schedule) : Call → Cents
  | .transported t => s.transport + s.perMile * billedMiles t
  | .fieldTermination => s.fieldTermination
  | .treatedNotTransported => s.treatNoTransport
  | .lift n => if 4 ≤ n then s.lift else 0

/-! ### § 4-14: uncollectible transports -/

/-- § 4-14: an "uncollectible transport" is (1) a patient who cannot be found
or identified, (2) a patient in city police custody or under arrest, or (3)
service "provided at least six months previously and upon which a diligent
collection effort has been made". -/
def uncollectible (cannotLocate inPoliceCustody : Bool) (monthsSince : Nat)
    (diligentEffort : Bool) : Bool :=
  cannotLocate || inPoliceCustody || (6 ≤ monthsSince && diligentEffort)

/-! ### §§ 4-15, 4-16: operator's permit, insurance, terms -/

/-- § 4-15: the policy must oblige the insurer to give "written notice of
cancellation not less than ten days prior to the date of any cancellation", and
must have no passenger liability exclusion. Days of notice given. -/
def insuranceOk (noticeDays : Nat) (passengerExclusion : Bool) : Bool :=
  10 ≤ noticeDays && !passengerExclusion

/-- § 4-16: "all permits issued under this chapter shall be valid for one year
from the date of issuance." In years. -/
def chapterPermitYears : Nat := 1

/-- § 4-16: "Decals expire concurrently with the ambulance operator's permit
under which they are issued." Days of validity left on each. -/
def decalDaysLeft (permitDaysLeft : Nat) : Nat := permitDaysLeft

/-! ### § 4-17: penalty -/

/-- § 4-17: "a fine of not more than $2,000.00. Each violation shall constitute
and be punishable as a separate offense." No minimum is stated. -/
def maxFineDollars (violations : Nat) : Nat := 2_000 * violations

/-- § 1-6(b): when the fine exceeds $500 and no culpable mental state is
prescribed, the city must show the defendant "acted with knowledge". § 4-17's
ceiling is above $500, so that rule reaches every Chapter 4 offense. -/
def knowledgeRequired : Bool := 500 < 2_000

/-- Local Government Code § 54.001(b): $2,000 for fire safety, zoning, or public
health and sanitation; otherwise $500 (dumping of refuse, $4,000, aside). -/
def stateCap (publicHealthOrFireSafety : Bool) : Nat := if publicHealthOrFireSafety then 2_000 else 500

/-! ## 3. Statements and proofs -/

/-- § 4-16's "all permits ... one year" and § 4-3(d)'s two years for the
driver's permit cannot both hold. -/
theorem driver_permit_terms_conflict : driverPermitYears ≠ chapterPermitYears := by decide

/-- A 17-year-old with a Class C license does not qualify; at 18 the same
applicant does. -/
example : driverQualified 17 true true = false := by decide
example : driverQualified 18 true true = true := by decide

/-- A fire department member assigned to a fire department ambulance needs no
driver's permit; anyone else does. -/
theorem fire_dept_needs_no_driver_permit (p : Bool) : driverPermitViolation true p = false := by
  cases p <;> rfl

/-- Two persons with the EMT driving and the other attending does not meet
§ 4-4: the EMT must be the attendant. -/
example : crewViolation .emergency 2 1 false = true := by decide
example : crewViolation .emergency 2 1 true = false := by decide
/-- A routine transfer has no crew rule in § 4-4. -/
example : crewViolation .routine 1 0 false = false := by decide

/-- One person can never satisfy § 4-4, whatever their qualifications. -/
theorem lone_crew_never_ok (e : Nat) (a : Bool) : crewOk 1 e a = false := by
  simp [crewOk]

/-- § 4-6's "more restrictive" rule: an ambulance meets the governing quantity
exactly when it meets both lists. -/
theorem more_restrictive_is_both (tac dept n : Nat) :
    equipped tac dept n = true ↔ tac ≤ n ∧ dept ≤ n := by
  simp [equipped, requiredQty, Nat.max_le]

/-- Under the narrow reading of § 4-9(a), a contract operator in its own
ambulance is not exempt; under the broad reading it is. -/
theorem agreement_operator_readings_differ :
    exemptNarrow .agreementOperator false = false ∧ exemptBroad .agreementOperator false = true := by
  decide

/-- The two readings agree for everyone but a contract operator in its own ambulance. -/
theorem readings_agree_elsewhere (op : Operator) (b : Bool) (h : ¬ (op = .agreementOperator ∧ b = false)) :
    exemptNarrow op b = exemptBroad op b := by
  cases op <;> cases b <;> simp_all [exemptNarrow, exemptBroad]

/-- Defense (2) on its own terms needs no dispatcher, but under the closing
paragraph it fails without notice and permission. -/
theorem out_of_city_defense_needs_dispatcher :
    defenseOwnTerms (.outOfCity true true true true) = true ∧
    defenseApplies (.outOfCity true true true true) false = false := by decide

/-- No defense applies without the dispatcher's permission: the closing
paragraph is a condition of all four. -/
theorem no_defense_without_dispatcher (d : Defense) : defenseApplies d false = false := by
  simp [defenseApplies]

/-- The defenses do not swallow the rule: a private operator with no defense
furnishing emergency service commits the offense under either reading. -/
theorem private_operator_offends (b n : Bool) :
    unauthorizedEmergencyService (exemptNarrow .other b) none n = true ∧
    unauthorizedEmergencyService (exemptBroad .other b) none n = true := by
  simp [unauthorizedEmergencyService, exemptNarrow, exemptBroad]

/-- **A choice** recorded as a theorem: § 4-10's "medallion" is read as the
§ 4-8 decals, so a routine operator with permit, inspection and decals may run. -/
theorem medallion_is_the_decals : routineServiceAllowed true true true true = true := rfl

/-- Flashing lights on a routine transfer break § 4-11; on an emergency run they do not. -/
example : lightsViolation true .routine = true := by decide
example : lightsViolation true .emergency = false := by decide

/-- Mileage: 0.1 mile bills as one mile, 1.0 as one, 1.1 as two. -/
example : billedMiles 1 = 1 ∧ billedMiles 10 = 1 ∧ billedMiles 11 = 2 := by decide

/-- Billed miles are never fewer than the miles driven, and less than one more. -/
theorem billed_miles_bounds (t : Nat) :
    t ≤ 10 * billedMiles t ∧ 10 * billedMiles t < t + 10 := by
  simp only [billedMiles]; omega

/-- The lift response fee: the first three lift-only responses to a patient in
twelve months are free, the fourth and later are charged. -/
theorem lift_fee_from_fourth (s : Schedule) (n : Nat) :
    fee s (.lift n) = if n < 4 then 0 else s.lift := by
  simp only [fee]; by_cases h : 4 ≤ n <;> simp [h] <;> omega

/-- A worked transport: $1,000 base and $15 a mile, 7.3 miles, bills 8 miles: $1,120. -/
example :
    fee ⟨1000_00, 15_00, 0, 0, 0⟩ (.transported 73) = 1120_00 := by decide

/-- § 4-14(3): an account five months old is not uncollectible on age alone,
however diligent the effort; at six months it is. -/
example : uncollectible false false 5 true = false := by decide
example : uncollectible false false 6 true = true := by decide

/-- Nine days' cancellation notice is too few for § 4-15; ten is enough. -/
example : insuranceOk 9 false = false ∧ insuranceOk 10 false = true := by decide

/-- Three violations of Chapter 4: up to $6,000, each a separate offense; and
§ 1-6(b) makes knowledge an element. -/
example : maxFineDollars 3 = 6_000 ∧ knowledgeRequired = true := by decide

/-- § 4-17's $2,000 is within the state cap only on the public-health reading. -/
theorem fine_needs_public_health_reading :
    maxFineDollars 1 ≤ stateCap true ∧ stateCap false < maxFineDollars 1 := by decide

/-- § 4-2: one meeting in a year falls short. -/
example : committeeMeetsEnough 1 = false ∧ committeeMeetsEnough 2 = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def permitTerm : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 4-3(d), 4-16: is a city emergency ambulance driver's permit \
    valid for two years (§ 4-3(d)) or one (§ 4-16, 'all permits issued under this chapter')?"
  assumed := "The specific and later § 4-3(d) controls: two years for the driver's permit, \
    one year for the operator's permit (`driver_permit_terms_conflict`); § 1-2's \
    greater-restriction rule would favor one year."

def agreementOperator : OpenQuestion where
  sections := [(.HS, "773.003")]
  question := "Houston Code § 4-9(a): does 'while driving emergency ambulances operated by the \
    fire department' limit the exemption of a mobile stroke unit or other operator under an \
    agreement with the city?"
  assumed := "Both readings are modelled (`exemptNarrow`, `exemptBroad`); neither is taken \
    as the law."

theorem permitTerm_settled : Settled permitTerm := sorry
theorem agreementOperator_settled : Settled agreementOperator := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch04Ambulances
