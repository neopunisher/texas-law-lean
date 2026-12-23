import TxLaw.Rules.Core

/-!
# Family Code §§ 6.301–6.304: who may maintain a divorce suit in Texas

From the official text, current through 2025 (§§ 6.303 and 6.304 last amended by
Acts 2011, 82nd Leg., R.S., ch. 436).

**What turns on the words.** § 6.301 asks one spouse, "either the petitioner or
the respondent", for both six months in the state and 90 days in the county.
§ 6.302 lets a nonresident sue where the domiciliary spouse "resides at the time
the petition is filed", with no 90 days (`nonresident_needs_no_90_days`).

**Modelled.** §§ 6.301, 6.302 and 6.304. § 6.303's time away on public service
counts as residence, so the days given here already include it.

**Not modelled.** Which acts make a domicile or a residence (findings);
jurisdiction over a nonresident respondent (§ 6.305); annulment (§ 6.306). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.DivorceResidency

structure Spouse where
  /-- The day from which the spouse has been "a domiciliary of this state";
  `none` if domiciled elsewhere. -/
  domiciledSince : Option Day := none
  /-- The day from which the spouse has resided in the county where the suit is
  filed; `none` if not residing there. -/
  countySince : Option Day := none
  /-- "not previously a resident of this state", "serving in the armed forces" or
  accompanying a spouse who is: the day from which stationed at military
  installations in Texas. § 6.304 -/
  stationedInStateSince : Option Day := none
  /-- Stationed at an installation in the filing county since this day. § 6.304 -/
  stationedInCountySince : Option Day := none
  deriving DecidableEq, Repr

/-- "for the preceding six-month period", counted in calendar months (Gov't Code
§ 311.014(c)). -/
def sixMonths (since filed : Day) : Bool := decide (plusMonths since 6 ≤ filed)

/-- "for the preceding 90-day period". -/
def ninetyDays (since filed : Day) : Bool := decide (since.plus 90 ≤ filed)

/-- § 6.304: considered "a Texas domiciliary and a resident of that county". -/
def deemed (s : Spouse) (filed : Day) : Bool :=
  s.stationedInStateSince.any (sixMonths · filed) &&
    s.stationedInCountySince.any (ninetyDays · filed)

/-- § 6.301(1)–(2), both of one spouse. -/
def qualifies301 (s : Spouse) (filed : Day) : Bool :=
  (s.domiciledSince.any (sixMonths · filed) && s.countySince.any (ninetyDays · filed)) ||
    deemed s filed

/-- § 6.302: the other spouse "has been a domiciliary of this state for at least
the last six months", the petitioner is domiciled elsewhere, and the county is
where the domiciliary spouse resides at filing. **A choice:** this stands on its
own, so § 6.301(2)'s 90 days in the county is not also asked; see
`CaseLaw.nonresidentNinetyDays`. -/
def qualifies302 (petitioner respondent : Spouse) (filed : Day) : Bool :=
  petitioner.domiciledSince.isNone && !deemed petitioner filed &&
    respondent.domiciledSince.any (sixMonths · filed) && respondent.countySince.isSome

/-- May the suit be maintained in this county? -/
def maintainable (petitioner respondent : Spouse) (filed : Day) : Bool :=
  qualifies301 petitioner filed || qualifies301 respondent filed ||
    qualifies302 petitioner respondent filed

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "6.301"), (.FA, "6.302"), (.FA, "6.303"), (.FA, "6.304"), (.GV, "311.014")]

#guard citesExist cites

/-- **One spouse's state residence and the other's county residence do not
add up.** -/
theorem halves_do_not_combine :
    maintainable { domiciledSince := some (date 2020 1 1) }
      { countySince := some (date 2020 1 1) } (date 2026 6 1) = false := by decide

/-- **A nonresident may sue the day after the other spouse moves counties.** -/
theorem nonresident_needs_no_90_days :
    maintainable {} {
      domiciledSince := some (date 2020 1 1),
      countySince := some (date 2026 5 31) } (date 2026 6 1) = true ∧
    qualifies301 {
      domiciledSince := some (date 2020 1 1),
      countySince := some (date 2026 5 31) } (date 2026 6 1) = false := by decide

/-- Six months from 1 December is 1 June; 90 days in the county by then. -/
example : maintainable {
    domiciledSince := some (date 2025 12 1), countySince := some (date 2026 3 1) }
    {} (date 2026 6 1) = true := by decide
example : maintainable {
    domiciledSince := some (date 2025 12 2), countySince := some (date 2026 3 1) }
    {} (date 2026 6 1) = false := by decide
/-- Stationed in Texas since October 2025, never a resident before. -/
example : maintainable {
    stationedInStateSince := some (date 2025 10 1),
    stationedInCountySince := some (date 2025 10 1) } {} (date 2026 6 1) = true := by decide

namespace CaseLaw

/-- `qualifies302`. -/
def nonresidentNinetyDays : OpenQuestion where
  sections := [(.FA, "6.301"), (.FA, "6.302")]
  question := "§ 6.301 says a divorce suit 'may not be maintained' unless a spouse has six \
    months in the state and 90 days in the county. § 6.302 lets a nonresident spouse file \
    where the domiciliary spouse 'resides at the time the petition is filed'. Must that \
    spouse also have resided there for 90 days?"
  assumed := "No: § 6.302 stands on its own (`qualifies302`). The case law has not been \
    searched for this block."

theorem nonresidentNinetyDays_settled : Settled nonresidentNinetyDays := sorry

end CaseLaw

end TxLaw.Rules.FA.DivorceResidency
