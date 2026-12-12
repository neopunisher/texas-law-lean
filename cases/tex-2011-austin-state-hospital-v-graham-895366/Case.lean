import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2011-austin-state-hospital-v-graham-895366/case.md`,
formalized. -/

namespace Cases.C895366

#date "the trial court signed the order (year not stated)" (date 2009 6 1)

/-- The order denying the Doctors' motions to dismiss under § 101.106(a), (e). -/
def doctorsOrder : Order :=
  { signed := date 2009 6 1, actionFiled := date 2008 1 1, motion := .dismissal,
    movant := .publicServant, grounds := { individualImmunity := true },
    outcome := .denied }

/-- Graham sued the Hospital and two of its employees together; the Hospital
moved to dismiss the employees. -/
def election : CP.CommonClaims.ElectionFacts :=
  { filed := date 2008 1 1, sued := .bothAtOnce, unitMovedToDismiss := true }

#rules doctorsOrder
#rules election

#claim "The Doctors may appeal the denial under § 51.014(a)(5), though the motion was not one for summary judgment" :
  subdivisions doctorsOrder = [5]

#rejected "Court of appeals: a § 101.106(e) motion to dismiss is neither vehicle (a)(5) or (a)(8) names, so no interlocutory appeal" :
  appealableByRight doctorsOrder = false

#claim "The Supreme Court has jurisdiction to determine the court of appeals' jurisdiction" :
  mayDecideAppealsCourtsJurisdiction false = true

#claim "The Doctors were entitled to dismissal once the Hospital moved under § 101.106(e)" :
  CP.CommonClaims.employeeDismissed election = true

end Cases.C895366
