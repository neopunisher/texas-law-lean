import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2013-state-v-betts-2948317/case.md`, formalized. -/

namespace Cases.C2948317

#date "the dogs were seized" (date 2011 4 27)
def obtained : Day := date 2011 4 27

/-- Dogs seen from the street, then seized from the fenced backyard without
warrant, consent or emergency. -/
def backyardSeizure : Evidence :=
  { act := .homeSearch, consent := false, emergency := false, plainView := true,
    accusedOwnInterest := true }

#rules backyardSeizure obtained

#claim "The evidence seized from the backyard is excluded" :
  excludedOn obtained backyardSeizure = true

end Cases.C2948317
