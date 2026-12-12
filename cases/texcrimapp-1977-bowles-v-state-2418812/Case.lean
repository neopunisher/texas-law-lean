import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules.CR.JuryChargeAndPunishment (Offense Account secondStep defenseEntitled)

/-! The facts of `cases/texcrimapp-1977-bowles-v-state-2418812/case.md`, formalized. -/

namespace Cases.C2418812

#date "the offense was committed" (date 1974 12 2)
def committed : Day := date 1974 12 2

def exposure : Facts :=
  { victimAge := 10, actorExposed := true, knewChildPresent := true,
    intentToArouse := true, monthsActorOlder := 240 }

/-- § 21.11(a)(2) as charged. -/
def charged : Offense :=
  { mental := .knowing,
    elements := ["exposes genitals", "intent to arouse or gratify", "child under 17"] }

/-- § 21.08(a), indecent exposure: reckless about whether another is present. -/
def indecentExposure : Offense :=
  { mental := .reckless,
    elements := ["exposes genitals", "intent to arouse or gratify"] }

/-- The only testimony: he called to her and intentionally exposed himself. It
disputes nothing charged. -/
def complainantsAccount : Account := {}

#rules exposure committed

#rules charged complainantsAccount

#claim "Exposure to a ten year old, knowing she was present, is indecency with a child" :
  offense2111On committed exposure = some true

#claim "No testimony of recklessness: no instruction on indecent exposure was owed" :
  defenseEntitled true indecentExposure charged [complainantsAccount] = false

#claim "Testimony that he was only reckless about her presence would have raised it" :
  defenseEntitled true indecentExposure charged
    [{ mentalShown := some .reckless }] = true

end Cases.C2418812
