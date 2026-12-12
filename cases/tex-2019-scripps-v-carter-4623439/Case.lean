import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2019-scripps-v-carter-4623439/case.md`, formalized. -/

namespace Cases.C4623439

#date "the trial court denied the second motion for summary judgment (date not stated)" (date 2013 6 1)

/-- The denial of the newspaper's second motion for summary judgment, after a
first interlocutory appeal; the motion raised new grounds. -/
def secondDenial : Order :=
  { signed := date 2013 6 1, actionFiled := date 2009 1 1, motion := .summaryJudgment,
    movant := .media, grounds := { mediaFreeSpeech := true }, outcome := .denied }

#rules secondDenial

#claim "The denial of the newspaper's second motion is appealable under § 51.014(a)(6)" :
  subdivisions secondDenial = [6]

#rejected "Carter: § 51.014 authorizes no second interlocutory appeal, so there is no jurisdiction" :
  appealableByRight secondDenial = false

end Cases.C4623439
