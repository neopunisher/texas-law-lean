import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1996-state-v-garza-1777772/case.md`, formalized. -/

namespace Cases.C1777772

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the new trial was purportedly granted (stand-in)" (date 1991 8 1)
def entry : Day := date 1991 8 1

def docketGrant : Order := { kind := .grantsNewTrial, signedInWriting := false }

def wouldBeNotice : Notice := { filed := date 1991 8 8 }

#rules docketGrant wouldBeNotice entry

#disputed "The State could have appealed the purported grant of a new trial"
  "Art. 44.01(d) counts from the order the court entered; an unsigned docket entry is no order (Rosenbaum 1991; Sanavongxay)" :
  mayAppeal entry docketGrant wouldBeNotice = true

end Cases.C1777772
