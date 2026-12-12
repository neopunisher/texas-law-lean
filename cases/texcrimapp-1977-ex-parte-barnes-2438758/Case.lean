import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-ex-parte-barnes-2438758/case.md`, formalized. -/

namespace Cases.C2438758

#date "the offense was committed (stand-in day)" (date 1976 6 1)
def committed : Day := date 1976 6 1

/-- Attempting to obtain a controlled substance by fraud: the offense intended
is defined in art. 4476-15, outside the Penal Code. -/
def charged : PE.CulpabilityAndParties.Attempt :=
  { intended := .third, mind := { consciousObjective := true }, step := .other true,
    outsidePenalCode := true }

#rules charged committed

#claim "§ 15.01 does not reach the offense: the indictment charges no attempt" :
  PE.CulpabilityAndParties.attemptGradeOn committed charged = none

#date "the habeas application was filed (stand-in day)" (date 1977 1 1)
def filed : Day := date 1977 1 1

/-- Guilty plea, imposition of sentence suspended, probation. -/
def application (d : Day) : CR.HabeasCorpus.Application :=
  { judgment := { disposition := .communitySupervision }, filed := d,
    inCustody := false, claim := { ground := .jurisdiction } }

#rules (application filed)

#disputed "Relief granted to a probationer on an art. 11.07 application"
  "Art. 11.07 reaches only a final felony conviction; a conviction with imposition of sentence suspended and probation was not final. The court did not address it." :
  (CR.HabeasCorpus.screen1107 (application filed)).dismisses = false

end Cases.C2438758
