import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2012-loaisiga-v-cerda-5282933/case.md`, formalized. -/

namespace Cases.C5282933

#date "the trial court signed the order denying the motions (date not stated)" (date 2010 1 15)

/-- The denial of the motions to dismiss under § 74.351: reports had been served,
and no extension was granted. -/
def denial : Order :=
  { signed := date 2010 1 15, actionFiled := date 2009 6 1, motion := .healthCareDismissal,
    outcome := .denied, reportServed := true }

/-- The petition for review, without any conflict among the courts of appeals. -/
def noConflict : Review :=
  { orderSigned := date 2010 1 15, actionFiled := date 2009 6 1, interlocutory := true,
    under51_014a := subdivisions denial }

/-- The same, with the conflict the Court identified: this court of appeals held
a groping claim is not a health care liability claim; *Vanderwerff v. Beathard*
(Dallas 2007) held a like claim against a chiropractor is one. -/
def review : Review := { noConflict with conflict := some { inconsistent := true } }

/-- Dr. Kilgore's report: served within 120 days, states that the claims have
merit and concerns Dr. Loaisiga; it names no standard of care and says only that
the acts "harmed the plaintiffs". -/
def kilgore : CP.CommonClaims.Report :=
  { served := date 2009 9 3, statesStandard := false, explainsCausation := false }

/-- The motion as it goes back on remand, if § 74.351 applies: objections made,
no extension yet granted. -/
def motion : CP.CommonClaims.ReportCase :=
  { claim := { defendant := .physician, duringPatientCare := true },
    filed := date 2009 6 1, reports := [kilgore], objected := some (date 2009 9 20),
    decided := date 2010 1 15 }

#rules denial
#rules review
#rules motion

#claim "The denial is appealable under § 51.014(a)(9)" : subdivisions denial = [9]

#claim "An interlocutory appeal under (a)(9) is ordinarily final in the court of appeals" :
  finalInCourtOfAppeals noConflict = true

#claim "The Supreme Court has jurisdiction because the courts of appeals hold differently" :
  supremeCourtHasJurisdiction review = true

#claim "The deficient reports do not require dismissal: an extension to cure may be considered" :
  CP.CommonClaims.dispose motion = .extensionAvailable

#rejected "Dr. Loaisiga: the deficiencies in the reports require dismissal of the claims" :
  CP.CommonClaims.dispose motion = .dismissedWithFees

end Cases.C5282933
