import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-ex-parte-miles-2947079/case.md`, formalized. -/

namespace Cases.C2947079

open TxLaw.Rules.CR.HabeasCorpus

#date "the subsequent applications were filed" (date 2009 9 18)
def filed : Day := date 2009 9 18

/-- WR-64,325-01 and -02: Brady, filed 13 October 2005, denied 4 April 2007. -/
def initialWrit : Prior := { filed := date 2005 10 13 }

/-- Undisclosed police reports, obtained after a request received 27 March 2007. -/
def brady (filed : Day) : Application :=
  { filed := filed, priors := [initialWrit],
    claim := { ground := .constitutional, newEvidence := true,
               factAscertainable := some (date 2007 3 27) } }

/-- The analyst's affidavit of 27 July 2010 about gunshot residue. -/
def residue (filed : Day) : Application :=
  { filed := filed, priors := [initialWrit],
    claim := { ground := .constitutional, newEvidence := true,
               factAscertainable := some (date 2010 7 27) } }

def innocence (filed : Day) : Application :=
  { filed := filed, priors := [initialWrit],
    claim := { ground := .actualInnocence, newEvidence := true,
               factAscertainable := some (date 2007 3 27) } }

#rules (brady filed)

#claim "The Brady ground is not barred by art. 11.07 § 4" :
  barred1107 (brady filed) = false

#claim "The Brady ground is open to a decision on the merits" :
  screen1107 (brady filed) = .merits

#claim "The gunshot-residue ground is not barred by art. 11.07 § 4" :
  barred1107 (residue filed) = false

#claim "The actual-innocence ground is open to a decision on the merits" :
  screen1107 (innocence filed) = .merits

end Cases.C2947079
