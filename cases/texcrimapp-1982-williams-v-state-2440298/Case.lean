import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1982-williams-v-state-2440298/case.md`. -/

namespace Cases.C2440298

#date "the trial (year inferred)" (date 1978 6 1)
def tried : Day := date 1978 6 1

def identity : Evidence :=
  { form := .oralStipulation, covers := ["same person as in the prior conviction"] }

def williams : Conviction :=
  { waiver := { pleadingGuilty := false }
    beforeJury := true
    elements := ["same person as in the prior conviction"]
    evidence := [identity]
    consent := { waivedConfrontation := false, courtApprovedInWriting := false, filed := false } }

#rules williams tried

#claim "After a jury verdict art. 1.15 asks for no such evidence: the oral stipulation stands" :
  needsEvidence williams.waiver.charge williams.beforeJury = false ∧
    evidenceSatisfied williams tried = true

#claim "In a bench trial on guilt the same stipulation would not count (not a holding)" :
  counts williams.consent tried identity = false

end Cases.C2440298
