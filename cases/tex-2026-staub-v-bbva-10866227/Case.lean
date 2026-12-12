import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C10866227

#date "the borrower gave notice of the billing error" (date 2020 12 2)

/-- A promotional interest rate, not honoured and not corrected within 60 days. -/
def rateBreach : Failure :=
  { noticeGiven := date 2020 12 2, breaksConstitutionalTerm := false,
    daysSinceNotice := 90, correctedAfterDays := none }

#rules rateBreach

#claim "No forfeiture for the uncorrected breach of the interest-rate term" :
  forfeits rateBreach = some false

#rejected "Young: any breach not corrected within 60 days forfeits principal and interest" :
  forfeits rateBreach = some true

end Cases.C10866227
