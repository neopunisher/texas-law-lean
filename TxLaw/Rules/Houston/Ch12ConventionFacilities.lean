import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 12: convention and entertainment facilities

Written from the printed code (Supplement No. 92; Chapter 12 as amended in
full by Ord. No. 2011-391). Written out: the § 12-1 "day", "event period" and
"tax-exempt rate", and the yearly license-fee increase for Jones Hall (§ 12-6)
and the Wortham Center's Brown and Cullen theaters (§ 12-7): the CPI-U change,
but never less than 1% nor more than 3%, every August 1; fees fixed at
execution of the license.

Hours are counted on one clock that runs past midnight: `26` is 2 a.m. the
next morning.

What the text leaves open, each stated as a theorem:

* **Event periods leave gaps.** § 12-1 defines three kinds of "event period":
  six hours within 6 a.m.–4 p.m., eight within 8 a.m.–8 p.m., and the ten
  hours 4 p.m.–2 a.m. An evening event from 3 p.m. to 9 p.m., six hours long,
  fits none of them (`three_to_nine_fits_no_period`).
* **…and overlap.** A 10 a.m.–4 p.m. event fits both the six-hour and the
  eight-hour kind (`ten_to_four_fits_two_periods`).
* **An event period can begin before the "day".** A "day" runs from 8 a.m. to
  2 a.m., yet the first kind of event period may begin at 6 a.m.
  (`event_period_before_day`). The "day" yields to the license agreement
  ("unless otherwise specified"), so this is a mismatch of defaults only.

Not a finding: no period covers 2 a.m. to 6 a.m. (`small_hours_uncovered`),
but neither does the § 12-1 "day", which ends at 2 a.m.; nothing is left
unpriced that the chapter means to price.
* **Fees rise even when prices fall.** The § 12-6/12-7 floor raises fees 1%
  when the CPI-U falls (`fees_rise_in_deflation`), where § 1-13's general CPI
  rule would leave them unchanged; § 1-13(d)(1) excludes fees "subject to other
  automatic increase provisions", so the two never stack.
* **The Cullen Theater's fees are pegged to 2009 in a chapter enacted in
  2011.** § 12-7(b) says the scheduled amounts are "for license agreements
  executed through and including July 31, 2009"; §§ 12-6 and 12-7(a) name no
  base date for theirs. From that base, seventeen August increases to 2025
  give between 18.4% and 65.3% more (`cullen_range_2025`).

