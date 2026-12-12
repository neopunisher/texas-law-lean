import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1977-victory-v-state-2438764/case.md`, formalized. -/

namespace Cases.C2438764

#date "the offense was committed (date not stated; stand-in)" (date 1975 1 1)
def committed : Day := date 1975 1 1

/-- What the indictment alleged: a knowing and intentional touching of the
genitals of a child under 17, not the spouse. No intent to arouse or gratify. -/
def asAlleged : Facts :=
  { victimAge := 12, touchedAnusOrGenitals := true, intentionallyOrKnowingly := true,
    intentToArouse := false, monthsActorOlder := 240 }

/-- The same allegations with the missing intent. -/
def withIntent : Facts := { asAlleged with intentToArouse := true }

#rules asAlleged committed

#claim "The allegations without the intent to arouse or gratify are not indecency, whatever the child's age under 17" :
  ∀ n, n < 17 → offense2111On committed { asAlleged with victimAge := n } = some false

#claim "With the intent alleged they would be the offense" :
  offense2111On committed withIntent = some true

end Cases.C2438764
