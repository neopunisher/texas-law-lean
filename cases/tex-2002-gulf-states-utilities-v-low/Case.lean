import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ProportionateResponsibility
import TxLaw.Rules.BC.DtpaDamagesAndNotice
open TxLaw.Rules TxLaw.Cases

/-! Gulf States Utilities Co. v. Low, 79 S.W.3d 561 (Tex. 2002), No. 00-1249.
The facts of `case.md`, formalized. -/

namespace Cases.GulfStatesUtilitiesVLow

-- Suit filed before 1 September 1995 (the opinion applies "pre-1995 DTPA" law);
-- the exact day is not stated, so the last possible day is used.
#date "the suit was filed (before 1 Sept 1995; day not stated)" (date 1995 8 31)

/-! ### Negligence: Civil Practice and Remedies Code ch. 33 -/

/-- GSU, found 60% responsible. -/
def gsu : CP.ProportionateResponsibility.Defendant := { pct := 60 }

/-- As the Supreme Court took the verdict: $20,000 past mental anguish; the $100
food-spoilage finding had no evidence, the $5,000 psychological-treatment finding
was set aside by the trial court. Low 40%. -/
def negligence : CP.ProportionateResponsibility.Case :=
  { damages := 20_000_00, claimant := 40, defendants := [gsu] }

#rules negligence gsu

#claim "Supreme Court: Low recovers $12,000 (mental anguish reduced by his 40%)" :
  CP.ProportionateResponsibility.s012 negligence = 12_000_00

#claim "Low (40%) is not barred by § 33.001" :
  CP.ProportionateResponsibility.s001 negligence = false

/-- The trial court's judgment counted the $100 food award too. -/
def negligenceTrial : CP.ProportionateResponsibility.Case :=
  { damages := 20_100_00, claimant := 40, defendants := [gsu] }

#rejected "Trial court (reversed in part): Low recovers $12,100" :
  CP.ProportionateResponsibility.s012 negligenceTrial = 12_100_00

/-! ### DTPA: Business & Commerce Code § 17.50(b)(1) -/

/-- No "knowingly" finding was submitted; no evidence supported any economic
DTPA damages; mental anguish $20,000. -/
def dtpa : BC.DtpaDamagesAndNotice.Findings :=
  { economic := 0, mentalAnguish := 20_000_00, state := .none }

#rules dtpa

#claim "Supreme Court: no DTPA mental-anguish damages without a knowing finding" :
  BC.DtpaDamagesAndNotice.b1MentalAnguish dtpa = 0

#claim "Supreme Court: the verdict will not permit a recovery of DTPA damages" :
  BC.DtpaDamagesAndNotice.b1Actual dtpa = 0

/-- The court of appeals deemed a "knowingly" finding under Rule 279 and awarded
the mental anguish under the DTPA. -/
def dtpaDeemed : BC.DtpaDamagesAndNotice.Findings :=
  { economic := 0, mentalAnguish := 20_000_00, state := .knowing }

#claim "Court of appeals (reversed on Rule 279, not on the arithmetic): with a deemed knowing finding the $20,000 mental anguish is DTPA damages" :
  BC.DtpaDamagesAndNotice.b1MentalAnguish dtpaDeemed = 20_000_00

end Cases.GulfStatesUtilitiesVLow
