import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CommunitySupervisionPeriods
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2009-ivey-v-state-1767234/case.md`, formalized. -/

namespace Cases.C1767234

open TxLaw.Rules.CR.CommunitySupervisionPeriods

#date "the information was filed (offense date not stated)" (date 2005 5 1)

/-- Misdemeanor DWI under § 49.04(a), (b). -/
def dwi : Offense := { grade := .classB }

/-- 35 days in county jail and a $2,000 fine, as the jury assessed. -/
def assessed : Sentence := .other

#rules dwi assessed

#claim "The judge could place Ivey on community supervision: the assessed sentence leaves him eligible" :
  eligible assessed = true

#claim "The two-year period set by the judge is within the misdemeanor maximum" :
  24 ≤ maxRegular dwi

end Cases.C1767234
