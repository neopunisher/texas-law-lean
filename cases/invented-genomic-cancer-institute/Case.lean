import TxLaw.Cases.Harness
import TxLaw.Rules.HS.GenomicAct
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.HS.GenomicAct

/-! The invented facts of `cases/invented-genomic-cancer-institute/case.md`, formalized. -/

namespace Cases.InventedGenomicCancerInstitute

#date "the storage and use" (date 2026 6 1)

def institute : Entity :=
  { org := { nonprofit := true, formedIncorporatedOrRegisteredIn := [.unitedStates],
             headquarteredIn := some .unitedStates },
    researchFacility := true, genomeWorkInTexas := true }

def usMaker : Party :=
  { org := { listedForm := true, forProfit := true,
             formedIncorporatedOrRegisteredIn := [.unitedStates],
             headquarteredIn := some .unitedStates, affairsPrimarilyIn := some .unitedStates,
             majorityOfSharesHeldIn := some .unitedStates } }

def chineseMaker : Party :=
  { org := { listedForm := true, forProfit := true,
             formedIncorporatedOrRegisteredIn := [.china], headquarteredIn := some .china } }

def sequencer : Product :=
  { deviceOrPlatform := true, usedForSequencingOrGenomeResearch := true, producedBy := usMaker }

def analysisSoftware : Product :=
  { programOrRelatedEquipment := true, usedForSequencingOrSequencerFunctions := true,
    producedBy := usMaker }

/-- A chemical: neither a device or platform nor a program or related equipment. -/
def reagent : Product := { producedBy := chineseMaker }

def patientData : Holding :=
  { storedIn := [.unitedStates], throughStorageCompany := true, encrypted := true,
    accessRestricted := true, otherSecurityPractices := true,
    accessibleFrom := [.unitedStates] }

/-- A published reference set, open to anyone anywhere, kept in the United States. -/
def openDataset : Holding :=
  { storedIn := [.unitedStates], encrypted := true, accessRestricted := true,
    otherSecurityPractices := true, openData := true,
    accessibleFrom := [.unitedStates, .china, .russia] }

def certification : Certification := { submitted := date 2025 12 15, byAttorney := true }

def conduct : Conduct :=
  { day := date 2026 6 1, products := [sequencer, analysisSoftware, reagent],
    holdings := [patientData, openDataset], deadlinesPassed := [2025],
    certifications := [certification] }

def patient : Claimant :=
  { texasResident := true, patient := true, harmed := true,
    ownData := { day := date 2026 6 1, products := [sequencer, analysisSoftware],
                 holdings := [patientData] },
    accrued := date 2026 6 1, actualDamages := 1_000_00 }

#rules institute conduct
#rules institute patient
#rules reagent
#rules openDataset
#rules certification

#claim "Ch. 174 applies to the institute" : a003 institute = true

#claim "The sequencer and software may be used" :
  (a005 sequencer, a005 analysisSoftware) = (false, false)

#claim "A Chinese-made reagent is not a sequencer or software" : a005 reagent = false

#claim "Though its maker is listed" : listed chineseMaker = true

#claim "Open data readable from China and Russia does not break (c)" :
  (a007a openDataset, a007c openDataset) = (false, false)

#claim "The attorney's filing of 15 December 2025 certifies 2025" :
  certified 2025 [certification] = true

#claim "No violation" : violations institute conduct = []

#claim "No civil penalty" : civilPenalty institute conduct = 0

#claim "A patient claiming harm has no action under § 174.011 without a violation" :
  a011a institute patient = false

end Cases.InventedGenomicCancerInstitute
