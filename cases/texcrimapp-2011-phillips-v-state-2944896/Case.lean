import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2011-phillips-v-state-2944896/case.md`, formalized. -/

namespace Cases.C2944896

#date "the latest offense charged was committed" (date 1983 11 1)

/-- Former aggravated rape of a child or aggravated sexual abuse. -/
def former : CR.CriminalLimitations.Facts :=
  { kind := .other, grade := .first, victimChild := true, victimUnder17 := true }

/-- Count 12: aggravated sexual assault of a child. -/
def count12 : CR.CriminalLimitations.Facts :=
  { kind := .aggSexualAssault, grade := .first, childVictim := true, victimUnder17 := true }

/-- Indecency with a child. -/
def indecency : CR.CriminalLimitations.Facts :=
  { kind := .indecency, grade := .second, victimChild := true, victimUnder17 := true }

/-- A count dated the last day before 1 September 1983, indicted 10 January 2007. -/
def formerDates : CR.CriminalLimitations.Dates :=
  { committed := day 1983 8 31, presented := day 2007 1 10 }

/-- 1 November 1983, indicted 10 January 2007. -/
def latestDates : CR.CriminalLimitations.Dates :=
  { committed := day 1983 11 1, presented := day 2007 1 10 }

#rules count12 latestDates (CR.CriminalLimitations.periodOf count12)

#claim "Former offense not named in art. 12.01: three years" :
  CR.CriminalLimitations.periodOf former = .fromCommission 3

#claim "A count of former aggravated rape or sexual abuse is barred" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf former) formerDates = false

#claim "Count 12, aggravated sexual assault of a child, is barred" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf count12) latestDates = false

#claim "A count of indecency with a child is barred" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf indecency) latestDates = false

end Cases.C2944896
