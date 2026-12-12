import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1967-gunter-v-state-1526207/case.md`, formalized. -/

namespace Cases.C1526207

#date "the confession" (date 1967 1 24)
def arrested : Day := date 1967 1 19
def confessed : Day := date 1967 1 24

/-- The magistrate, about 13 hours after the arrest. -/
def magistration : Magistration :=
  { hours := 13,
    warnings := [.accusationAndAffidavit, .rightToCounsel, .rightToSilence,
      .appointedCounselIfIndigent, .examiningTrial, .statementNotRequiredAndUsable] }

/-- The warnings before the statement, by the magistrate and the deputy. -/
def warned : Warnings :=
  { silent := true
    usedAtTrial := true
    usedInCourt := true
    lawyerPresent := true
    appointedLawyer := true
    terminate := true
    fromMagistrate := true }

/-- The written statement of 24 January, taken after he asked for the deputy. -/
def confession : Statement :=
  { medium := .written, listener := .peaceOfficer, prompt := .expressQuestion,
    custody := { formallyArrested := true },
    warnings := warned,
    understood := true, expresslyWaived := true, answeredAfterWarnings := true,
    writing := { signed := true, showsWarnings := true, showsWaiver := true },
    invocation := .lawyerClear, questionedAfterInvocation := true, accusedReinitiated := true,
    inPlaceOfDetention := true }

#rules confession confessed
#rules magistration arrested

#claim "The confession was not taken in violation of Miranda" :
  mirandaViolated confessed confession = false

#claim "The confession was admissible" :
  admissibleOn confessed confession = true

#claim "He could be heard after asking the magistrate for counsel, having begun the talk himself" :
  policeMayApproach confessed true true true false = true

end Cases.C1526207
