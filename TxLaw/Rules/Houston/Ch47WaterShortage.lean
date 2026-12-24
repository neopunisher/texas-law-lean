import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 47, Articles VII–VIII: water shortages; abandonment of city utility facilities

Written from the printed code (Supplement No. 92), Article VII (§§ 47-249 to
47-265, as replaced by Ord. No. 2012-997) and Article VIII (§§ 47-266 to
47-300), in three passes:

1. **Types** – a stage, the system's condition, a customer, a moment of
   outdoor use.
2. **The text, clause by clause** – the stage triggers (§§ 47-252 to 47-254),
   the watering schedules and bans (§§ 47-251 to 47-254), the emergency stage
   (§ 47-255), variances (§ 47-256), fines, surcharges and shut-offs
   (§ 47-257), defenses (§ 47-258); then when a city facility may be abandoned,
   the hearing notice, burden, and the 90-day notice before service ends
   (§§ 47-267 to 47-277).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The triggers nest.** Every condition that triggers stage four also
  triggers stage three, and every stage-three condition triggers stage two
  (`triggers_nest`), except that stage four has no capacity-loss trigger.
* **Stage two's first schedule is stage one's, made mandatory.** The voluntary
  stage-one schedule (§ 47-251(d)(3)) and the mandatory stage-two schedule
  (1) (§ 47-252(d)(1)) allow exactly the same hours
  (`stage_one_equals_stage_two_first`). Consistent, and plainly intended: a
  consistency check, not a defect.
* **An emergency that is never ratified.** § 47-255(a): the declaration "must be
  subsequently ratified within ten days ... by the city council", but the
  section does not say what happens if it is not; it ends only "when ... the
  city council finds that the conditions ... no longer exist"
  (`unratified_emergency_continues`). Read with the requirement as a
  condition, it lapses on day eleven.
* **A prohibition inside a defense.** § 47-258(c)(1) gives health-care
  facilities a defense "to prosecution under section 47-254", "however, no
  outdoor use by a health care facility is permitted during stage three and
  stage four water shortages". The (c) defenses do not reach § 47-253, so as a
  limit on the defense the words "stage three" do nothing
  (`health_care_defense_unaffected_in_three`). Read as the prohibition they are
  worded as, they take § 47-253(d)'s primary-business exception from a
  health-care facility (`health_care_proviso_bars_stage_three`).
* **Stage-four fines skip the first-time warning.** Stages two and three allow
  a written warning first; stage four goes straight to $1,000–$2,000
  (`stage_fines_rise`). Consistent; noted for the table.
* **Broken cross-references.** § 47-272 requires hearings "in accordance with
  sections 37-88, 37-90, 37-93, 37-95 and 37-96 through 37-99"; Chapter 37
  ends at § 37-86 (`hearing_rules_missing`). The hearing therefore has no
  procedural rules beyond Article VIII's own.

Choices, each marked "**A choice:**" where made: "is 80 percent" of capacity
is read as 80 percent or more; "less than" is strict; "between 7:00 p.m. and
5:00 a.m." includes both ends; the § 47-258(c)(1) proviso is a prohibition
that also acts in stage three; a use unlawful in an emergency is charged under
§ 47-254 (`chargedAs`); runoff is unlawful in stage two even from hand watering
(`CaseLaw.handWateringRunoff`).

Not modelled: the definitions not used in a rule; the information plan and
department plans (§ 47-250), the stage-one and stage-two declarations'
form; force majeure (§§ 47-253(e), 47-254(f)); the hearing examiner's weighing
(§ 47-270(b)) and the report (§ 47-274), council action (§ 47-275). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch47WaterShortage

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state section § 47-257 rests on: "in accordance with section 54.001 of
the Texas Local Government Code". -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["47-249", "47-251", "47-252", "47-253", "47-254", "47-255", "47-256", "47-257", "47-258",
   "47-267", "47-268", "47-269", "47-271", "47-272", "47-273", "47-276", "47-277"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Stages and triggers -/

