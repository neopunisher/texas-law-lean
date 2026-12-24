import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Civil Practice and Remedies Code §§ 37.009 and 30.022: two fee statutes

§ 37.009 (declaratory judgments) lets a court award fees as "equitable and
just", to either side. § 30.022 gives fees only to a "prevailing party" in a
suit to stop enforcement of an abortion law, defines who that is, and allows a
separate action for them.

Not modelled: liability of the litigant's lawyer under § 30.022(a); (d); any
challenge to § 30.022's validity; the part of § 16.072 that carries a
limitations period to "the next day that the county offices are open for
business" when the offices are closed on a day that is not a weekend or
holiday. Reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.DeclaratoryAndAbortionSuitFees

open TxLaw.Rules TxLaw.Authority

/-- What kind of fee statute a claim is under, which decides whether it can
keep a moot case alive (`TxLaw.Precedent.Mootness`). -/
inductive Basis where
  /-- Fees as equity and justice require, whoever wins (§ 37.009). -/
  | equitableEitherSide
  /-- Fees to a prevailing party only (§§ 27.009(a), 30.022). -/
  | prevailingPartyOnly
  deriving DecidableEq, Repr

def s37_009 : Basis := .equitableEitherSide
def s30_022basis : Basis := .prevailingPartyOnly

/-- A claim or cause of action brought against a party. -/
structure Claim where
  /-- § 30.022(a): seeks declaratory or injunctive relief. -/
  seeksDeclaratoryOrInjunctive : Bool
  /-- § 30.022(a): to prevent enforcement of a law "that regulates or restricts
  abortion or that limits taxpayer funding for individuals or entities that
  perform or promote abortions". -/
  againstAbortionLawEnforcement : Bool
  deriving DecidableEq, Repr

/-- How the claim stands. -/
inductive Outcome where
  | pending
  /-- Dismissed, "regardless of the reason for the dismissal". -/
  | dismissed
  | judgmentForDefendant
  | judgmentForClaimant
  deriving DecidableEq, Repr

/-- § 30.022(a): the kind of claim. -/
def s022a (c : Claim) : Bool := c.seeksDeclaratoryOrInjunctive && c.againstAbortionLawEnforcement

/-- § 30.022(b): the party the claim was brought against is a prevailing party. -/
def s022b (c : Claim) (o : Outcome) : Bool :=
  s022a c && (o == .dismissed || o == .judgmentForDefendant)

/-- § 30.022(c): a separate action is brought not later than the third
anniversary of the day the dismissal or judgment became final, or the time to
appeal expired. **A choice:** the anniversary is Core's `plusYears`, 12 months a
year (Gov't Code § 311.005(12)) ending as § 311.014(c) ends a count of months,
which § 1.002 of this code applies. So the anniversary of 29 February is
28 February (`CaseLaw.leapDayAnniversary`). An anniversary on "a Saturday, Sunday, or legal holiday" extends
the period to the next day that is none of those (§ 311.014(b); § 16.072 of
this code likewise for a limitations period). `holiday` marks the legal
holidays; without it only weekends move the day. -/
def s022c_timely (final filed : Day) (holiday : Holidays := noHolidays) : Bool :=
  filed ≤ (plusYears final 3).rollPast fun d => isWeekend d || holiday d

/-- The third anniversary of 26 December 2023 is Saturday 26 December 2026, so
Monday the 28th is in time and Tuesday the 29th is not; with the 28th a
holiday, the 29th is. -/
example : s022c_timely (date 2023 12 26) (date 2026 12 28) = true ∧
    s022c_timely (date 2023 12 26) (date 2026 12 29) = false ∧
    s022c_timely (date 2023 12 26) (date 2026 12 29) (· == date 2026 12 28) = true := by
  decide

/-- An anniversary on a weekday (Friday 11 December 2026) is the last day. -/
example : s022c_timely (date 2023 12 11) (date 2026 12 11) = true ∧
    s022c_timely (date 2023 12 11) (date 2026 12 12) = false := by decide

/-- **Before a dismissal or judgment there is no prevailing party.** -/
theorem pending_no_prevailing (c : Claim) : s022b c .pending = false := by
  simp [s022b]

/-- **The reason for a dismissal does not matter** under the text of
§ 30.022(b)(1). -/
theorem dismissal_prevails (c : Claim) (h : s022a c = true) : s022b c .dismissed = true := by
  simp [s022b, h]

def cites : List (Code × String) :=
  [(.CP, "30.022"), (.CP, "37.009"), (.CP, "1.002"), (.CP, "16.072"), (.GV, "311.005"),
   (.GV, "311.014")]

#guard citesExist cites

def node37009 : Node :=
  { key := "CP-37.009", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 37.009"
    supplies := "In a declaratory judgment proceeding the court may award fees as are equitable and just."
    source := "data/derived/text/CP.jsonl"
    words := "the court may award costs and reasonable and necessary attorney's fees as are equitable and just." }

def node30022 : Node :=
  { key := "CP-30.022", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 30.022(a)-(c)"
    supplies := "One who seeks to enjoin or declare against enforcement of an abortion law owes the prevailing party's fees; dismissal for any reason makes the defendant prevail, and a separate action lies for three years."
    source := "data/derived/text/CP.jsonl"
    words := "regardless of the reason for the dismissal" }

/-! ### Questions for case law -/

namespace CaseLaw

/-- `s022c_timely`. -/
def leapDayAnniversary : OpenQuestion where
  sections := [(.CP, "30.022"), (.CP, "1.002"), (.GV, "311.005"), (.GV, "311.014")]
  question := "Under § 30.022(c), when the dismissal or judgment became final, or the time to \
    appeal expired, on 29 February, is the third anniversary 28 February or 1 March of the third \
    year after?"
  assumed := "28 February, as § 311.014(c) ends a count of months, before § 311.014(b) is \
    applied (`s022c_timely`)."

theorem leapDayAnniversary_settled : Settled leapDayAnniversary := sorry

end CaseLaw

end TxLaw.Rules.CP.DeclaratoryAndAbortionSuitFees
