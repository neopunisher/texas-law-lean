import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2020-ex-parte-rodgers-4743406/case.md`, formalized. -/

namespace Cases.C4743406

#date "the offense was committed" (date 2017 3 9)
def committed : Day := date 2017 3 9

/-- DWI with two prior DWI convictions of 10 November 1999: F-9652378-IW, as
alleged, and F-9949146-HW, which the habeas record shows could have replaced the
non-existent F-9652378-HW. -/
def dwi : PE.DwiGrading.Case := { offense := .dwi, priorOther := 2 }

/-- The one remaining punishment-enhancement allegation, the felony DWI of
9 July 2008 (F-0717649-R). § 12.42(a) reads only that it is a felony; the
offense date is not given and the conviction date stands in. -/
def p2008 : PE.RepeatFelonyOffenders.Prior := { kind := .other, offenseDay := day 2008 7 9 }

/-- The third-degree felony DWI, with that previous felony. -/
def felony : PE.RepeatFelonyOffenders.Facts := { grade := .third, priors := [p2008] }

#rules dwi committed
#rules felony committed

#claim "With the substitute 1999 conviction, the DWI is a third-degree felony" :
  PE.DwiGrading.gradeOn committed dwi = some .third

#claim "With one more felony DWI, punishment is properly that of a second-degree felony" :
  PE.RepeatFelonyOffenders.punishmentOn committed felony = some (.forGrade .second)

#claim "The 15 years assessed is within the second-degree range" :
  PE.RepeatFelonyOffenders.noShorter (maxConfinement .second) (.years 15) = true ∧
  PE.RepeatFelonyOffenders.noShorter (.years 15) (minConfinement .second) = true

#claim "Two convictions, one of them held for § 12.42, do not reach a felony: three were needed" :
  PE.DwiGrading.gradeOn committed
    { offense := .dwi, priorOther := PE.DwiGrading.availableUnder4909 2 1 } = some .classA

#rejected "Applicant: on a valid record the offense could be only a misdemeanor DWI" :
  PE.DwiGrading.gradeOn committed dwi = some .classA

end Cases.C4743406
