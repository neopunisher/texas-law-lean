import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2018-san-antonio-v-tenorio-6241310/case.md`, formalized. -/

namespace Cases.C6241310

#date "the trial court denied the plea (stand-in)" (date 2015 6 1)
def signedOn : Day := date 2015 6 1

def notice : Requirement := { inStatute := true, required := true, dueBeforeSuit := true }

def order : Order :=
  { signed := signedOn, actionFiled := date 2013 6 1, motion := .pleaToJurisdiction,
    movant := .municipality, grounds := { missed := some notice }, outcome := .denied }

#rules notice
#rules order

#claim "The denial of the City's plea was appealable under § 51.014(a)(8)" :
  subdivisions { order with signed := signedOn } = [8]

#claim "Notice is jurisdictional against the City: missing it requires dismissal" :
  jurisdictional notice true (date 2018 3 23) = true

end Cases.C6241310
