import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
import TxLaw.Rules.GV.ComputationOfTime
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-ex-parte-vieira-9429499/case.md`, formalized. -/

namespace Cases.C9429499

#date "the offense was committed" (date 2019 7 7)

/-- The charge as named: aggravated assault by threat by a public servant. -/
def charged : CR.CriminalLimitations.Facts := { kind := .aggAssault, grade := .first }

/-- The primary crime: assault by threat, a Class C misdemeanor. -/
def primary : CR.CriminalLimitations.Facts := { kind := .assault, grade := .classC }

/-- Offense 7 July 2019, indictment 9 July 2021, nothing excluded. -/
def asIndicted : CR.CriminalLimitations.Dates :=
  { committed := date 2019 7 7, presented := date 2021 7 9 }

/-- The same, presented on 8 July 2021, the day the court named as the last. -/
def onLastDay : CR.CriminalLimitations.Dates :=
  { committed := date 2019 7 7, presented := date 2021 7 8 }

#rules primary asIndicted (CR.CriminalLimitations.periodOf primary)

#claim "Aggravated assault by threat carries the two-year period of the primary crime" :
  CR.CriminalLimitations.periodOf charged = .fromCommission 2

#claim "The primary crime, Class C assault by threat, carries two years" :
  CR.CriminalLimitations.periodOf primary = .fromCommission 2

#rejected "The court of appeals: the indictment of 9 July 2021 was within limitations" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf primary) asIndicted = true

#claim "The last day to present the indictment was 8 July 2021" :
  (CR.CriminalLimitations.lastDay (CR.CriminalLimitations.periodOf primary) asIndicted).map
    Day.ymd = some (2021, 7, 8)

#claim "An indictment presented on 8 July 2021 would have been in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf primary) onLastDay = true

#claim "Under § 311.014(c), two years counted from 7 July 2019 end on 7 July 2021" :
  GV.ComputationOfTime.yearsEnd ⟨2019, 7, 7⟩ 2 = ⟨2021, 7, 7⟩

end Cases.C9429499
