import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2016-wood-v-hsbc-5447551/case.md`, formalized. -/

namespace Cases.C5447551

open TxLaw.Rules.CP.CivilLimitations

#date "the suit was filed" (date 2012 7 9)

/-- Quiet title against the home-equity lien, counted from closing. -/
def quietTitle : Facts :=
  { claim := { action := .quietTitleInvalidHomesteadLien }, start := date 2004 7 2 }

def filed : Day := date 2012 7 9

#rules quietTitle

#claim "The quiet-title claim filed on 9 July 2012 was not barred" :
  timely quietTitle filed = some true

#rejected "REVERSED (court of appeals): the four-year residual statute barred the claim" :
  timely quietTitle filed = some false

end Cases.C5447551
