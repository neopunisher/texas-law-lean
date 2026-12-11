import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 9, Article V: heliports and helistops

Written from the printed code (Supplement No. 92; Chapter 9, Article V as set
out by Ord. No. 2015-1103 and amended by Ord. No. 2018-11), in three passes:

1. **Types** – a landing, a facility, sound energy, calendar days.
2. **The text, clause by clause** – the § 9-315 definitions that carry numbers
   (hospital building, interested party, plan scales), the § 9-316 landing rule
   and its defenses, the § 9-317 license, the § 9-318 government exemption, the
   § 9-319 notices (20-day sign of 32 to 40 square feet, two newspaper notices a
   week apart, the five-day windows), the § 9-320 500-foot restricted license,
   the § 9-321 temporary licenses, the § 9-323 noise test, the § 9-324 terms and
   deposit, the § 9-325 hearing notice and grant conditions, the § 9-327 annual
   inspection, § 9-328 renewal, the § 9-329 hearing and emergency suspension,
   the § 9-331 appeal, § 9-332 maintenance, § 9-333 changes, the § 9-334
   insurance, § 9-335 transfer, and the amortization of §§ 9-336 to 9-338.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The noise formula is the time-weighted average (no defect).** Flattened to
  one line, § 9-323(e) reads as if the whole sum were divided by SO, which would
  put the result 10 log SO below ambient with no helicopters. On the printed
  page (Supp. No. 80, p. 689) the fraction bar runs only under
  "H × T × 10^(L/10))", so the formula is Leq = 10 log(10^(Lamb/10) +
  H·T·10^(L/10)/SO): with no helicopters it gives the ambient level
  (`formula_is_ambient_without_helicopters`), and an operation that raises the
  level about 3 dBA fails (`three_dba_increase_fails`). The other reading is
  stated only to show why it is rejected (`whole_sum_reading_below_ambient`).
* **The distance restriction is missing.** § 9-325(a)(2)a. requires a finding
  that the facility "is not in violation of the distance restriction set out in
  section 9-322", but § 9-322 sets no distance; it only says how a survey proves
  distances (`no_distance_restriction`). The condition is vacuous as printed.
* **Appeal deadlines for grants, suspensions and revocations.** § 9-331(a) lets
  an applicant, licensee or interested party appeal a "grant, denial,
  suspension, or revocation", but the ten days run "after notice is given that a
  license has been denied"; for the other three decisions no deadline is stated
  in this article (`appeal_deadline_only_for_denial`); a deadline in the General
  Appeals Board's own Building Code rules, not modelled, may fill it. And
  § 9-329(c) sends the appeal to the General Appeals Board but then speaks of
  "an appeal to the city council".
* **The annexation rules pull against each other.** § 9-338 gives a facility
  in territory annexed after December 9, 1983 "six years to comply", yet says it
  "shall be governed by the provisions of sections 9-336 and 9-337", whose
  amortization ends on fixed dates (November 10, 2021 and at the latest
  November 10, 2025). The natural harmonizing reading lets the six years stand
  in for § 9-336(a)'s date and applies the rest of §§ 9-336 and 9-337 (special
  permit, rebuilding, operation caps); but § 9-337's "November 10, 2025 whichever
  occurs first" is a fixed date, so for territory annexed after November 2019
  the six years would outrun it (`annexed_six_years_outruns_9337`). § 9-336(b)(3)
  also uses a different annexation date, December 29, 1982, so facilities annexed
  between the two dates fall under § 9-336(b)(3) only.

Choices, each marked "**A choice:**" where made: sound energy is counted in
units of 10^(L/10) for levels that are multiples of 10 dB, and the 2 dBA test
uses 10^0.2 ≈ 1.585; "six years to comply" (§ 9-338) runs from annexation; "within" a distance includes it; days are counted under
§ 1-2.

