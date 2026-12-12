import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1971-elder-v-state-1724759/case.md`. -/

namespace Cases.C1724759

#date "the trial before the court" (date 1968 4 26)
def tried : Day := date 1968 4 26

def elements : List String :=
  ["possession of the capsules", "the capsules contained a barbiturate",
   "a prior final misdemeanor conviction"]

def officers : Evidence := { form := .liveTestimony, covers := ["possession of the capsules"] }

def chemistStip : Evidence :=
  { form := .oralStipulation, covers := ["the capsules contained a barbiturate"] }

def priorStip : Evidence :=
  { form := .oralStipulation, covers := ["a prior final misdemeanor conviction"] }

def elder : Conviction :=
  { waiver := { pleadingGuilty := false }
    elements := elements
    evidence := [officers, chemistStip, priorStip]
    consent := { waivedConfrontation := false, toDocuments := false,
                 courtApprovedInWriting := false, filed := false } }

#rules elder tried

#claim "The evidence does not support the conviction (reversed)" :
  evidenceSatisfied elder tried = false

#claim "An oral stipulation could not be counted, even with every written formality" :
  counts {} tried chemistStip = false

#claim "The barbiturate content and the prior conviction are left unproved" :
  unproved elements elder.evidence elder.consent tried =
    ["the capsules contained a barbiturate", "a prior final misdemeanor conviction"]

end Cases.C1724759
