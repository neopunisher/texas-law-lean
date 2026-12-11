import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 14 (part 3): civil service Rules 11–13 —
layoffs, resignations, performance ratings

Written from the printed code (Supplement No. 92; Chapter 14 as amended in its
entirety by Ord. No. 2015-1300), in three passes:

1. **Types** – employees in a layoff, merit ratings in hundredths of a point,
   calendar days.
2. **The text, clause by clause** – the 45-day notice (§ 14-140), who goes
   first (§ 14-141), the combined merit rating (§ 14-141.1), the four layoff
   tiers and the six tiebreakers (§ 14-141.2), exemptions and their 10-day
   lead (§ 14-141.3), grant-funded positions (§ 14-141.4), the reemployment
   list and restored leave (§ 14-142), demotion in lieu of layoff (§ 14-143),
   the 7-day plan, the 10-day request for review and the 20-day decision
   (§ 14-144), nondiscrimination review (§ 14-145), resignations and
   abandonment (§§ 14-151 to 14-156), and the presumption of satisfactory
   performance (§ 14-162).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The third tiebreaker never breaks a tie.** § 14-141.2(c) orders a tier
  by "seniority, based on total continuous employment"; § 14-141.2(d) applies
  its tiebreakers only to those still tied after (c), and its step (3) is
  "the commencement of their total continuous employment" — the very thing (c)
  already compared. Whenever step (3) is reached, it finds a tie
  (`step3_is_vacuous`).
* **A combined merit rating "of 9".** § 14-144(c) lets a laid-off employee with
  eight years' service challenge "a combined merit rating of 9". Read
  literally, a rating of exactly 9.00 — the bottom of tier 3 — may be
  challenged, but 8.99, one tier lower and first in line, may not
  (`rating_of_nine_literal`). Read as "9 or less", the challenge reaches
  everyone below standard.
* **Cross-references to § 14-141.** § 14-144(a)(4) and (5) call for each
  employee's "combined merit rating score and layoff tier pursuant to section
  14-141" and "any exemption designations made pursuant to section 14-141";
  § 14-141 defines neither: the rating is in § 14-141.1, the tiers in
  § 14-141.2 and exemptions in § 14-141.3. The intended targets are plain from
  the division, so this is a stale reference rather than a gap
  (`plan_references_resolve_elsewhere`).
* **Two different roll-forward rules.** § 14-144(b) extends a tenth day falling
  "on a Saturday, Sunday, or holiday"; § 1-2 rolls forward only from a Sunday
  or closed holiday. Notice on a Wednesday makes the tenth day a Saturday:
  § 14-144(b) gives until Monday, § 1-2 would have ended on Saturday
  (`saturday_rolls_here_not_in_1_2`). § 14-144(b) is the specific rule and
  governs.

Checked and consistent: the tiers cover every rating exactly once
(`tiers_partition`); the combined rating equals the three-year sum when all
three years are rated and three times the average otherwise
(`combined_full_years`); a layoff plan needs at least 55 days from the
exemption filing to the layoff (`layoff_lead_time`).

