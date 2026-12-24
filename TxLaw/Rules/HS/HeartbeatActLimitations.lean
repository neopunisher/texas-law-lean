import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Health and Safety Code § 171.208(d): when a Heartbeat Act suit must be brought

"Not later than the fourth anniversary of the date the cause of action
accrues", notwithstanding Chapter 16 or any other law. The rest of § 171.208
is in `TxLaw.Rules.HS.Abortion`.

When a cause of action accrues is the caller's date. **A choice:** the anniversary
is Core's `plusYears`, 12 months a year (Gov't Code § 311.005(12)) ending as
§ 311.014(c) ends a count of months, which § 1.002 of this code applies. So an
accrual on 29 February has its anniversary on 28 February in a year without a
29th; for a fourth anniversary that is only a year like 2100.

**A choice:** an anniversary that is a Saturday, Sunday or legal holiday is
carried to the next day that is none of those (Gov't Code § 311.014(b), applied
by § 1.002). Civil Practice and Remedies Code § 16.072 says much the same of
limitations, but it is in chapter 16, notwithstanding which § 171.208(d) applies,
so it is not relied on. Whether those opening words also shut out § 311.014(b) is
`CaseLaw.anniversaryOnAWeekend`. Legal holidays are supplied by the caller; with
none given only weekends extend the period. Reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.HeartbeatActLimitations

open TxLaw.Rules TxLaw.Authority

/-- § 171.208(d): the action is brought in time, "not later than the fourth
anniversary". Gov't Code § 311.014(b): "If the last day of any period is a
Saturday, Sunday, or legal holiday, the period is extended to include the next
day that is not a Saturday, Sunday, or legal holiday." `holiday` marks the legal
holidays. -/
def s208d (accrued filed : Day) (holiday : Holidays := noHolidays) : Bool :=
  filed ≤ (plusYears accrued 4).rollPast fun d => isWeekend d || holiday d

/-- **The last day is the fourth anniversary**, here a Monday. -/
example : s208d (date 2022 8 31) (date 2026 8 31) = true ∧
    s208d (date 2022 8 31) (date 2026 9 1) = false := by decide

/-- 3 January 2026 is a Saturday, so suit on Monday the 5th is in time. -/
example : s208d (date 2022 1 3) (date 2026 1 5) = true ∧
    s208d (date 2022 1 3) (date 2026 1 6) = false := by decide

/-- 1 January 2027 is a Friday and a holiday: suit on Monday the 4th is in time
once the holiday is supplied. -/
example : s208d (date 2023 1 1) (date 2027 1 4) = false ∧
    s208d (date 2023 1 1) (date 2027 1 4) (· == date 2027 1 1) = true := by decide

/-- **Once late, always late**: a later filing on the same accrual is also
barred. -/
theorem stays_barred (a f f' : Day) (holiday : Holidays) (h : s208d a f holiday = false)
    (hf : f.n ≤ f'.n) : s208d a f' holiday = false := by
  simp only [s208d, decide_eq_false_iff_not, Day.le_def] at h ⊢
  omega

def cites : List (Code × String) := [(.HS, "171.208"), (.HS, "1.002"), (.GV, "311.014")]

#guard citesExist cites

def node171208 : Node :=
  { key := "HS-171.208", kind := .statute
    cite := "Tex. Health & Safety Code § 171.208(d)"
    supplies := "A private Heartbeat Act action must be brought not later than the fourth anniversary of the date the cause of action accrues."
    source := "data/derived/text/HS.jsonl"
    words := "a person may bring an action under this section not later than the fourth anniversary of the date the cause of action accrues." }

namespace CaseLaw

/-- `s208d`. -/
def anniversaryOnAWeekend : OpenQuestion where
  sections := [(.HS, "171.208"), (.HS, "1.002"), (.GV, "311.014")]
  question := "§ 171.208(d) allows suit 'not later than the fourth anniversary' of accrual, \
    'Notwithstanding Chapter 16, Civil Practice and Remedies Code, or any other law'. If that \
    day is a Saturday, Sunday, or legal holiday, does Gov't Code § 311.014(b) carry it to the \
    next day that is not, or do the opening words shut the extension out?"
  assumed := "It is carried forward (`s208d`): HSC § 1.002 applies chapter 311 to each \
    provision of the code except as the code expressly provides otherwise, and (d) does not \
    name it."

theorem anniversaryOnAWeekend_settled : Settled anniversaryOnAWeekend := sorry

end CaseLaw

end TxLaw.Rules.HS.HeartbeatActLimitations
