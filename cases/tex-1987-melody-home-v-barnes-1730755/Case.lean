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

/-- The repairs, about 1982. -/
def accrued : Day := date 1982 6 1
/-- Filing day not stated; before the 1986 court of appeals decision. -/
def filed : Day := date 1983 1 1

#rules barnes accrued filed

#disputed "The $5,000 discretionary damages is within what the knowing finding allows"
  "The 1979 § 17.50(b)(1) lets the trier of fact award 'not more than three times the amount of actual damages in excess of $1,000'. Counted as a total, as Jim Walter Homes v. Valencia, 690 S.W.2d 239, 241 (Tex. 1985), read it, that is $6,300 on the $2,100 excess: $4,200 beyond the actual damages, and $9,300 in all with the $2,000 doubling. Melody Home decided whether the breach was actionable and did not discuss the amount; only the additive reading (at most $11,400) gives the judgment (open question multipleIsTotalOrAdditional)." :
  5_000_00 ≤ (BC.DtpaDamagesAndNotice.discretionaryOn accrued filed barnes).getD 0

#disputed "The affirmed judgment's $10,100 ($3,100 actual + $2,000 doubling + $5,000 discretionary) is within § 17.50(b)(1)"
  "The 1979 § 17.50(b)(1) lets the trier of fact award 'not more than three times the amount of actual damages in excess of $1,000'. Counted as a total, as Jim Walter Homes v. Valencia, 690 S.W.2d 239, 241 (Tex. 1985), read it, that is $6,300 on the $2,100 excess: $4,200 beyond the actual damages, and $9,300 in all with the $2,000 doubling. Melody Home decided whether the breach was actionable and did not discuss the amount; only the additive reading (at most $11,400) gives the judgment (open question multipleIsTotalOrAdditional)." :
  3_100_00 + 2_000_00 + 5_000_00 ≤
    (BC.DtpaDamagesAndNotice.maxAwardOn accrued filed barnes).getD 0

end Cases.C1730755
