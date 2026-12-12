import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2936385

#date "the offense was committed" (date 1990 5 30)
def committed : Day := date 1990 5 30

/-- A habitation entered without consent to steal; theft attempted and committed
inside. No weapons or injury alleged. -/
def mabry : BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true, intentOnEntry := [{ theft := true }], committed := [{ theft := true }] }

#rules mabry committed

#claim "Burglary as pleaded under § 30.02(a)(1) and (a)(3)" :
  (versionOn committed).map (fun v => s3002a1 mabry v && s3002a3 mabry v) = some true

#claim "First degree on 30 May 1990, the premises being a habitation" :
  burglaryGradeOn committed mabry = some .first

#claim "Under the Penal Code at the time of the decision the same conduct is second degree" :
  burglaryGradeOn (date 2004 6 9) mabry = some .second

end Cases.C2936385
