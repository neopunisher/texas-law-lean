import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.PE.CapitalMurder
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! Lomax v. State (2007): see case.md. -/

namespace Cases.C2100862

#date "the collision (date not stated; stand-in)" (date 2002 1 1)
def committed : Day := date 2002 1 1

/-- § 19.02(b)(3): felony murder; names no culpable mental state. -/
def felonyMurderDef : Definition := { offense := .felonyMurder }

/-- Driving while intoxicated, an offense under chapter 49 (§ 49.11). -/
def dwiDef : Definition := { offense := .chapter49 }

/-- The five-year-old killed by the collision, in the course of a felony DWI;
no intent or knowledge alleged or found. -/
def child : PE.CapitalMurder.Death :=
  { age := 5, intentionally := false, dangerousActInFelony := true }

def charge : PE.CapitalMurder.Charge := { deaths := [child], actorAge := 30 }

#rules felonyMurderDef committed
#rules charge committed

#claim "§ 19.02(b)(3) plainly dispenses with a culpable mental state" :
  requiredMensOn committed felonyMurderDef = none

#claim "The underlying felony DWI requires no culpable mental state either" :
  requiredMensOn committed dwiDef = none

#claim "Conviction affirmed with no culpable mental state proved" :
  s6_02a (requiredMensOn committed felonyMurderDef) none = true

#claim "The offense is murder, a first degree felony, not capital murder" :
  PE.CapitalMurder.gradeOn committed charge = some .first

#rejected "Appellant: § 19.02(b)(3) requires intent, knowledge or recklessness" :
  requiredMensOn committed felonyMurderDef = some .reckless

end Cases.C2100862
