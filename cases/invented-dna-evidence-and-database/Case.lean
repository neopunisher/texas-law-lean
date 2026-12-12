import TxLaw.Cases.Harness
import TxLaw.Rules.CR.DnaTesting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.DnaTesting

/-! The invented facts of `cases/invented-dna-evidence-and-database/case.md`, formalized. -/

namespace Cases.InventedDnaEvidenceAndDatabase

#date "the notice was mailed" (date 2025 7 1)

def shirt : Specimen :=
  { containsBiologicalMaterial := true, felonyInvestigation := true,
    mightIdentifyOrExclude := true }

def serving : CaseStatus := { unapprehendedActor := false, disposition := .tdcjConfinement }

def notice : DestructionNotice :=
  { mailedToAll := true, defendantReceiptProved := some (date 2021 1 1),
    mailedToAttorney := date 2021 1 1 }

def arrestee : Person := { arrestedForFelony := true }
/-- A felony arrestee, never charged: none of the events the sections name. -/
def afterArrest : RecordEvents := {}

#rules serving
#rules arrestee
#rules afterArrest

#claim "The shirt is biological evidence" : biologicalEvidence shirt = true

#claim "The notice steps of (d) are satisfied by 1 June 2021" :
  destructionNoticeSatisfied notice (date 2021 6 1) = true

#claim "The shirt may not be destroyed while he is serving (assumed reading)" :
  mayDestroy serving notice (date 2021 6 1) = false

#claim "The unsolved kit, eleven years old, must be kept" : mustRetainKit 11 true = true

#claim "The felony arrest required a specimen" : mustGiveSample arrestee = true

#claim "Never charged: § 411.1471(e) removes nothing" : mustExpunge afterArrest = false

#claim "Knowingly disclosing the profile is a state jail felony" :
  disclosureGrade true false = some .stateJail

end Cases.InventedDnaEvidenceAndDatabase