Not modelled: the department director's judgment on exemptions and on keeping
temporary staff (§§ 14-141, 14-141.3), taken as Bool inputs; the commission's
review procedure beyond its deadlines (§ 14-144(b)); § 14-150 (requesting a
written resignation). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch14LayoffsAndResignations

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 14-144(c) names Chapter 146 of the Local Government Code (meet and
confer for municipal employees); § 1-2's computation of time sits on the
city's ordinance power. -/
def cites : List (Code × String) := [(.LG, "146.001"), (.LG, "146.002"), (.LG, "51.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["14-140", "14-141", "14-141.1", "14-141.2", "14-141.3", "14-141.4", "14-142", "14-143",
   "14-144", "14-145", "14-151", "14-152", "14-153", "14-154", "14-155", "14-156", "14-162"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Notice and who goes first -/

/-- § 14-140: "The department director shall notify the employee in writing at
least 45 calendar days in advance of the layoff." -/
def layoffNoticeDays : Nat := 45

def layoffNoticeOk (noticeDay layoffDay : Nat) : Bool := noticeDay + layoffNoticeDays ≤ layoffDay

/-- § 14-141: "No employee in a regular position shall be laid-off while any
probationary, temporary, part-time, seasonal, or emergency employee is
performing comparable duties in the same department unless the department
director determines" that keeping them is necessary. -/
def regularLayoffAllowed (lesserDoingComparableWork directorNecessity : Bool) : Bool :=
  !lesserDoingComparableWork || directorNecessity

/-- § 14-141, § 14-142: names of those laid off "who have received performance
ratings reflecting acceptable performance or higher, shall be placed on a
reemployment list for a period of one year". -/
def onReemploymentList (acceptableRating : Bool) (monthsSinceLayoff : Nat) : Bool :=
  acceptableRating && monthsSinceLayoff < 12

/-! ## 2. The combined merit rating: § 14-141.1

Ratings in hundredths of a point: `9_00` is 9. -/

/-- § 14-141.1: "the total point score of overall appraisal ratings received
during the past three years' annual performance ratings"; for a year without a
rating "the average of the scores the employee received in the remaining
year(s) ... shall be used"; with no rating at all, an unscheduled review "shall
be multiplied by three". `years` holds each year's (already averaged) score.
**A choice:** the average is taken over the whole, then rounded down to the
hundredth: three times the rated total over the number of rated years. -/
def combinedMerit (years : List (Option Nat)) (unscheduled : Nat) : Nat :=
  let rated := years.filterMap id
  if rated.isEmpty then 3 * unscheduled else 3 * rated.sum / rated.length

/-! ## 3. Tiers and order: § 14-141.2 -/

/-- § 14-141.2(b): Tier 1 "probationary, temporary, part-time, seasonal and
emergency employees"; Tier 2 a combined rating "below 9"; Tier 3 "greater than
or equal to 9 and less than or equal to 11.07"; Tier 4 "greater than 11.07". -/
def tier (lesserStatus : Bool) (merit : Nat) : Nat :=
  if lesserStatus then 1
  else if merit < 9_00 then 2
  else if merit ≤ 11_07 then 3
  else 4

/-- An employee in a layoff. Dates are day numbers; a later start is less
seniority. -/
structure Employee where
  lesserStatus : Bool
  merit : Nat
  /-- start of total continuous employment -/
  continuousStart : Nat
  /-- start of continuous service in the current classification -/
  classStart : Nat
  /-- most recent performance review score -/
  recentScore : Nat
  /-- date of the application for current continuous employment -/
  applied : Nat
  /-- total city service, in days -/
  totalService : Nat
  /-- order drawn at random by the director -/
  lot : Nat
  exempt : Bool
  deriving DecidableEq, Repr

/-- § 14-141.2(c): lowest tier first; within a tier "the employee ... having the
least seniority ... will be the first laid off", seniority "based on total
continuous employment". `true` when `a` goes before `b`, `false` when not
decided by (c). -/
def beforeByC (a b : Employee) : Bool :=
  tier a.lesserStatus a.merit < tier b.lesserStatus b.merit ||
  (tier a.lesserStatus a.merit == tier b.lesserStatus b.merit &&
    b.continuousStart < a.continuousStart)

/-- (c) leaves `a` and `b` tied. -/
def tiedAfterC (a b : Employee) : Bool :=
  tier a.lesserStatus a.merit == tier b.lesserStatus b.merit &&
  a.continuousStart == b.continuousStart

/-- § 14-141.2(d): the tiebreakers, each "only in the event a tie still exists":
the first step that separates `a` and `b`, with whether `a` goes first.
(1) later start in the current classification first; (2) lower recent review
first; (3) later start of total continuous employment first; (4) later
application first; (5) less total city service first; (6) by lot. -/
def tiebreak (a b : Employee) : Option (Nat × Bool) :=
  if a.classStart ≠ b.classStart then some (1, b.classStart < a.classStart)
  else if a.recentScore ≠ b.recentScore then some (2, a.recentScore < b.recentScore)
  else if a.continuousStart ≠ b.continuousStart then some (3, b.continuousStart < a.continuousStart)
  else if a.applied ≠ b.applied then some (4, b.applied < a.applied)
  else if a.totalService ≠ b.totalService then some (5, a.totalService < b.totalService)
  else if a.lot ≠ b.lot then some (6, a.lot < b.lot)
  else none

/-! ## 4. Exemptions, grants, plans, review -/

/-- § 14-141.3: an exemption needs a written finding of special qualifications
(1) or of harm to service from retraining or loss of skills (2), and must reach
the city attorney "At least ten calendar days prior to the date that the laid
off employees are formally notified". -/
def exemptionOk (writtenFinding1 writtenFinding2 : Bool) (filedDay noticeDay : Nat) : Bool :=
  (writtenFinding1 || writtenFinding2) && filedDay + 10 ≤ noticeDay

/-- § 14-141.4: when grant funding is cut, the layoff affects "only those
employees whose positions are funded in whole or in part through the source of
funding that has been reduced". -/
def grantLayoffReaches (fundedByCutSource : Bool) : Bool := fundedByCutSource

/-- § 14-144(a): the plan is filed "At least seven calendar days prior to the
date that the laid off employees are formally notified". -/
def planOk (filedDay noticeDay : Nat) : Bool := filedDay + 7 ≤ noticeDay

/-- § 14-144(a): what the plan must set out. Items (4) and (5) refer to
"section 14-141" for the merit rating, tier and exemptions. -/
structure LayoffPlan where
  reasonAndFunding : Bool
  orgChartBefore : Bool
  namesAddressesClassifications : Bool
  meritAndTierForAll : Bool
  exemptions : Bool
  deriving DecidableEq, Repr

def LayoffPlan.complete (p : LayoffPlan) : Bool :=
  p.reasonAndFunding && p.orgChartBefore && p.namesAddressesClassifications &&
  p.meritAndTierForAll && p.exemptions

/-- Where § 14-144(a)(4)–(5) point, and where the thing they name is. -/
def referencedIn14_144 : List String := ["14-141", "14-141"]
def actuallyDefinedIn : List String := ["14-141.1", "14-141.2", "14-141.3"]

/-- § 14-144(b): "permanent employee shall mean a full-time regular employee
... in a classified civil service position who has completed the one-year
probationary period", not one excepted under Article Va, § 2. -/
def permanent (fullTimeRegular classified probationDone excepted : Bool) : Bool :=
  fullTimeRegular && classified && probationDone && !excepted

/-- § 14-144(b): the request for review is due "within ten calendar days after
the date that the employee is given written notice"; "If the tenth day falls on
a Saturday, Sunday, or holiday, the time ... shall be extended to the next
working day." Unlike § 1-2 (`periodEnd`), Saturday rolls forward too. -/
def reviewDeadline (holiday : Holidays) (notice : Day) : Day :=
  let rec go : Nat → Day → Day
    | 0, d => d
    | f + 1, d => if isWeekend d || holiday d then go f (d.plus 1) else d
  go 7 (notice.plus 10)

/-- § 1-2's rule, for comparison: only a Sunday or closed holiday rolls forward.
Unlike `Common.periodEnd`, holidays are a list and the search stops after 7 rolled
days (`periodEnd`: 31). -/
def deadline1_2 (holidays : List Day) (start : Day) (n : Nat) : Day :=
  let rec go : Nat → Day → Day
    | 0, d => d
    | f + 1, d => if isSunday d || holidays.contains d then go f (d.plus 1) else d
  go 7 (start.plus n)

/-- § 14-144(b): the commission's written decision "not later than the twentieth
day next following the date that the review is concluded". -/
def decisionTimely (concluded decided : Nat) : Bool := decided ≤ concluded + 20

/-- § 14-144(c): a challenge to "a combined merit rating of 9" by "a laid off
employee with at least eight years of service", read literally. -/
def mayChallengeLiteral (yearsService merit : Nat) : Bool := 8 ≤ yearsService && merit == 9_00

/-- The same, read as "9 or less". -/
def mayChallengeAtMost (yearsService merit : Nat) : Bool := 8 ≤ yearsService && merit ≤ 9_00

/-! ## 5. After the layoff: §§ 14-142, 14-143, 14-145 -/

/-- § 14-142(4): on return "within one year of the layoff", the employee "shall
have restored all unused sick leave hours accrued ... under the Compensable sick
leave plan, not to exceed 1,040 hours". -/
def sickHoursRestored (monthsAway accrued : Nat) : Nat :=
  if monthsAway < 12 then min accrued 1040 else 0

/-- § 14-143: one "in line for layoff from a position to which he was promoted
within the preceding 12 months" may be demoted to his previous class, given a
vacancy the director wants filled and his acceptance of the lower pay. -/
def demotionInLieu (monthsSincePromotion : Nat) (vacancy accepts : Bool) : Bool :=
  monthsSincePromotion < 12 && vacancy && accepts

/-- § 14-145: if the commission finds a denial or preference on a listed basis,
"it shall order the reinstatement of the wronged employee(s) with back pay". -/
def reinstateWithBackPay (discriminationFound : Bool) : Bool := discriminationFound

/-! ## 6. Resignations: §§ 14-151 to 14-156, and § 14-162 -/

/-- § 14-151: a separation reported as a resignation that "did not result from
the voluntary act of the employee" may be treated as a removal. -/
def mayTreatAsRemoval (voluntary : Bool) : Bool := !voluntary

/-- § 14-152: one who "voluntarily resigns ... shall forfeit all rights", and any
return to a list "shall not take precedence over the rights of those who were
laid off". -/
def keepsCivilServiceRights (voluntarilyResigned : Bool) : Bool := !voluntarilyResigned

/-- § 14-153: withdrawal "upon his written request before the effective date
thereof and with the written approval of the department director". -/
def mayWithdraw (requestDay effectiveDay : Nat) (approved : Bool) : Bool :=
  decide (requestDay < effectiveDay) && approved

/-- § 14-154: "No employee ... retired on pension for service retirement shall be
eligible for reappointment to regular employment that includes eligibility for
the same pension"; a disability retiree may return on medical clearance. -/
def reappointable (serviceRetired samePension disabilityRetired cleared : Bool) : Bool :=
  !(serviceRetired && samePension) && (!disabilityRetired || cleared)

/-- § 14-155: "absent for three consecutive working days, without having
notified his immediate superior, shall be considered to have abandoned his
position", after "reasonable affirmative steps to ascertain the whereabouts". -/
def abandoned (consecutiveDaysAbsent : Nat) (notified stepsTaken : Bool) : Bool :=
  3 ≤ consecutiveDaysAbsent && !notified && stepsTaken

/-- § 14-156(a), (c): an employee other than an appointed or elected officer who
is a candidate for any public elective office "shall immediately, in writing
make such candidacy known"; "Failure ... shall be a violation of this rule." -/
def candidacyViolation (officer candidate disclosed : Bool) : Bool :=
  !officer && candidate && !disclosed

/-- § 14-162: "The commission will assume that all employees are performing
their assigned duties in a satisfactory manner unless and until the department
director notifies the commission to the contrary." -/
def presumedSatisfactory (directorNotifiedOtherwise : Bool) : Bool := !directorNotifiedOtherwise

/-! ## 7. Statements and proofs -/

/-- Every rating of a regular employee falls in exactly one of tiers 2, 3, 4. -/
theorem tiers_partition (m : Nat) :
    (tier false m = 2 ↔ m < 9_00) ∧ (tier false m = 3 ↔ 9_00 ≤ m ∧ m ≤ 11_07) ∧
    (tier false m = 4 ↔ 11_07 < m) := by
  simp only [tier]
  by_cases h1 : m < 900 <;> by_cases h2 : m ≤ 1107 <;> simp [h1, h2] <;> omega

/-- Three rated years: the combined rating is their sum. -/
theorem combined_full_years (a b c u : Nat) :
    combinedMerit [some a, some b, some c] u = a + b + c := by
  simp [combinedMerit, List.filterMap]
  omega

/-- One year missing: three times the average of the other two. 3.00 and 4.00
give 10.50, tier 3. -/
example : combinedMerit [some 3_00, none, some 4_00] 0 = 10_50 ∧ tier false 10_50 = 3 := by decide

/-- No rating ever: the unscheduled review times three. -/
example : combinedMerit [none, none, none] 2_90 = 8_70 ∧ tier false 8_70 = 2 := by decide

/-- "Standard" each year (3.00) gives 9.00, the floor of tier 3. -/
example : combinedMerit [some 3_00, some 3_00, some 3_00] 0 = 9_00 ∧ tier false 9_00 = 3 := by decide

/-- Probationary and similar employees are tier 1 whatever their ratings. -/
example : tier true 15_00 = 1 := by decide

/-- Step (3) of § 14-141.2(d) is reached only after (c) left the two tied, and
then it never decides: (c) already compared the same date. -/
theorem step3_is_vacuous (a b : Employee) (h : tiedAfterC a b = true) :
    ∀ w, tiebreak a b ≠ some (3, w) := by
  intro w
  simp only [tiedAfterC, Bool.and_eq_true, beq_iff_eq] at h
  unfold tiebreak
  repeat' split
  all_goals simp_all

/-- Two employees tied through (c) and steps (1)–(2) skip straight to step (4). -/
example :
    let a : Employee := ⟨false, 10_00, 100, 200, 3_00, 90, 4000, 1, false⟩
    let b : Employee := ⟨false, 10_00, 100, 200, 3_00, 80, 4000, 2, false⟩
    tiedAfterC a b = true ∧ tiebreak a b = some (4, true) := by decide

/-- A layoff on day 55 at the earliest after exemptions filed on day 0: ten days
to notice, then 45. The plan, due 7 days before notice, fits inside. -/
theorem layoff_lead_time (f n l : Nat) (he : exemptionOk true false f n = true)
    (hn : layoffNoticeOk n l = true) : f + 55 ≤ l := by
  have h1 : f + 10 ≤ n := by simpa [exemptionOk] using he
  have h2 : n + 45 ≤ l := by
    unfold layoffNoticeOk layoffNoticeDays at hn; exact of_decide_eq_true hn
  omega

example : exemptionOk true false 0 10 = true ∧ planOk 3 10 = true ∧ layoffNoticeOk 10 55 = true := by
  decide

/-- 8.99 cannot be challenged under the literal reading; 9.00 can. Under the
"9 or less" reading both can. -/
theorem rating_of_nine_literal :
    mayChallengeLiteral 8 8_99 = false ∧ mayChallengeLiteral 8 9_00 = true ∧
    mayChallengeAtMost 8 8_99 = true ∧ tier false 8_99 < tier false 9_00 := by decide

/-- § 14-144(a)(4)–(5) cite § 14-141; what they name is defined in §§ 14-141.1
to 14-141.3, which are not the section cited. -/
theorem plan_references_resolve_elsewhere :
    referencedIn14_144.all (fun r => !actuallyDefinedIn.contains r) = true := by decide

/-- Notice Wednesday 2 December 2026: the tenth day is Saturday 12 December.
§ 14-144(b) runs to Monday 14 December; § 1-2's rule would stop on Saturday. -/
theorem saturday_rolls_here_not_in_1_2 :
    (date 2026 12 12).weekday = 5 ∧
    reviewDeadline noHolidays (date 2026 12 2) = date 2026 12 14 ∧
    deadline1_2 [] (date 2026 12 2) 10 = date 2026 12 12 := by decide

/-- A decision 21 days after the review is late. -/
example : decisionTimely 100 120 = true ∧ decisionTimely 100 121 = false := by decide

/-- Restored sick leave stops at 1,040 hours, and only within a year. -/
example : sickHoursRestored 6 1500 = 1040 ∧ sickHoursRestored 12 500 = 0 := by decide

/-- Promoted 11 months ago: demotion in lieu of layoff is open; 12 months, not. -/
example : demotionInLieu 11 true true = true ∧ demotionInLieu 12 true true = false := by decide

/-- Two days absent without notice is not abandonment; three is. -/
example : abandoned 2 false true = false ∧ abandoned 3 false true = true := by decide

/-- A withdrawal asked for on the effective date is too late. -/
example : mayWithdraw 10 10 true = false := by decide

/-- A service retiree cannot return to a job that carries the same pension. -/
example : reappointable true true false false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def ratingOfNine : OpenQuestion where
  sections := [(.LG, "146.002")]
  question := "Houston Code § 14-144(c): does 'a combined merit rating of 9' mean exactly \
    9, or 9 or less?"
  assumed := "Both readings are modelled (`mayChallengeLiteral`, `mayChallengeAtMost`)."

def meritRounding : OpenQuestion where
  sections := [(.LG, "51.001")]
  question := "Houston Code § 14-141.1: when a year's rating is missing and the average of \
    the others is used, how is the average rounded?"
  assumed := "Down to the hundredth of a point, over the whole (`combinedMerit`)."

theorem ratingOfNine_settled : Settled ratingOfNine := sorry
theorem meritRounding_settled : Settled meritRounding := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch14LayoffsAndResignations
