import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2454245

#date "the statements were made (the day of the killings)" (date 1980 3 20)
def made : Day := date 1980 3 20

/-- At the hospital, under arrest, after *Miranda* warnings; § 3 undisputedly not
complied with; offered to rebut his claim that he could not remember. -/
def hospital : Statement :=
  { custody := { formallyArrested := true },
    warnings := { silent := true, usedInCourt := true, lawyerPresent := true,
                  appointedLawyer := true },
    answeredAfterWarnings := true,
    offeredFor := .impeachment }

/-- Told to the first officer at the Butler house before any arrest: "I've just
killed my wife." -/
def atScene : Statement := { prompt := .volunteered }

#rules hospital made

#claim "The unrecorded hospital statements were not admissible even to impeach" :
  admissibleOn made hospital = false

#claim "Because of § 3 as then in force, the Miranda warnings notwithstanding" :
  barsOn made hospital = [.notRecorded]

#claim "The declaration at the scene was properly admitted" :
  admissibleOn made atScene = true

end Cases.C2454245
