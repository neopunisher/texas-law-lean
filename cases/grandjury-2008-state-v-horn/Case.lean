import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SelfDefense
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SelfDefense

/-! The facts of `cases/grandjury-2008-state-v-horn/case.md`, formalized. A grand
jury's refusal to indict is not a holding and gives no reasons; see case.md. -/

namespace Cases.HornNoBill

#date "the shooting" (date 2007 11 14)
def committed : Day := date 2007 11 14

/-- Defense of the neighbor's property: two men leaving the house next door by
a window with a bag, in daylight. That he reasonably believed the property could
not be protected or recovered otherwise (police had been called and had not
arrived) is assumed here; no one has published a finding. -/
def property : Property :=
  { ownProperty := false, believedForceNecessary := true, believedDeadlyNecessary := true,
    fleeingAfter := some .burglary, nighttime := false, theftOrMischief := true,
    believedNoOtherMeans := true, foundReasonable := true }

#rules property committed

#claim "On the reported facts, with the § 9.42(3) belief assumed, § 9.43 and § 9.42(2)(B) give a route to justification" :
  justifiedDeadlyForProperty property = true

#claim "That route depends on the § 9.42(3) belief" :
  justifiedDeadlyForProperty { property with believedNoOtherMeans := false } = false

/-! Not claims about any ruling. -/

-- If "during the nighttime" in § 9.42(2)(B) limited burglary too, the property
-- route would close for a daytime shooting.
example : s9_42 property (nighttimeModifiesAll := true) = false := by decide

-- The request of the owner is not needed for theft (§ 9.43(1)); without theft
-- or mischief it would be.
example : justifiedDeadlyForProperty { property with theftOrMischief := false } = false := by decide

/-- The other ground reported: the men came into his own front yard and he
feared for his life. -/
def person : Encounter :=
  { place := .ownPremises, capableOfDeathOrSBI := true, believedForceNecessary := true,
    believedDeadlyNecessary := true, foundReasonable := true }

-- Under the 2007 text a finding that a reasonable person would have stayed in
-- does not by itself defeat this; under the text of 1995 it could.
example : justifiedOn committed person = some true ∧
    justifiedOn (date 2007 8 31) person = some false := by decide

end Cases.HornNoBill
