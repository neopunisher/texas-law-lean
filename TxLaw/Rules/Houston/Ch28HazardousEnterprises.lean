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
  completed (`technical_review_unbounded`), while (e) requires, within 30
  business days of the application, either the decision or a request for
  more information; a slow technical review leaves only the second.
* **February 15, 1997 may be in two status classes.** § 28-232(c)(4) a.
  covers enterprises "established prior to February 16, 1997", b. those
  "registered between February 15, 1997 and the effective date". If "between"
  includes its ends, February 15 is in both (`feb_15_1997_overlap`); if it
  excludes them (§ 1-2 says nothing either way), a. and b. meet exactly with
  no overlap (`feb_15_exclusive_partition`), which is the likelier meaning.
* **Registrations get a looser land-use test**: two-thirds or one-half of the
  tracts instead of one-third (§ 28-236(c)(2)); the thresholds nest
  (`registration_thresholds_nest`).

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
spaces, and generator or motor-fuel storage. -/
def isEnterprise (g : HGroup) (overMaq highlyToxic publicWater labExempt fuelStorage : Bool) : Bool :=
  overMaq && !publicWater && !labExempt && !fuelStorage &&
    (match g with
     | .h1 | .h2 | .h3 => true
     | .h4 => highlyToxic
     | _ => false)

/-- § 28-222(2): lab spaces "up to 500 square feet each ... with an aggregate
maximum area of ten percent on each floor". -/
def labExempt (spaces : List Nat) (floorSqFt : Nat) : Bool :=
  spaces.all (· ≤ 500) && 10 * spaces.sum ≤ floorSqFt

/-- § 28-222 "Land use test area": radius "1,000 feet". -/
def testRadiusFt : Nat := 1_000

/-- § 28-222 "Multifamily residential": "three or more separate dwelling units". -/
def isMultifamily (units : Nat) : Bool := 3 ≤ units

/-! ## 2. Permits: §§ 28-223 to 28-238 -/

/-- § 28-223: an enterprise needs a posted permit; unposted is presumed absent. -/
def operatingOffense (enterprise permit posted : Bool) : Bool := enterprise && !(permit && posted)

/-- § 28-225(a): "not less than $100.00 nor more than $2,000.00 for each
violation", each day separate. -/
def fineLo : Cents := dollars 100
def fineHi : Cents := dollars 2_000
def maxFineForDays (days : Nat) : Cents := perDay fineHi days

/-- § 28-226(d): expert costs paid "within 30 days", or the modification is denied. -/
def modificationDeemedDenied (daysSinceNotice : Nat) (paid : Bool) : Bool := 30 < daysSinceNotice && !paid

/-- § 28-228: the four members; "unanimous consent of all members is required". -/
def committeeMembers : Nat := 4
def committeeAdvances (yes : Nat) : Bool := yes == committeeMembers

/-- A tract in the land-use test area. -/
inductive Tract where
  | residential
  | multifamily (units : Nat)
  | otherImproved
  | unimproved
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

/-- § 28-232(a): approve unless false or incomplete, a revocation "during the
two-year period preceding" (days; **A choice:** 730), or the land-use test fails. -/
def mustApprove (ok : Bool) (daysSinceRevocation : Option Nat) (ts : List Tract) : Bool :=
  ok && (match daysSinceRevocation with
         | some d => 730 < d
         | none => true) && !landUseFails ts

/-- § 28-232(b): notice of intent to seek a modification "within 90 business
days"; the application "held open for one year"; an extension "not to exceed
one year from the original date". Days from the notice-of-intent date. -/
def modificationNoticeTimely (businessDays : Nat) : Bool := businessDays ≤ 90
def heldOpenUntil : Nat := 365
def extensionMaxUntil : Nat := 365

/-- § 28-232(c)(4): the status classes by date. -/
def statusA (established : Day) : Bool := decide (established < date 1997 2 16)
def statusB (registered : Day) : Bool :=
  decide (date 1997 2 15 ≤ registered) && decide (registered ≤ date 2020 12 16)

/-- § 28-232(c)(4)b. with "between" read exclusively. -/
def statusBExclusive (registered : Day) : Bool :=
  decide (date 1997 2 15 < registered) && decide (registered < date 2020 12 16)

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

/-- § 28-235(b): an existing enterprise may run without a permit "for a 60-day
period following the effective date". Day numbers from December 16, 2020. -/
def mayRunWithoutPermit (daysAfterEffective : Nat) (applied : Bool) : Bool :=
  daysAfterEffective ≤ 60 || applied

/-- § 28-236(c)(2): a registration without rail: two-thirds if access is only
from a major thoroughfare, one-half otherwise. With rail: no restriction. -/
def registrationExpansionFails (rail majorOnly : Bool) (ts : List Tract) : Bool :=
  !rail && (if majorOnly then resShareAtLeast 2 3 ts else resShareAtLeast 1 2 ts)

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
`completion` business days to finish and the full ten to submit. -/
def daysToCommittee (completion : Nat) : Nat := toOfficials + completion + 10 + toCommittee

/-- § 28-242(d): "A unanimous recommendation of the review committee is required". -/
def modificationGranted (yes : Nat) (findings : Bool) : Bool := committeeAdvances yes && findings

/-! ## 4. Statements and proofs -/

theorem extension_adds_nothing : extensionMaxUntil - heldOpenUntil = 0 := by decide

/-- If the officials take more than ten business days to complete their
review, the committee cannot have it within the 30-day limit of (e), which
can then be met only by a request for more information. -/
theorem technical_review_unbounded :
    daysToCommittee 10 = decisionLimit ∧ decisionLimit < daysToCommittee 11 := by decide

theorem feb_15_1997_overlap : statusA (date 1997 2 15) = true ∧ statusB (date 1997 2 15) = true := by
  decide

/-- On the exclusive reading every date before the effective date is in
exactly one of a. and b. -/
theorem feb_15_exclusive_partition :
    (statusA (date 1997 2 15) = true ∧ statusBExclusive (date 1997 2 15) = false) ∧
    (statusA (date 1997 2 16) = false ∧ statusBExclusive (date 1997 2 16) = true) := by decide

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

/-- One sensitive use anywhere in the test area denies the permit. -/
example : mustApprove true none [.otherImproved, .otherImproved, .sensitive] = false := by decide

/-- A revocation 730 days before bars a new permit; 731 does not. -/
example : mustApprove true (some 730) [.otherImproved] = false ∧
    mustApprove true (some 731) [.otherImproved] = true := by decide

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
example : labExempt [500, 500, 500] 15_000 = true ∧ labExempt [500, 500, 500] 14_999 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def modificationExtension : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-232(b): can an extension 'not to exceed one year from the \
    original date of the notice of intent' give a modification applicant any time beyond the \
    one year the application is already held open?"
  assumed := "No, on the words (`extension_adds_nothing`)."

theorem modificationExtension_settled : Settled modificationExtension := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28HazardousEnterprises
