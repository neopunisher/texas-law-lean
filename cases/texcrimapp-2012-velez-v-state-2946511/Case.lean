import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.CapitalMurder
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2012-velez-v-state-2946511/case.md`, formalized. -/

namespace Cases.C2946511

#date "the offense was committed" (date 2005 10 31)
def committed : Day := date 2005 10 31

/-- Acela Moreno: testified at trial; indicted for the same capital murder. -/
def moreno : Witness := { chargedSameOrLesser := true }

/-- The non-accomplice evidence. -/
def otherEvidence : List Item := [.presentNearScene, .suspiciousConduct, .ownAdmission]

/-- The death charged: a child not yet one year old; `intentionally` is the
jury's finding. -/
def angel : TxLaw.Rules.PE.CapitalMurder.Death := { age := 0, intentionally := true }

/-- `actorAge` is a placeholder for an adult. -/
def charge : TxLaw.Rules.PE.CapitalMurder.Charge := { deaths := [angel], actorAge := 18 }

#rules moreno otherEvidence
#rules charge committed

#claim "Moreno was an accomplice as a matter of law" :
  accompliceStatus moreno = .asMatterOfLaw

#claim "The trial court should have instructed the jury that she was" :
  accompliceCharge moreno = .instructAccomplice

#claim "Non-accomplice evidence corroborates her: it tends to connect Velez" :
  maySustainConviction moreno otherEvidence = true

#claim "Corroborated even without his statement about rough play" :
  tendsToConnect [.presentNearScene, .suspiciousConduct] = true

#claim "Mere presence, by itself, would not corroborate" :
  maySustainConviction moreno [.presentNearScene] = false

#rejected "Appellant: omitting the accomplice instruction was egregious harm" :
  TxLaw.Rules.CR.JuryChargeAndPunishment.accompliceHarm true true = some .egregious

#claim "On the jury's findings, capital murder of a child under six" :
  TxLaw.Rules.PE.CapitalMurder.gradeOn committed charge = some .capital

end Cases.C2946511
