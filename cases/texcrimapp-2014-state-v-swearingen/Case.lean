import TxLaw.Cases.Harness
import TxLaw.Rules.CR.DnaTesting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.DnaTesting

/-! The facts of `cases/texcrimapp-2014-state-v-swearingen/case.md`, formalized. -/

namespace Cases.StateVSwearingen

#date "the motion was filed" (date 2013 1 1)
def filed : Day := date 2013 1 1

/-- The ligature: an affidavit that touch DNA is likely, no proof of biological
material. -/
def ligature : Motion :=
  { filed := filed, item := { provedBiologicalMaterial := false },
    existsAndTestable := true, chainOfCustody := true, likelyHasBiologicalMaterial := true,
    percentNotConvicted := 0 }

/-- Fingernail scrapings: biological material by definition. -/
def scrapings : Motion := { ligature with item := {} }

#rules ligature

#claim "Biological material merely probable: the ligature does not qualify" :
  (versionOn filed).map (eligibleIn · ligature.item) = some false

#claim "The fingernail scrapings qualify as evidence" :
  (versionOn filed).map (eligibleIn · scrapings.item) = some true

#claim "No testing of the ligature" : (versionOn filed).map (mustOrderIn · ligature) = some false

#claim "No testing of the fingernail scrapings" :
  (versionOn filed).map (mustOrderIn · scrapings) = some false

#rejected "Trial court: testing of the ligature ordered" :
  (versionOn filed).map (mustOrderIn · ligature) = some true

/-- Not a result in the case: under the text since 2015 the proof requirement is
gone from the motion, so the ligature would qualify as evidence. -/
def today : Bool := eligibleIn .v2017 ligature.item

#claim "Comparison only: the ligature would qualify as evidence today" : today = true

end Cases.StateVSwearingen
