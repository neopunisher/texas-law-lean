import TxLaw.Cases.Harness
import TxLaw.Rules.BC.DtpaDamagesAndNotice
open TxLaw.Rules TxLaw.Cases

/-! Melody Home Manufacturing Co. v. Barnes, 741 S.W.2d 349 (Tex. 1987).
The facts of `case.md`, formalized. -/

namespace Cases.C1730755

#date "the repairs (about 1982; day not stated)" (date 1982 6 1)

/-- $3,100 actual damages; knowing breach of the implied warranty of
workmanlike repair. -/
def barnes : BC.DtpaDamagesAndNotice.Findings :=
  { economic := 3_100_00, state := .knowing }

#rules barnes

#claim "The $5,000 discretionary damages is within what the knowing finding allows" :
  5_000_00 ≤ BC.DtpaDamagesAndNotice.additional barnes

#claim "The affirmed judgment's $10,100 ($3,100 actual + $2,000 doubling + $5,000 discretionary) is within § 17.50(b)(1)" :
  3_100_00 + 2_000_00 + 5_000_00 ≤ BC.DtpaDamagesAndNotice.maxAward barnes

end Cases.C1730755
