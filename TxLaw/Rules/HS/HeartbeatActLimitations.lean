import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Health and Safety Code § 171.208(d): when a Heartbeat Act suit must be brought

"Not later than the fourth anniversary of the date the cause of action
accrues", notwithstanding Chapter 16 or any other law. The rest of § 171.208
is in `TxLaw.Rules.HS.Abortion`.

When a cause of action accrues is the caller's date. An accrual on 29 February
gets 1 March as its anniversary (the calendar's own carry). Reading aid, not
legal advice.
-/

namespace TxLaw.Rules.HS.HeartbeatActLimitations

open TxLaw.Rules TxLaw.Authority

/-- The `n`th anniversary of a day. -/
def anniversary (d : Day) (n : Nat) : Day :=
  let (y, m, dd) := d.ymd
  date (y + n) m dd

/-- § 171.208(d): the action is brought in time. -/
def s208d (accrued filed : Day) : Bool := filed.n ≤ (anniversary accrued 4).n

/-- **The last day is the fourth anniversary.** -/
example : s208d (date 2022 8 31) (date 2026 8 31) = true ∧
    s208d (date 2022 8 31) (date 2026 9 1) = false := by decide

/-- **Once late, always late**: a later filing on the same accrual is also
barred. -/
theorem stays_barred (a f f' : Day) (h : s208d a f = false) (hf : f.n ≤ f'.n) :
    s208d a f' = false := by
  simp only [s208d, decide_eq_false_iff_not] at h ⊢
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
