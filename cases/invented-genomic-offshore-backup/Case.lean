import TxLaw.Cases.Harness
import TxLaw.Rules.HS.GenomicAct
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.HS.GenomicAct

/-! The invented facts of `cases/invented-genomic-offshore-backup/case.md`, formalized. -/

namespace Cases.InventedGenomicOffshoreBackup

#date "the storage, use and sale" (date 2026 6 1)

def lab : Entity :=
  { org := { listedForm := true, forProfit := true,
             formedIncorporatedOrRegisteredIn := [.unitedStates],
             headquarteredIn := some .unitedStates },
    genomeWorkInTexas := true }

def chineseCompany : Organization :=
  { listedForm := true, forProfit := true,
    formedIncorporatedOrRegisteredIn := [.china], headquarteredIn := some .china,
    affairsPrimarilyIn := some .china, majorityOfSharesHeldIn := some .china }

def usSubsidiary : Party :=
  { org := { listedForm := true, forProfit := true,
             formedIncorporatedOrRegisteredIn := [.unitedStates],
             headquarteredIn := some .unitedStates, affairsPrimarilyIn := some .unitedStates },
    ties := [{ other := chineseCompany, subsidiary := true, ownedOrControlled := true }] }

def sequencer : Product :=
  { deviceOrPlatform := true, usedForSequencingOrGenomeResearch := true,
    producedBy := { org := chineseCompany } }

/-- Written for the lab: it is the software that matters, not who ordered it. -/
def analysisSoftware : Product :=
  { programOrRelatedEquipment := true, usedForSequencingOrSequencerFunctions := true,
    producedBy := usSubsidiary }

def primaryCopy : Holding :=
  { storedIn := [.unitedStates], encrypted := true, accessRestricted := true,
    otherSecurityPractices := true, accessibleFrom := [.unitedStates] }

def backup : Holding :=
  { storedIn := [.hongKong], throughStorageCompany := true, encrypted := true,
    accessRestricted := true, otherSecurityPractices := true,
    accessibleFrom := [.unitedStates, .hongKong] }

def planSale : Transfer :=
  { inBankruptcyProceeding := true, underChapter11Plan := true, filed := date 2026 3 2,
    recipient := usSubsidiary }

def conduct : Conduct :=
  { day := date 2026 6 1, products := [sequencer, analysisSoftware],
    holdings := [primaryCopy, backup], transfers := [planSale], deadlinesPassed := [2025] }

def patient : Claimant :=
  { texasResident := true, patient := true, harmed := true,
    ownData := { day := date 2026 6 1, products := [sequencer], holdings := [backup],
                 transfers := [planSale] },
    accrued := date 2026 6 1, actualDamages := 8_000_00, statutoryFound := 12_000_00,
    courtCostsAndFees := 5_000_00 }

/-- Bought a kit; neither treated by the lab nor enrolled in a study. -/
def customer : Claimant := { patient with patient := false }

#rules lab conduct
#rules lab patient
#rules sequencer
#rules usSubsidiary
#rules backup
#rules planSale

#claim "Ch. 174 applies to the lab" : a003 lab = true

#claim "The Chinese-made sequencer may not be used" : a005 sequencer = true

#claim "Software from a Chinese-owned US subsidiary may not be used" :
  a005 analysisSoftware = true

#claim "The subsidiary is listed only by item (4)" :
  (listed1 usSubsidiary, listed2 usSubsidiary, listed3 usSubsidiary, listed4 usSubsidiary)
    = (false, false, false, true)

#claim "The Hong Kong backup is stored in a foreign adversary" : a007a backup = true

#claim "Its security measures are not counted as broken (assumed)" : a007b backup = false

#claim "It is accessible from a foreign adversary" : a007c backup = true

#claim "The plan sale is prohibited" : a006 planSale = true

#claim "Nothing filed by 31 December 2025 certifies 2025" :
  certified 2025 conduct.certifications = false

#claim "The violations found" :
  violations lab conduct =
    [.usedListedTechnology, .usedListedTechnology, .storedInAdversary,
     .accessibleFromAdversary, .bankruptcyTransfer, .noCertification]

#claim "Six violations: $60,000 to the State" : civilPenalty lab conduct = 60_000_00

#claim "The patient may sue" : a011a lab patient = true

#claim "Four violations touched her data: statutory damages of at most $20,000" :
  a011a1B (violationsToClaimant lab patient).length = 20_000_00

#claim "She obtains the $12,000 found (over $8,000 actual) plus $5,000 costs and fees" :
  privateRecovery lab patient = 17_000_00

#claim "A customer who is neither patient nor research subject has no action" :
  a011a lab customer = false

end Cases.InventedGenomicOffshoreBackup