Not modelled: the design standards and Construction and Fire Code approvals the
director checks (§ 9-319(a)); whether a site has "excessive safety hazards or a
substantially negative community impact" (§ 9-321(e), an input); the
director's duties (§ 9-326); the injunction (§ 9-330). Article V states no
penalty, so § 1-6 applies. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch09Heliports

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Health and Safety Code § 241.003 ("general hospital", "special hospital",
used in § 9-315's "hospital building"). -/
def cites : List (Code × String) := [(.HS, "241.003")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["9-315", "9-316", "9-317", "9-318", "9-319", "9-320", "9-321", "9-322", "9-323", "9-324",
   "9-325", "9-327", "9-328", "9-329", "9-331", "9-332", "9-333", "9-334", "9-335", "9-336",
   "9-337", "9-338"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions (§ 9-315) -/

/-- § 9-315 "Hospital building": a structure with inpatient rooms or wards
"with an occupancy capacity to house ten or more persons while admitted as
inpatients". -/
def hospitalBuilding (inpatientCapacity : Nat) : Bool := 10 ≤ inpatientCapacity

/-- § 9-315 "Interested party": residing or owning property "within 2,400 feet of
the center of the touchdown pad". -/
def interestedParty (feetFromPad : Nat) (residesOrOwns : Bool) : Bool :=
  residesOrOwns && feetFromPad ≤ 2_400

/-- § 9-315: the plot plan's scale "not less than one inch equals 50 feet"; the
site plan's "no less than one inch equals 300 feet". Feet per inch. -/
def plotPlanScaleOk (feetPerInch : Nat) : Bool := feetPerInch ≤ 50
def sitePlanScaleOk (feetPerInch : Nat) : Bool := feetPerInch ≤ 300

/-- § 9-315 "Operation means a takeoff and landing ... A touch and go movement is
counted as one operation." -/
def operations (landingTakeoffPairs touchAndGos : Nat) : Nat := landingTakeoffPairs + touchAndGos

/-! ## 2. The text -/

/-- Where a helicopter lands or takes off, for § 9-316. -/
inductive Site where
  | airport
  | licensed
  | specialPermit
  | governmentFacility
  | other
  deriving DecidableEq, Repr

/-- § 9-316(a): unlawful "except at ... (1) An airport; or (2) A heliport or
helistop that holds a valid license or special permit"; (b) affirmative defenses:
a § 9-318 exempt facility, "a medical evacuation or an emergency operation". -/
def landingOffense (s : Site) (medevac emergency : Bool) : Bool :=
  match s with
  | .airport | .licensed | .specialPermit | .governmentFacility => false
  | .other => !medevac && !emergency

/-- § 9-317 and § 9-318: a license is required to "construct, establish,
maintain, or operate" a heliport or helistop, except a facility of the state or
federal government or a subdivision or agency. -/
def licenseOffense (operates licensed government : Bool) : Bool :=
  operates && !licensed && !government

/-! ### § 9-319: notices -/

/-- § 9-319(d)(1): a sign posted "for at least 20 days before an application ...
may be considered", "not less than 32 square feet nor more than 40 square feet". -/
def signOk (daysPosted squareFeet : Nat) : Bool :=
  20 ≤ daysPosted && 32 ≤ squareFeet && squareFeet ≤ 40

/-- § 9-319(d)(2): two notices "exactly one week apart"; the second "no more than
five days before the application is submitted"; the application not considered
"until at least five days have passed since the second notice". Calendar days. -/
def publicationOk (first second submitted considered : Nat) : Bool :=
  second == first + 7 && second ≤ submitted && submitted ≤ second + 5 && second + 5 ≤ considered

/-! ### § 9-320: restricted licenses -/

/-- § 9-320(a): a news or hospital helistop "situated within 500 feet of the
hospital building or television/radio news building", measured in a straight
line to the center of the touchdown pad. -/
def restrictedEligible (newsOrHospital : Bool) (feet : Nat) : Bool := newsOrHospital && feet ≤ 500

/-! ### § 9-321: temporary licenses -/

/-- § 9-321(a): "valid for a period not to exceed ten consecutive days"; "no more
than two such temporary licenses a month for a particular location". -/
def temporaryOk (days licensesThisMonth : Nat) : Bool := days ≤ 10 && licensesThisMonth ≤ 2

/-- § 9-321(b): for a construction project, "one 90-day-period, renewable for two
additional 90-day periods", and beyond that only on good cause and only until
the project is completed. Days of validity. -/
def constructionTemporaryMaxDays (goodCauseExtensions : Nat) : Nat := 90 * (3 + goodCauseExtensions)

/-! ### § 9-322: location -/

/-- § 9-322(a): a sealed survey showing distances "equal to or exceed[ing] a
requirement of this article" is prima facie evidence of compliance. The section
states no distance requirement of its own: the list of distances it sets. -/
def section9_322Distances : List Nat := []

/-! ### § 9-323: noise -/

/-- Sound energy for a level that is a multiple of 10 dB: 10^(L/10). -/
def energy (tens : Nat) : Nat := 10 ^ tens

/-- § 9-323(e): "L eq = 10 log (10 Lamb/10 + H × T × 10 L/10 ) / SO", with the
fraction bar printed under the helicopter term only, so
Leq = 10 log(10^(Lamb/10) + H·T·10^(L/10)/SO). "H = Number of daily helicopter
operations", "T = Time duration of each helicopter noise operation (seconds)",
"SO = Number of seconds in period of operations". Returned as energy times SO
(so it stays a whole number). -/
def leqEnergy (ambient heli h t so : Nat) : Nat := so * ambient + h * t * heli

/-- The reading the flattened text suggests and the page layout rules out: the
whole sum divided by SO. Energy times SO. -/
def leqEnergyWholeSum (ambient heli h t : Nat) : Nat := ambient + h * t * heli

/-- § 9-323(d): "The estimated increase ... shall not exceed the ambient noise
level by more than two dBA": Leq energy at most 10^0.2 times ambient energy.
**A choice:** 10^0.2 ≈ 1.585. Both energies are scaled by SO. -/
def passesNoise (leqTimesSo ambient so : Nat) : Bool := 1000 * leqTimesSo ≤ 1585 * so * ambient

/-- § 9-323(a): the test applies to every license except a temporary or a
restricted one; § 9-320(b): the restricted application needs no noise study. -/
def noiseTestApplies (temporary restricted : Bool) : Bool := !temporary && !restricted

/-! ### §§ 9-324, 9-328: terms, deposit, renewal -/

/-- § 9-324(a)–(b): heliport and helistop licenses are "valid for a period of six
years from date of issuance"; § 9-328(a): renewable "for an additional six-year
term". Years. -/
def licenseYears : Nat := 6

/-- § 9-324(e): "a deposit of $500.00 ... nonrefundable and ... applied to the
license fee when the application for license is approved"; (f) no refunds. What
the applicant pays beyond the deposit, and what is returned if denied. -/
def balanceDue (licenseFee : Cents) (approved : Bool) : Cents × Cents :=
  if approved then (licenseFee - dollars 500, 0) else (0, 0)

/-- § 9-328(b): renewal "at least 60 days prior to the expiration date". -/
def renewalTimely (daysBeforeExpiry : Nat) : Bool := 60 ≤ daysBeforeExpiry

/-- § 9-328(c)–(d): renewal without review if inspections pass, no modification
is requested, and no dispute of facts was noticed; otherwise the director
reviews. -/
def renewalWithoutReview (inspectionsPass modification dispute : Bool) : Bool :=
  inspectionsPass && !modification && !dispute

/-! ### §§ 9-325, 9-327, 9-329, 9-331: hearings, inspections, appeals -/

/-- § 9-325(a)(1)b.: "a minimum of ten days' written notice of the time and place
of the hearing" when there is opposition. -/
def hearingNoticeOk (daysNotice : Nat) : Bool := 10 ≤ daysNotice

/-- § 9-325(a)(2): the director "shall grant a license where he finds" no
violation of the § 9-322 distance restriction, the § 9-323 noise standard, the
Construction and Fire Codes, and the rest of the article. -/
def mustGrant (distanceOk noiseOk codesOk restOk : Bool) : Bool :=
  distanceOk && noiseOk && codesOk && restOk

/-- § 9-327: "the director shall inspect all licensed heliports or helistops at
least once annually". -/
def inspectedEnough (inspectionsThisYear : Nat) : Bool := 1 ≤ inspectionsThisYear

/-- § 9-329(b): the hearing "not less than five days after receipt of the
notice"; an emergency suspension "for up to ten days prior to a hearing"; the
order "within five days" after the hearing. -/
def revocationHearingOk (daysAfterNotice : Nat) : Bool := 5 ≤ daysAfterNotice
def emergencySuspensionOk (days : Nat) : Bool := days ≤ 10
def orderTimely (daysAfterHearing : Nat) : Bool := daysAfterHearing ≤ 5

/-- Decisions that § 9-331(a) makes appealable. -/
inductive Decision where
  | grant | denial | suspension | revocation
  deriving DecidableEq, Repr

/-- § 9-331(a): appeal "within ten days after notice is given that a license has
been denied". The stated deadline for each appealable decision, in days. -/
def appealDeadline : Decision → Option Nat
  | .denial => some 10
  | _ => none

/-- § 9-331(b): an appeal from the board to council "within ten days after
receipt of written notice containing the findings and decision of the board". -/
def councilAppealTimely (days : Nat) : Bool := days ≤ 10

/-! ### §§ 9-332 to 9-335: maintenance, changes, insurance, transfer -/

/-- § 9-332: maintained "in a safe and sanitary condition", and required equipment
"in good working order". Both judgments are inputs. -/
def maintenanceViolation (safeAndSanitary equipmentWorking : Bool) : Bool :=
  !(safeAndSanitary && equipmentWorking)

/-- § 9-333(b): a change to the landing surface "submitted in writing to the
director 30 days prior" and not begun before FAA airspace determination and no
objection. -/
def surfaceChangeOk (daysNotice : Nat) (faaLetters : Bool) : Bool := 30 ≤ daysNotice && faaLetters

/-- § 9-334(b)–(c): "a combined single limit ... of $5,000,000.00 per
occurrence"; not canceled "without at least 30 days' written notice". -/
def insuranceOk (limit : Cents) (cancellationNoticeDays : Nat) : Bool :=
  5_000_000_00 ≤ limit && 30 ≤ cancellationNoticeDays

/-- § 9-335: transfer allowed if the licensee "gives written notice to the
director at least 30 days prior" and is in compliance. -/
def transferOk (daysNotice : Nat) (compliant : Bool) : Bool := 30 ≤ daysNotice && compliant

/-! ### §§ 9-336 to 9-338: existing facilities and annexation -/

/-- § 9-336(a): existing facilities need not comply "until November 10, 2021". -/
def amortizationEnd : Day := date 2021 11 10

/-- § 9-337: after the amortization period, no existing facility is in violation
"until either the opening of a public use heliport with adequate facilities
within two miles ... or November 10, 2025 whichever occurs first". `none`: no
such heliport has opened. -/
def complianceDue (publicHeliportOpened : Option Day) : Day :=
  match publicHeliportOpened with
  | some d => if d.n < (date 2025 11 10).n then d else date 2025 11 10
  | none => date 2025 11 10

/-- § 9-336(e): improvements "destroyed or damaged in excess of 50 percent of the
value" on the tax rolls "shall not be rebuilt". Percent damaged. -/
def mayRebuild (percentDamaged : Nat) : Bool := percentDamaged ≤ 50

/-- § 9-336(g): an existing facility may not exceed its licensed monthly
operations nor use noisier helicopters. -/
def existingWithinLimits (monthlyOps licensedOps : Nat) (noisierType : Bool) : Bool :=
  monthlyOps ≤ licensedOps && !noisierType

/-- § 9-338: a facility in territory annexed "subsequent to December 9, 1983"
must apply "within 60 days of the effective date of annexation", and if it cannot
comply "shall have six years to comply". The day by which it must comply under
the six-year reading (365-day years, **A choice:**). -/
def annexedApplyBy (annexation : Day) : Day := periodEndStrict annexation 60
-- unlike Common.plusYears, six 365-day years, not calendar years
def annexedSixYears (annexation : Day) : Day := annexation.plus (6 * 365)

/-! ## 3. Statements and proofs -/

/-- With no helicopters the formula gives exactly the ambient level, and passes. -/
theorem formula_is_ambient_without_helicopters (amb so : Nat) :
    leqEnergy amb 0 0 0 so = so * amb ∧ passesNoise (so * amb) amb so = true := by
  simp only [leqEnergy, passesNoise, Nat.zero_mul, Nat.add_zero, decide_eq_true_eq]
  refine ⟨trivial, ?_⟩
  · have : 1000 * (so * amb) ≤ 1585 * (so * amb) := Nat.mul_le_mul_right _ (by decide)
    simpa [Nat.mul_assoc] using this

/-- Why the whole-sum reading is rejected: with no helicopters it gives an energy
SO times smaller than ambient, a level 10 log SO below it. -/
theorem whole_sum_reading_below_ambient (amb so t : Nat) (hso : 1 < so) (ha : 0 < amb) :
    leqEnergyWholeSum amb 0 0 t < leqEnergy amb 0 0 t so := by
  simp only [leqEnergyWholeSum, leqEnergy, Nat.zero_mul, Nat.add_zero]
  calc amb = 1 * amb := (Nat.one_mul amb).symm
    _ < so * amb := Nat.mul_lt_mul_of_pos_right hso ha

/-- Ambient 60 dBA over a 12-hour day (43,200 s); ten operations of 43 s at
80 dBA raise the average about 3 dBA, and the license is denied; five such
operations (about 1.8 dBA) pass. -/
theorem three_dba_increase_fails :
    let amb := energy 6; let heli := energy 8; let so := 43_200
    passesNoise (leqEnergy amb heli 10 43 so) amb so = false ∧
    passesNoise (leqEnergy amb heli 5 43 so) amb so = true := by decide

/-- § 9-322 states no distance, so the § 9-325(a)(2)a. finding is always met. -/
theorem no_distance_restriction : section9_322Distances = [] := rfl

/-- Only a denial has a stated appeal deadline. -/
theorem appeal_deadline_only_for_denial :
    appealDeadline .denial = some 10 ∧ appealDeadline .grant = none ∧
    appealDeadline .suspension = none ∧ appealDeadline .revocation = none := by decide

/-- Territory annexed on 1 January 2024: six years runs past 2029, but § 9-337's
last compliance date was November 10, 2025. -/
theorem annexed_six_years_outruns_9337 :
    (complianceDue none).n < (annexedSixYears (date 2024 1 1)).n ∧
    (annexedSixYears (date 2024 1 1)).ymd.1 = 2029 := by decide

/-- § 9-337: a public heliport opening within two miles on 1 March 2023 brings
the compliance date forward to that day. -/
example : complianceDue (some (date 2023 3 1)) = date 2023 3 1 := by decide

/-- The two annexation dates of §§ 9-336(b)(3) and 9-338 differ by 345 days. -/
example : (date 1983 12 9).n - (date 1982 12 29).n = 345 := by decide

/-- A landing in a parking lot is an offense unless it is a medical evacuation or
an emergency. -/
example : landingOffense .other false false = true ∧ landingOffense .other true false = false := by
  decide

/-- Notices on days 0 and 7, submitted day 12, considered day 12: timely; on day 11
the director may not yet consider it. -/
example : publicationOk 0 7 12 12 = true ∧ publicationOk 0 7 12 11 = false := by decide

/-- A notice eight days apart fails "exactly one week". -/
example : publicationOk 0 8 10 13 = false := by decide

/-- A 36-square-foot sign posted 20 days is enough; 19 days or 41 square feet is not. -/
example : signOk 20 36 = true ∧ signOk 19 36 = false ∧ signOk 20 41 = false := by decide

/-- A hospital helistop 500 feet away may have a restricted license; 501 feet may not. -/
example : restrictedEligible true 500 = true ∧ restrictedEligible true 501 = false := by decide

/-- A construction temporary license runs up to 270 days without good cause. -/
example : constructionTemporaryMaxDays 0 = 270 := by decide

/-- A third temporary license in a month at one location is not allowed. -/
example : temporaryOk 5 3 = false := by decide

/-- On a $3,000 license fee, an approved applicant pays $2,500 more; a denied one
gets nothing back. -/
example : balanceDue 3_000_00 true = (2_500_00, 0) ∧ balanceDue 3_000_00 false = (0, 0) := by decide

/-- $5,000,000 coverage with 30 days' cancellation notice is enough. -/
example : insuranceOk 5_000_000_00 30 = true ∧ insuranceOk 4_999_999_99 30 = false := by decide

/-- A hospital with nine inpatient beds is not a "hospital building". -/
example : hospitalBuilding 9 = false ∧ hospitalBuilding 10 = true := by decide

/-- A neighbor 2,401 feet away is not an interested party. -/
example : interestedParty 2_401 true = false ∧ interestedParty 2_400 true = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def annexationAmortization : OpenQuestion where
  sections := [(.HS, "241.003")]
  question := "Houston Code § 9-338: does a facility in territory annexed after the dates of \
    § 9-337 have six years from annexation to comply, or is it bound by the fixed dates of \
    §§ 9-336 and 9-337?"
  assumed := "Not decided; the six years are taken to run from annexation and the tension \
    with § 9-337's fixed date is stated in `annexed_six_years_outruns_9337`."

def appealDeadlines : OpenQuestion where
  sections := [(.HS, "241.003")]
  question := "Houston Code § 9-331(a): what deadline governs an appeal of a grant, \
    suspension or revocation, when the ten days run from notice that a license 'has been \
    denied'?"
  assumed := "None stated in Article V (`appeal_deadline_only_for_denial`); the General \
    Appeals Board's own rules are not modelled."

theorem annexationAmortization_settled : Settled annexationAmortization := sorry
theorem appealDeadlines_settled : Settled appealDeadlines := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch09Heliports
