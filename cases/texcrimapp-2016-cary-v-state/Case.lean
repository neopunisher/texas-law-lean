import TxLaw.Cases.Harness
import TxLaw.Rules.EL.JudicialContributionLimits
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2016-cary-v-state/case.md`, formalized. -/

namespace Cases.CaryVState

#date "the contributions were made (Jan.–Mar. 2008)" (date 2008 1 4)

/-- The 2008 race for the 380th District Court of Collin County. The judicial
district is Collin County; its population (491,675 in the 2000 census,
782,341 in 2010) is between 250,000 and one million on either count. -/
def race : EL.JudicialContributionLimits.Race :=
  { office := .district, population := 491_675 }

#rules race

#claim "The maximum contribution by an individual in a judicial campaign in Collin County was $2,500" :
  EL.JudicialContributionLimits.S155.limit race = 2_500_00

end Cases.CaryVState
