import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte McWilliams*, 634 S.W.2d 815 (Tex. Crim. App. 1980, 1982). Facts in `case.md`. -/

namespace Cases.C1622246

#date "the rape indictment was presented (stand-in: the offense day)" (date 1975 3 21)
def presented : Day := date 1975 3 21

def rapeIndictment (d : Day) : CR.PleasAndWaivers.Charging :=
  { presented := d, defect := .missingElement, trialDay := date 1975 7 24 }

#rules (rapeIndictment presented)

#claim "The indictment's missing mental state was not forfeited by the guilty plea without objection" :
  CR.PleasAndWaivers.forfeited (rapeIndictment presented) = false

#date "the application was filed (stand-in day)" (date 1980 1 1)
def filed : Day := date 1980 1 1

def sufficiency (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, claim := { ground := .sufficiency } }

#rules (sufficiency filed)

#claim "Sufficiency of the evidence may not be attacked by habeas corpus" :
  CR.HabeasCorpus.screen1107 (sufficiency filed) = .notCognizable

end Cases.C1622246
