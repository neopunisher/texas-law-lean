import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1987-ex-parte-salas-5242762/case.md`, formalized. -/

namespace Cases.C5242762

#date "the earliest of the later prior offenses (as alleged)" (date 1974 11 3)

/-- Cause 4604: aggravated assault with a deadly weapon causing bodily injury. -/
def aggravatedAssault : CR.CriminalLimitations.Facts := { kind := .aggAssault, grade := .third }

/-- Cause 4605: attempted murder; the offense attempted is murder. -/
def murder : CR.CriminalLimitations.Facts := { kind := .murder, grade := .first }

/-- Cause 4606: carrying a handgun on licensed premises. -/
def handgun : CR.CriminalLimitations.Facts := { kind := .other, grade := .third }

/-- An offense committed the day the first prior became final, indicted
6 May 1975. -/
def atFinality : CR.CriminalLimitations.Dates :=
  { committed := date 1971 1 15, presented := date 1975 5 6 }

/-- The first prior conviction, final 15 January 1971. -/
def first : PE.RepeatFelonyOffenders.Prior := { offenseDay := day 1971 1 15, daysToFinal := 0 }

/-- Cause 4606, dated at the earliest day its period reaches back to from the
indictment. -/
def second : PE.RepeatFelonyOffenders.Prior :=
  { offenseDay := day 1975 5 6 - (CR.CriminalLimitations.periodOf handgun).days - 1 }

#rules handgun atFinality (CR.CriminalLimitations.periodOf handgun)

#claim "Attempted murder has no limitation" :
  CR.CriminalLimitations.d_a murder = .noLimit

#claim "Carrying a handgun on licensed premises: three years" :
  CR.CriminalLimitations.periodOf handgun = .fromCommission 3

#claim "Aggravated assault: three years" :
  CR.CriminalLimitations.periodOf aggravatedAssault = .fromCommission 3

#claim "The handgun indictment could not reach an offense of 15 January 1971" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf handgun) atFinality = false

#claim "The attempted murder indictment could, so it proves nothing about the date" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.d_a murder) atFinality = true

#claim "Sequence required by § 12.42(d) is shown" :
  PE.RepeatFelonyOffenders.sequenced [first, second] = true

end Cases.C5242762
