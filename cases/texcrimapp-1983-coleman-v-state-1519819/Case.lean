import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! Coleman v. State (Tex. Crim. App. March 16, 1983). See case.md. -/

namespace Cases.C1519819

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the statement was made" (date 1975 11 6)
def made : Day := date 1975 11 6

/-- The written confession to the burglary: arrested 5 November 1975; warned by a
magistrate at 12:25 a.m. and asked for counsel, which was not provided; then
questioned alone by the sheriff for hours, warned again, and signed. The sheriff
agreed, at appellant's proposal, not to file the other burglaries. -/
def confession : Statement :=
  { medium := .written, listener := .peaceOfficer, prompt := .expressQuestion,
    custody := { formallyArrested := true, atPoliceStation := true },
    warnings := { fromMagistrate := true }, understood := true,
    answeredAfterWarnings := true, writing := { signed := true },
    invocation := .lawyerClear, questionedAfterInvocation := true,
    accusedReinitiated := false, freshWarningsAfterBreak := false,
    promise := .specificLeniency, promiseByAuthority := true }

/-- The same without the sheriff's agreement: the ground the court decided
(Edwards v. Arizona) on its own. -/
def noAgreement : Statement := { confession with promise := Promise.none }

/-- The same with no request for counsel and no agreement. -/
def noRequest : Statement := { noAgreement with invocation := Invocation.none }

#rules confession made
#rules noAgreement made
#rules noRequest made

#claim "Questioning after the request for counsel violated the invocation" :
  invocationViolated confession = true

#claim "The confession should not have been admitted (on the request for counsel alone)" :
  admissibleOn made noAgreement = false

#claim "The ground of exclusion is the invocation of counsel" :
  barsOn made noAgreement = [Bar.invocation]

#claim "Without the request for counsel this record shows no other bar" :
  admissibleOn made noRequest = true

#rejected "Trial court: the confession is admissible" :
  admissibleOn made confession = true

end Cases.C1519819
