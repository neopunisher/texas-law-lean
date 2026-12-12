import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2017-city-of-magnolia-v-smedley-5449394/case.md`,
formalized. -/

namespace Cases.C5449394

#date "the trial court denied the motion for summary judgment" (date 2015 7 27)

/-- The first motion: a Rule 91a motion to dismiss and plea to the jurisdiction,
denied in part on June 15, 2015. -/
def plea : Order :=
  { signed := date 2015 6 15, actionFiled := date 2014 1 1, motion := .pleaToJurisdiction,
    movant := .municipalDevelopmentCorporation,
    grounds := { governmentalImmunity := true, justiciability := true }, outcome := .denied }

/-- The second: an evidence-based motion for summary judgment on immunity and
redressability, denied July 27, 2015. -/
def summaryJudgment : Order :=
  { plea with signed := date 2015 7 27, motion := .summaryJudgment }

#rules summaryJudgment

#claim "The denial of the plea to the jurisdiction is appealable under § 51.014(a)(8)" :
  subdivisions plea = [8]

#claim "The denial of the summary-judgment motion is also appealable under § 51.014(a)(8)" :
  subdivisions summaryJudgment = [8]

#claim "The Supreme Court may decide whether the court of appeals had jurisdiction" :
  mayDecideAppealsCourtsJurisdiction false = true

end Cases.C5449394
