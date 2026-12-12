import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2189890

#date "the defendant failed to appear" (date 2004 3 25)

/-- C.C.P. arts. 22.13(a)(5) and 22.16(a). -/
def suretyRelief : Measure := .mandatorySuretyRemittitur

#rules suretyRelief

#claim "Arts. 22.13(a)(5) and 22.16(a) do not violate art. II § 1" :
  measureViolates suretyRelief = false

#rejected "Courts below: the mandatory exoneration and remittitur statutes are unconstitutional" :
  measureViolates suretyRelief = true

end Cases.C2189890
