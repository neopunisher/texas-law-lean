import TxLaw.Cases.Harness
import TxLaw.Rules.PE.EvadingArrest
open TxLaw.Rules TxLaw.Cases

/-! Hernandez v. State, PD-0176-25 (Tex. Crim. App. Dec. 19, 2025). See case.md. -/

namespace Cases.HernandezVState

#date "the offense was committed" (date 2020 3 17)

/-- As the Court of Criminal Appeals held the evidence: the State did not prove
the attempted detention was lawful (no reasonable suspicion). -/
def conduct : PE.EvadingArrest.Conduct :=
  { intentionallyFlees := true, knowsWhoPursuerIs := true, lawfulAttempt := false }

/-- As the jury and the court of appeals found it: the detention was lawful. -/
def conductBelow : PE.EvadingArrest.Conduct := { conduct with lawfulAttempt := true }

/-- Fled in a pickup truck from a peace officer; no prior evading conviction is mentioned. -/
def facts : PE.EvadingArrest.Facts :=
  { pursuer := .peaceOfficer, priorConviction := false, usedVehicle := true,
    usedWatercraft := false, sbiFromApprehension := false, deathFromApprehension := false,
    tireDeviceAgainstPursuer := false, sbiFromTireDevice := false, smugglingShown := false }

#rules conduct facts
#rules conductBelow facts

#claim "No offense: evidence insufficient on the lawful-detention element; acquittal (either version of (b))" :
  PE.EvadingArrest.grade conduct .v1 facts = none ∧
  PE.EvadingArrest.grade conduct .v2 facts = none

#rejected "REVERSED (trial court and court of appeals): guilty of evading arrest or detention with a motor vehicle" :
  (PE.EvadingArrest.grade conduct .v2 facts).isSome = true

#claim "On the facts as the jury found them, evading with a vehicle is an offense (for comparison)" :
  (PE.EvadingArrest.grade conductBelow .v1 facts).isSome = true ∧
  (PE.EvadingArrest.grade conductBelow .v2 facts).isSome = true

end Cases.HernandezVState
