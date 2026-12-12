import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C2456086

#date "the pleas were taken (stand-in; not stated)" (date 1972 1 1)
def pleaDay : Day := date 1972 1 1

/-- The court asked about force and fear, not about promises or persuasion; his
own attorney then asked about hope of probation or parole, before judgment. -/
def state : PleaState :=
  { askedAboutFear := true, askedAboutPersuasion := false, persuasionShownOtherwise := true }

#rules state pleaDay

#claim "Sufficient compliance: the pleas could be received" :
  mayAcceptPlea state pleaDay = true

end Cases.C2456086
