import TxLaw.Invalid

/-!
# Penal Code §§ 21.06, 21.15, 21.16, 33.021, 36.03 and 42.11: offenses courts were asked to strike

Six offenses, each the subject of a constitutional challenge. For each, the
block keeps apart what **the words** reach (a definition named for the
subdivision), what **a court held** about those words (an `Invalidation`, or
for the one upheld, a recorded construction), and whether the conduct **can be
punished** (`punishable...`).

| Words | Holding | Extent |
|---|---|---|
| § 21.06(a) | *Lawrence v. Texas* (2003) | private consensual conduct of adults |
| former § 42.09(a)(3), flag desecration | *Texas v. Johnson* (1989) | as applied to political expression |
| § 42.11, destruction of flag | *State v. Johnson* (Tex. Crim. App. 2015) | on its face |
| § 21.15(b)(1) (2007 text), photographing and recording | *Ex parte Thompson* (2014) | on its face |
| § 33.021(b) (2007 text) | *Ex parte Lo* (2013) | on its face |
| § 36.03(a)(1) with § 1.07(a)(9)(F) | *Ex parte Perry* (2016) | on its face, that portion |
| § 39.02(a)(2), prosecuting a veto | *Ex parte Perry* (2016) | as applied (separation of powers) |
| § 21.16(b) (2015 text) | *Ex parte Jones* (2021, unpublished) | upheld, as construed |

**Texts.** Current text from the corpus. Earlier texts: former § 42.09 as
quoted in *Texas v. Johnson*, 491 U.S. 397, n.1, and by the Dallas court of
appeals in the same case; §§ 21.15, 21.16 and 33.021 from the enrolled bills
under `data/raw/session-laws` (80R HB 1804, HB 401, SB 6; 84R SB 344, SB 1135,
SB 1317; 85R HB 2552; 86R HB 98; 89R HB 1465, SB 1621). §§ 21.06, 36.03 and
42.11 have not changed the words read here since before the cases.

**Not modelled.** Culpable mental states the words do not state (§ 6.02),
except where *Jones* read them in; parties; defenses of chapters 8 and 9; the
federal and state constitutional doctrine beyond the recorded holdings;
§ 33.021(f-1); § 39.02(a)(1), (c)–(f); former § 42.09(a)(1)–(2), monuments and
places of worship or burial. This is a reading aid, not legal advice.

**Increases not computed here.** §§ 12.47 and 12.49 (bias, a controlled
substance) on the chapter 21 offenses, and § 12.501 (retaliation against a
public servant) on § 21.16 can raise these grades. For an offense on or after
February 6, 2024, apply `TxLaw.Rules.PE.PunishmentIncreases.punishment` to the
grade.
-/

namespace TxLaw.Rules.PE.ChallengedOffenses

def cites : List (Code × String) :=
  [(.PE, "21.06"), (.PE, "21.01"), (.PE, "21.15"), (.PE, "21.16"), (.PE, "33.021"),
   (.PE, "36.03"), (.PE, "39.02"), (.PE, "1.07"), (.PE, "42.11"), (.CR, "62.001")]
#guard citesExist cites

/-- The cited sections whose changes the dated rules (those that take a `Day`)
account for. §§ 21.06 and 36.03 have no amendment since 1994 to the words read
here; § 42.11 is the 1989 flag clause, which `flagTextOn` dates. A case claim on
this block should use a dated rule: the block holds several unrelated sections,
and an amendment to any of them would otherwise mark the claim stale. -/
def versioned : List (Code × String) :=
  [(.PE, "21.06"), (.PE, "21.15"), (.PE, "21.16"), (.PE, "33.021"), (.PE, "36.03"), (.PE, "42.11")]

/-! ## § 21.06: homosexual conduct -/

/-- What §§ 21.01(1) and 21.06 ask, and the circumstances *Lawrence* listed. -/
structure SexFacts where
  /-- "with another individual of the same sex". § 21.06(a) -/
  sameSex : Bool
  /-- "any contact between any part of the genitals of one person and the mouth
  or anus of another person". § 21.01(1)(A) -/
  genitalMouthOrAnusContact : Bool
  /-- "the penetration of the genitals or the anus of another person with an
  object". § 21.01(1)(B) -/
  objectPenetration : Bool := false
  /-- The age of the younger participant, in years. -/
  youngerAge : Nat
  /-- Both in fact consented. -/
  mutualConsent : Bool
  /-- The act was done in private (a home), not in public. -/
  inPrivate : Bool
  /-- One was paid for the act. -/
  forPayment : Bool := false
  /-- One had custody of or authority over the other (guard and prisoner,
  teacher and pupil), so that "consent might not easily be refused". -/
  authorityOverOther : Bool := false
  /-- A finding that a participant was a person "who might be injured". -/
  mightBeInjured : Bool := false
  deriving DecidableEq, Repr

/-- § 21.01(1): "Deviate sexual intercourse" is (A) or (B). -/
def s2101_1 (x : SexFacts) : Bool := x.genitalMouthOrAnusContact || x.objectPenetration

/-- § 21.06(a): "A person commits an offense if he engages in deviate sexual
intercourse with another individual of the same sex." The words ask nothing of
age, consent or place. -/
def s2106a (x : SexFacts) : Bool := s2101_1 x && x.sameSex

/-- § 21.06(b): "a Class C misdemeanor". -/
def grade2106b : Grade := .classC

/-- *Lawrence v. Texas*. The opinion does not say "on its face"; it lists what
the case "does not involve". Recorded as reaching only what is left
(`lawrenceReaches`); see `CaseLaw.lawrenceScope`. -/
def lawrence : Invalidation where
  target := (.PE, "21.06")
  provision := "(a), as to private consensual conduct of adults"
  citation := "Lawrence v. Texas, 539 U.S. 558 (2003)"
  court := .scotus
  decided := date 2003 6 26
  facial := false
  words := "The Texas statute furthers no legitimate state interest which can justify its \
    intrusion into the personal and private life of the individual."
  holding := "Adults may not be punished under § 21.06 for private consensual sexual conduct \
    (due process, Fourteenth Amendment). The case did not involve minors, persons who might be \
    injured or coerced or in relationships where consent might not easily be refused, public \
    conduct or prostitution."

/-- The circumstances of the holding. **A choice:** "minors" is read as persons
under 18. -/
def lawrenceReaches (x : SexFacts) : Bool :=
  18 ≤ x.youngerAge && x.mutualConsent && x.inPrivate && !x.forPayment && !x.authorityOverOther
    && !x.mightBeInjured