/-- The water shortage stages, and the emergency. -/
inductive Stage where
  | none | one | two | three | four | emergency
  deriving DecidableEq, Repr

/-- §§ 47-251 to 47-254 headings: the overall reduction goal, percent. -/
def goalPercent : Stage → Nat
  | .none => 0 | .one => 5 | .two => 10 | .three => 20 | .four => 35 | .emergency => 35

/-- The system's condition, for the triggers. -/
structure Condition where
  /-- months of storage, projected from historic monthly production -/
  monthsHistoric : Nat
  /-- months of storage, projected from the latest 24 hours -/
  monthsCurrent : Nat
  /-- current production, percent of available treatment capacity -/
  productionPct : Nat
  /-- capacity lost, percent -/
  capacityLostPct : Nat
  /-- pressure, psi -/
  psi : Nat
  deriving DecidableEq, Repr

/-- § 47-252(a): stage two "(1) ... less than 24 months ...; (2) ... less than
16 months ...; (3) ... 80 percent of the available treatment capacity; (4) Loss
of approximately 20 percent ...; or (5) ... 45 pounds per square inch or less". -/
def triggersTwo (c : Condition) : Bool :=
  c.monthsHistoric < 24 || c.monthsCurrent < 16 || 80 ≤ c.productionPct ||
    20 ≤ c.capacityLostPct || c.psi ≤ 45

/-- § 47-253(a): stage three: 18 months, 12 months, 85 percent, 25 percent, 40 psi. -/
def triggersThree (c : Condition) : Bool :=
  c.monthsHistoric < 18 || c.monthsCurrent < 12 || 85 ≤ c.productionPct ||
    25 ≤ c.capacityLostPct || c.psi ≤ 40

/-- § 47-254(a): stage four: 12 months, six months, 90 percent, 35 psi (no
capacity-loss trigger). -/
def triggersFour (c : Condition) : Bool :=
  c.monthsHistoric < 12 || c.monthsCurrent < 6 || 90 ≤ c.productionPct || c.psi ≤ 35

/-! ## 2. Outdoor use -/

/-- Days of the week, Sunday first. -/
inductive Wd where
  | sun | mon | tue | wed | thu | fri | sat
  deriving DecidableEq, Repr

/-- The customer, for the schedules: § 47-249 "Even-numbered street address"
ends in 0, 2, 4, 6, 8; "locations without addresses shall be deemed to have an
even-numbered street address". -/
inductive Who where
  | singleFamilyEven
  | singleFamilyOdd
  | other
  deriving DecidableEq, Repr

def whoOf (singleFamily : Bool) (lastDigit : Option Nat) : Who :=
  if !singleFamily then .other
  else match lastDigit with
    | some d => if d % 2 = 0 then .singleFamilyEven else .singleFamilyOdd
    | none => .singleFamilyEven

/-- §§ 47-251(d)(3), 47-252(d)(1): "Sundays and Thursdays" (even), "Saturdays and
Wednesdays" (odd), "Tuesdays and Fridays" (all other customers). -/
def twoDays : Who → List Wd
  | .singleFamilyEven => [.sun, .thu]
  | .singleFamilyOdd => [.sat, .wed]
  | .other => [.tue, .fri]

/-- § 47-252(d)(2): "Saturdays" (odd), "Sundays" (even), "Tuesdays" (other). -/
def oneDay : Who → List Wd
  | .singleFamilyEven => [.sun]
  | .singleFamilyOdd => [.sat]
  | .other => [.tue]

def Wd.next : Wd → Wd
  | .sun => .mon | .mon => .tue | .tue => .wed | .wed => .thu
  | .thu => .fri | .fri => .sat | .sat => .sun

