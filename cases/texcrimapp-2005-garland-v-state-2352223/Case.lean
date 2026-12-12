import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! Garland v. State, No. PD-1231-04 (Tex. Crim. App. 2005). See case.md. -/

namespace Cases.C2352223

open TxLaw.Rules.PE.RepeatFelonyOffenders

#date "the offense was committed (not stated; before the December 2001 indictment)" (date 2001 6 1)
def committed : Day := date 2001 6 1

/-- The 12 August 1992 general court-martial conviction for rape, alleged in the
second enhancement paragraph and pleaded "true". -/
def courtMartial : Prior := { kind := .other }

/-- What was left to be shown after the State abandoned the "substantially
similar elements" part of the paragraph: a previous felony, not a listed
out-of-state offense for § 12.42(c)(2). -/
def abandoned : Facts :=
  { grade := .second, c2A := true, c2AListedSince := date 1997 9 1,
    c2B := false, priors := [courtMartial] }

/-- The paragraph as indicted: the previous offense also has elements
substantially similar to § 22.011. -/
def asIndicted : Facts :=
  { abandoned with c2B := true, c2BListedSince := date 1997 9 1 }

#rules abandoned
#rules asIndicted

#claim "Sexual assault with the prior used only as a repeat paragraph is punished as a first degree felony" :
  punishmentOn committed abandoned = some (.forGrade .first)

#claim "25 years lies within the first degree range (5 to 99 years or life), so the sentence was lawful" :
  (punishmentOn committed abandoned = some (.forGrade .first)) ∧
    noShorter (.years 25) (minConfinement .first) = true ∧
    noShorter (maxConfinement .first) (.years 25) = true

#claim "With the substantially-similar allegation, § 12.42(c)(2) would have required life (footnote 1)" :
  punishmentOn committed asIndicted = some .life

#rejected "Court of appeals (reversed): 25 years was below the life § 12.42(c)(2) required, so void" :
  punishmentOn committed abandoned = some .life

#claim "Governed by §§ 12.35, 12.42 as in force from 1 September 1997 (version v1997)" :
  versionOn committed = some .v1997

end Cases.C2352223