/-- Whether § 21.06 can be punished on these facts: the words, less what
*Lawrence* reaches. -/
def punishable2106 (x : SexFacts) : Bool := s2106a x && !lawrenceReaches x

/-! The words of §§ 21.06 and 21.01(1) read here have stood since the 1994
recodification; the dated rules answer from 1 September 1994. -/

def text2106On (d : Day) (x : SexFacts) : Option Bool :=
  if date 1994 9 1 ≤ d then some (s2106a x) else none

def grade2106On (d : Day) : Option Grade := if date 1994 9 1 ≤ d then some grade2106b else none

def punishable2106On (d : Day) (x : SexFacts) : Option Bool :=
  if date 1994 9 1 ≤ d then some (punishable2106 x) else none

/-- The words never reach a couple of different sexes, whatever the act. -/
theorem s2106a_needs_same_sex (x : SexFacts) (h : x.sameSex = false) : s2106a x = false := by
  simp [s2106a, h]

/-- In public, the words still reach the act and the recorded holding does not. -/
example : punishable2106 { sameSex := true, genitalMouthOrAnusContact := true, youngerAge := 30,
                           mutualConsent := true, inPrivate := false } = true := by decide

example : s2106a { sameSex := true, genitalMouthOrAnusContact := true, youngerAge := 30,
                   mutualConsent := true, inPrivate := true } = true ∧
          punishable2106 { sameSex := true, genitalMouthOrAnusContact := true, youngerAge := 30,
                           mutualConsent := true, inPrivate := true } = false := by decide

/-! ## Flags: former § 42.09(a)(3) and § 42.11 -/

/-- Whose flag it is. Former § 42.09(a)(3) said "a state or national flag";
§ 42.11 says "the flag of the United States or the State of Texas". -/
inductive FlagOf where
  | unitedStates | texas | otherStateOrNation | notAFlag
  deriving DecidableEq, Repr

/-- What was done to it. -/
inductive Treatment where
  | burned | damaged | defaced | mutilated
  /-- Physical mistreatment that alters nothing, such as dragging or trampling. -/
  | otherPhysicalMistreatment
  | wordsOnly
  deriving DecidableEq, Repr

structure FlagFacts where
  flag : FlagOf
  treatment : Treatment
  /-- "intentionally or knowingly" -/
  intentionalOrKnowing : Bool
  /-- A finding of what the actor knew: that the act "will seriously offend one
  or more persons likely to observe or discover his action". Former § 42.09(b) -/
  knewWouldSeriouslyOffend : Bool
  /-- "capable of being flown from a staff". § 42.11(b) -/
  canFlyFromStaff : Bool := true
  /-- Only a representation on a document, periodical, stationery, painting,
  photograph, clothing or jewelry. § 42.11(b) -/
  representationOnly : Bool := false
  /-- "done in conformity with statutes ... relating to the proper disposal of
  damaged flags". § 42.11(c) -/
  properDisposal : Bool := false
  /-- The act was part of a political demonstration. -/
  politicalDemonstration : Bool := false
  /-- A disturbance of the peace, or injury or a threat of injury, occurred or
  was threatened. -/
  breachOfPeace : Bool := false
  deriving DecidableEq, Repr

/-- Former § 42.09(a)(3) and (b): "A person commits an offense if he
intentionally or knowingly desecrates: ... a state or national flag", where
"desecrate" means "deface, damage, or otherwise physically mistreat in a way
that the actor knows will seriously offend one or more persons likely to
observe or discover his action". Burning and mutilating are ways of damaging. -/
def former4209a3 (x : FlagFacts) : Bool :=
  x.intentionalOrKnowing
    && (x.flag != .notAFlag)
    && (x.treatment != .wordsOnly)
    && x.knewWouldSeriouslyOffend

/-- § 42.11(a)–(b): "damages, defaces, mutilates, or burns the flag of the
United States or the State of Texas". -/
def s4211a (x : FlagFacts) : Bool :=
  x.intentionalOrKnowing
    && (x.flag == .unitedStates || x.flag == .texas)
    && x.canFlyFromStaff && !x.representationOnly
    && (x.treatment == .burned || x.treatment == .damaged || x.treatment == .defaced
          || x.treatment == .mutilated)

/-- § 42.11(c), the exception for proper disposal. -/
def s4211c (x : FlagFacts) : Bool := x.properDisposal

/-- § 42.11: (a) unless (c). -/
def s4211 (x : FlagFacts) : Bool := s4211a x && !s4211c x

/-- § 42.11(d), and former § 42.09(c): "a Class A misdemeanor". -/
def gradeFlag : Grade := .classA

/-- The grade on `d`, over the days `flagTextOn` covers. -/
def gradeFlagOn (d : Day) : Option Grade := if date 1984 1 1 ≤ d then some gradeFlag else none

/-- The flag offense in force on `d`. § 42.11 took effect on 1 September 1989.
Before that, former § 42.09(a)(3) as quoted for a 1984 offense; no version is
modelled before 1984. -/
def flagTextOn (d : Day) (x : FlagFacts) : Option Bool :=
  if date 1989 9 1 ≤ d then some (s4211 x)
  else if date 1984 1 1 ≤ d then some (former4209a3 x)
  else none

/-- *Texas v. Johnson*. Decided as applied: "we address only Johnson's claim
that § 42.09 as applied to political expression like his violates the First
Amendment". -/
def texasVJohnson : Invalidation where
  target := (.PE, "42.09")
  provision := "(a)(3) as it read before September 1989 (flag desecration)"
  citation := "Texas v. Johnson, 491 U.S. 397 (1989)"
  court := .scotus
  decided := date 1989 6 21
  facial := false
  words := "Nor does the State's interest in preserving the flag as a symbol of nationhood and \
    national unity justify his criminal conviction for engaging in political expression."
  holding := "Burning a flag as political protest, with no breach of the peace, may not be \
    punished as desecration."

/-- The facts the *Texas v. Johnson* holding reaches. -/
def johnsonReaches (x : FlagFacts) : Bool :=
  x.politicalDemonstration && !x.breachOfPeace && x.treatment != .wordsOnly

/-- *State v. Johnson*: § 42.11 is invalid on its face. -/
def stateVJohnson : Invalidation where
  target := (.PE, "42.11")
  provision := ""
  citation := "State v. Johnson, 475 S.W.3d 860 (Tex. Crim. App. 2015)"
  court := .texasHighest
  decided := date 2015 10 7
  facial := true
  words := "We hold that the statute is invalid on its face"
  holding := "§ 42.11 is substantially overbroad under the First Amendment."