/-- "Between 7:00 p.m. and 5:00 a.m. of the following day" on a listed day: the
evening of that day from 19:00, or the next morning to 05:00. Minutes of the day. -/
-- unlike Common.inWindow, tied to the listed days: the evening must fall on one, the morning after one.
def wateringWindow (days : List Wd) (d : Wd) (minute : Nat) : Bool :=
  (days.contains d && hm 19 0 ≤ minute) ||
    (days.any (fun x => x.next == d) && minute ≤ hm 5 0)

/-- § 47-251(d)(3), stage one (voluntary): "a. Sundays and Thursdays ... even-numbered
...; b. Saturdays and Wednesdays ... odd-numbered ...; c. Tuesdays and Fridays
for all other customers", written out on its own. -/
def stageOneDays (w : Who) : List Wd :=
  match w with
  | .singleFamilyOdd => [.sat, .wed]
  | .other => [.tue, .fri]
  | .singleFamilyEven => [.sun, .thu]

/-- Which schedule a stage-two declaration chose. -/
inductive StageTwoSchedule where
  | twoDays
  | oneDay
  deriving DecidableEq, Repr

/-- § 47-249 "Outdoor use" (4): "shall not include the required use of city water
to (i) alleviate conditions threatening life, safety, or welfare of the public
... or (ii) comply with federal, state, or local laws or regulations". -/
inductive RequiredUse where
  | alleviateThreat
  | complyWithLaw
  deriving DecidableEq, Repr

