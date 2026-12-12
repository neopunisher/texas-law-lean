import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1911-brown-cracker-v-city-of-dallas-4166616/case.md`, formalized. -/

namespace Cases.C4166616

#date "the case was decided (the ordinance is not dated)" (date 1911 5 17)

/-- Bawdy houses banned everywhere in Dallas except one district, where they are
to be confined; Penal Code art. 361 bans them everywhere. -/
def segregation : Ordinance :=
  { conflictsWithConstitution := false
    expresslyPreempted := false
    cannotObeyBoth := false
    statuteOnSameSubject := true
    authorizesWhatLawForbids := true }

#rules segregation

#claim "The segregation ordinance is void as in conflict with the Penal Code" :
  ordinanceValid segregation = false

end Cases.C4166616
