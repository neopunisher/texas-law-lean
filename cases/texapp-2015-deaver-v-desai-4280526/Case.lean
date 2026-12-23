import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
import TxLaw.Rules.CP.TcpaMotionTimeline
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4280526

open TxLaw.Rules.CP.CivilLimitations

#date "the claims accrued (latest possible)" (date 2011 12 31)

def defamation : Facts := { claim := { action := .libel }, start := date 2011 8 31 }

def distress : Facts := { claim := { action := .personalInjury }, start := date 2011 12 31 }

/-- The earliest day in 2014 on which the petition could have been filed. -/
def filed : Day := date 2014 1 1

/-- Whether suit filed on `filed` was within the period. -/
def inTime (f : Facts) : Bool := (lastDay f).any (fun d => decide (filed ≤ d))

/-- The § 27.005 showing for one claim: speech found, a prima facie case
assumed, and a defense exactly when the claim is out of time. -/
def showing (f : Facts) : CP.TcpaMotionTimeline.Showing :=
  { freeSpeech := true, primaFacie := true, defenseAsMatterOfLaw := !inTime f }

#rules defamation
#rules distress

#claim "The defamation suit was out of time" : inTime defamation = false

#claim "The one-year period ended in August 2012 at the latest" :
  lastDay defamation = some (date 2012 8 31)

#claim "The emotional distress suit was out of time" : inTime distress = false

#claim "The defamation claim must be dismissed despite a prima facie case" :
  CP.TcpaMotionTimeline.dismiss (showing defamation) = true

#claim "The emotional distress claim must be dismissed despite a prima facie case" :
  CP.TcpaMotionTimeline.dismiss (showing distress) = true

#rejected "REVERSED (trial court): the motion to dismiss these claims was denied" :
  CP.TcpaMotionTimeline.dismiss (showing defamation) = false

end Cases.C4280526
