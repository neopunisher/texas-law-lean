import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Civil Practice and Remedies Code §§ 37.009 and 30.022: two fee statutes

§ 37.009 (declaratory judgments) lets a court award fees as "equitable and
just", to either side. § 30.022 gives fees only to a "prevailing party" in a
suit to stop enforcement of an abortion law, defines who that is, and allows a
separate action for them.

Not modelled: liability of the litigant's lawyer under § 30.022(a); (d); any
challenge to § 30.022's validity. Reading aid, not legal advice.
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
  /-- § 30.022(a): to prevent enforcement of a law that regulates or restricts
  abortion, or limits funding for those who perform or promote it. -/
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
28 February. -/
def s022c_timely (final filed : Day) : Bool := filed ≤ plusYears final 3

/-- **Before a dismissal or judgment there is no prevailing party.** -/
theorem pending_no_prevailing (c : Claim) : s022b c .pending = false := by
  simp [s022b]

/-- **The reason for a dismissal does not matter** under the text of
§ 30.022(b)(1). -/
theorem dismissal_prevails (c : Claim) (h : s022a c = true) : s022b c .dismissed = true := by
  simp [s022b, h]

def cites : List (Code × String) := [(.CP, "30.022"), (.CP, "37.009")]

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

end TxLaw.Rules.CP.DeclaratoryAndAbortionSuitFees
