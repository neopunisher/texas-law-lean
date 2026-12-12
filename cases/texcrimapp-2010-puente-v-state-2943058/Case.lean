import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2010-puente-v-state-2943058/case.md`, formalized. -/

namespace Cases.C2943058

open PE.SexualOffenses

def committed : Day := date 2008 1 1
#date "the offense was committed (not in the opinion; the 25-year under-six minimum was pleaded and the plea was in October 2008)" committed

/-- The indictment as it stood: anal penetration of a child younger than six. -/
def underSix : Facts := { victimAge := 5, penetratedAnus := true, monthsActorOlder := 120 }
/-- The unenhanced lesser allegation: younger than 14 (13 stands for it). -/
def underFourteen : Facts := { underSix with victimAge := 13 }
/-- "A child", with nothing saying younger than 14 (16 stands for it). -/
def childOnly : Facts := { underSix with victimAge := 16 }
/-- Neither a child's age nor any lack of consent alleged. -/
def noAgeNoConsent : Facts := { underSix with victimAge := 30 }

#rules underSix committed

#claim "Indictment as it stood: first degree with a 25-year minimum" :
  grade22021On committed underSix = some .first ∧ minYears22021On committed underSix = some 25

#claim "Lesser included (under 14): first degree, 5-year minimum, so 21 years is within range" :
  grade22021On committed underFourteen = some .first ∧
  minYears22021On committed underFourteen = some 5 ∧ 5 ≤ 21

#claim "Footnote 6: a child not alleged under 14 is second-degree sexual assault only" :
  grade22021On committed childOnly = none ∧ grade22011On committed childOnly = some .second

#claim "Footnote 6: with neither age nor lack of consent alleged, no offense" :
  offense22011On committed noAgeNoConsent = some false

end Cases.C2943058