/-- Whether the flag offense in force on `d` can be punished. Before 1
September 1989 the words are former § 42.09(a)(3), which only *Texas v.
Johnson* (as applied) reaches; from that day they are § 42.11, which *State v.
Johnson* holds invalid. The facial holding about § 42.11 does not touch conduct
under the former section. -/
def punishableFlagOn (d : Day) (x : FlagFacts) : Option Bool :=
  (flagTextOn d x).map fun t =>
    if date 1989 9 1 ≤ d then t && !(barred [stateVJohnson] (.PE, "42.11") d)
    else t && !(johnsonReaches x)

/-- § 42.11 can be punished on no facts and no day from its enactment: the
holding is facial and the words are unchanged. -/
theorem s4211_never_punishable (x : FlagFacts) (d : Day) (h : date 1989 9 1 ≤ d) :
    punishableFlagOn d x = some false := by
  simp [punishableFlagOn, flagTextOn, h, barred, stateVJohnson, Invalidation.bars]

/-- *Texas v. Johnson* is as applied. Under the former words the burning at a
demonstration cannot be punished; the same burning with a breach of the peace is
outside the recorded holding and is left to the words. -/
example :
    let x : FlagFacts := { flag := .unitedStates, treatment := .burned, intentionalOrKnowing := true,
                           knewWouldSeriouslyOffend := true, politicalDemonstration := true }
    punishableFlagOn (date 1984 8 22) x = some false ∧
      punishableFlagOn (date 1984 8 22) { x with breachOfPeace := true } = some true := by decide

/-- The two texts differ: another state's flag was within the former words, and
is outside the current ones. -/
example :
    let x : FlagFacts := { flag := .otherStateOrNation, treatment := .burned,
                           intentionalOrKnowing := true, knewWouldSeriouslyOffend := true }
    former4209a3 x = true ∧ s4211 x = false := by decide

/-- Burning one's own worn flag without knowing it would offend anyone: outside
the former words, inside § 42.11(a) unless the disposal conforms to statute. -/
example :
    let x : FlagFacts := { flag := .unitedStates, treatment := .burned,
                           intentionalOrKnowing := true, knewWouldSeriouslyOffend := false }
    former4209a3 x = false ∧ s4211 x = true ∧ s4211 { x with properDisposal := true } = false := by
  decide

/-! ## § 21.15: improper photography, now invasive visual recording -/

inductive RecordingAct where
  | photographOrRecord
  | broadcastOrTransmit
  /-- Promoting a photograph, recording, broadcast or transmission. (b)(3) -/
  | promote
  deriving DecidableEq, Repr

inductive Place where
  | bathroom | privateDressingRoom
  /-- A changing area that is not private. § 21.15(a)(3) (2015) -/
  | otherChangingRoom
  /-- A bedroom or another place where a reasonable person would believe they
  "could disrobe in privacy". § 21.15(a)(3-a) (2025) -/
  | otherPrivatePlace
  | elsewhere
  deriving DecidableEq, Repr

structure RecordingFacts where
  act : RecordingAct
  /-- Where the person shown was. For `promote`, the facts of the image. -/
  place : Place
  /-- "without the other person's consent", negated. -/
  consent : Bool
  /-- "with intent to arouse or gratify the sexual desire of any person" (2007 text). -/
  intentToArouse : Bool
  /-- "with intent to invade the privacy of the other person". -/
  intentToInvadePrivacy : Bool
  /-- The image is of the "naked or clothed genitals, pubic area, anus,
  buttocks, or female breast". § 21.15(a)(2) (2015) -/
  intimateArea : Bool := false
  /-- A finding: the person "has a reasonable expectation that the intimate area
  is not subject to public view". § 21.15(b)(1) (2015) -/
  expectedOutOfPublicView : Bool := false
  /-- A finding: the actor promoted it "knowing the character and content of the
  photograph, recording, broadcast, or transmission". Read only for `promote`.
  § 21.15(b)(3) -/
  knewCharacterAndContent : Bool := false
  deriving DecidableEq, Repr

/-- The versions of § 21.15(b). -/
inductive RecordingVersion where
  | v2007 | v2015 | v2025
  deriving DecidableEq, Repr

/-- The day each took effect (80R HB 1804; 84R SB 1317; 89R HB 1465). -/
def RecordingVersion.since : RecordingVersion → Day
  | .v2007 => date 2007 9 1 | .v2015 => date 2015 6 18 | .v2025 => date 2025 9 1

def recordingVersionOn (d : Day) : Option RecordingVersion :=
  inForceOn RecordingVersion.since [.v2007, .v2015, .v2025] d

/-- Each version starts on its day and not the day before; before 1 September
2007 none is modelled. -/
example : recordingVersionOn (date 2007 8 31) = none ∧
    recordingVersionOn (date 2007 9 1) = some .v2007 ∧
    recordingVersionOn (date 2015 6 17) = some .v2007 ∧
    recordingVersionOn (date 2015 6 18) = some .v2015 ∧
    recordingVersionOn (date 2025 8 31) = some .v2015 ∧
    recordingVersionOn (date 2025 9 1) = some .v2025 := by decide

def bathroomOrDressing (p : Place) : Bool := p == .bathroom || p == .privateDressingRoom

/-- § 21.15(b)(1) (2007): records or transmits "a visual image of another at a
location that is not a bathroom or private dressing room" (A) without consent
and (B) with intent to arouse or gratify. -/
def former2115b1 (x : RecordingFacts) : Bool :=
  x.act != .promote && !bathroomOrDressing x.place && !x.consent && x.intentToArouse

/-- § 21.15(b)(2) (2007): the same in a bathroom or private dressing room, with
intent to invade privacy or to arouse or gratify. -/
def former2115b2 (x : RecordingFacts) : Bool :=
  x.act != .promote && bathroomOrDressing x.place && !x.consent
    && (x.intentToInvadePrivacy || x.intentToArouse)

/-- § 21.15(b)(3) (2007): "knowing the character and content ..., promotes" an
image "described by Subdivision (1) or (2)". **A choice:** "described by" takes
in the image's consent and intent, so the fields describe how the image was
made. -/
def former2115b3 (x : RecordingFacts) : Bool :=
  x.act == .promote && x.knewCharacterAndContent
    && (former2115b1 { x with act := .photographOrRecord }
          || former2115b2 { x with act := .photographOrRecord })

