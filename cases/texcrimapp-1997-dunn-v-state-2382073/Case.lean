import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2382073

#date "Dunn was arrested (stand-in date)" (date 1994 1 1)
def obtained : Day := date 1994 1 1

/-- Keys and receipt seized on arrest under a warrant the magistrate forgot to sign. -/
def seized : Evidence := { act := .arrest, warrant := some { formalDefect := true } }

/-- The videotaped statement, after Miranda warnings and waiver. -/
def statement : Statement :=
  { custody := { formallyArrested := true },
    warnings := { silent := true, usedInCourt := true, lawyerPresent := true,
                  appointedLawyer := true },
    expresslyWaived := true, recording := some {} }

#rules seized obtained
#rules statement obtained

#claim "The arrest on the unsigned warrant did not comply with law" : violation seized = true

#claim "The good-faith exception applies: the items are not excluded" :
  excludedOn obtained seized = false

#rejected "Appellant: art. 38.23(b) cannot apply to an unsigned warrant" :
  excludedOn obtained seized = true

#claim "The statement was voluntary and Miranda was satisfied" :
  involuntary statement = false ∧ mirandaViolated obtained statement = false

end Cases.C2382073
