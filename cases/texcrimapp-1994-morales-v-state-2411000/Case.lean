import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! Morales v. State, 872 S.W.2d 753 (Tex. Crim. App. 1994). See case.md. -/

namespace Cases.C2411000

open TxLaw.Rules.CR.PleasAndWaivers

#date "the plea was taken (not stated; between the 1989 codification and the 1992 appeal)" (date 1991 1 1)
def pleaDay : Day := date 1991 1 1
/-- The day of the decision, which picks the harm doctrine. -/
def decided : Day := date 1994 1 26

/-- A felony plea (aggravated possession of marihuana) under a plea bargain. -/
def plea : PleaContext := { charge := .felony, bargain := true }

/-- The deportation admonishment was never given; the record says nothing about
her citizenship, and she showed no harm. -/
def noDeportationWarning : Complaint :=
  { item := .deportation, delivery := .omitted, citizenship := .recordSilent }

#rules plea noDeportationWarning pleaDay decided

#claim "Art. 26.13(a)(4) required the deportation admonishment of this plea" :
  required plea pleaDay .deportation = true

#claim "A total failure to give it is not substantial compliance" :
  substantial noDeportationWarning = false

#claim "Reversible without any showing of harm: the reversal is affirmed" :
  review plea noDeportationWarning pleaDay decided = .reversible

#rejected "State and McCormick, P.J., dissenting: with a silent record and no harm shown, the conviction stands" :
  (review plea noDeportationWarning pleaDay decided).upheld = some true

end Cases.C2411000
