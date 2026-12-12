import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1730938

open CR.StatementsAndSuppression

#date "the confessions were made" (date 1971 8 6)
def made : Day := date 1971 8 6

def warned : Warnings :=
  { fromMagistrate := true, silent := true, usedAtTrial := true, lawyerPresent := true,
    appointedLawyer := true }

/-- The oral admission to the polygraph operator, and the directions to the bayou. -/
def oral : Statement :=
  { listener := .policeAgent
    custody := { formallyArrested := true, atPoliceStation := true }
    warnings := warned
    answeredAfterWarnings := true
    assertsFactAboutOffense := true
    factFoundTrue := true }

/-- The typed statement signed after 1 a.m. -/
def written : Statement :=
  { medium := .written
    custody := { formallyArrested := true, atPoliceStation := true }
    warnings := warned
    expresslyWaived := true }

/-- The confession as the product of an arrest on an affidavit that showed no
cause (the premise the court assumed). -/
def afterBadArrest : Evidence :=
  { act := .arrest, warrant := some { statesFacts := false } }

#rules oral made
#rules written made
#rules afterBadArrest made

#claim "The oral confession that led to the body was admissible" :
  admissibleOn made oral = true

#claim "The written confession was admissible" : admissibleOn made written = true

#disputed "A voluntary confession was not inadmissible although the arrest may have been invalid"
  "Art. 38.23(a) bars evidence obtained in violation of law; voluntariness alone does not purge an illegal arrest (Brown v. Illinois, 1975)." :
  excludedOn made afterBadArrest = false

end Cases.C1730938
