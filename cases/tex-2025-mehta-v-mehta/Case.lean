import TxLaw.Cases.Harness
import TxLaw.Rules.FA.SpousalMaintenance
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2025-mehta-v-mehta/case.md`, formalized. -/

namespace Cases.MehtaVMehta

#date "the final divorce decree ordering maintenance (December 2021)" (date 2021 12 1)

/-- Hannah Mehta, as the Supreme Court found the record supports. -/
def hannah : FA.SpousalMaintenance.Facts :=
  { married := { years := 21, days := 0 },
    lacksSufficientProperty := true,
    violenceOffense := false, offenseTiming := .otherTime,
    incapacitatingDisability := false,
    lacksAbilityToEarn := false,
    custodianOfDisabledChild := true }

/-- The same facts as the court of appeals found them: no legally sufficient
evidence that she would lack sufficient property. -/
def hannahCoa : FA.SpousalMaintenance.Facts := { hannah with lacksSufficientProperty := false }

#rules hannah

#claim "Hannah is eligible for spousal maintenance under § 8.051(2)(C) (Supreme Court)" :
  FA.SpousalMaintenance.s51_2C hannah = true ∧ FA.SpousalMaintenance.eligible hannah = true

#rejected "Court of appeals (reversed): Hannah was not eligible for maintenance under § 8.051" :
  FA.SpousalMaintenance.eligible hannah = false

#claim "On the court of appeals' view of the property evidence, she was not eligible" :
  FA.SpousalMaintenance.eligible hannahCoa = false

end Cases.MehtaVMehta
