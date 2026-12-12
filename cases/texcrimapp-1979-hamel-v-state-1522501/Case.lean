import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1979-hamel-v-state-1522501/case.md`. -/

namespace Cases.C1522501

#date "the statement was made" (date 1975 11 28)
def made : Day := date 1975 11 28

/-- The oral statement naming where the heroin was, later found there. -/
def statement : Statement :=
  { prompt := .confrontation,
    custody := { formallyArrested := true },
    warnings := { fromMagistrate := true },
    answeredAfterWarnings := true,
    assertsFactAboutOffense := true,
    factFoundTrue := true }

#rules made statement

#claim "The oral statement was admissible" : admissibleOn made statement = true

#claim "The statement did not violate Miranda" : mirandaViolated made statement = false

end Cases.C1522501
