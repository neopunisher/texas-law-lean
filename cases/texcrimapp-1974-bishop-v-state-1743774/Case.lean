import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1974-bishop-v-state-1743774/case.md`. -/

namespace Cases.C1743774

#date "the pleas of guilty (year only is inferred)" (date 1973 6 1)
def pleaded : Day := date 1973 6 1

def elements : List String :=
  ["assault or violence", "took the property", "intent to appropriate it"]

def confession : Evidence := { form := .liveTestimony, covers := elements }

def bishop : Conviction :=
  { elements := elements
    evidence := [confession]
    consent := { waivedConfrontation := false, toOralStipulation := false, toDocuments := false,
                 courtApprovedInWriting := false, filed := false } }

#rules bishop pleaded

#claim "The sworn confession in open court supports each conviction (affirmed)" :
  evidenceSatisfied bishop pleaded = true

#claim "The confession needs no stipulation formalities to count" :
  counts bishop.consent pleaded confession = true

end Cases.C1743774
