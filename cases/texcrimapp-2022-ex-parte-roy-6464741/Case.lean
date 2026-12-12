import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2022-ex-parte-roy-6464741/case.md`, formalized. -/

namespace Cases.C6464741

#date "the -07 application was filed" (date 2021 3 23)
def filed : Day := date 2021 3 23

/-- -07: false evidence at punishment. -/
def writ07 (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d,
    priors :=
      [{ filed := date 2000 1 1 },
       { filed := date 2005 1 1, result := .dismissed },
       { filed := date 2020 5 26 },
       { filed := date 2021 1 1, result := .dismissed }],
    claim :=
      { ground := .constitutional, newEvidence := true,
        factAscertainable := some (date 2020 5 11),
        pleadsViolation := true, pleadsInnocence := false } }

#rules (writ07 filed)

#claim "The -07 application is barred as subsequent" :
  CR.HabeasCorpus.screen1107 (writ07 filed) = .barred

#claim "The -07 application is dismissed" :
  (CR.HabeasCorpus.screen1107 (writ07 filed)).dismisses = true

end Cases.C6464741
