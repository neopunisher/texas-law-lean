import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SelfDefense
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SelfDefense

/-! The facts of `cases/texcrimapp-2011-morales-v-state/case.md`, formalized. -/

namespace Cases.MoralesVState

#date "the shooting" (date 2007 12 2)
def committed : Day := date 2007 12 2

/-- Morales himself: he shot Lopez. Nothing in the opinion says he provoked
Lopez or was himself committing a crime. -/
def morales : Encounter :=
  { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := true,
    believedDeadlyNecessary := true, foundReasonable := false }

/-- The circumstances on the defense account, as Morales would have believed
them: Lopez was beating his brother Juan with a pipe while Juan lay helpless,
and Juan was only defending himself. The requested charge spoke of "an offense
described by Subsection (a)(2)(B)"; murder is the one chosen here for a pipe
attack. Whether the belief was reasonable on its own is left unfound. -/
def believed : Encounter := { morales with knewCrime := some .murder }

/-- The same, if Juan was instead taking part in a riot without justification,
which the court of appeals held was undisputed. -/
def juanRioting : Encounter := { believed with activity := .criminal }

#rules morales committed

/-- `believed`, with the belief also found reasonable, so that only retreat is left. -/
def found : Encounter := { believed with foundReasonable := true }

#claim "A retreat finding decided deadly force until 31 August 2007 and is no part of it since" :
  justifiedOn committed found = justifiedOn committed { found with wouldNotHaveRetreated := true } ∧
    justifiedOn (date 2007 8 31) found ≠
      justifiedOn (date 2007 8 31) { found with wouldNotHaveRetreated := true }

#claim "Failure to retreat may still be weighed where (c) does not apply (here, an actor who provoked)" :
  retreatMayBeConsidered { morales with provoked := true } = true

#claim "Failure to retreat may not be weighed where (c) applies" :
  retreatMayBeConsidered morales = false

#claim "If Morales reasonably believed Juan was only defending himself (and Lopez was committing a listed crime), the presumption was available" :
  presumed believed = true ∧ s9_33 morales believed true = true

/-! Not claims about what the court held. -/

-- The two readings of § 9.33 on these facts. If Juan's fighting was believed to
-- be unjustified, the court's third-person test loses the presumption; the
-- reading that asks only about "the actor" keeps it.
example : s9_33 morales juanRioting true = false ∧
    s9_33Words morales juanRioting true = true := by decide

-- Without the presumption the same shooting needs a finding of reasonableness.
example : s9_33 morales { believed with knewCrime := Option.none } true = false := by decide

end Cases.MoralesVState
