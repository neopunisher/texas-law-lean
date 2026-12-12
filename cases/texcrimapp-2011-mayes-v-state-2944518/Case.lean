import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CommunitySupervisionPeriods

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.CommunitySupervisionPeriods

/-! *Mayes v. State* (2011); see `case.md`. -/

namespace Cases.C2944518

#date "the offense was committed (stand-in)" (date 2005 1 1)

/-- Sexual assault of a child, second degree. -/
def sexualAssault : Offense :=
  { grade := .second, childSafetyZoneFelony := true, sexOffense := true }

def twoYears : Sentence := .imprisonment 24

#rules sexualAssault
#rules twoYears

#claim "A two year sentence is within the second degree range" :
  minConfinement sexualAssault.grade = .years 2

#claim "A two year sentence does not bar community supervision" :
  eligible twoYears = true

#claim "Jury-recommended supervision: minimum period five years" :
  minJury sexualAssault = some 60

#claim "Jury-recommended supervision: maximum period ten years" :
  maxRegular sexualAssault = 120

end Cases.C2944518
