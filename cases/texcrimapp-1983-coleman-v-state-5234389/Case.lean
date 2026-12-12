import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C5234389

#date "the statement was made (25 or 26 February 1980)" (date 1980 2 25)
def made : Day := date 1980 2 25

/-- To Detective Mikeal, in custody, never reduced to writing or recorded;
offered in rebuttal to impeach. -/
def toDetective : Statement :=
  { custody := { formallyArrested := true },
    offeredFor := .impeachment }

#rules toDetective made

#claim "Not admissible even for the purpose of impeachment" :
  admissibleOn made toDetective = false

#claim "Barred by art. 38.22 § 3 (no recording), not by § 5" :
  barsOn made toDetective = [.notRecorded]

#rejected "Trial court: admissible to impeach under art. 38.22 § 5" :
  statutoryBars made toDetective = []

end Cases.C5234389