/-- § 21.15(b) from 18 June 2015: "without the other person's consent and with
intent to invade the privacy of the other person" (1) an intimate area expected
to be out of public view, (2) a person in a bathroom or changing room (from 1
September 2025, any place with a reasonable expectation of privacy), or (3)
promoting either, "knowing the character and content". -/
def s2115b (v : RecordingVersion) (x : RecordingFacts) : Bool :=
  let b1 := x.intimateArea && x.expectedOutOfPublicView
  let b2 := match v with
    | .v2025 => x.place != .elsewhere
    | _ => x.place == .bathroom || x.place == .privateDressingRoom || x.place == .otherChangingRoom
  !x.consent && x.intentToInvadePrivacy && (b1 || b2)
    && (x.act != .promote || x.knewCharacterAndContent)

/-- § 21.15(b) as in force on `d`. -/
def text2115On (d : Day) (x : RecordingFacts) : Option Bool :=
  (recordingVersionOn d).map fun
    | .v2007 => former2115b1 x || former2115b2 x || former2115b3 x
    | v => s2115b v x

/-- § 21.15(c): "a state jail felony". -/
def grade2115c : Grade := .stateJail

def grade2115On (d : Day) : Option Grade := (recordingVersionOn d).map fun _ => grade2115c

/-- *Ex parte Thompson*. -/
def thompson : Invalidation where
  target := (.PE, "21.15")
  provision := "(b)(1) (2007 text), as to taking photographs and recording visual images"
  citation := "Ex parte Thompson, 442 S.W.3d 325 (Tex. Crim. App. 2014)"
  court := .texasHighest
  decided := date 2014 9 17
  facial := true
  words := "We hold that Section 21.15(b)(1) of the Texas Penal Code, to the extent it \
    proscribes the taking of photographs and the recording of visual images, is \
    unconstitutional on its face in violation of the Free Speech clause of the First Amendment."
  holding := "The taking and recording part of (b)(1) is void. The broadcast and transmission \
    part was not addressed, nor were (b)(2) and (b)(3)."
  repairedOn := some (date 2015 6 18)

/-- Whether § 21.15 can be punished on `d`: under the 2007 text, a conviction
may rest on (b)(2), (b)(3) or the broadcast part of (b)(1), but not on taking or
recording under (b)(1). See `CaseLaw.promotionOfProtectedImage`. -/
def punishable2115On (d : Day) (x : RecordingFacts) : Option Bool :=
  (recordingVersionOn d).map fun
    | .v2007 =>
        (former2115b1 x && !(x.act == .photographOrRecord && thompson.bars d))
          || former2115b2 x || former2115b3 x
    | v => s2115b v x

/-- A photograph of a swimmer in public, meant to arouse: within the 2007
words, outside the 2015 ones. -/
example :
    let x : RecordingFacts := { act := .photographOrRecord, place := .elsewhere, consent := false,
                                intentToArouse := true, intentToInvadePrivacy := false, intimateArea := true }
    text2115On (date 2012 6 1) x = some true ∧ punishable2115On (date 2012 6 1) x = some false ∧
      text2115On (date 2016 6 1) x = some false := by decide

/-- What *Thompson* left: sending the same image is still within (b)(1). -/
example :
    punishable2115On (date 2012 6 1) { act := .broadcastOrTransmit, place := .elsewhere,
                                       consent := false, intentToArouse := true, intentToInvadePrivacy := false }
      = some true := by decide

/-- And promoting it is reached by (b)(3), though making it cannot be punished
(`CaseLaw.promotionOfProtectedImage`). -/
example :
    punishable2115On (date 2012 6 1) { act := .promote, place := .elsewhere,
                                       consent := false, intentToArouse := true, intentToInvadePrivacy := false,
                                       knewCharacterAndContent := true }
      = some true := by decide

/-- Without knowing what it was, passing it on is not within (b)(3). -/
example :
    text2115On (date 2012 6 1) { act := .promote, place := .elsewhere,
                                 consent := false, intentToArouse := true, intentToInvadePrivacy := false }
      = some false := by decide

/-! ## § 21.16: unlawful disclosure of intimate visual material -/

/-- How the disclosure "reveals the identity of the depicted person". (b)(4) -/
inductive Identification where
  | notRevealed
  /-- (b)(4)(A): "any accompanying or subsequent information or material
  related to the visual material". -/
  | accompanyingInformation
  /-- (b)(4)(B): "information or material provided by a third party in response
  to the disclosure". -/
  | thirdPartyResponse
  deriving DecidableEq, Repr

structure DisclosureFacts where
  /-- "with the person's intimate parts exposed or engaged in sexual conduct" -/
  intimateOrSexual : Bool
  /-- "the effective consent of the depicted person" -/
  effectiveConsent : Bool
  /-- "the person discloses" the material. -/
  disclosed : Bool
  /-- The disclosure was intentional. "intentionally discloses" is in (b)(1) as
  enacted in 2015; HB 98 struck the word from 1 September 2019. -/
  intentional : Bool
  /-- "with the intent to harm that person" (2019) -/
  intentToHarm : Bool := false
  /-- The actor obtained it "under circumstances in which the depicted person
  had a reasonable expectation that the visual material would remain private". -/
  obtainedUnderExpectation : Bool
  /-- It was "created under" such circumstances, whoever obtained it how. -/
  createdUnderExpectation : Bool := false
  /-- "the person knows or has reason to believe that" so (2019). -/
  knewOfExpectation : Bool := false
  /-- "causes harm to the depicted person" -/
  causedHarm : Bool
  identification : Identification
  /-- The identifying information came from the actor. -/
  identityFromActor : Bool := false
  /-- The actor knew, or was aware of and disregarded a substantial risk, that
  there was no effective consent. Read in by *Jones*; in no version's words. -/
  awareNoConsent : Bool := false
  /-- The actor knowingly or recklessly revealed who the person was. Read in by
  *Jones*. -/
  identifiedKnowinglyOrRecklessly : Bool := false
  /-- (f)(1): in the course of law enforcement or medical practice, reporting
  unlawful activity, or a permitted legal proceeding. -/
  lawfulPurpose : Bool := false
  /-- (f)(2): only the person's voluntary exposure "in a public or commercial setting". -/
  voluntaryPublicExposure : Bool := false
  /-- (f)(3): an interactive computer service passing on another's material. -/
  computerService : Bool := false
  deriving DecidableEq, Repr

/-- What both versions of § 21.16(b)(1)–(4) ask: the material, no effective
consent, a disclosure, the circumstances, harm and identification. -/
def s2116bCommon (x : DisclosureFacts) : Bool :=
  x.intimateOrSexual && !x.effectiveConsent && x.disclosed
    && (x.obtainedUnderExpectation || x.createdUnderExpectation)
    && x.causedHarm && x.identification != .notRevealed

