import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2011-leza-v-state-2944348/case.md`, formalized. -/

namespace Cases.C2944348

-- arrested within 48 hours of the offense of 4 April 2007
#date "the statement was made" (date 2007 4 5)
def made : Day := date 2007 4 5

/-- The recorded interrogation at the homicide office. He signed a form showing
he understood the warnings, said nothing express about waiving, and answered. -/
def interview : Statement :=
  { custody := { formallyArrested := true, atPoliceStation := true },
    warnings := Warnings.full,
    understood := true,          -- trial court's finding, over the heroin claim
    expresslyWaived := false,
    answeredAfterWarnings := true,
    recording := some {},
    offenseSection := "19.03",
    inPlaceOfDetention := true }

#rules interview made

#claim "The video-recorded oral statement was admissible" :
  admissibleOn made interview = true

#claim "No Miranda, art. 38.22 or voluntariness bar applies" :
  barsOn made interview = []

#rejected "Appellant: art. 38.22 § 3(a)(2) needs an express waiver on the recording" :
  s3822_3a2 interview {} = false

end Cases.C2944348
