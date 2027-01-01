import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article VII: hazardous enterprises

Written from the printed code (Supplement No. 92), §§ 28-221 to 28-242, as
rewritten by Ord. No. 2020-1092 (effective December 16, 2020): what an
enterprise is, the permit and its land-use test, registrations of
nonconforming enterprises, revocation, modifications, and the fine of $100 to
$2,000 a day.

What the text leaves open, each stated as a theorem:

* **The modification extension adds nothing.** § 28-232(b) holds a
  modification application open "for one year from the date of the notice of
  intent"; an extension may be granted "for a period not to exceed one year
  from the original date of the notice of intent". Both end on the same day
  (`extension_adds_nothing`).
* **A technical deadline with no start.** § 28-242(b) gives the building
  official and fire marshal "ten business days after the date their
  recommendations are completed" to submit them; nothing bounds when they are
  completed (`slow_review_misses_limit`), while (e) requires, within 30
  business days of the application, either the decision or a request for
  more information; a slow enough technical review leaves only the second.
* **Does "between" include February 15, 1997?** § 28-232(c)(4) a. covers
  nonconforming enterprises "established prior to February 16, 1997", b.
  conforming restricted ones "registered between February 15, 1997 and the
  effective date". No enterprise is both nonconforming and conforming, so the
  two never overlap (`status_a_b_disjoint`). **A choice:** "between" includes
  its ends; otherwise a conforming restricted enterprise registered that day
  is in no class (`feb_15_registration`).
* **A registration's expansion gets a looser residential test**: two-thirds or
  one-half of the tracts instead of one-third (§ 28-236(c)(2)); the thresholds
  nest (`registration_thresholds_nest`). The sensitive-use test still applies.
  Applying for a registration takes no land-use test at all (§ 28-235(c)).
* **Knowledge.** The fine can exceed $500 and no mental state is stated, so
  § 1-6(b) requires knowledge (`Common.knowledgeRequired`).

