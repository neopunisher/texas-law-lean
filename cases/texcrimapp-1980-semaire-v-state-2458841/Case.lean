import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SelfDefense
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2458841

open TxLaw.Rules.PE.SelfDefense

-- Stand-in date: the opinion gives none (see case.md).
#date "the shooting (stand-in)" (date 1978 1 1)

/-- Semaire's own account of the shooting. -/
def account : Encounter :=
  { place := .anothersPremisesUninvited, capableOfDeathOrSBI := true,
    believedForceNecessary := true, believedDeadlyNecessary := true,
    foundReasonable := false, activity := .criminal }

/-- The same, had the jury found that he provoked her force. -/
def ifProvoked : Encounter := { account with provoked := true, foundReasonable := true }

#rules account

#claim "His account raises self-defense: the jury must be charged" :
  selfDefenseRaised account = true

#rejected "Trial court: the evidence does not raise self-defense" :
  selfDefenseRaised account = false

#claim "Provocation is a live jury question: if found, no justification" :
  justified ifProvoked = false

#claim "His account fits the text with the retreat condition, retreat and reasonableness left to the jury" :
  justifiedIn .v1995 { account with foundReasonable := true, wouldNotHaveRetreated := true } = true

end Cases.C2458841
