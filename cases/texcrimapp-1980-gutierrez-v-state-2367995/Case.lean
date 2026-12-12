import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1980-gutierrez-v-state-2367995/case.md`, formalized. -/

namespace Cases.C2367995

open PE.RepeatFelonyOffenders

#date "the offense was committed (19 January 1977)" (date 1977 1 19)

/-- Possession of heroin, which its statute (art. 4476-15, § 4.04) makes a
second degree felony, with one previous felony conviction. -/
def gutierrez : Facts := { grade := .second, priors := [{}] }

#rules gutierrez

#claim "Properly enhanced: punished as a first degree felony (§ 12.42(b))" :
  punishment gutierrez = .forGrade .first

#rejected "Appellant: § 12.41 makes the heroin offense third degree, so only second degree punishment" :
  punishment gutierrez = .forGrade .second

#claim "The 50 years assessed is within the first degree range" :
  noShorter (.years 50) (minimum (punishment gutierrez)) = true

end Cases.C2367995
