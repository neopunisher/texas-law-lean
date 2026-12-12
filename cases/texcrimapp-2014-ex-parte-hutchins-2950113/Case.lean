import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `case.md` (CourtListener cluster 2950113), formalized. -/

namespace Cases.C2950113

#date "the offense was committed (assumed; not stated)" (date 2009 1 1)
def committed : Day := date 2009 1 1

/-- Each prior became final on 23 October 1998; 1 January 1998 stands in for
the offense dates, which are not stated. -/
def offended : Nat := (date 1998 1 1).n
def toFinal : Nat := (date 1998 10 23).n - (date 1998 1 1).n

def burglary : Prior :=
  { kind := .stateJail, enhanced := true, offenseDay := offended, daysToFinal := toFinal }
def prescriptionFraud : Prior :=
  { kind := .stateJail, offenseDay := offended, daysToFinal := toFinal }
def firearmByFelon : Prior :=
  { kind := .other, offenseDay := offended, daysToFinal := toFinal }

def endangerment : Facts :=
  { grade := .stateJail, priors := [burglary, prescriptionFraud, firearmByFelon] }

#rules endangerment committed

#claim "Child endangerment was punishable as a third degree felony" :
  punishmentOn committed endangerment = some (.forGrade .third)

#claim "The same in every version with former § 12.42(a)(1)" :
  [date 1996 1 1, date 1997 9 1, date 2007 9 1].all
    (fun d => punishmentOn d endangerment == some (.forGrade .third)) = true

#rejected "It could be enhanced again to a second degree felony" :
  punishmentOn committed endangerment = some (.forGrade .second)

end Cases.C2950113
