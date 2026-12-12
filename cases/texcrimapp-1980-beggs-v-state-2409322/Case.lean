import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! Beggs v. State (1980): see case.md. -/

namespace Cases.C2409322

#date "the bath (date not stated; stand-in)" (date 1978 1 1)

/-- Her state of mind about the injury, on her testimony that she thought the
water normal: no objective to injure, no awareness that injury was certain. -/
def aboutInjury : Mind := {}

/-- Her state of mind about the act: she meant to give the bath and knew she was. -/
def aboutBathing : Mind := { consciousObjective := true, aware := true }

/-- The requested mistake-of-fact instruction. It is raised if, taking her
account as true, knowledge (or intent) as to the injury is not there. -/
def mistakeInstruction : CR.JuryChargeAndPunishment.Instruction :=
  { subject := .defensiveIssue, requested := true,
    raisedByEvidence := !(actsWith .knowing .result aboutInjury) }

#rules aboutInjury
#rules mistakeInstruction

#claim "Her account has neither intent nor knowledge as to the injury" :
  actsWith .intentional .result aboutInjury = false ∧
  actsWith .knowing .result aboutInjury = false

#claim "Read as nature of conduct (the State), her act would be intentional" :
  actsWith .intentional .nature aboutBathing = true

#claim "Refusing the requested mistake instruction was error" :
  CR.JuryChargeAndPunishment.isError mistakeInstruction = true

#rejected "State: she was due no instruction on mistake of fact" :
  CR.JuryChargeAndPunishment.isError mistakeInstruction = false

end Cases.C2409322
