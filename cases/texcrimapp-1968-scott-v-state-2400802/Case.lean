import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2400802

open CR.StatementsAndSuppression

#date "the oral statement was made" (date 1966 10 19)
def made : Day := date 1966 10 19

/-- At the county jail: he says he lost property at the scene and leads the
officers to his billfold. -/
def billfold : Statement :=
  { prompt := .volunteered
    custody := { formallyArrested := true }
    assertsFactAboutOffense := true
    factFoundTrue := true }

#rules billfold made

#claim "Former art. 38.22 did not bar the statement that led to the billfold" :
  statutoryBars made billfold = []

#claim "The oral statement was admissible although made in custody" :
  admissibleOn made billfold = true

end Cases.C2400802
