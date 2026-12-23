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
29th; for a fourth anniversary that is only a year like 2100. Reading aid, not
legal advice.
-/

namespace TxLaw.Rules.HS.HeartbeatActLimitations

open TxLaw.Rules TxLaw.Authority

/-- § 171.208(d): the action is brought in time. -/
def s208d (accrued filed : Day) : Bool := filed ≤ plusYears accrued 4

/-- **The last day is the fourth anniversary.** -/
example : s208d (date 2022 8 31) (date 2026 8 31) = true ∧
    s208d (date 2022 8 31) (date 2026 9 1) = false := by decide

/-- **Once late, always late**: a later filing on the same accrual is also
barred. -/
theorem stays_barred (a f f' : Day) (h : s208d a f = false) (hf : f.n ≤ f'.n) :
    s208d a f' = false := by
  simp only [s208d, decide_eq_false_iff_not, Day.le_def] at h ⊢
  omega

def cites : List (Code × String) := [(.HS, "171.208")]

#guard citesExist cites

def node171208 : Node :=
  { key := "HS-171.208", kind := .statute
    cite := "Tex. Health & Safety Code § 171.208(d)"
    supplies := "A private Heartbeat Act action must be brought not later than the fourth anniversary of the date the cause of action accrues."
    source := "data/derived/text/HS.jsonl"
    words := "a person may bring an action under this section not later than the fourth anniversary of the date the cause of action accrues." }

end TxLaw.Rules.HS.HeartbeatActLimitations
