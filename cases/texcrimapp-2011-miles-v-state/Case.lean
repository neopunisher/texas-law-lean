import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstanceDelivery
import TxLaw.Rules.HS.ControlledSubstancePossession
open TxLaw.Rules TxLaw.Cases

/-! Miles v. State, PD-1708-08 & PD-1709-08 (Tex. Crim. App. Dec. 7, 2011)
(Keller, P.J., dissenting). See case.md. -/

namespace Cases.MilesVState

#date "the offense was committed (not stated; before the 2008 appeal)" (date 2007 1 1)
def committed : Day := date 2007 1 1

/-- "200 to less than 400 grams" of a codeine mixture; 200 g stands for the band. -/
def weight : Nat := 200_000

def charged : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg1, conduct := .possessWithIntent, weight := weight, childPresent := false }

#rules charged committed
#rules HS.ControlledSubstancePossession.Group.pg1 weight
#rules HS.ControlledSubstancePossession.Group.pg3 weight

#claim "Penalty Group 1, 200 to 400 grams, with intent to deliver: maximum fine $100,000 (§ 481.112(e))" :
  (HS.ControlledSubstanceDelivery.punishedAsOn committed charged).map (·.fine) = some 100_000

#claim "Possession of 200 to 400 grams in Penalty Group 1 is a first degree felony (§ 481.115(e))" :
  HS.ControlledSubstancePossession.grade .pg1 weight = .first

#claim "Possession of 200 to 400 grams in Penalty Group 3 is a second degree felony (§ 481.117(d))" :
  HS.ControlledSubstancePossession.grade .pg3 weight = .second

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 481.112–481.114 as in force from 1 September 1994 (version v1994)" :
  HS.ControlledSubstanceDelivery.versionOn committed = some .v1994

end Cases.MilesVState
