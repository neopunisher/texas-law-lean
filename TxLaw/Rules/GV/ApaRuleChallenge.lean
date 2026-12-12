import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Government Code § 2001.038(a)–(c): a declaratory judgment on an agency rule

What must be alleged, where, and against whom. The allegation is what the
statute asks for; whether the plaintiff also has standing is the general
doctrine (`TxLaw.Precedent.Standing`). Reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.ApaRuleChallenge

open TxLaw.Rules TxLaw.Authority

structure Action where
  /-- § 2001.038(a): alleged that the rule or its threatened application
  "interferes with or impairs" a legal right or privilege of the plaintiff. -/
  allegesInterference : Bool := false
  /-- § 2001.038(a): or "threatens to interfere with or impair" one. -/
  allegesThreat : Bool := false
  /-- § 2001.038(b): brought in a Travis County district court. -/
  inTravisCounty : Bool
  /-- § 2001.038(c): the agency is a party. -/
  agencyIsParty : Bool
  deriving DecidableEq, Repr

/-- § 2001.038(a): the allegation that opens the action. -/
def s038a (a : Action) : Bool := a.allegesInterference || a.allegesThreat

/-- § 2001.038(a)–(c) together. -/
def properlyPleaded (a : Action) : Bool := s038a a && a.inTravisCounty && a.agencyIsParty

/-- **A threatened impairment is enough to allege.** -/
theorem threat_suffices (a : Action) (h : a.allegesThreat = true) : s038a a = true := by
  simp [s038a, h]

def cites : List (Code × String) := [(.GV, "2001.038")]

#guard citesExist cites

def node2001038 : Node :=
  { key := "GV-2001.038", kind := .statute
    cite := "Tex. Gov't Code § 2001.038(a)"
    supplies := "A rule may be challenged by declaratory judgment on an allegation that it or its threatened application interferes with or impairs, or threatens to, a legal right or privilege of the plaintiff."
    source := "data/derived/text/GV.jsonl"
    words := "if it is alleged that the rule or its threatened application interferes with or impairs, or threatens to interfere with or impair, a legal right or privilege of the plaintiff." }

end TxLaw.Rules.GV.ApaRuleChallenge
