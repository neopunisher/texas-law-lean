import TxLaw.Cases.Harness
import TxLaw.Rules.BC.DtpaDamagesAndNotice
open TxLaw.Rules TxLaw.Cases

/-! Donwerth v. Preston II Chrysler-Dodge, Inc., 775 S.W.2d 634 (Tex. 1989).
The facts of `case.md`, formalized. -/

namespace Cases.C2455468

#date "the sale and the DTPA claim (March 1983)" (date 1983 3 1)

/-- The jury did not find the misrepresentation was made knowingly. -/
def found : BC.DtpaDamagesAndNotice.MentalState := .none

def consumerPrevails : Bool := false
/-- "As a matter of law, the Donwerths' claim was not groundless." -/
def groundless : Bool := false
/-- No court found bad faith. -/
def courtBadFaith : Bool := false
/-- The jury's answer, which the court held was not the jury's to give. -/
def juryBadFaith : Bool := true
/-- Not found, and not preserved. -/
def harassment : Bool := false

/-- The sale, March 1983. -/
def accrued : Day := date 1983 3 1
/-- The counterclaim: day not stated; before the 1987 court of appeals decision. -/
def filed : Day := date 1985 1 1

#rules found accrued filed consumerPrevails groundless courtBadFaith harassment

#claim "No attorney's fees to Preston II" :
  BC.DtpaDamagesAndNotice.feeAwardsOn accrued filed consumerPrevails groundless courtBadFaith
    harassment = some []

#claim "Even with the jury's bad-faith answer, a suit that is not groundless carries no fees on that ground" :
  BC.DtpaDamagesAndNotice.feeAwardsOn accrued filed consumerPrevails groundless juryBadFaith
    harassment = some []

#claim "A court finding of harassment alone gives the defendant fees" :
  BC.DtpaDamagesAndNotice.feeAwardsOn accrued filed consumerPrevails groundless courtBadFaith
    true = some [BC.DtpaDamagesAndNotice.Party.defendant]

end Cases.C2455468
