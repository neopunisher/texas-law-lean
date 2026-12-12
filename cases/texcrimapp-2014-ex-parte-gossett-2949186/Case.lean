import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2014-ex-parte-gossett-2949186/case.md`, formalized. -/

namespace Cases.C2949186

#date "the applications were filed" (date 2014 1 1)
def filed : Day := date 2014 1 1

/-- -05: the two-year sentence has discharged, no collateral consequence raised. -/
def writ05 (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, inCustody := false, collateralConsequence := false }

/-- Filing day of the later application. -/
def later : Day := date 2015 1 1

/-- Footnote 1: a later application raising collateral consequences. -/
def refiled (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, inCustody := false, collateralConsequence := true,
    priors := [{ filed := date 2014 1 1, result := .dismissed }] }

#rules (writ05 filed)

#claim "The -05 application fails for lack of confinement" :
  CR.HabeasCorpus.screen1107 (writ05 filed) = .noConfinement

#claim "The -05 application is dismissed" :
  (CR.HabeasCorpus.screen1107 (writ05 filed)).dismisses = true

#claim "A later application will not be barred by art. 11.07 § 4" :
  CR.HabeasCorpus.barred1107 (refiled later) = false

#claim "Raising collateral consequences, he may be heard" :
  CR.HabeasCorpus.screen1107 (refiled later) = .merits

end Cases.C2949186
