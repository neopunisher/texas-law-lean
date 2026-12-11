import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2021-ex-parte-hill/case.md`, formalized. -/

namespace Cases.HillCase

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

/-- 2000 aggravated sexual assault of a child (§ 22.021), listed in
§ 12.42(c)(2)(B) and in art. 42A.054(a). Vacated in 2018. Days assumed. -/
def asa2000 : Prior := { kind := .other, offenseDay := old 1999 1 1, daysToFinal := 365, aggravated := true }
/-- The felony theft conviction the court calls the "replacement" conviction.
Its dates are not in the opinion. -/
def theft : Prior := { kind := .other }

#date "the indecency offense was committed (2007; day not in the opinion)" (date 2007 1 1)

/-- Indecency with a child by contact, § 21.11(a)(1): second degree, and listed
in § 12.42(c)(2)(A)(i). -/
def indecencyAsSentenced : Facts := { grade := .second, c2A := true, c2B := true, priors := [asa2000] }
def indecencyNow : Facts := { grade := .second, c2A := true, c2B := false, priors := [theft] }

#rules indecencyAsSentenced
#rules indecencyNow

#claim "As sentenced in 2012: indecency punished in the first-degree range under § 12.42(b)" :
  punishment indecencyAsSentenced = .forGrade .first

#claim "CCA: the actual criminal history (felony theft) supports the first-degree range for indecency" :
  punishment indecencyNow = .forGrade .first

#date "the sexual-assault offense was committed (2008; day not in the opinion)" (date 2008 1 1)

/-- Sexual assault of a child, § 22.011(a)(2): second degree, listed in (c)(2)(A). -/
def assaultAsSentenced : Facts := { grade := .second, c2A := true, c2B := true, priors := [asa2000] }
def assaultUnenhanced : Facts := { grade := .second, c2A := true }
def assaultNow : Facts := { grade := .second, c2A := true, c2B := false, priors := [theft] }

#rules assaultAsSentenced
#rules assaultNow

#claim "As sentenced in 2012: automatic life for sexual assault of a child under § 12.42(c)(2)" :
  punishment assaultAsSentenced = .life

#claim "CCA: without the vacated enhancement the range is that of a second-degree felony" :
  punishment assaultUnenhanced = .forGrade .second

#claim "CCA: the actual criminal history cannot support the automatic life sentence" :
  punishment assaultNow ≠ .life

end Cases.HillCase
