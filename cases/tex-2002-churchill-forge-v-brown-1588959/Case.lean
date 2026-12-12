import TxLaw.Cases.Harness
import TxLaw.Rules.PR.RepairAndDeductRemedies
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PR.RepairAndDeductRemedies

/-! The facts of `cases/tex-2002-churchill-forge-v-brown-1588959/case.md`, formalized. -/

namespace Cases.C1588959

-- The opinion gives no lease or fire date; 1 January 1999 stands in (the
-- petition, No. 00-0270, shows the fire came before 2000).
#date "the fire (date not stated in the opinion)" (date 1999 1 1)

/-- The fire, as Churchill Forge alleges it: caused by Jeff, a tenant, through
negligence (not wear and tear). Every other element of § 92.056(b) is taken in
the tenant's favour, so that only the cause of the condition decides. -/
def fireByTenant : Liability :=
  { noticeToRentPlace := true, materiallyAffects := true,
    firstGiven := day 1999 1 1, firstReceived := day 1999 1 1, firstTracked := true,
    today := day 1999 3 1, causedByTenantSide := true }

/-- The seven kinds of remedy of §§ 92.056(e) and 92.0563(a). -/
def remedies : List Remedy :=
  [.terminate, .repairAndDeduct, .orderRepair, .rentReduction, .civilPenalty,
   .actualDamages, .costsAndFees]

#rules fireByTenant

#claim "Subchapter B imposes no liability on the landlord for a fire the tenant caused" :
  S056.liable fireByTenant = false

#claim "The tenant has no remedy under Subchapter B for that damage" :
  remedies.all (fun r => !S056.available (S056.liable fireByTenant) false r) = true

#rejected "The landlord bears the tenant-caused repair under Subchapter B, so shifting it to the tenant would waive a tenant remedy" :
  S056.available (S056.liable fireByTenant) false .actualDamages = true

-- A check of the block, not a holding: without the tenant's causing the fire the
-- same record makes the landlord liable, so the cause is what decides.
example : S056.liable { fireByTenant with causedByTenantSide := false } = true := by decide

end Cases.C1588959
