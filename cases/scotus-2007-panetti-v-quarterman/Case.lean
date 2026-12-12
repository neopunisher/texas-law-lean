import TxLaw.Cases.Harness
import TxLaw.Rules.CR.NewScienceAndCompetency
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR
open TxLaw.Rules.CR.NewScienceAndCompetency (Prisoner)

/-! The facts of `cases/scotus-2007-panetti-v-quarterman/case.md`, formalized. -/

namespace Cases.ScotusPanettiVQuarterman

def motionFiled : Day := date 2003 12 10
/-- The execution date set on 31 October 2003. -/
def executionDate : Day := date 2004 2 5

#date "the art. 46.05 motion" (date 2003 12 10)

/-- What the District Court found, which the Fifth Circuit held was enough: he is
aware that he committed the murders, that he will be executed, and of the reason
the State gives. Whether he rationally understands that reason was not found.
"Imminent" in (h)(1) is not among the findings and is assumed. -/
def panetti (filed : Day) (rational : Bool) : Prisoner :=
  { motionFiled := filed, executionDate := executionDate,
    understandsToBeExecuted := true, awareOfStatedReason := true,
    rationalUnderstanding := rational }

#rules (panetti motionFiled false)

/-! ## The standard -/

#claim "Under the Fifth Circuit's standard (awareness) he is competent whether or not he rationally understands the reason" :
  ([true, false].all fun r =>
    !NewScienceAndCompetency.incompetentUnder (panetti motionFiled r) .awareness) = true

#rejected "The District Court's findings of awareness are enough to establish that he may be executed" :
  ([true, false].all fun r => NewScienceAndCompetency.mayBeExecuted (panetti motionFiled r)) = true

#claim "The findings made do not settle competence under Panetti: with a rational understanding he may be executed, without it he may not" :
  ([true, false].map fun r => NewScienceAndCompetency.mayBeExecuted (panetti motionFiled r)) = [true, false]

/-! ## The Texas proceedings of 2003 and 2004 -/

#claim "The Court of Criminal Appeals had no jurisdiction to review the denial of the motion without a hearing (January 2004)" :
  NewScienceAndCompetency.l motionFiled executionDate true .noSubstantialShowing = false

#claim "Counterfactual, not a holding: for a motion filed from 1 September 2007 a party could have had such a denial reviewed" :
  NewScienceAndCompetency.l (date 2007 9 1) (date 2008 6 1) true .noSubstantialShowing = true

/-! ## The 2014 date -/

#date "the 2014 renewed motion" (date 2014 11 14)

#claim "14 November 2014 was within the twenty days of (l-1) before the 3 December execution date" :
  NewScienceAndCompetency.l1 (date 2014 11 14) (date 2014 12 3) = true

#claim "Counterfactual, not a holding: a denial of an art. 46.05 motion filed that day could not have been reviewed" :
  NewScienceAndCompetency.l (date 2014 11 14) (date 2014 12 3) true .noSubstantialShowing = false

end Cases.ScotusPanettiVQuarterman
