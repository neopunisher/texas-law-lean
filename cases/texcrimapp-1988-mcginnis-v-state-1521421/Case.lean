import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1988-mcginnis-v-state-1521421/case.md`, formalized. -/

namespace Cases.C1521421

def committed : Day := date 1984 10 18
#date "the jeans were taken (18 October 1984)" committed

/-- Twelve pairs of jeans worth at least $200 and less than $750, with both
alleged prior theft convictions. -/
def asIndicted : Theft.Facts := { value := 200_00, priorTheftConvictions := 2 }

/-- The same without the void 1977 conviction. -/
def proved : Theft.Facts := { asIndicted with priorTheftConvictions := 1 }
/-- The top of the pleaded value range. -/
def provedHigh : Theft.Facts := { proved with value := 749_99 }

#rules proved

#claim "With both prior theft convictions the theft is a felony" :
  (Theft.grade asIndicted).isFelony = true

#claim "With both priors it is a felony of the third degree (former § 31.03(d)(4)(C))" :
  Theft.grade asIndicted = .third

#claim "Without the void prior only misdemeanor theft remains (transfer to a misdemeanor court)" :
  (Theft.grade proved).isMisdemeanor = true ∧ (Theft.grade provedHigh).isMisdemeanor = true

#rejected "Jury verdict: felony theft on the facts left after the void prior" :
  (Theft.grade proved).isFelony = true ∨ (Theft.grade provedHigh).isFelony = true

end Cases.C1521421
