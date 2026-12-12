import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2011-roccaforte-v-jefferson-county-2541563/case.md`,
formalized. -/

namespace Cases.C2541563

#date "the trial court signed the order (stand-in)" (date 2008 1 1)

/-- Local Gov't Code § 89.0041: written notice by the 30th business day after
suit is filed. -/
def postSuitNotice : Requirement :=
  { inStatute := true, required := true, dueBeforeSuit := false }

def signedOn : Day := date 2008 1 1

/-- The order granting the County's jurisdictional plea. -/
def order : Order :=
  { signed := date 2008 1 1, actionFiled := date 2005 1 1, motion := .pleaToJurisdiction,
    movant := .county, grounds := { governmentalImmunity := true }, outcome := .granted }

#rules postSuitNotice
#rules order

#claim "The order granting the County's plea was appealable under § 51.014(a)(8)" :
  subdivisions { order with signed := signedOn } = [8]

#claim "Roccaforte's interlocutory appeal stayed all other proceedings in the trial court" :
  b_staysAll { order with signed := signedOn } = true

#claim "The post-suit notice requirement of § 89.0041 is not jurisdictional" :
  jurisdictional postSuitNotice true (date 2011 4 29) = false

#rejected "County: § 311.034 makes the § 89.0041 notice jurisdictional" :
  jurisdictional postSuitNotice true (date 2011 4 29) = true

end Cases.C2541563
