import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.CR.NewScienceAndCompetency
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2013-staley-v-state-2947720/case.md`, formalized. -/

namespace Cases.C2947720

#date "the State filed the second art. 46.05 motion" (date 2012 3 1)
def motion2012 : Day := date 2012 3 1
def executionDate : Day := date 2012 5 16

def motion2006 : Day := date 2006 1 15

/-- The experts' account at the 2006 hearing, without forced medication. -/
def unmedicated (d : Day) : CR.NewScienceAndCompetency.Prisoner :=
  { motionFiled := d, executionDate := date 2006 2 15,
    understandsToBeExecuted := true, awareOfStatedReason := true,
    rationalUnderstanding := false }

#rules (unmedicated motion2006)

#claim "The Court of Criminal Appeals may review the 2012 finding of competency" :
  CR.NewScienceAndCompetency.l motion2012 executionDate true .foundNotIncompetent = true

#rejected "The former statute governs, so the finding of competency is not reviewable (State)" :
  CR.NewScienceAndCompetency.l motion2012 executionDate true .foundNotIncompetent = false

#claim "Without the forced medication he is incompetent and may not be executed" :
  CR.NewScienceAndCompetency.mayBeExecuted (unmedicated motion2006) = false

#date "the habeas application was filed" (date 2012 6 1)
def filed : Day := date 2012 6 1

/-- The competency claims in the subsequent art. 11.071 application. -/
def writ (d : Day) : CR.HabeasCorpus.Application :=
  { judgment := { disposition := .death }, filed := d,
    priors := [{ filed := date 1997 1 1 }, { filed := date 2004 1 1 }],
    claim :=
      { attacks := .sentenceAdministration, ground := .constitutional, newEvidence := true,
        factAscertainable := some (date 2012 4 1), pleadsViolation := true } }

#rules (writ filed)

#disputed "The competency claims are not cognizable on habeas corpus"
  "Art. 11.071 does not mention competency; sending it to art. 46.05 alone is case law (Green v. State) the block does not model." :
  CR.HabeasCorpus.screen11071 (writ filed) = .notCognizable

end Cases.C2947720
