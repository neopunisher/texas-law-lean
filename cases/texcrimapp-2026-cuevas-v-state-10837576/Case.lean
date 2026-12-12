import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.SelfDefense
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2026-cuevas-v-state-10837576/case.md`, formalized. -/

namespace Cases.C10837576

open TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules.PE

#date "the offense was committed" (date 2017 7 1)
def committed : Day := date 2017 7 1

/-- Cuevas's account: robbed at gunpoint during a marijuana sale, then fired. -/
def encounter : SelfDefense.Encounter :=
  { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := true,
    believedDeadlyNecessary := true, foundReasonable := false, knewCrime := some .robbery,
    activity := .criminal }

def objection : Complaint := { means := .dictated }

#rules encounter committed
#rules objection

#claim "Engaged in criminal activity: no presumption of reasonableness" :
  SelfDefense.presumedOn committed encounter = some false

#claim "Self-defense was still raised for the jury" :
  SelfDefense.selfDefenseRaised encounter = true

#rejected "State at trial: one committing a crime cannot claim self-defense" :
  SelfDefense.justifiedOn committed { encounter with foundReasonable := true } = some false

#claim "Instructing on the inapplicable presumption was error (assumed)" :
  s3614_forbidden { notRaisedByEvidence := !SelfDefense.presumed encounter } = true

#claim "The objection preserved the complaint, so the some-harm standard applied" :
  preserved committed (some objection) = true

end Cases.C10837576
