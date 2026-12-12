import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2007-ex-parte-roemer-1615745/case.md`, formalized. -/

namespace Cases.C1615745

#date "the offense was committed (the day Roemer was charged with DWI; see case.md)" (date 2003 5 8)
def committed : Day := date 2003 5 8

/-- The 1990 conviction for involuntary manslaughter under former § 19.05(a)(2).
It is not a conviction under § 49.08 (`s4908 := false`); former § 49.09(f) let it
be used however old (`alwaysUsable`). Only the year is given. -/
def p1990 : PE.DwiGrading.Prior :=
  { committed := date 1990 1 1, judgment := date 1990 1 1, s4908 := false, alwaysUsable := true }

/-- DWI in 2003 with that one prior. -/
def dwi : PE.DwiGrading.Case := { offense := .dwi, priorOther := 1, record := [p1990] }

/-- The contrast the court draws: the same prior, had it been a § 49.08
(intoxication manslaughter) conviction, which § 49.09(b)(1) names. -/
def dwiAfter4908 : PE.DwiGrading.Case :=
  { offense := .dwi, priorManslaughter := 1, record := [{ p1990 with s4908 := true }] }

#rules dwi committed

#claim "One prior that is not under § 49.08: Class A misdemeanor under § 49.09(a)" :
  PE.DwiGrading.gradeOn committed dwi = some .classA

#claim "It is § 49.09(a) that applies, and not (b)(2), which needs two" :
  PE.DwiGrading.s4909aOn committed dwi = some true ∧
  PE.DwiGrading.s4909b2On committed dwi = some false

#claim "The § 49.09(a) minimum term is 30 days" : PE.DwiGrading.minHours dwi = 720

#claim "Class A carries at most one year, so the four-year sentence is illegal" :
  maxConfinement .classA = .years 1

#claim "Had the prior been one intoxication manslaughter conviction, § 49.09(b)(1) would make a felony" :
  PE.DwiGrading.gradeOn committed dwiAfter4908 = some .third

#rejected "The plea and sentence set aside: felony DWI on the one 1990 prior" :
  PE.DwiGrading.gradeOn committed dwi = some .third

end Cases.C1615745
