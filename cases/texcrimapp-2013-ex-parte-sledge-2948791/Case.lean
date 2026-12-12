import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `cases/texcrimapp-2013-ex-parte-sledge-2948791/case.md`, formalized. -/

namespace Cases.C2948791

#date "the subsequent application was filed (stand-in)" (date 2012 7 1)

/-- The initial application: insufficient evidence, denied without written order. -/
def initialWrit : Prior :=
  { filed := date 2012 1 1, sameConviction := true, attacks := .judgment, result := .merits }

/-- The trial court lacked jurisdiction to adjudicate: the capias was late. -/
def lateCapias : Claim :=
  { attacks := .judgment, ground := .jurisdiction, couldHaveAppealed := false,
    rejectedOnAppeal := false, newEvidence := false, presentedBefore := false,
    legalBasis := none, factAscertainable := some (date 2012 1 1),
    pleadsViolation := false, pleadsInnocence := false,
    pleadsInnocenceOfDegree := false, pleadsSpecialIssue := false }

def second : Application :=
  { judgment := { felony := true, disposition := .sentence, appealOpen := false },
    filed := date 2012 7 1, inCustody := true, collateralConsequence := false,
    priors := [initialWrit], claim := lateCapias }

/-- The same claim raised the first time. -/
def asOriginal : Application := { second with priors := [] }

#rules second

#claim "The subsequent application is barred as an abuse of the writ" :
  screen1107 second = .barred

#rejected "Dissent: lack of jurisdiction lets the merits be reached in a subsequent application" :
  screen1107 second = .merits

#claim "Raised in a first application, the jurisdiction claim would be considered on the merits" :
  screen1107 asOriginal = .merits

end Cases.C2948791
