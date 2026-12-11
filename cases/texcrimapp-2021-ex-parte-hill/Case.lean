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

def committedIndecency : Day := date 2007 1 1
#date "the indecency offense was committed (2007; day not in the opinion)" committedIndecency
/-- Indecency with a child by contact, § 21.11(a)(1): second degree. H.B. 8 listed
it in § 12.42(c)(2)(A)(i) from 1 September 2007, after this offense. -/
def indecencyAsSentenced : Facts :=
  { grade := .second, c2A := true, c2AListedSince := date 2007 9 1, c2B := true, priors := [asa2000] }
def indecencyNow : Facts :=
  { grade := .second, c2A := true, c2AListedSince := date 2007 9 1, c2B := false, priors := [theft] }

#rules indecencyAsSentenced
#rules indecencyNow

#claim "As sentenced in 2012: indecency punished in the first-degree range under § 12.42(b)" :
  punishmentOn committedIndecency indecencyAsSentenced = some (.forGrade .first)

#claim "CCA: the actual criminal history (felony theft) supports the first-degree range for indecency" :
  punishmentOn committedIndecency indecencyNow = some (.forGrade .first)

-- The same facts on either side of H.B. 8 (eff. 1 Sept 2007), which listed indecency by
-- contact (§ 21.11(a)(1)) in § 12.42(c)(2)(A): the life sentence needs the later text.
#claim "The same indecency: first degree under (b) on 31 August 2007, life under (c)(2) from 1 September 2007 (H.B. 8)" :
  punishmentOn (date 2007 8 31) indecencyAsSentenced = some (.forGrade .first) ∧
  punishmentOn (date 2007 9 1) indecencyAsSentenced = some .life

def committedAssault : Day := date 2008 1 1
#date "the sexual-assault offense was committed (2008; day not in the opinion)" committedAssault
/-- Sexual assault of a child, § 22.011(a)(2): second degree, listed in
(c)(2)(A)(i) since S.B. 46 (1 September 1997). -/
def assaultAsSentenced : Facts :=
  { grade := .second, c2A := true, c2AListedSince := date 1997 9 1, c2B := true, priors := [asa2000] }
def assaultUnenhanced : Facts := { grade := .second, c2A := true, c2AListedSince := date 1997 9 1 }
def assaultNow : Facts :=
  { grade := .second, c2A := true, c2AListedSince := date 1997 9 1, c2B := false, priors := [theft] }

#rules assaultAsSentenced
#rules assaultNow

#claim "As sentenced in 2012: automatic life for sexual assault of a child under § 12.42(c)(2)" :
  punishmentOn committedAssault assaultAsSentenced = some (.life)

#claim "CCA: without the vacated enhancement the range is that of a second-degree felony" :
  punishmentOn committedAssault assaultUnenhanced = some (.forGrade .second)

#claim "CCA: the actual criminal history cannot support the automatic life sentence" :
  punishmentOn committedAssault assaultNow ≠ some (.life)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 September 1997 (version v1997)" :
  PE.RepeatFelonyOffenders.versionOn committedIndecency = some .v1997
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 September 2007 (version v2007)" :
  PE.RepeatFelonyOffenders.versionOn committedAssault = some .v2007

end Cases.HillCase
