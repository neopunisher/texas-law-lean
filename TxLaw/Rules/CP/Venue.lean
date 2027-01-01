import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code ch. 15: venue

§§ 15.002, 15.003 and 15.064, from the official text, current through 2025
(15.003(c) amended 2025).

**Modelled.** The general rule, convenience transfer, multiple plaintiffs and
their interlocutory appeal, and review of venue on appeal.

**Not modelled.** The mandatory and permissive exceptions of Subchapters B and
C, which displace § 15.002 where they apply; where events "substantially"
occurred and what is a "principal office" (findings). A reading aid, not legal
advice.
-/

namespace TxLaw.Rules.CP.Venue

/-- A Texas county, by name. -/
abbrev County := String

structure Suit where
  /-- (a)(1): counties where all or a substantial part of the events occurred. -/
  eventCounties : List County := []
  /-- The defendant is a natural person. -/
  naturalPerson : Bool := true
  /-- (a)(2): a natural person's county of residence at accrual, if in Texas. -/
  residenceAtAccrual : Option County := none
  /-- (a)(3): the principal office in this state of a defendant that is not a natural person. -/
  principalOffice : Option County := none
  /-- (a)(4): the plaintiff's county of residence at accrual, if in Texas. -/
  plaintiffResidence : Option County := none
  deriving Repr

/-- (a)(2) or (a)(3), whichever fits the defendant. -/
def defendantCounty (s : Suit) : Option County :=
  if s.naturalPerson then s.residenceAtAccrual else s.principalOffice

/-- § 15.002(a): the counties of proper venue under the general rule. -/
def properCounties (s : Suit) : List County :=
  let first := s.eventCounties ++ (defendantCounty s).toList
  if first.isEmpty then s.plaintiffResidence.toList else first

structure Convenience where
  /-- Filed and served with or before the answer, by a defendant. -/
  timelyMotion : Bool
  hardshipInjustice : Bool
  balanceFavorsOther : Bool
  noInjusticeToOthers : Bool
  deriving DecidableEq, Repr

/-- (b): the court "may transfer" between two counties of proper venue. -/
def mayTransfer (s : Suit) («from» to_ : County) (c : Convenience) : Bool :=
  (properCounties s).contains «from» && (properCounties s).contains to_ && c.timelyMotion &&
    c.hardshipInjustice && c.balanceFavorsOther && c.noInjusticeToOthers

/-! ## § 15.003: each plaintiff -/

structure Joinder where
  /-- The plaintiff independently establishes proper venue. -/
  independentVenue : Bool
  /-- (a)(1)–(4). -/
  joinderProper : Bool := false
  noUnfairPrejudice : Bool := false
  essentialNeed : Bool := false
  fairAndConvenient : Bool := false
  deriving DecidableEq, Repr

/-- (a): may this plaintiff's part stay in the county of suit? -/
def mayStay (j : Joinder) : Bool :=
  j.independentVenue ||
    (j.joinderProper && j.noUnfairPrejudice && j.essentialNeed && j.fairAndConvenient)

inductive Ruled where
  /-- A § 15.003(a) determination, (b)(1) or (2). -/
  | joinder15003
  /-- Any other venue hearing, § 15.064(a). -/
  | ordinary
  /-- A convenience transfer, § 15.002(b)–(c). -/
  | convenience
  deriving DecidableEq, Repr

/-- § 15.003(b), § 15.064(a) and § 15.002(c). -/
def interlocutoryAppeal (r : Ruled) : Bool := r == .joinder15003

/-- § 15.003(c)(2): judgment due by the 120th day after the appeal is perfected. -/
def appealJudgmentDue (perfected : Day) : Day := perfected.plus 120

/-- § 15.064(b) and § 15.002(c): on appeal from the merits, is it reversible
error? Improper venue always is; a convenience ruling never is. -/
def reversible (r : Ruled) (venueImproper : Bool) : Bool :=
  r != .convenience && venueImproper

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CP, "15.002"), (.CP, "15.003"), (.CP, "15.064")]

#guard citesExist cites

/-- **The plaintiff's county counts only when nothing else does.** -/
theorem plaintiff_last (s : Suit) (c : County) (h : s.eventCounties = c :: []) (p : County) :
    properCounties { s with plaintiffResidence := some p } = properCounties s := by
  simp [properCounties, defendantCounty, h]

/-- **The general rule can name no county**: events outside Texas, and neither
side resident here. The text gives no fallback. -/
theorem no_county : properCounties {} = [] := by decide

/-- **A plaintiff with independent venue needs none of the four items.** -/
theorem independent_enough (j : Joinder) (h : j.independentVenue = true) : mayStay j = true := by
  simp [mayStay, h]

/-- **All four items are needed otherwise.** -/
theorem essential_need_needed (j : Joinder) (h₁ : j.independentVenue = false)
    (h₂ : j.essentialNeed = false) : mayStay j = false := by simp [mayStay, h₁, h₂]

example : properCounties { eventCounties := ["Travis"], residenceAtAccrual := some "Harris" }
    = ["Travis", "Harris"] := by decide
def companySuit : Suit :=
  { naturalPerson := false, residenceAtAccrual := some "Harris", plaintiffResidence := some "Bexar" }

example : properCounties companySuit = ["Bexar"] := by decide
example : interlocutoryAppeal .ordinary = false := by decide
example : reversible .convenience true = false := by decide

namespace CaseLaw

/-- `no_county`. -/
def noTexasContact : OpenQuestion where
  sections := [(.CP, "15.002")]
  question := "§ 15.002(a)(4) sends a suit to the county where the plaintiff resided when \
    (1)-(3) do not apply. Where is venue when the plaintiff did not reside in Texas either?"
  assumed := "§ 15.002 names no county (`no_county`)."

theorem noTexasContact_settled : Settled noTexasContact := sorry

end CaseLaw

end TxLaw.Rules.CP.Venue