Not modelled: the department, director and their duties (§§ 12-2 to 12-5);
the lease and interlocal agreement; the dollar amounts in the city fee
schedule. Whether an applicant has "a material role in the production" is the
director's judgment, a Bool input. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch12ConventionFacilities

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Local Government Code § 54.001 (enforcement of municipal ordinances) and
Government Code § 791.011 (interlocal contracts, the § 12-1 "interlocal
agreement"). -/
def cites : List (Code × String) := [(.LG, "54.001"), (.GV, "791.011")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String := ["12-1", "12-6", "12-7"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 12-1: day and event period -/

/-- An event, from hour `start` to hour `stop` on the running clock. -/
structure Span where
  start : Nat
  stop : Nat
  deriving DecidableEq, Repr

/-- § 12-1 "Day ... means the period of time from 8:00 a.m. to 2:00 a.m." -/
def inDay (s : Span) : Bool := decide (8 ≤ s.start) && decide (s.stop ≤ 26)

/-- The three kinds of event (or non-event) period, § 12-1. -/
inductive Period where
  /-- "(1) Any period of six consecutive hours between the hours of 6:00 a.m.
  and 4:00 p.m." -/
  | six
  /-- "(2) Any period of eight consecutive hours between the hours of 8:00 a.m.
  and 8:00 p.m." -/
  | eight
  /-- "(3) The period of ten consecutive hours between the hours of 4:00 p.m.
  and 2:00 a.m." -/
  | ten
  deriving DecidableEq, Repr

/-- The window each kind lies in and its length. -/
def Period.window : Period → Nat × Nat × Nat
  | .six => (6, 16, 6)
  | .eight => (8, 20, 8)
  | .ten => (16, 26, 10)

/-- The event lies inside one period of the kind. **A choice:** an event
shorter than the period still uses a whole period. -/
def fits (p : Period) (s : Span) : Bool :=
  let (lo, hi, len) := p.window
  decide (lo ≤ s.start) && decide (s.stop ≤ hi) && decide (s.start ≤ s.stop) &&
  decide (s.stop - s.start ≤ len)

def fitsSome (s : Span) : Bool := fits .six s || fits .eight s || fits .ten s

/-- Each kind's window is exactly as long as, or longer than, its period. -/
theorem windows_hold_their_periods (p : Period) :
    p.window.2.2 ≤ p.window.2.1 - p.window.1 := by cases p <;> decide

theorem three_to_nine_fits_no_period : fitsSome ⟨15, 21⟩ = false := by decide

theorem ten_to_four_fits_two_periods : fits .six ⟨10, 16⟩ = true ∧ fits .eight ⟨10, 16⟩ = true := by
  decide

theorem event_period_before_day : fits .six ⟨6, 12⟩ = true ∧ inDay ⟨6, 12⟩ = false := by decide

/-- No period covers 2 a.m. to 6 a.m. Not a gap: the § 12-1 "day" (8 a.m. to
2 a.m.) does not reach those hours either. -/
theorem small_hours_uncovered (p : Period) (h : Nat) (h1 : 2 ≤ h) (h2 : h + 1 ≤ 6) :
    fits p ⟨h, h + 1⟩ = false := by
  have : h = 2 ∨ h = 3 ∨ h = 4 ∨ h = 5 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> cases p <;> decide

/-- An evening show at 7:30 p.m. to midnight is a "ten" period. -/
example : fits .ten ⟨19, 24⟩ = true := by decide

/-- § 12-1 "Tax-exempt rate": who may claim it. -/
inductive Applicant where
  | unitedStates | texas | agencyOrSubdivision | exempt501c3 | other
  deriving DecidableEq, Repr

/-- § 12-1: the tax-exempt rate is a fee "for non-exhibit space" in Jones Hall or
the Wortham Center to the listed bodies, "provided that the
applicant must demonstrate to the sole satisfaction of the director that the
applicant has a material role in the production"; "An applicant whose role is
primarily signing the license agreement in exchange for payment ... shall not
qualify". `materialRole`: the director's judgment. -/
def taxExemptRate (a : Applicant) (materialRole primarilySigning nonExhibitSpace : Bool) : Bool :=
  nonExhibitSpace && a != .other && materialRole && !primarilySigning

example : taxExemptRate .exempt501c3 true true true = false := rfl
example : taxExemptRate .other true false true = false := rfl
/-- Exhibit space has no tax-exempt rate. -/
example : taxExemptRate .exempt501c3 true false false = false ∧
    taxExemptRate .exempt501c3 true false true = true := by decide

/-! ## §§ 12-6, 12-7: the yearly increase -/

/-- §§ 12-6, 12-7(a), (b): "increase by an amount equal to the percentage
increase in the ... CPI-U ..., provided that (I) if the CPI-U has not increased
or if ... less than one percent, then ... by one percent, and (ii) ... if the
CPI-U has increased by more than three percent, then ... by only three
percent." Basis points. -/
def increaseBp (cpiBp : Int) : Nat := (max 100 (min 300 cpiBp)).toNat

theorem increase_between_one_and_three (c : Int) : 100 ≤ increaseBp c ∧ increaseBp c ≤ 300 := by
  simp only [increaseBp]; omega

/-- The new fee in `Cents`, rounded down. **A choice:** rounding. -/
def raise (fee : Cents) (cpiBp : Int) : Cents := fee + fee * increaseBp cpiBp / 10000

/-- § 1-13(a) for comparison: unchanged unless the CPI rose. -/
def generalRaise (fee : Cents) (cpiBp : Int) : Cents :=
  if 0 < cpiBp then fee + fee * cpiBp.toNat / 10000 else fee

theorem fees_rise_in_deflation :
    raise 1000000 (-200) = 1010000 ∧ generalRaise 1000000 (-200) = 1000000 := by decide

/-- A 7% year still raises fees only 3%. -/
example : raise 1000000 700 = 1030000 := by decide

/-- Fees after a run of years. -/
def raiseYears (fee : Cents) : List Int → Cents
  | [] => fee
  | c :: cs => raiseYears (raise fee c) cs

/-- The lowest and highest fee after `n` August increases. -/
def lowest (fee : Cents) (n : Nat) : Cents := raiseYears fee (List.replicate n 0)
def highest (fee : Cents) (n : Nat) : Cents := raiseYears fee (List.replicate n 1000)

theorem raise_monotone (a b : Cents) (c : Int) (h : a ≤ b) : raise a c ≤ raise b c := by
  unfold raise
  have : a * increaseBp c / 10000 ≤ b * increaseBp c / 10000 :=
    Nat.div_le_div_right (Nat.mul_le_mul_right _ h)
  unfold Cents at *
  omega

theorem raise_ge_one_percent (fee : Cents) (c : Int) : fee + fee * 100 / 10000 ≤ raise fee c := by
  unfold raise
  have h := (increase_between_one_and_three c).1
  have : fee * 100 / 10000 ≤ fee * increaseBp c / 10000 :=
    Nat.div_le_div_right (Nat.mul_le_mul_left _ h)
  unfold Cents at *
  omega

/-- Each license is "subject to the license fees that are in effect at the time
of the execution". `cpis`: the CPI-U changes for the August 1 increases between
the schedule's base and execution. -/
def feeAtExecution (base : Cents) (cpis : List Int) : Cents := raiseYears base cpis

/-- § 12-7(b): a $10,000.00 Cullen Theater fee as scheduled for agreements
through July 31, 2009, after the seventeen August increases of 2009–2025: at
least $11,842.98 and at most $16,528.39. -/
theorem cullen_range_2025 :
    lowest 1000000 17 = 1184298 ∧ highest 1000000 17 = 1652839 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def eventPeriodGap : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 12-1: how is an event at Jones Hall or the Wortham Center \
    charged when it fits no single 'event period', for instance 3 p.m. to 9 p.m.?"
  assumed := "An event must lie within one period of a kind (`fits`); such events fit \
    none (`three_to_nine_fits_no_period`)."

def baseDate : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 12-6, 12-7: from what date do the August 1 increases run \
    for the fee-schedule amounts of Jones Hall and the Brown Theater, § 12-7(b) naming \
    July 31, 2009 only for the Cullen Theater?"
  assumed := "The base is an input (`feeAtExecution`)."

theorem eventPeriodGap_settled : Settled eventPeriodGap := sorry
theorem baseDate_settled : Settled baseDate := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch12ConventionFacilities
