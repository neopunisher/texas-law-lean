import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CapitalMurder
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The "shooting in the ceiling" hypothetical of
`cases/texcrimapp-1987-lane-v-state-2364113/case.md`, formalized. -/

namespace Cases.C2364113

open PE.CapitalMurder PE.CulpabilityAndParties

#date "the offense was committed" (date 1982 11 20)

/-- The hypothetical robber's mind about pulling the trigger and firing: his
conscious objective. -/
def trigger : Mind := { consciousObjective := true }

/-- His mind about the death: a warning shot into the ceiling that ricochets. No
desire to kill and no awareness that death was reasonably certain is supposed. -/
def aboutDeath : Mind := {}

/-- The death in the hypothetical: in the course of a robbery, neither
intentional nor knowing. `dangerousActInFelony` takes the most the facts could
be, as the opinion does. The age is not given. -/
def lewis : Death :=
  { age := 30, intentionally := s6_03a .result aboutDeath,
    knowingly := s6_03b .result aboutDeath, dangerousActInFelony := true,
    inCourseOf := some .robbery }

/-- The robber's age is not given either. -/
def ceiling : Charge := { deaths := [lewis], actorAge := 30 }

#rules ceiling
#rules trigger PE.CulpabilityAndParties.Element.nature

#claim "Intending to pull the trigger is intent as to the conduct" :
  meets .intentional .nature trigger = true

#claim "It is not intent as to the result, the death" :
  meets .intentional .result aboutDeath = false

#rejected "the prosecutor: the warning shot that kills may be capital murder" :
  capitalIn ceiling .v1994 = true

#claim "At the most, the hypothetical is murder under § 19.02(a)(3)" :
  gradeIn ceiling .v1994 = some .first

end Cases.C2364113