/-- § 21.16(b)(1)–(4), 1 September 2015 to 31 August 2019: "the person
intentionally discloses". -/
def former2116b (x : DisclosureFacts) : Bool := s2116bCommon x && x.intentional

/-- § 21.16(b) from 1 September 2019: adds "with the intent to harm that
person" and "knows or has reason to believe that", and no longer says
"intentionally". (Whatever § 6.02 would require of the disclosure itself is not
modelled.) -/
def s2116b (x : DisclosureFacts) : Bool :=
  s2116bCommon x && x.intentToHarm && x.knewOfExpectation

/-- § 21.16(f): the affirmative defenses to (b). -/
def s2116f (x : DisclosureFacts) : Bool :=
  x.lawfulPurpose || x.voluntaryPublicExposure || x.computerService

/-- § 21.16(b), with (f), as in force on `d`. -/
def text2116bOn (d : Day) (x : DisclosureFacts) : Option Bool :=
  if date 2019 9 1 ≤ d then some (s2116b x && !s2116f x)
  else if date 2015 9 1 ≤ d then some (former2116b x && !s2116f x)
  else none

/-- § 21.16(g): a Class A misdemeanor as enacted; "state jail felony" from 1
September 2017 (HB 2552). -/
def grade2116On (d : Day) : Option Grade :=
  if date 2017 9 1 ≤ d then some .stateJail
  else if date 2015 9 1 ≤ d then some .classA
  else none

/-- *Ex parte Jones*'s reading of the pre-2019 (b), **as charged there**:
material the actor obtained, and identity revealed by information the actor
gave. Unpublished, so it binds no later court; kept apart from the words. -/
def jonesConstruction (x : DisclosureFacts) : Bool :=
  former2116b x && x.obtainedUnderExpectation && x.awareNoConsent
    && x.identification == .accompanyingInformation && x.identityFromActor
    && x.identifiedKnowinglyOrRecklessly

/-- The construction is of the text in force from 1 September 2015 to 31 August
2019; no other day has one. -/
def jonesConstructionOn (d : Day) (x : DisclosureFacts) : Option Bool :=
  if date 2015 9 1 ≤ d ∧ d < date 2019 9 1 then some (jonesConstruction x && !s2116f x) else none

/-- Whether § 21.16(b) can be punished on `d`. No `Invalidation` is recorded:
the court of appeals' holding of facial invalidity was reversed, so the answer
is the words'. -/
def punishable2116bOn (d : Day) (x : DisclosureFacts) : Option Bool := text2116bOn d x

/-- The construction only narrows the words. -/
theorem jones_narrows (x : DisclosureFacts) (h : jonesConstruction x = true) :
    former2116b x = true := by
  simp [jonesConstruction, Bool.and_eq_true] at h
  exact h.1.1.1.1.1

/-- The two texts are not nested. A disclosure that was not intentional, made
with intent to harm, is outside the 2015 words and inside the 2019 words. -/
example :
    let x : DisclosureFacts := { intimateOrSexual := true, effectiveConsent := false, disclosed := true,
                                 intentional := false, intentToHarm := true, obtainedUnderExpectation := true,
                                 knewOfExpectation := true, causedHarm := true,
                                 identification := .accompanyingInformation }
    former2116b x = false ∧ s2116b x = true := by decide

/-- Material that reached the actor with nothing to show it was private, but
was made in private: the "created under" clause reaches it. *Jones*'s
construction, confined to the "obtained" route charged there, does not. -/
example :
    let x : DisclosureFacts := { intimateOrSexual := true, effectiveConsent := false,
                                 disclosed := true, intentional := true, obtainedUnderExpectation := false,
                                 createdUnderExpectation := true, causedHarm := true,
                                 identification := .accompanyingInformation, identityFromActor := true,
                                 awareNoConsent := true, identifiedKnowinglyOrRecklessly := true }
    former2116b x = true ∧ jonesConstruction x = false := by decide

/-- A third person naming the one depicted satisfies (b)(4)(B). -/
example :
    former2116b { intimateOrSexual := true, effectiveConsent := false, disclosed := true,
                  intentional := true, obtainedUnderExpectation := true, causedHarm := true,
                  identification := .thirdPartyResponse } = true := by decide

/-! ## § 33.021: online solicitation of a minor -/

structure OnlineFacts where
  actorAge : Nat
  /-- The other person's true age. -/
  otherAge : Nat
  /-- The age the other person "represents himself or herself to be"; `none` if
  the person represented none. Read by (a)(1)(A) as it stood before 1 September
  2015: "represents himself or herself to be younger than 17 years of age". -/
  representedAge : Option Nat := none
  /-- The age "the actor believes" the other person "to be" "at the time of the
  commission of the offense"; `none` if no belief about the age is shown. (a)(1)(B)
  asks whether it is "younger than 17 years of age", (f) whether "younger than
  14". A belief with no number (only "under 17") is entered as an age that meets
  what was believed and no more: 16. -/
  believedAge : Option Nat := none
  /-- "over the Internet, by electronic mail or text message ..." -/
  electronic : Bool
  intentional : Bool
  /-- Communicated in a "sexually explicit" manner or sent such material: it
  "relates to or describes sexual conduct". (a)(3), (b)(1)–(2) -/
  sexuallyExplicit : Bool
  /-- "with the intent to arouse or gratify the sexual desire of any person" (2007) -/
  intentToArouse : Bool
  /-- "with the intent to commit an offense listed in Article 62.001(5)(A), (B),
  or (K), Code of Criminal Procedure" (2015) -/
  intentToCommitListedOffense : Bool := false
  /-- "knowingly solicits a minor to meet another person, including the actor". (c) -/
  solicitsMeeting : Bool := false
  /-- "with the intent that the minor will engage in sexual contact, sexual
  intercourse, or deviate sexual intercourse". (c) -/
  intendsSexualAct : Bool := false
  marriedToOther : Bool := false
  otherConsented : Bool := false
  /-- The actor's birth day. Read, with `otherBorn`, for "three years older".
  (e)(2) -/
  actorBorn : Option Day := none
  /-- The other person's true birth day. (e)(2) -/
  otherBorn : Option Day := none
  deriving DecidableEq, Repr

/-- § 33.021(a)(1)(A) before 1 September 2015: "an individual who represents
himself or herself to be younger than 17 years of age". -/
def representsUnder17 (x : OnlineFacts) : Bool := x.representedAge.any (· < 17)

/-- § 33.021(a)(1)(B): "an individual whom the actor believes to be younger than
17 years of age". -/
def believesUnder17 (x : OnlineFacts) : Bool := x.believedAge.any (· < 17)

