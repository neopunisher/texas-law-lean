import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2015-ross-v-st-lukes-2831496/case.md`, formalized. -/

namespace Cases.C2831496

#date "the trial court signed the order of dismissal (date not stated)" (date 2012 10 1)

/-- Ross, visiting a patient's room as a friend, slipped near the lobby exit
doors where the floor was being cleaned and buffed. None of the seven
considerations is shown by the record. -/
def slip : CP.CommonClaims.ClaimFacts :=
  { defendant := .healthCareProvider, safety := {} }

/-- The hospital's motion to dismiss for want of any expert report. -/
def motion : CP.CommonClaims.ReportCase :=
  { claim := slip, filed := date 2011 6 1, decided := date 2012 10 1 }

/-- The order granting that motion. -/
def dismissal : Order :=
  { signed := date 2012 10 1, actionFiled := date 2011 6 1, motion := .healthCareDismissal,
    outcome := .granted }

/-- The petition for review: this court of appeals and *Good Shepherd v. Twilley*
(Texarkana 2013) read *Williams* differently. -/
def review : Review :=
  { orderSigned := date 2012 10 1, actionFiled := date 2011 6 1, interlocutory := true,
    under51_014a := subdivisions dismissal, conflict := some { inconsistent := true } }

#rules slip
#rules motion
#rules dismissal
#rules review

#claim "A visitor's slip near the lobby exit is not a health care liability claim" :
  CP.CommonClaims.isHealthCareLiabilityClaim slip = false

#rejected "Trial court and court of appeals: it is a health care liability claim" :
  CP.CommonClaims.isHealthCareLiabilityClaim slip = true

#claim "No expert report was required" :
  CP.CommonClaims.dispose motion = .notGoverned

#claim "The Supreme Court has jurisdiction because of the conflict with Twilley" :
  supremeCourtHasJurisdiction review = true

#disputed "§ 51.014(a)(10) permits an appeal from an order granting relief sought by a motion to dismiss for failure to file an expert report"
  "(a)(10) reaches an order that 'grants relief sought by a motion under Section 74.351(l)', the challenge to a report's adequacy. A motion to dismiss because no report was served is made under § 74.351(b), and (a)(9) reaches only its denial." :
  appealableByRight dismissal = true

end Cases.C2831496