Not modelled: the Building Code's H-occupancy classes and maximum allowable
quantities (incorporated by reference: an enterprise is a Bool input built
from them); confidentiality (§ 28-227(b)); the review committee's findings
(§ 28-242(c), Bool inputs). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28HazardousEnterprises

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The confidentiality statute § 28-227(b) names, and the state cap on fines. -/
def cites : List (Code × String) := [(.GV, "418.178"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-222", "28-223", "28-225", "28-226", "28-227", "28-228", "28-231", "28-232", "28-233",
   "28-234", "28-235", "28-236", "28-237", "28-238", "28-241", "28-242"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions: § 28-222 -/

/-- Building Code occupancy groups relevant here. -/
inductive HGroup where
  | h1 | h2 | h3 | h4 | h5 | none_
  deriving DecidableEq, Repr

/-- § 28-222 "Enterprise": H-1, H-2 or H-3 over the MAQs; H-4 only if highly
toxic material is involved; excluding public water plants, small research-lab
spaces "classified as H-2, H-3 or H-4" (never H-1), and generator or motor-fuel
storage. `labExempt`: the spaces pass the `labExempt` test. -/
def isEnterprise (g : HGroup) (overMaq highlyToxic publicWater labExempt fuelStorage : Bool) : Bool :=
  overMaq && !publicWater && !(labExempt && g != .h1) && !fuelStorage &&
    (match g with
     | .h1 | .h2 | .h3 => true
     | .h4 => highlyToxic
     | _ => false)

/-- § 28-222(2): spaces "up to 500 square feet each in research labs operated
under the authority of a hospital, college, or university ... with an aggregate
maximum area of ten percent on each floor". The H-group limit is in
`isEnterprise`. -/
def labExempt (hospitalCollegeOrUniversityLab : Bool) (spaces : List Nat) (floorSqFt : Nat) : Bool :=
  hospitalCollegeOrUniversityLab && spaces.all (· ≤ 500) && 10 * spaces.sum ≤ floorSqFt

/-- § 28-222 "Land use test area": radius "1,000 feet". -/
def testRadiusFt : Nat := 1_000

/-- § 28-222 "Multifamily residential": "three or more separate dwelling units". -/
def isMultifamily (units : Nat) : Bool := 3 ≤ units

/-! ## 2. Permits: §§ 28-223 to 28-238 -/

/-- § 28-225(a): "not less than $100.00 nor more than $2,000.00 for each
violation", each day separate. -/
def fineLo : Cents := dollars 100
def fineHi : Cents := dollars 2_000
def maxFineForDays (days : Nat) : Cents := perDay fineHi days

/-- § 28-223: an enterprise needs a posted permit; unposted is presumed absent.
§ 1-6(b): the fine exceeds $500 and no mental state is stated, so it must be
shown that the person "acted with knowledge". `allowedWithoutPermit`:
§ 28-235(b) lets the enterprise run without one (`mayRunWithoutPermit`). -/
def operatingOffense (enterprise permit posted knowing : Bool)
    (allowedWithoutPermit : Bool := false) : Bool :=
  enterprise && !allowedWithoutPermit && !(permit && posted) &&
    (!knowledgeRequired fineHi false || knowing)

/-- § 28-226(d): "Full payment shall be made within 30 days after the date of
written notice"; if it is not "made as provided", the modification "shall be
deemed denied", so a late payment does not undo it. `paidInFullOnDay`: the day
after the notice on which full payment was made, if it was. -/
def modificationDeemedDenied (daysSinceNotice : Nat) (paidInFullOnDay : Option Nat) : Bool :=
  30 < daysSinceNotice && !(paidInFullOnDay.any (· ≤ 30))

/-- § 28-228: the four members; "unanimous consent of all members is required". -/
def committeeMembers : Nat := 4
def committeeAdvances (yes : Nat) : Bool := yes == committeeMembers

/-- A tract in the land-use test area. -/
inductive Tract where
  | residential
  | multifamily (units : Nat)
  | otherImproved
  | unimproved
  /-- the applicant's own tract, with no building or structure -/
  | applicantUnimproved
  | sensitive
  deriving DecidableEq, Repr

/-- § 28-232(a)(3)a.: a multifamily tract counts "one tract for each eight
dwelling units or fraction thereof"; unimproved tracts (other than the
applicant's) are left out. -/
def Tract.weight : Tract → Nat
  | .multifamily u => (u + 7) / 8
  | .unimproved => 0
  | _ => 1

def Tract.isRes : Tract → Bool
  | .residential | .multifamily _ => true
  | _ => false

def resCount (ts : List Tract) : Nat := ((ts.filter Tract.isRes).map Tract.weight).sum
def totCount (ts : List Tract) : Nat := (ts.map Tract.weight).sum

/-- The residential share is at least `num/den` of the counted tracts. -/
def resShareAtLeast (num den : Nat) (ts : List Tract) : Bool :=
  0 < totCount ts && num * totCount ts ≤ den * resCount ts

/-- § 28-232(a)(3): "One-third or more" residential, or any sensitive use in
the test area. -/
def landUseFails (ts : List Tract) : Bool := resShareAtLeast 1 3 ts || ts.contains .sensitive

/-- § 28-231(a): "restricted, unrestricted, or registration". -/
inductive Category where
  | restricted | unrestricted | registration
  deriving DecidableEq, Repr

/-- § 28-232(a): approve unless false or incomplete, a revocation "during the
two-year period preceding the date of filing", or, for "a restricted or
unrestricted permit", the land-use test fails. § 28-235(c): registrations
"shall not be subject to the land use criteria". § 1-2: "year" means a calendar
year. `revoked` is the day of the revocation, `filed` of the application. **A
choice:** a revocation exactly two years before filing is still inside the
period; one of 29 February has its second anniversary on 28 February, as
`plusYears` counts. -/
def mustApprove (category : Category) (ok : Bool) (revoked : Option Day) (filed : Day)
    (ts : List Tract) : Bool :=
  ok && (match revoked with
         | some d => plusYears d 2 < filed
         | none => true) && (category == .registration || !landUseFails ts)

/-- § 28-232(b): notice of intent to seek a modification "within 90 business
days"; the application "held open for one year"; an extension "not to exceed
one year from the original date". The day each of those years ends, from the day
`notice` of the notice of intent; calendar years (§ 1-2; 28 February for a
29 February notice, as `plusYears` counts). -/
def modificationNoticeTimely (businessDays : Nat) : Bool := businessDays ≤ 90
def heldOpenUntil (notice : Day) : Day := plusYears notice 1
def extensionMaxUntil (notice : Day) : Day := plusYears notice 1

/- The year from 1 March 2027 takes in 29 February 2028 and is 366 days. -/
example : heldOpenUntil (date 2027 3 1) = date 2028 3 1 := by decide

/-- § 28-232(c)(4)a.: "An existing nonconforming enterprise established prior
to February 16, 1997". -/
def statusA (established : Day) (conforming : Bool) : Bool :=
  !conforming && decide (established < date 1997 2 16)

/-- § 28-232(c)(4)b.: "A conforming restricted enterprise registered between
February 15, 1997 and the effective date". **A choice:** both ends included. -/
def statusB (registered : Day) (conforming restricted : Bool) : Bool :=
  conforming && restricted && decide (date 1997 2 15 ≤ registered) &&
    decide (registered ≤ date 2020 12 16)

/-- § 28-232(c)(4)b. with "between" read exclusively. -/
def statusBExclusive (registered : Day) (conforming restricted : Bool) : Bool :=
  conforming && restricted && decide (date 1997 2 15 < registered) &&
    decide (registered < date 2020 12 16)

/-- § 28-234(a)(4): discontinued "for a continuous period of 180 days";
(b) notice "a minimum of 30 days before". -/
def discontinued (days : Nat) : Bool := 180 ≤ days
def revocationNoticeOk (days : Nat) : Bool := 30 ≤ days

/-- § 28-234(d): suspension in lieu of revocation only for ground (3). -/
inductive Ground where
  | falseApp | error | noncompliance | discontinued
  deriving DecidableEq, Repr

def suspensionAvailable (g : Ground) (unintended measuresTaken : Bool) : Bool :=
  g == .noncompliance && unintended && measuresTaken

/-- § 28-235(b): an enterprise existing or in construction on the effective date
may run without a permit "for a 60-day period following the effective date
during which an application may be filed", and "thereafter may be authorized by
the planning official to continue to operate while the city is acting upon the
application". `existingOnEffective`: it was in existence or in process of
construction then. Day numbers from December 16, 2020. `filingPeriod` is longer
only if extended for a registration (§ 28-235(e)). -/
def mayRunWithoutPermit (existingOnEffective : Bool) (daysAfterEffective : Nat)
    (filedOnDay : Option Nat) (authorized cityStillActing : Bool) (filingPeriod : Nat := 60) : Bool :=
  existingOnEffective && (daysAfterEffective ≤ 60 ||
    (filedOnDay.any (· ≤ filingPeriod) && authorized && cityStillActing))

/-- § 28-236(c)(2): expansion under a registration without rail follows "the
application process for an enterprise permit ..., except that the residential
land use test criteria" become two-thirds if access is only from a major
thoroughfare, one-half otherwise; the sensitive-use criterion of
§ 28-232(a)(3)b. is not adjusted. (c)(1), with rail: "no restriction". -/
def registrationExpansionFails (rail majorOnly : Bool) (ts : List Tract) : Bool :=
  !rail && ((if majorOnly then resShareAtLeast 2 3 ts else resShareAtLeast 1 2 ts) ||
    ts.contains .sensitive)

/-- §§ 28-236 to 28-238: what each permit lets the holder do without a new permit. -/
inductive Permit where
  | restricted | unrestricted | registration (rail : Bool) (outdoorDesignated : Bool)
  deriving DecidableEq, Repr

def mayExpandBuildingWithoutNewPermit : Permit → Bool
  | .unrestricted => true
  | .registration true _ => true
  | _ => false

def mayUseOutdoors : Permit → Bool
  | .unrestricted => true
  | .registration _ o => o
  | .restricted => false

/-- § 28-238: no permit lets the holder enlarge the tract. -/
def mayExpandTract (_ : Permit) : Bool := false

/-! ## 3. Modifications: §§ 28-241, 28-242 -/

/-- § 28-242: the steps, in business days. (a) copy to officials "within five
business days"; (b) recommendations "within ten business days after the date
their recommendations are completed", then to the committee "within five
business days"; (e) decision "within 30 business days" of the application. -/
def toOfficials : Nat := 5
def toCommittee : Nat := 5
def decisionLimit : Nat := 30

/-- Business days from the application to the committee, if the officials take
`completion` business days to finish. The five days to send the request, the
ten to `submit` and the five to `distribute` are maximums; by default the last
two are used in full. -/
def daysToCommittee (completion : Nat) (submit : Nat := 10) (distribute : Nat := toCommittee) : Nat :=
  toOfficials + completion + submit + distribute

/-- § 28-242(d): "A unanimous recommendation of the review committee is required". -/
def modificationGranted (yes : Nat) (findings : Bool) : Bool := committeeAdvances yes && findings

/-! ## 4. Statements and proofs -/

theorem extension_adds_nothing (notice : Day) :
    extensionMaxUntil notice = heldOpenUntil notice := rfl

/-- If every step takes its whole allowance, a technical review completed after
more than ten business days reaches the committee past the 30-day limit of (e).
Quicker submission and distribution leave more room: 11 days of review can
reach it on day 16. -/
theorem technical_review_unbounded :
    daysToCommittee 10 = decisionLimit ∧ decisionLimit < daysToCommittee 11 := by decide

example : daysToCommittee 11 0 0 = 16 := by decide

/-- Nothing bounds the completion, however quick the other steps are. -/
theorem slow_review_misses_limit (limit : Nat) : ∃ completion, limit < daysToCommittee completion 0 0 :=
  ⟨limit + 1, by simp only [daysToCommittee, toOfficials]; omega⟩

/-- a. is for nonconforming enterprises and b. for conforming ones: whatever
the dates, none is in both. -/
theorem status_a_b_disjoint (established registered : Day) (conforming restricted : Bool) :
    (statusA established conforming && statusB registered conforming restricted) = false := by
  cases conforming <;> simp [statusA, statusB]

/-- A conforming restricted enterprise registered on February 15, 1997 is in b.
with the ends included, and in neither a. nor b. with them excluded. -/
theorem feb_15_registration :
    statusB (date 1997 2 15) true true = true ∧ statusBExclusive (date 1997 2 15) true true = false ∧
    statusA (date 1997 2 15) true = false := by decide

/-- A share past one-half is past one-third, and past two-thirds is past one-half. -/
theorem registration_thresholds_nest (ts : List Tract) :
    (resShareAtLeast 2 3 ts = true → resShareAtLeast 1 2 ts = true) ∧
    (resShareAtLeast 1 2 ts = true → resShareAtLeast 1 3 ts = true) := by
  simp only [resShareAtLeast, Bool.and_eq_true, decide_eq_true_eq]
  constructor <;> intro ⟨h1, h2⟩ <;> exact ⟨h1, by omega⟩

/-- Exactly one-third residential fails; two of seven does not. -/
example : landUseFails [.residential, .otherImproved, .otherImproved] = true ∧
    landUseFails [.residential, .residential, .otherImproved, .otherImproved, .otherImproved,
      .otherImproved, .otherImproved] = false := by decide

/-- An 81-unit apartment counts as 11 tracts; vacant land does not count. -/
example : (Tract.multifamily 81).weight = 11 ∧ Tract.unimproved.weight = 0 := by decide

/-- One sensitive use anywhere in the test area denies a restricted or
unrestricted permit, but not a registration. -/
example : mustApprove .restricted true none (date 2029 3 1)
      [.otherImproved, .otherImproved, .sensitive] = false ∧
    mustApprove .registration true none (date 2029 3 1) [.sensitive, .otherImproved] = true := by
  decide

/-- A revocation two calendar years before filing (731 days here, over
29 February 2028) bars a new permit; a day more does not. -/
example : mustApprove .restricted true (some (date 2027 3 1)) (date 2029 3 1) [.otherImproved]
      = false ∧
    mustApprove .restricted true (some (date 2027 3 1)) (date 2029 3 2) [.otherImproved] = true ∧
    mustApprove .registration true (some (date 2027 3 1)) (date 2029 3 1) [.otherImproved]
      = false := by decide

/-- A sensitive use also stops the expansion of a registration without rail. -/
example : registrationExpansionFails false false [.sensitive, .otherImproved, .otherImproved] = true ∧
    registrationExpansionFails true false [.sensitive, .otherImproved, .otherImproved] = false := by decide

/-- The applicant's unimproved tract counts: one residential in four passes;
left out, one in three would fail. -/
example : landUseFails [.applicantUnimproved, .residential, .otherImproved, .otherImproved] = false ∧
    landUseFails [.unimproved, .residential, .otherImproved, .otherImproved] = true := by decide

/-- Day 100: an application filed in the 60 days is not enough without the
planning official's authorization. A new enterprise gets no grace period. -/
example : mayRunWithoutPermit true 60 none false false = true ∧
    mayRunWithoutPermit false 60 none false false = false ∧
    mayRunWithoutPermit true 100 (some 30) false true = false ∧
    mayRunWithoutPermit true 100 (some 30) true true = true ∧
    mayRunWithoutPermit true 100 (some 90) true true = false ∧
    mayRunWithoutPermit true 100 (some 90) true true (filingPeriod := 90) = true := by decide

/-- Payment on day 45 is too late. -/
example : modificationDeemedDenied 45 (some 45) = true ∧ modificationDeemedDenied 45 (some 30) = false ∧
    modificationDeemedDenied 30 none = false := by decide

/-- Operating without a permit is no offense without knowledge. -/
theorem operating_needs_knowledge (enterprise permit posted allowed : Bool) :
    operatingOffense enterprise permit posted false allowed = false := by
  cases enterprise <;> cases permit <;> cases posted <;> cases allowed <;> decide

/-- Knowingly running without a permit is an offense, unless § 28-235(b) allows
it while the city acts on a timely application. -/
example : operatingOffense true false false true = true ∧
    operatingOffense true false false true (mayRunWithoutPermit true 100 (some 30) true true) = false := by
  decide

/-- § 28-238: an unrestricted permit allows building out but never enlarging the tract. -/
theorem unrestricted_builds_not_grows :
    mayExpandBuildingWithoutNewPermit .unrestricted = true ∧ ∀ p, mayExpandTract p = false := by
  exact ⟨rfl, fun _ => rfl⟩

/-- Three of four committee members are not enough. -/
example : modificationGranted 3 true = false ∧ modificationGranted 4 true = true := by decide

/-- A week of unpermitted operation: up to $14,000. -/
example : maxFineForDays 7 = dollars 14_000 := by decide

/-- The $2,000 maximum fits Local Government Code § 54.001(b)(1), fire safety. -/
theorem fine_fits_fire_safety_cap :
    fineHi ≤ stateCap .fireSafety ∧ withinStateCap .fireSafety fineHi = true := by decide

/-- § 28-222: a lab of three 500-square-foot rooms on a 15,000-square-foot floor
is exempt; on a 14,999-square-foot floor it is not. -/
example : labExempt true [500, 500, 500] 15_000 = true ∧ labExempt true [500, 500, 500] 14_999 = false ∧
    labExempt false [300] 10_000 = false := by decide

/-- The lab exclusion never takes out an H-1 space. -/
example : isEnterprise .h1 true false false (labExempt true [300] 10_000) false = true ∧
    isEnterprise .h2 true false false (labExempt true [300] 10_000) false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def modificationExtension : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-232(b): can an extension 'not to exceed one year from the \
    original date of the notice of intent' give a modification applicant any time beyond the \
    one year the application is already held open?"
  assumed := "No, on the words (`extension_adds_nothing`)."

theorem modificationExtension_settled : Settled modificationExtension := sorry

def registeredBetween : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-232(c)(4)b: does 'registered between February 15, 1997 and the \
    effective date' include those two days?"
  assumed := "Yes (`statusB`, `feb_15_registration`)."

theorem registeredBetween_settled : Settled registeredBetween := sorry

def revocationTwoYears : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-232(a)(2): is a revocation exactly two years before the \
    application is filed 'during the two-year period preceding' the filing?"
  assumed := "Yes, through the second anniversary of the revocation (`mustApprove`)."

theorem revocationTwoYears_settled : Settled revocationTwoYears := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28HazardousEnterprises