/-- § 33.021(f): "an individual whom the actor believes to be younger than 14
years of age at the time of the commission of the offense". -/
def believesUnder14 (x : OnlineFacts) : Bool := x.believedAge.any (· < 14)

/-- § 33.021(a)(1), "Minor". Before 1 September 2015, clause (A) was a person
who *represents* himself to be under 17; since, one who *is* under 17. -/
def minorOn (d : Day) (x : OnlineFacts) : Bool :=
  if date 2015 9 1 ≤ d then x.otherAge < 17 || believesUnder17 x
  else representsUnder17 x || believesUnder17 x

/-- § 33.021(b) (2007): "A person who is 17 years of age or older commits an
offense if, with the intent to arouse or gratify the sexual desire of any
person, the person, over the Internet ..., intentionally" (1) or (2). -/
def former33021b (x : OnlineFacts) : Bool :=
  17 ≤ x.actorAge && x.intentToArouse && x.electronic && x.intentional && x.sexuallyExplicit
    && (representsUnder17 x || believesUnder17 x)

/-- § 33.021(b) from 1 September 2015. -/
def s33021b (x : OnlineFacts) : Bool :=
  17 ≤ x.actorAge && x.intentToCommitListedOffense && x.electronic && x.intentional
    && x.sexuallyExplicit && (x.otherAge < 17 || believesUnder17 x)

/-- "the actor was not more than three years older than the minor". (e)(2) **A
choice:** measured by birth days, not completed years. Without both birth days,
the completed ages show it only when the actor's is at most two more than the
other's: at a difference of three the actor may be almost four years older, so it
is not taken as shown. The other person's true age is used, also where the person
is a "minor" only because the actor believes so (`CaseLaw.threeYearsOlder`). -/
def notMoreThanThreeYearsOlder (x : OnlineFacts) : Bool :=
  match x.actorBorn, x.otherBorn with
  | some actor, some other => decide (other ≤ plusYears actor 3)
  | _, _ => decide (x.actorAge < x.otherAge + 3)

/-- § 33.021(e), a defense: married, or "not more than three years older than
the minor and the minor consented". It covered (b) and (c) before 1 September
2015 and covers (c) alone since. -/
def s33021e (x : OnlineFacts) : Bool :=
  x.marriedToOther || (notMoreThanThreeYearsOlder x && x.otherConsented)

def defense33021eOn (d : Day) (x : OnlineFacts) : Bool :=
  decide (d < date 2015 9 1) && s33021e x

/-- § 33.021(b), with (e), as in force on `d`; from 1 September 2007. -/
def text33021bOn (d : Day) (x : OnlineFacts) : Option Bool :=
  if date 2015 9 1 ≤ d then some (s33021b x)
  else if date 2007 9 1 ≤ d then some (former33021b x && !s33021e x)
  else none

/-- § 33.021(c), solicitation to meet; read with the current text. -/
def s33021c (x : OnlineFacts) : Bool :=
  x.electronic && x.solicitsMeeting && x.intendsSexualAct && (x.otherAge < 17 || believesUnder17 x)
    && !s33021e x

/-- § 33.021(f), from 1 September 2007: a (b) offense is "a felony of the third
degree", second degree if the minor is, or is believed to be, under 14. -/
def grade33021bf (x : OnlineFacts) : Grade :=
  if x.otherAge < 14 || believesUnder14 x then .second else .third

def grade33021bOn (d : Day) (x : OnlineFacts) : Option Grade :=
  if date 2007 9 1 ≤ d then some (grade33021bf x) else none

/-- § 33.021(f), second sentence: "An offense under Subsection (c) is a felony of
the second degree." Whatever the minor's age. -/
def grade33021cf : Grade := .second

/-- The same from 1 September 2007 (80R SB 6); the earlier grade is not
modelled. -/
def grade33021cOn (d : Day) : Option Grade :=
  if date 2007 9 1 ≤ d then some grade33021cf else none

/-- *Ex parte Lo*. -/
def lo : Invalidation where
  target := (.PE, "33.021")
  provision := "(b) (2007 text)"
  citation := "Ex parte Lo, 424 S.W.3d 10 (Tex. Crim. App. 2013)"
  court := .texasHighest
  decided := date 2013 10 30
  facial := true
  words := "we conclude that Section 33.021(b) of the Texas Penal Code is over-broad because it \
    prohibits a wide array of constitutionally protected speech and is not narrowly drawn to \
    achieve only the legitimate objective of protecting children from sexual abuse."
  holding := "(b), with the intent to arouse or gratify, was overbroad on its face. (c) was not \
    at issue."
  repairedOn := some (date 2015 9 1)

/-- Whether § 33.021(b) can be punished on `d`. -/
def punishable33021bOn (d : Day) (x : OnlineFacts) : Option Bool :=
  (text33021bOn d x).map fun t => t && !(barred [lo] (.PE, "33.021") d)

/-- No conduct before 1 September 2015 can be punished under (b). -/
theorem former33021b_never_punishable (x : OnlineFacts) (d : Day)
    (h : d < date 2015 9 1) (b : Bool) (hb : punishable33021bOn d x = some b) : b = false := by
  have hbar : barred [lo] (.PE, "33.021") d = true := by
    simp [barred, lo, Invalidation.bars, h]
  simp [punishable33021bOn, hbar] at hb
  exact hb.2

/-- The ages believed and represented decide it, not the true age alone. An
officer of 30 whom the actor believes to be 16 is a "minor"; believed to be 17,
not. Before 1 September 2015 one who represented being 16 was a minor whatever
the actor believed; since then the representation counts for nothing. -/
example :
    let x : OnlineFacts := { actorAge := 40, otherAge := 30, electronic := true, intentional := true,
                             sexuallyExplicit := true, intentToArouse := true }
    minorOn (date 2016 1 1) { x with believedAge := some 16 } = true ∧
    minorOn (date 2016 1 1) { x with believedAge := some 17 } = false ∧
    minorOn (date 2012 1 1) { x with representedAge := some 16, believedAge := some 30 } = true ∧
    minorOn (date 2012 1 1) { x with representedAge := some 17, believedAge := some 30 } = false ∧
    minorOn (date 2016 1 1) { x with representedAge := some 16, believedAge := some 30 } = false := by
  decide

/-- § 33.021(f): second degree if the minor is, or is believed to be, under 14.
Believed to be 13: second degree; 14: third. -/
example :
    let x : OnlineFacts := { actorAge := 40, otherAge := 30, electronic := true, intentional := true,
                             sexuallyExplicit := true, intentToArouse := true }
    grade33021bf { x with believedAge := some 13 } = .second ∧
    grade33021bf { x with believedAge := some 14 } = .third ∧
    grade33021bf { x with otherAge := 13 } = .second ∧
    grade33021bf { x with otherAge := 14 } = .third := by decide

