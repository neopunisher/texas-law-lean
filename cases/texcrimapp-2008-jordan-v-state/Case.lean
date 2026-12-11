import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstanceDelivery
open TxLaw.Rules TxLaw.Cases

/-! Jordan v. State, 256 S.W.3d 286 (Tex. Crim. App. 2008). See case.md. -/

namespace Cases.JordanVState

#date "the offense was committed (not stated; on or before 2001)" (date 2001 1 1)
def committed : Day := date 2001 1 1

open HS.ControlledSubstanceDelivery in
def offense : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg1, conduct := .possessWithIntent, weight := 988_760, childPresent := false }

#rules offense committed

#claim "988.76 grams of cocaine with intent to deliver falls under § 481.112(f)" :
  HS.ControlledSubstanceDelivery.subOn committed offense.group offense.weight = some .f

#claim "Unenhanced range: life, or 15 to 99 years (§ 481.112(f))" :
  (HS.ControlledSubstanceDelivery.punishedAsOn committed offense).map (·.min) = some (.years 15) ∧
  (HS.ControlledSubstanceDelivery.punishedAsOn committed offense).map (·.max) = some .life

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 481.112–481.114 as in force from 1 September 1994 (version v1994)" :
  HS.ControlledSubstanceDelivery.versionOn committed = some .v1994

end Cases.JordanVState
