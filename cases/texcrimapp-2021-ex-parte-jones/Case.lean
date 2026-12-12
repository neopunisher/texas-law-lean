import TxLaw.Cases.Harness
import TxLaw.Rules.PE.ChallengedOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.ChallengedOffenses

/-! Ex parte Jones, No. PD-0552-18 (Tex. Crim. App. May 26, 2021) (per curiam,
not designated for publication). See case.md. -/

namespace Cases.Texcrimapp2021ExParteJones

#date "the offense was alleged to have been committed (date not in the opinions; before the writ application of 6 September 2017)" (date 2017 6 1)
def committed : Day := date 2017 6 1

/-- As charged: "intentionally disclose visual material, namely, photograph,
depicting the complainant with her naked genitals exposed", "obtained by the
defendant under circumstances in which the complainant had a reasonable
expectation of privacy", without effective consent, causing "embarrassment" and
revealing identity "through accompanying or subsequent information provided by
defendant". The information pleads the lack of consent with "intentionally or
knowingly"; no intent to harm is alleged (the text then did not require it). -/
def charged : DisclosureFacts :=
  { intimateOrSexual := true, effectiveConsent := false, disclosed := true, intentional := true,
    intentToHarm := false, knewOfExpectation := false,
    obtainedUnderExpectation := true, causedHarm := true,
    identification := .accompanyingInformation, identityFromActor := true,
    awareNoConsent := true, identifiedKnowinglyOrRecklessly := true }

/-- The court's example of what the State could not prove: the material "simply
appeared in the defendant's inbox with nothing to indicate that the depicted
person expected the material to remain private". So nothing about how he got it
gave an expectation of privacy. `createdUnderExpectation` is set true, which the
example does not say: it is the harder case, an image made in private. -/
def inbox : DisclosureFacts :=
  { charged with obtainedUnderExpectation := false, createdUnderExpectation := true }

#rules charged committed

#claim "The information charges an offense under the words of § 21.16(b) as they read in 2017" :
  text2116bOn committed charged = some true

#rejected "Court of appeals (Tyler 2018): § 21.16(b) is unconstitutional on its face, so the charge cannot be prosecuted" :
  punishable2116bOn committed charged = some false

#claim "As construed and as charged, proof of the alleged facts with the two mental states violates the statute" :
  jonesConstructionOn committed charged = some true

#claim "As construed, the State must show the defendant knew or recklessly disregarded that there was no consent" :
  jonesConstructionOn committed { charged with awareNoConsent := false } = some false

#claim "As construed, the State must show the defendant knowingly or recklessly identified the person" :
  jonesConstructionOn committed { charged with identifiedKnowinglyOrRecklessly := false } = some false

#claim "As charged (the material was 'obtained'), a recipient with nothing to indicate privacy is not within the construed offense, even if the image was made in private" :
  jonesConstructionOn committed inbox = some false

-- Not a holding: what the other limb of (b)(2), not charged here, says on the same facts.
#claim "The words' 'created under' clause would reach that recipient" :
  text2116bOn committed inbox = some true

#claim "Under this accusation he cannot be convicted when a third party, not he, identified the person" :
  jonesConstructionOn committed
    { charged with identification := .thirdPartyResponse, identityFromActor := false } = some false

-- Version in force (a test of the dating against the effective dates of the enrolled bills).
#claim "The 2019 amendment, adding intent to harm, would not reach the facts as then alleged" :
  text2116bOn (date 2019 9 1) charged = some false

end Cases.Texcrimapp2021ExParteJones
