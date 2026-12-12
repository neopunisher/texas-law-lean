import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2020-arellano-4751951/case.md`, formalized. -/

namespace Cases.C4751951

#date "the blood was drawn (day not given; stand-in)" (date 2017 1 1)
def obtained : Day := date 2017 1 1

/-- A warrant on a sworn affidavit whose only defect is the magistrate's
illegible signature. -/
def warrant : CR.StatementsAndSuppression.Warrant := { formalDefect := true }

def bloodDraw : CR.StatementsAndSuppression.Evidence :=
  { act := .bloodDraw, warrant := some warrant }

#rules bloodDraw obtained

#claim "An illegible magistrate's signature does not by itself defeat the art. 38.23(b) good-faith exception" :
  CR.StatementsAndSuppression.s3823b bloodDraw = true

#rejected "Court of appeals: good-faith reliance is automatically precluded by the illegible signature" :
  CR.StatementsAndSuppression.s3823b bloodDraw = false

end Cases.C4751951
