import TxLaw.CourtRulesData.Check
import TxLaw.Rules.Core

/-!
# Checking a rules block's citations of court rules

A block under `TxLaw/Rules/Court/` lists the rules it reads in `courtCites`, the
way every block lists statute sections in `cites`, and checks them with
`#guard courtCitesExist courtCites`.
-/

namespace TxLaw.Rules

export TxLaw.CourtRulesData (RuleSet)

/-- Is there a rule of that set with that number? -/
def courtRuleExists (s : RuleSet) (label : String) : Bool :=
  (TxLaw.CourtRulesData.sets s).any fun r => Nat.beq r.key (keyOf label)

/-- Every rule in the list exists. -/
def courtCitesExist (cites : List (RuleSet × String)) : Bool :=
  cites.all fun c => courtRuleExists c.1 c.2

#guard courtCitesExist [(.TRCP, "329b"), (.TRAP, "26"), (.TRCP, "500.4")]
#guard !courtRuleExists .TRCP "379"

end TxLaw.Rules
