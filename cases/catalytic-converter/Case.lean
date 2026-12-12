import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
import TxLaw.Rules.CR.CriminalLimitations
import TxLaw.Rules.CP.TheftLiabilityAct
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/catalytic-converter/case.md`, formalized. -/

namespace Cases.CatalyticConverter

#date "the offense was committed" (date 2024 3 3)
def committed : Day := date 2024 3 3

/-! ### The grade (Penal Code § 31.03) -/

def theft : Theft.Facts :=
  { value := 300_00, replacementCost := 1_800_00, catalyticConverter := true,
    priorTheftConvictions := 1 }
def shown : Theft.Shown := { ownerElderly := true, possessedFirearm := true }

#rules theft shown committed

#claim "Charged as a felony of the third degree" :
  Theft.punishedAsOn committed theft shown = some .third

/-! ### Limitations (Code of Criminal Procedure arts. 12.01–12.05) -/

def offense : CR.CriminalLimitations.Facts :=
  { kind := .theft, grade := Theft.punishedAs theft shown, victimElderly := true }
def dates : CR.CriminalLimitations.Dates :=
  { committed := day 2024 3 3, presented := day 2027 4 1 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "The indictment was presented in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = true

/-! ### The civil suit (Civil Practice and Remedies Code ch. 134) -/

def suit : CP.TheftLiabilityAct.Facts :=
  { defendantConduct := ["31.03"], actual := 1_800_00, additional := 2_500_00 }

#rules suit

#disputed "Judgment for $4,300 in damages"
    "§ 134.005(a)(1) allows at most $1,000 of additional damages on top of the $1,800 actual, so $2,800" :
  CP.TheftLiabilityAct.recoveryEither suit = 4_300_00

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by § 31.03(e)–(f-2) as in force from 29 May 2023 (version v2023)" :
  Theft.versionOn committed = some .v2023

end Cases.CatalyticConverter
