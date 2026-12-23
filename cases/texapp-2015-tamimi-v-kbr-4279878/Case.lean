import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texapp-2015-tamimi-v-kbr-4279878/case.md`, formalized. -/

namespace Cases.C4279878

open TxLaw.Rules.CP.CivilLimitations

def contractFrom (d : Day) : Facts :=
  { claim := { action := .otherWithoutExpressPeriod }, start := d }

def filed : Day := date 2009 8 7

def inTime (f : Facts) : Option Bool := (lastDay f).map (fun d => decide (filed ≤ d))

#date "KBR last refused the headcounts claim on the court's view" (date 2005 7 6)

def headcounts : Facts := contractFrom (date 2005 7 6)

#rules headcounts

#claim "The minimum-headcounts claim was barred" : inTime headcounts = some false

#date "the earliest termination-claim denial" (date 2005 11 1)

def sk00413 : Facts := contractFrom (date 2005 11 21)
def sh00175 : Facts := contractFrom (date 2005 12 27)
def sk00415 : Facts := contractFrom (date 2005 11 1)
def lastNotice : Facts := contractFrom (date 2005 3 19)

#rules sk00413

#claim "SK00413 termination claim timely" : inTime sk00413 = some true
#claim "SH00175 termination claim timely" : inTime sh00175 = some true
#claim "SK00415 termination claim timely" : inTime sk00415 = some true

#claim "The last termination notice was more than four years before suit" :
  inTime lastNotice = some false

#rejected "REVERSED (trial court): the termination-for-convenience claim on SK00413 was barred" :
  inTime sk00413 = some false

end Cases.C4279878
