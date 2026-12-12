import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! Davis v. State, 829 S.W.2d 218 (Tex. Crim. App. 1992). See case.md. -/

namespace Cases.C1575717

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the evidence was obtained" (date 1990 2 23)
def obtained : Day := date 1990 2 23

/-- The investigative stop. A dispatch reported three black males selling
narcotics in front of apartment eight; appellant was one of three men there,
they made for a car when the patrol car arrived, and he wore a trench coat on a
65-degree day. -/
def stop : Evidence :=
  { act := .stop, specificFacts := true }

/-- The pat-down for weapons, on the same facts. -/
def patDown : Evidence :=
  { act := .personSearch, specificFacts := true, weaponsFrisk := true }

/-- Opening the matchbox found in the coat pocket: no warrant, no consent, no
arrest yet, and nothing in it seen or smelled before it was opened. -/
def matchbox : Evidence :=
  { act := .personSearch, specificFacts := true, warrant := none, consent := false,
    incidentToLawfulArrest := false, sawOrSmelledContraband := false, plainView := false }

#rules stop obtained
#rules patDown obtained
#rules matchbox obtained

#claim "The investigatory stop was justified" :
  violation stop = false

#claim "There were adequate grounds to pat appellant down for weapons" :
  violation patDown = false

#claim "The cocaine from the opened matchbox is inadmissible (judgment reversed)" :
  excludedOn obtained matchbox = true

#rejected "Trial court and court of appeals: the matchbox search was constitutional, so the cocaine comes in" :
  excludedOn obtained matchbox = false

end Cases.C1575717
