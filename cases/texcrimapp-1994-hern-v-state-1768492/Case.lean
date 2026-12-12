import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! *Hern v. State* (1994); see `case.md`. -/

namespace Cases.C1768492

#date "the plea; the offense was committed on or before this day" (date 1992 7 10)

/-- Theft of a firearm over $400, charged as a third degree felony, with no
enhancement allegation in the indictment pleaded to. -/
def hern : Facts := { grade := .third }

/-- The sentence pronounced. -/
def pronounced : Term := .years 20

#rules hern

#claim "Punished as a third degree felony" :
  punishment hern = .forGrade .third

#claim "Twenty years exceeds the maximum, so the conviction is void" :
  (match punishment hern with
    | .forGrade g => noShorter (maxConfinement g) pronounced
    | _ => true) = false

#rejected "Trial court's admonishment: a second degree range, up to 20 years" :
  punishment hern = .forGrade .second

end Cases.C1768492
