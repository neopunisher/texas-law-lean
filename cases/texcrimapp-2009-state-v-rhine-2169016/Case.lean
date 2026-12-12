import TxLaw.Cases.Harness
import TxLaw.Rules.WA.CleanAirActOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.WA.CleanAirActOffenses

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2169016

#date "the offense was committed (the fire in Northlake)" (date 2005 7 8)

/-- The conduct as the information alleges it: intentionally or knowingly
burning crossties, fiberglass, tires and PVC pipe outdoors in violation of a
rule adopted under Health and Safety Code ch. 382 (30 TAC § 111.201). -/
def alleged : Conduct := { mental := .knowing, violatesListed := true }

/-- Rhine is a natural person. -/
def rhine : Defendant := .individual

#rules alleged rhine (Offense.s7177)

#claim "The information alleges an offense under Water Code § 7.177(a)(5)" :
  s7177a alleged = true

#claim "Punishable by up to 180 days in jail (§ 7.187(2)(C))" :
  confCap .s7177 rhine false = some (.days 180)

#claim "Fine of not less than $1,000 or more than $50,000 (§ 7.187(1)(B), quoted as the offense's punishment)" :
  fineRange .s7177 rhine false = ⟨1_000_00, 50_000_00⟩

end Cases.C2169016