/-- Outdoor use facts. -/
structure Use where
  who : Who
  day : Wd
  minute : Nat
  /-- § 47-249 "outdoor use" (2): irrigation of planted areas by hand, with a
  hose of one inch or less, bucket or can ("for purposes of section 47-252 of
  this Code only" not irrigation; washing under (3) is not reached) -/
  handWatering : Bool
  /-- runoff onto other property or streets -/
  runoff : Bool
  /-- § 47-253(d): "to continue production and protect inventory of their
  primary business products" -/
  primaryBusiness : Bool
  /-- § 47-258(c)(1): the user is "a health care facility" (§ 21-236) -/
  healthCareFacility : Bool := false
  /-- § 47-249 (4): why the use was required, if it was -/
  requiredFor : Option RequiredUse := none
  deriving DecidableEq, Repr

/-- § 47-252(d)–(e): outdoor use in stage two is unlawful outside the schedule;
runoff always. A required use is not outdoor use (§ 47-249 (4)). **A choice:**
(e)'s "Any outdoor water use" that runs off the property includes hand watering,
though § 47-249 (2) takes hand watering out of irrigation "for purposes of
section 47-252" (`CaseLaw.handWateringRunoff`). -/
def stageTwoUnlawful (sch : StageTwoSchedule) (u : Use) : Bool :=
  u.requiredFor.isNone &&
    (u.runoff ||
      (!u.handWatering &&
        !wateringWindow (match sch with | .twoDays => twoDays u.who | .oneDay => oneDay u.who) u.day u.minute))

/-- § 47-253(d): "all outdoor use shall be unlawful except" for primary
business products; a required use is not outdoor use (§ 47-249 (4)).
§ 47-258(c)(1): "however, no outdoor use by a health care facility is permitted
during stage three and stage four water shortages". **A choice:** the words are
a prohibition, so the business exception does not serve a health-care facility;
the other reading keeps them a limit on the (c)(1) defense, where "stage three"
has nothing to act on (`CaseLaw.healthCareStageThree`). -/
def stageThreeUnlawful (u : Use) : Bool :=
  u.requiredFor.isNone && (!u.primaryBusiness || u.healthCareFacility)

/-- § 47-254(d): stage-four facts. -/
structure Stage4Facts where
  /-- city water was used for one of the § 47-249 "outdoor use" purposes (1)–(3) -/
  outdoor : Bool
  /-- single-family gallons this month, or multifamily gallons per unit -/
  residentialGallons : Option Nat
  /-- non-residential: usage and baseline (gallons) -/
  nonResidential : Option (Nat × Nat)
  /-- reduction percent required by the declaration (default 15) -/
  requiredPct : Nat
  /-- § 47-249 (4): why the outdoor use was required, if it was -/
  requiredFor : Option RequiredUse := none
  deriving DecidableEq, Repr

/-- § 47-254(d)(1)–(4): "All outdoor use"; "more than 4,000 gallons ... per
month" (per unit for multifamily); and for others "failure to reduce use of
city water by 15 percent of baseline usage". -/
def stageFourUnlawful (f : Stage4Facts) : Bool :=
  (f.outdoor && f.requiredFor.isNone) ||
    (match f.residentialGallons with
     | some g => 4_000 < g
     | none => false) ||
    (match f.nonResidential with
     | some (use, base) => 100 * use > (100 - f.requiredPct) * base
     | none => false)

/-- § 47-254(e): the ten percent rate reduction, not for customers whose
"average monthly usage during the preceding 12-month period was less than
4,000 gallons". -/
def rateReductionAvailable (avgGallons reductionPct : Nat) : Bool :=
  4_000 ≤ avgGallons && 20 ≤ reductionPct

/-- § 47-249: baseline usage, "the average of the highest city water usage ...
during three consecutive months within the 12-month period". The best
three-month run, as a sum (divide by 3 for the average). -/
def bestThree : List Nat → Nat
  | a :: b :: c :: rest => max (a + b + c) (bestThree (b :: c :: rest))
  | _ => 0

/-- § 47-255(a): the emergency, its ratification "within ten days", and its
end only by council finding. Days since declaration. -/
def emergencyInForce (_daysSince : Nat) (_ratified : Bool) (councilEnded : Bool) : Bool :=
  !councilEnded

/-- Read with ratification as a condition: the emergency lapses after day ten
without it. -/
def emergencyInForceIfRatified (daysSince : Nat) (ratified councilEnded : Bool) : Bool :=
  !councilEnded && (ratified || daysSince ≤ 10)

/-- § 47-255(b): "During an emergency water shortage all provisions of sections
47-252, 47-253, and 47-254 shall apply." -/
def emergencyApplies : List String := ["47-252", "47-253", "47-254"]

/-- The stage whose section a violation is charged under. In an emergency the
violation is of § 47-252, § 47-253 or § 47-254 (§ 47-255(b)), and every outdoor
use the first two forbid is also "All outdoor use" under § 47-254(d)(1).
**A choice:** an emergency violation is charged under § 47-254; for a charge
laid under § 47-252 or § 47-253, ask `penaltyFor` and `defends` for `.two` or
`.three` (`CaseLaw.emergencyChargedSection`). -/
def chargedAs : Stage → Stage
  | .emergency => .four
  | s => s

/-! ## 3. Variances, penalties, defenses: §§ 47-256 to 47-258 -/

/-- § 47-256(a): grounds (any one). -/
def varianceGrounds (emergency technical alternative : Bool) : Bool :=
  emergency || technical || alternative

/-- § 47-256(c): "No variance shall be retroactive", except for "a residential
customer who is a member of a family consisting of five or more persons living
in a single residential unit served by a single water meter". -/
def varianceCoversPast (residential singleUnitSingleMeter : Bool) (familySize : Nat) : Bool :=
  residential && singleUnitSingleMeter && 5 ≤ familySize

/-- § 47-257(a): the fine range for a stage's violations, cents, and whether a
first-time warning is allowed. -/
structure Penalty where
  lo : Cents
  hi : Cents
  warningFirst : Bool
  deriving DecidableEq, Repr

def penaltyFor (s : Stage) : Penalty :=
  match chargedAs s with
  | .two => ⟨100_00, 2_000_00, true⟩
  | .three => ⟨500_00, 2_000_00, true⟩
  | .four => ⟨1_000_00, 2_000_00, false⟩
  | _ => ⟨100_00, 2_000_00, false⟩

/-- § 47-257(a): "With the exception of customers with water service contracts
... any person who violates any provision of this article shall be guilty of an
offense". For a contract customer there is no fine under this section (`none`);
(b) leaves the city its remedies under the contract and Texas law. -/
def penaltyUnder (waterServiceContract : Bool) (s : Stage) : Option Penalty :=
  if waterServiceContract then none else some (penaltyFor s)

/-- § 47-257(a)(2)–(3): water may be turned off after violations "on three
separate instances within a 30-day period" (stages three and four). Days of
each violation, in increasing order. **A choice:** a 30-day period is 30
calendar days counting both ends, so the first and third fall at most 29 days
apart. -/
def threeWithin30 : List Nat → Bool
  | [] => false
  | a :: rest =>
    (match rest with
     | _ :: c :: _ => decide (c < a + 30)
     | _ => false) || threeWithin30 rest

/-- § 47-257(a)(3): exceeding the stage-four allowance "by ten percent or more"
draws "a 20 percent surcharge for the current and two subsequent billing
periods". The surcharge on bills `b₀ b₁ b₂`. -/
def stageFourSurcharge (allowed used : Nat) (bills : List Cents) : Cents :=
  if 110 * allowed ≤ 100 * used then ((bills.take 3).map (· * 20 / 100)).foldl (· + ·) 0 else 0

/-- § 47-257(a)(2)–(3): reinstatement after a shut-off requires paying all fines
and charges and agreeing to "the maximum rate ... during the 12 months". -/
def reinstated (finesPaid maxRateAgreed : Bool) : Bool := finesPaid && maxRateAgreed

/-- § 47-258: the defenses. -/
inductive Defense where
  | variance
  | governmental
  | publicGarden
  | agricultural
  /-- (c)(1), with whether the use was outdoor -/
  | healthCare (outdoor : Bool)
  /-- (c)(2) -/
  | multifamilyEducation
  deriving DecidableEq, Repr

/-- § 47-258(a)–(c): the defense answers prosecution under this stage's section.
(a) all three; (b) §§ 47-252, 47-253; (c) § 47-254 only. An emergency
prosecution is taken to be under § 47-254 (`chargedAs`). -/
def defends (d : Defense) (s : Stage) : Bool :=
  match d with
  | .variance | .governmental => chargedAs s == .two || chargedAs s == .three || chargedAs s == .four
  | .publicGarden | .agricultural => chargedAs s == .two || chargedAs s == .three
  | .healthCare outdoor => chargedAs s == .four && !outdoor
  | .multifamilyEducation => chargedAs s == .four

/-- The same, if the health-care proviso ("no outdoor use ... during stage three
and stage four") is dropped: what it changes. -/
def defendsWithoutProviso (d : Defense) (s : Stage) : Bool :=
  match d with
  | .healthCare _ => chargedAs s == .four
  | _ => defends d s

/-! ## 4. Abandonment: §§ 47-267 to 47-277 -/

/-- § 47-268(b): "surplus if no customer receives utility service directly". -/
def surplus (customersServed : Nat) : Bool := customersServed == 0

/-- § 47-268(c): seriously substandard: any of four grounds (judgments, Bool). -/
def seriouslySubstandard (leaks capacity contamination access : Bool) : Bool :=
  leaks || capacity || contamination || access

/-- §§ 47-268(a), 47-269, 47-273: abandonment needs the utility official's
proposal, and either surplus (official alone) or council approval after a
hearing at which the official proved, "by clear and convincing evidence",
both substandard and public necessity. -/
def abandonmentAuthorized (proposed : Bool) (customers : Nat)
    (hearingHeld provedSubstandard provedNecessity councilApproved : Bool) : Bool :=
  proposed &&
    (surplus customers ||
      (hearingHeld && provedSubstandard && provedNecessity && councilApproved))

/-- § 47-269(b): no new connections while a non-surplus proposal is pending. -/
def newConnectionAllowed (pending : Bool) : Bool := !pending

/-- § 47-271: notice to customers and owners "within 50 feet"; publication
"once a week for two consecutive weeks", the first "at least 15 days prior". -/
def mailedNoticeTo (customer : Bool) (feet : Nat) : Bool := customer || feet ≤ 50
def publicationOk (firstDaysBefore weeklyCount : Nat) : Bool := 15 ≤ firstDaysBefore && 2 ≤ weeklyCount

/-- § 47-272 names these hearing rules. -/
def hearingRules : List String := ["37-88", "37-90", "37-93", "37-95", "37-96", "37-97", "37-98", "37-99"]

/-- § 47-276: mitigation work on private property only with consent. -/
def mitigationWorkAllowed (onPrivate consent : Bool) : Bool := !onPrivate || consent

/-- § 47-277: service ends only when the motion's terms are met (or the customer
blocked them) and after "90 days' written notice". -/
def serviceMayEnd (termsMetOrBlocked : Bool) (daysNotice : Nat) : Bool :=
  termsMetOrBlocked && 90 ≤ daysNotice

/-! ## 5. Statements and proofs -/

/-- Every stage-four condition is a stage-three condition, and every
stage-three condition a stage-two one. -/
theorem triggers_nest (c : Condition) :
    (triggersFour c = true → triggersThree c = true) ∧
    (triggersThree c = true → triggersTwo c = true) := by
  rcases c with ⟨a, b, p, l, s⟩
  simp only [triggersFour, triggersThree, triggersTwo, Bool.or_eq_true, decide_eq_true_eq]
  constructor <;> intro h <;> omega

/-- The goals rise with the stages. -/
example : goalPercent .one < goalPercent .two ∧ goalPercent .two < goalPercent .three ∧
    goalPercent .three < goalPercent .four := by decide

/-- A loss of 30% of capacity alone triggers stage three but not stage four. -/
example : triggersThree ⟨30, 30, 50, 30, 60⟩ = true ∧ triggersFour ⟨30, 30, 50, 30, 60⟩ = false := by
  decide

/-- Stage one's voluntary schedule is stage two's schedule (1), for every
customer. -/
theorem stage_one_equals_stage_two_first (w : Who) : stageOneDays w = twoDays w := by
  cases w <;> rfl

/-- An even-numbered household may water at 11 p.m. Sunday and 4 a.m. Monday
in stage two, not at 6 p.m. Sunday or 11 p.m. Monday. -/
example : stageTwoUnlawful .twoDays ⟨.singleFamilyEven, .sun, 23 * 60, false, false, false, false, none⟩ = false ∧
    stageTwoUnlawful .twoDays ⟨.singleFamilyEven, .mon, 4 * 60, false, false, false, false, none⟩ = false ∧
    stageTwoUnlawful .twoDays ⟨.singleFamilyEven, .sun, 18 * 60, false, false, false, false, none⟩ = true ∧
    stageTwoUnlawful .twoDays ⟨.singleFamilyEven, .mon, 23 * 60, false, false, false, false, none⟩ = true := by
  decide

/-- Hand watering is outside the stage-two ban; runoff is never allowed. -/
example : stageTwoUnlawful .oneDay ⟨.other, .mon, 12 * 60, true, false, false, false, none⟩ = false ∧
    stageTwoUnlawful .oneDay ⟨.other, .tue, 20 * 60, false, true, false, false, none⟩ = true := by decide

/-- § 47-249 (4): a use required to comply with law is not outdoor use, at any
stage; without that reason the same use is unlawful in stage three. -/
example : stageThreeUnlawful ⟨.other, .mon, 12 * 60, false, false, false, false, some .complyWithLaw⟩ = false ∧
    stageTwoUnlawful .oneDay ⟨.other, .mon, 12 * 60, false, true, false, false, some .alleviateThreat⟩ = false ∧
    stageFourUnlawful ⟨true, none, none, 15, some .complyWithLaw⟩ = false ∧
    stageThreeUnlawful ⟨.other, .mon, 12 * 60, false, false, false, false, none⟩ = true := by decide

/-- No two classes share a watering day under schedule (1). -/
theorem schedules_disjoint :
    (twoDays .singleFamilyEven).all (fun d => !(twoDays .singleFamilyOdd).contains d &&
      !(twoDays .other).contains d) = true ∧
    (twoDays .singleFamilyOdd).all (fun d => !(twoDays .other).contains d) = true := by decide

/-- A location without an address is watered as even. -/
example : whoOf true none = .singleFamilyEven ∧ whoOf true (some 7) = .singleFamilyOdd := by decide

/-- § 47-254: 4,000 gallons is allowed, 4,001 is not; a business using 86% of
baseline has not cut 15%. -/
example : stageFourUnlawful ⟨false, some 4_000, none, 15, none⟩ = false ∧
    stageFourUnlawful ⟨false, some 4_001, none, 15, none⟩ = true ∧
    stageFourUnlawful ⟨false, none, some (86, 100), 15, none⟩ = true ∧
    stageFourUnlawful ⟨false, none, some (85, 100), 15, none⟩ = false := by decide

/-- § 47-249 baseline: the best three consecutive months. -/
example : bestThree [10, 30, 40, 20, 50, 5] = 110 := by decide

/-- § 47-255 as written: an emergency never ratified is still in force on day
40; read with ratification as a condition, it lapsed after day 10. -/
theorem unratified_emergency_continues :
    emergencyInForce 40 false false = true ∧ emergencyInForceIfRatified 40 false false = false ∧
    emergencyInForceIfRatified 10 false false = true := by decide

/-- Dropping the health-care proviso would not change the defense in stage
three: the defense never answers a stage-three prosecution, with or without
it. -/
theorem health_care_defense_unaffected_in_three (o : Bool) :
    defends (.healthCare o) .three = defendsWithoutProviso (.healthCare o) .three := by
  cases o <;> rfl

/-- Read as a prohibition, the proviso's "stage three" does work: no outdoor use
by a health-care facility is permitted, primary business product or not. -/
theorem health_care_proviso_bars_stage_three (u : Use) (h : u.healthCareFacility = true)
    (hr : u.requiredFor = none) : stageThreeUnlawful u = true := by
  simp [stageThreeUnlawful, h, hr]

/-- Other customers keep the business exception. -/
example : stageThreeUnlawful ⟨.other, .mon, 12 * 60, false, false, true, false, none⟩ = false ∧
    stageThreeUnlawful ⟨.other, .mon, 12 * 60, false, false, true, true, none⟩ = true := by decide

/-- Its mention of stage four does work: outdoor use loses the defense there. -/
example : defends (.healthCare true) .four = false ∧ defendsWithoutProviso (.healthCare true) .four = true := by
  decide

/-- In an emergency the fine floor is § 47-254's, and a variance or authorized
governmental use is still a defense. -/
example : (penaltyFor .emergency).lo = 1_000_00 ∧ defends .variance .emergency = true ∧
    defends .governmental .emergency = true ∧ defends .agricultural .emergency = false := by decide

/-- § 47-257(a): a water service contract customer is outside the fines. -/
example : penaltyUnder true .three = none ∧ penaltyUnder false .three = some (penaltyFor .three) := by
  decide

/-- Agriculture and public gardens have no defense in stage four. -/
example : defends .agricultural .four = false ∧ defends .agricultural .three = true := by decide

/-- The fine floors rise with the stages, and the ceiling stays $2,000 (within
LG § 54.001(b)(1)'s cap). -/
theorem stage_fines_rise :
    (penaltyFor .two).lo < (penaltyFor .three).lo ∧ (penaltyFor .three).lo < (penaltyFor .four).lo ∧
    (penaltyFor .two).hi = 2_000_00 ∧ (penaltyFor .four).hi = 2_000_00 ∧
    (penaltyFor .four).warningFirst = false := by decide

/-- Every stage's ceiling is within Common's `stateCap` for public health and
sanitation. -/
example (s : Stage) : withinStateCap .publicHealthSanitation (penaltyFor s).hi = true := by
  cases s <;> decide

/-- Every stage's floor is at or below its ceiling. -/
theorem fines_consistent (s : Stage) : (penaltyFor s).lo ≤ (penaltyFor s).hi := by
  cases s <;> decide

/-- Three violations on days 1, 15 and 30 fall within one 30-day period (days
1–30); on days 1, 15 and 31 they do not. -/
example : threeWithin30 [1, 15, 30] = true ∧ threeWithin30 [1, 15, 31] = false := by decide

/-- § 47-257(a)(3): 4,400 gallons on a 4,000 allowance is 10% over: a 20%
surcharge on three $50 bills, $30. -/
example : stageFourSurcharge 4_000 4_400 [50_00, 50_00, 50_00, 50_00] = 30_00 ∧
    stageFourSurcharge 4_000 4_399 [50_00, 50_00, 50_00] = 0 := by decide

/-- § 47-256(c): a family of five gets a retroactive variance; of four, not. -/
example : varianceCoversPast true true 5 = true ∧ varianceCoversPast true true 4 = false := by decide

/-- § 47-272's hearing rules are not in the Code: none of the named Chapter 37
sections exists. -/
theorem hearing_rules_missing :
    hearingRules.all (fun l => !(TxLaw.Houston.Gen.c36.sections.any fun s => s.label == l)) = true := by
  decide +kernel

/-- A surplus facility needs no hearing; a facility with customers needs the
whole procedure. -/
example : abandonmentAuthorized true 0 false false false false = true ∧
    abandonmentAuthorized true 3 true true false true = false := by decide

/-- § 47-277: 89 days' notice is not enough. -/
example : serviceMayEnd true 89 = false ∧ serviceMayEnd true 90 = true := by decide

/-- § 47-271: an owner 51 feet away gets no mailed notice. -/
example : mailedNoticeTo false 51 = false ∧ mailedNoticeTo false 50 = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def unratifiedEmergency : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-255(a): does an emergency water shortage declaration that \
    the city council does not ratify within ten days lapse, and can a person be fined under \
    §§ 47-252 to 47-254 during it?"
  assumed := "Both readings are modelled (`emergencyInForce`, `emergencyInForceIfRatified`)."

def handWateringRunoff : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 47-249 'Outdoor use' (2), 47-252(e): is hand watering that \
    drains off the property in stage two unlawful, when hand watering is not irrigation \
    'for purposes of section 47-252'?"
  assumed := "Yes (`stageTwoUnlawful`)."

def healthCareStageThree : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-258(c)(1): does 'no outdoor use by a health care facility is \
    permitted during stage three and stage four water shortages' forbid in stage three a use \
    that § 47-253(d) would otherwise allow, or does it only limit the (c)(1) defense to \
    prosecution under § 47-254?"
  assumed := "It forbids the use (`stageThreeUnlawful`)."

def emergencyChargedSection : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 47-255(b), 47-257(a): in an emergency water shortage, when one \
    outdoor use violates §§ 47-252, 47-253 and 47-254 at once, which section's fine range and \
    affirmative defenses apply?"
  assumed := "§ 47-254's (`chargedAs`)."

theorem unratifiedEmergency_settled : Settled unratifiedEmergency := sorry
theorem handWateringRunoff_settled : Settled handWateringRunoff := sorry
theorem healthCareStageThree_settled : Settled healthCareStageThree := sorry
theorem emergencyChargedSection_settled : Settled emergencyChargedSection := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch47WaterShortage
