import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2010-colquitt-v-brazoria-county-895262/case.md`, formalized. -/

namespace Cases.C895262

#date "the Supreme Court ruled" (date 2010 10 1)

def filed : Day := date 2006 2 25
/-- The end of the six months after the (stand-in) accident of 1 January 2006. -/
def noticePeriodEnds : Day := date 2006 7 1

/-- The § 101.101 notice, as it stood for this suit: due before suit only if
the six months had run when the suit was filed. -/
def noticeThisSuit : Requirement :=
  { inStatute := true, required := true, dueBeforeSuit := decide (noticePeriodEnds < filed) }

/-- The same requirement where the six months run before suit is filed. -/
def noticeOrdinary : Requirement :=
  { inStatute := true, required := true, dueBeforeSuit := true }

def signedOn : Day := date 2008 6 1

def order : Order :=
  { signed := date 2008 6 1, actionFiled := filed, motion := .pleaToJurisdiction,
    movant := .county, grounds := { governmentalImmunity := true }, outcome := .denied }

#rules noticeThisSuit
#rules order

#claim "The order denying the County's plea was appealable under § 51.014(a)(8)" :
  subdivisions { order with signed := signedOn } = [8]

#claim "The Tort Claims Act notice requirement is jurisdictional against a governmental unit" :
  jurisdictional noticeOrdinary true (date 2010 10 1) = true

#rejected "Court of appeals: notice before filing was a jurisdictional condition of this suit" :
  jurisdictional noticeThisSuit true (date 2010 10 1) = true

end Cases.C895262
