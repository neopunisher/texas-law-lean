import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1980-thornton-v-state-1514834/case.md`. -/

namespace Cases.C1514834

#date "the plea of guilty" (date 1977 12 7)
def pleaded : Day := date 1977 12 7

def elements : List String :=
  ["passed the writing to Epley", "the writing was forged", "knew it was forged",
   "intent to defraud and harm"]

/-- Confession of forgery "by making". -/
def confession : Evidence :=
  { form := .swornConfession,
    covers := ["the writing was forged", "knew it was forged", "intent to defraud and harm"] }

def plea : Evidence := { form := .pleaItself, covers := elements }

def thornton : Conviction := { elements := elements, evidence := [plea, confession] }

#rules thornton pleaded

#claim "The evidence does not support the conviction for forgery by passing" :
  evidenceSatisfied thornton pleaded = false

#claim "Only the passing is left unproved" :
  unproved elements thornton.evidence thornton.consent pleaded = ["passed the writing to Epley"]

end Cases.C1514834