/-- § 33.021(e)(2) by birth days. Born 1 January 2000 and 1 December 2003, on 15
December 2019 they are 19 and 16 but three years and eleven months apart: no
defense. Exactly three years apart is within it; a day more is not. -/
example :
    let x : OnlineFacts := { actorAge := 19, otherAge := 16, electronic := true, intentional := true,
                             sexuallyExplicit := false, intentToArouse := false, solicitsMeeting := true,
                             intendsSexualAct := true, otherConsented := true,
                             actorBorn := some (date 2000 1 1), otherBorn := some (date 2003 12 1) }
    s33021e x = false ∧ s33021c x = true ∧
      s33021c { x with otherBorn := some (date 2003 1 1) } = false ∧
      s33021c { x with otherBorn := some (date 2003 1 2) } = true := by decide

/-- Without birth days: completed ages two apart show the defense, three apart do
not. -/
example :
    let x : OnlineFacts := { actorAge := 19, otherAge := 16, electronic := true, intentional := true,
                             sexuallyExplicit := false, intentToArouse := false, otherConsented := true }
    s33021e x = false ∧ s33021e { x with actorAge := 18 } = true := by decide

/-- A (c) solicitation of a 15-year-old is second degree, where a (b) offense
against the same child is third. -/
example :
    let x : OnlineFacts := { actorAge := 40, otherAge := 15, electronic := true, intentional := true,
                             sexuallyExplicit := false, intentToArouse := false, solicitsMeeting := true,
                             intendsSexualAct := true }
    s33021c x = true ∧ grade33021cOn (date 2020 1 1) = some .second ∧
      grade33021bOn (date 2020 1 1) x = some .third := by decide

/-! ## § 36.03: coercion of a public servant or voter -/

/-- The threats § 1.07(a)(9) lists. -/
inductive Threat where
  /-- (A) -/ | commitOffense
  /-- (B) -/ | bodilyInjury
  /-- (C) -/ | accuse
  /-- (D) -/ | exposeToContempt
  /-- (E) -/ | harmCredit
  /-- (F), first half: "to take or withhold action as a public servant". -/
  | officialAction
  /-- (F), second half: "or to cause a public servant to take or withhold action". -/
  | causeOfficialAction
  | noThreat
  deriving DecidableEq, Repr

/-- What the actor sought. -/
inductive Sought where
  /-- "a specific exercise of his official power". (a)(1) -/
  | exerciseOfPower
  /-- "a specific performance of his official duty". (a)(1) -/
  | performanceOfDuty
  /-- "to violate the public servant's known legal duty". (a)(1) -/
  | violationOfDuty
  /-- That the public servant resign. The words do not mention it. -/
  | resignation
  /-- A voter "not to vote or to vote in a particular manner". (a)(2) -/
  | vote
  | somethingElse
  deriving DecidableEq, Repr

structure CoercionFacts where
  threat : Threat
  sought : Sought
  /-- "influences or attempts to influence" -/
  influencedOrAttempted : Bool
  /-- "the coercion is a threat to commit a felony". (b) -/
  threatIsFelony : Bool := false
  /-- The actor's office is one seat on "a controlling governmental unit that
  consists of more than one individual" (a court, council or board), not an
  office held by one person. -/
  actorOnMultiMemberBody : Bool := false
  /-- What was threatened or done is something the actor does as a member of
  that body. -/
  actionAsMember : Bool := false
  /-- The person influenced sits on the same body. -/
  targetOnSameBody : Bool := false
  deriving DecidableEq, Repr

/-- § 36.03(a)(1). `resignation` says whether seeking a resignation is seeking
"a specific performance of his official duty"; *Perry* expressly did not
decide it (`CaseLaw.resignationDemand`). -/
def s3603a1 (x : CoercionFacts) (resignation : Bool := true) : Bool :=
  x.threat != .noThreat && x.influencedOrAttempted
    && (x.sought == .exerciseOfPower || x.sought == .performanceOfDuty
          || x.sought == .violationOfDuty || (x.sought == .resignation && resignation))

/-- § 36.03(a)(2). -/
def s3603a2 (x : CoercionFacts) : Bool :=
  x.threat != .noThreat && x.influencedOrAttempted && x.sought == .vote

/-- § 36.03(c) as *Perry* construed it: "a member of the governing body of a
governmental entity" taking "official action", which includes a threat to act
as a member, wherever the recipient sits. -/
def s3603c (x : CoercionFacts) : Bool := x.actorOnMultiMemberBody && x.actionAsMember

/-- The State's reading of (c), which *Perry* rejected: both on the same body. -/
def s3603cSameBody (x : CoercionFacts) : Bool := s3603c x && x.targetOnSameBody

/-- § 36.03(a) less (c), which reaches only (a)(1). -/
def s3603 (x : CoercionFacts) : Bool := (s3603a1 x && !s3603c x) || s3603a2 x

/-- § 36.03(b): "a Class A misdemeanor unless the coercion is a threat to commit
a felony, in which event it is a felony of the third degree". -/
def grade3603b (x : CoercionFacts) : Grade := if x.threatIsFelony then .third else .classA

/-- The portion *Perry* struck: (a)(1) as to the performance of an official
duty, by a threat "to take or withhold action as a public servant". The
indictment there treated a demand to resign as such an attempt, so it is
counted here. -/
def perryPortion (x : CoercionFacts) : Bool :=
  x.threat == .officialAction && (x.sought == .performanceOfDuty || x.sought == .resignation)

def perryCoercion : Invalidation where
  target := (.PE, "36.03")
  provision := "(a)(1), as it incorporates § 1.07(a)(9)(F)"
  citation := "Ex parte Perry, 483 S.W.3d 884 (Tex. Crim. App. 2016)"
  court := .texasHighest
  decided := date 2016 2 24
  facial := true
  words := "We conclude that the portion of Penal Code § 36.03(a)(1) at issue here, as it \
    incorporates § 1.07(a)(9)(F), is unconstitutionally overbroad in violation of the First \
    Amendment."
  holding := "(a)(1) is overbroad on its face as far as it punishes a threat to take or withhold \
    action as a public servant to influence a specific performance of official duty."

/-! § 36.03 has not been amended since the 1994 recodification; the dated rules
answer from 1 September 1994. Before that day the definition of "coercion" was
different (*Perry* recounts that the version for public-administration offenses
said "unlawfully"), so no answer is given. -/

