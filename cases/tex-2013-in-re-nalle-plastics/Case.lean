import TxLaw.Cases.Harness
import TxLaw.Rules.CP.SupersedeasSecurityCap
open TxLaw.Rules TxLaw.Cases

/-! In re Nalle Plastics Family Ltd. Partnership, 406 S.W.3d 168 (Tex. 2013),
No. 11-0903. The facts of `case.md`, formalized. -/

namespace Cases.InReNallePlastics

-- The judgment's signing date is not stated (court of appeals 2011); 1 June 2011 assumed.
#date "the judgment was signed (not stated; assumed)" (date 2011 6 1)

/-- The judgment: $132,661 actual damages, $150,000 attorney's fees, interest
and costs (amounts not stated, entered as zero). The fees are entered as `other`:
neither compensatory damages nor costs. -/
def judgment : CP.SupersedeasSecurityCap.Judgment :=
  { compensatory := 132_661_00, appealInterest := 0, costs := 0, other := 150_000_00 }

#rules judgment

#claim "Supreme Court: the security excludes the $150,000 attorney's fees" :
  CP.SupersedeasSecurityCap.a judgment = 132_661_00

#rejected "Court of appeals and trial court (reversed): the security must include the fees" :
  CP.SupersedeasSecurityCap.a judgment = 132_661_00 + 150_000_00

end Cases.InReNallePlastics
