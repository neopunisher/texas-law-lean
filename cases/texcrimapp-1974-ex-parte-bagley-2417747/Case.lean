import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.CR.PleasAndWaivers
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1974-ex-parte-bagley-2417747/case.md`, formalized. -/

namespace Cases.C2417747

open TxLaw.Rules.CR

#date "the application was filed (stand-in day)" (date 1974 1 1)
def filed : Day := date 1974 1 1

/-- The second application: a *Miranda* claim the trial record could have
carried on the direct appeal he took. -/
def application (d : Day) : HabeasCorpus.Application :=
  { filed := d, inCustody := true,
    priors := [{ filed := date 1970 1 1 }],
    claim := { ground := .constitutional, couldHaveAppealed := true } }

#rules (application filed)

#claim "The unobjected, unappealed Miranda claim is not cognizable: writ denied" :
  HabeasCorpus.screen1107 (application filed) = .notCognizable

#claim "A complaint about evidence is waived by failing to object (art. 1.14)" :
  PleasAndWaivers.lostBySilence .objectionToEvidence = true

#date "the confession was taken" (date 1967 1 17)
def taken : Day := date 1967 1 17

/-- The second written statement, with the warnings the opinion recounts. -/
def confession : StatementsAndSuppression.Statement :=
  { medium := .written,
    custody := { formallyArrested := true },
    warnings := { silent := true, usedInCourt := true, lawyerPresent := true,
                  appointedLawyer := true },
    understood := true, answeredAfterWarnings := true }

#rules confession taken

#claim "The warnings given met Miranda" :
  StatementsAndSuppression.mirandaViolated taken confession = false

end Cases.C2417747