/-- Whether § 36.03 can be punished on `d`: the words, less the struck portion. -/
def punishable3603On (d : Day) (x : CoercionFacts) : Option Bool :=
  if date 1994 9 1 ≤ d then some (s3603 x && !(perryPortion x && perryCoercion.bars d)) else none

def exception3603On (d : Day) (x : CoercionFacts) : Option Bool :=
  if date 1994 9 1 ≤ d then some (s3603c x) else none

def text3603On (d : Day) (x : CoercionFacts) : Option Bool :=
  if date 1994 9 1 ≤ d then some (s3603 x) else none

/-- The two readings of (c) differ on a cross-entity threat: a county judge
threatening, as a member of the commissioners court, to cut a district
officer's funding. -/
example :
    let x : CoercionFacts := { threat := .officialAction, sought := .exerciseOfPower,
                               influencedOrAttempted := true, actorOnMultiMemberBody := true, actionAsMember := true }
    s3603 x = false ∧ s3603cSameBody x = false ∧ s3603c x = true := by decide

/-- A threat to commit a felony is outside the struck portion, whatever is sought. -/
example :
    punishable3603On (date 2020 1 1) { threat := .commitOffense, sought := .performanceOfDuty,
                                       influencedOrAttempted := true, threatIsFelony := true }
      = some true := by decide

/-- The struck portion is one row of a grid: the same official threat used to
influence an "exercise of his official power" is not named by the holding. -/
example :
    punishable3603On (date 2020 1 1) { threat := .officialAction, sought := .exerciseOfPower,
                                       influencedOrAttempted := true } = some true := by decide

/-! ## § 39.02(a)(2) and a veto -/

structure MisuseFacts where
  publicServant : Bool
  /-- "with intent to obtain a benefit or with intent to harm or defraud another" -/
  intentToBenefitOrHarm : Bool
  /-- "misuses government property ... that has come into the public servant's
  custody or possession": as alleged or found. -/
  misusedGovernmentThing : Bool
  /-- The only act relied on as the misuse is a governor's veto. -/
  onlyActIsVeto : Bool
  /-- The culpable mental state of the misuse: "he intentionally or knowingly".
  § 39.02(a) -/
  mental : Culpability := .intentional
  deriving DecidableEq, Repr

/-- *Perry*, Count I. -/
def perryVeto : Invalidation where
  target := (.PE, "39.02")
  provision := "(a)(2), where the only act prosecuted is a veto"
  citation := "Ex parte Perry, 483 S.W.3d 884 (Tex. Crim. App. 2016)"
  court := .texasHighest
  decided := date 2016 2 24
  facial := false
  words := "When the only act that is being prosecuted is a veto, then the prosecution itself \
    violates separation of powers."
  holding := "Prosecuting a governor for the veto itself violates the separation of powers."

/-- § 39.02(a)(2): with that intent, "he intentionally or knowingly: ...
misuses government property" or another thing of value. -/
def s3902a2 (x : MisuseFacts) : Bool :=
  x.publicServant && x.intentToBenefitOrHarm && x.mental.proves .knowing && x.misusedGovernmentThing

/-- § 39.02(a)(2), less what `perryVeto` reaches. The holding rests on the
separation of powers under the Texas Constitution, not on words of § 39.02. -/
def punishable3902a2 (x : MisuseFacts) : Bool := s3902a2 x && !x.onlyActIsVeto

/-- The same from 1 September 1994, the recodification. -/
def punishable3902a2On (d : Day) (x : MisuseFacts) : Option Bool :=
  if date 1994 9 1 ≤ d then some (punishable3902a2 x) else none

/-- A reckless misuse is not within (a)(2); a knowing one is. -/
example :
    let x : MisuseFacts := { publicServant := true, intentToBenefitOrHarm := true,
                             misusedGovernmentThing := true, onlyActIsVeto := false, mental := .reckless }
    s3902a2 x = false ∧ punishable3902a2 x = false ∧ s3902a2 { x with mental := .knowing } = true := by
  decide

/-! ## Open questions -/

namespace CaseLaw

/-- *Lawrence* lists what it did not involve. -/
def lawrenceScope : OpenQuestion where
  sections := [(.PE, "21.06")]
  question := "After Lawrence v. Texas, may § 21.06 still be applied to conduct involving a \
    minor, injury, coercion or custody, public conduct or prostitution?"
  assumed := "Nothing recorded here bars it: the holding is treated as reaching private \
    consensual conduct of adults only (`punishable2106`)."

/-- *Perry*, n. on Count II: not decided. -/
def resignationDemand : OpenQuestion where
  sections := [(.PE, "36.03")]
  question := "Is a threat meant to make a public servant resign an attempt to influence a \
    specific performance of the public servant's official duty under § 36.03(a)(1)?"
  assumed := "Yes, as the indictment in Ex parte Perry alleged (`s3603a1` takes `resignation`)."

/-- *Thompson* did not address (b)(3). -/
def promotionOfProtectedImage : OpenQuestion where
  sections := [(.PE, "21.15")]
  question := "Under the 2007 text, can a person be punished under (b)(3) for promoting an image \
    whose taking (b)(1) could not constitutionally punish?"
  assumed := "Nothing recorded here bars it (`punishable2115On`)."

/-- *Jones* is unpublished. -/
def jonesMentalStates : OpenQuestion where
  sections := [(.PE, "21.16")]
  question := "Does the pre-2019 § 21.16(b) require that the actor knew or recklessly disregarded \
    the lack of consent, and knowingly or recklessly revealed the person's identity?"
  assumed := "Not as a matter of the words or of binding precedent: `text2116bOn` reads the \
    words, and `jonesConstruction` records the unpublished reading."

/-- `notMoreThanThreeYearsOlder`. -/
def threeYearsOlder : OpenQuestion where
  sections := [(.PE, "33.021")]
  question := "§ 33.021(e)(2) asks that the actor be 'not more than three years older than the \
    minor'. Is that measured from birth day to birth day, or in completed years of age? Where \
    the person is a minor only because the actor believes so, whose age is compared?"
  assumed := "Birth day to birth day: a day over three years is more (`plusYears`). The other \
    person's true age is compared."

theorem lawrenceScope_settled : Settled lawrenceScope := sorry
theorem resignationDemand_settled : Settled resignationDemand := sorry
theorem promotionOfProtectedImage_settled : Settled promotionOfProtectedImage := sorry
theorem jonesMentalStates_settled : Settled jonesMentalStates := sorry
theorem threeYearsOlder_settled : Settled threeYearsOlder := sorry

end CaseLaw

end TxLaw.Rules.PE.ChallengedOffenses
