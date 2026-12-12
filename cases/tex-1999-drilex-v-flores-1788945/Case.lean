import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ProportionateResponsibility
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.ProportionateResponsibility

/-! The facts of `cases/tex-1999-drilex-v-flores-1788945/case.md`, formalized. -/

namespace Cases.C1788945

#date "the injury (date not in the opinion; stand-in)" (date 1993 1 1)

/-- The family as one claimant: $2,145,000 found, 10 percent responsibility,
Drilex at 60 percent, Amoco a settling person at 30 percent for $774,675. -/
def flores : CP.ProportionateResponsibility.Case :=
  { damages := 2_145_000_00, claimant := 10,
    defendants := [{ pct := 60 }],
    settling := [{ pct := 30, amount := 774_675_00 }] }

#rules flores

#claim "The family recovers $1,155,825 after the 10 percent and the whole Amoco settlement" :
  s012 flores = 1_155_825_00

#rejected "Court of appeals: $1,128,508.10 to Jorge and $69,761.91 to Maria" :
  s012 flores = 1_128_508_10 + 69_761_91

#claim "Jorge's 10 percent does not bar recovery" : s001 flores = false

end Cases.C1788945
