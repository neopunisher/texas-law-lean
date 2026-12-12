import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CriminalMischief
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-timms-v-state-1761280/case.md`, formalized. -/

namespace Cases.C1761280

open PE.CriminalMischief

/-- The acts the indictment alleged, supposing the owner had not consented. -/
def withoutConsent : Facts := { loss := 1_000_00, act := .damaged, ownerConsented := false }
/-- The same acts, done with the owner's consent. -/
def withConsent : Facts := { loss := 1_000_00, act := .damaged, ownerConsented := true }

#date "the alleged offense was committed" (date 1974 11 28)

#rules withoutConsent
#rules withConsent

#claim "Damage done with the owner's consent is not criminal mischief" :
  offense withConsent = false

#claim "The same damage without the owner's effective consent is an offense" :
  offense withoutConsent = true

#rejected "The acts alleged are an offense whether or not the owner consented" :
  offense withConsent = offense withoutConsent

end Cases.C1761280
