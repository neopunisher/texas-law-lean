import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2001-barfield-v-state-1439935/case.md`, formalized. -/

namespace Cases.C1439935

#date "the trial (day not given; stand-in)" (date 1998 1 1)

/-- Felony DWI in district court: not a justice or municipal court misdemeanor,
jury waived, plea of not guilty. -/
def justiceOrMunicipal : Bool := false
def juryTrial : Bool := false
def pleaNotGuilty : Bool := true
/-- No jury was elected for punishment. -/
def election : CR.JuryChargeAndPunishment.Election := {}

#rules election

#claim "A bench trial on a plea of not guilty is not bifurcated under art. 37.07, § 2(a)" :
  CR.JuryChargeAndPunishment.bifurcated justiceOrMunicipal juryTrial pleaNotGuilty = false

#claim "The statute would have applied to the same plea before a jury" :
  CR.JuryChargeAndPunishment.bifurcated justiceOrMunicipal true pleaNotGuilty = true

end Cases.C1439935
