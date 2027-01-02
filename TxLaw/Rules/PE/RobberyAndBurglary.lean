import TxLaw.Rules.Core

/-!
# Penal Code §§ 29.02, 29.03 and 30.02: robbery, aggravated robbery and burglary

From the official text as downloaded (current through 2025), with the
definitions of §§ 29.01, 30.01 and 1.07(a) that these sections use. This is a
reading aid, not legal advice.

**Computed.** Whether the facts are robbery under § 29.02(a)(1) or (2); whether
it is aggravated under § 29.03(a)(1), (2) or (3); whether they are burglary
under § 30.02(a)(1), (2) or (3); and the grade under § 29.02(b), § 29.03(b) and
§ 30.02(c), (c-1), (c-2), (d). Each subdivision has its own definition, so a
case can test the theory the indictment charged.

**Facts.** The fields are findings a jury makes about what happened and what
was in a person's mind. They state the conduct the defendant is criminally
responsible for, the defendant's own or a party's: party liability (ch. 7) is
not computed.

**Mental state for (a)(3).** § 30.02(a)(3) names no culpable mental state, so
§ 6.02(b) requires one and § 6.02(c) makes intent, knowledge or recklessness
enough (`BurglaryFacts.entryMental`); *Holcomb v. State*, 573 S.W.2d 814 (1978),
holds that one is required. § 6.02(b)–(c) read the same as when the code took
effect; (f), added in 2005, concerns local laws and is not used here.

**Deadly weapon.** "uses or exhibits" is read as the Court of Criminal Appeals
reads it: the actor had the object and employed it in any way that facilitated
the felony (*McCain v. State*, 22 S.W.3d 497 (2000)); it need not be seen, if
the actor had it and threatened with it (*Herring v. State*, 202 S.W.3d 764
(2006)).

**Earlier texts.** The dated rules (`…On`) cover offenses from 1 January 1974,
when the Penal Code took effect; before that no version is modelled.

| In force from | Change | Source for the older words |
|---|---|---|
| 1974-01-01 | §§ 29.02, 29.03(a)(1)–(2), 30.02 | the struck text in S.B. 1067 (1993); § 29.03(a) as quoted in opinions of the 1970s |
| 1989-09-01 | § 29.03(a)(3): victim 65 or older, or disabled | the section's source note; the earlier quotations have only (1) and (2) |
| 1994-09-01 | § 30.02(c) state jail for a building; (d) no longer reaches weapons or injury | S.B. 1067 (73R) |
| 1995-09-01 | (d) adds "committed or attempted to commit a felony" | S.B. 15 (74R) § 8 |
| 1999-09-01 | (a) adds "or an assault" | by elimination: S.B. 1067 has "felony or theft"; H.B. 1178 and S.B. 4 leave (a) alone, and S.B. 15 amends only (d) |
| 2017-09-01 | (c-1) controlled substances, third degree | H.B. 1178 (85R) § 2 |
| 2024-02-06 | (c-2) smuggling of persons, third degree | S.B. 4 (88th, 3rd C.S.) § 8 |

§ 29.02 reads the same in every version.

**Not modelled.** Parties (ch. 7); defences; attempt (§ 15.01); lesser included
offenses such as criminal trespass; §§ 30.03 and 30.04 (coin machines,
vehicles); enhancement under ch. 12; how many robberies one episode holds; the
sufficiency of an indictment or a jury charge; how intent may be inferred.

**Increases not computed here.** § 12.49 (a controlled substance, robbery
only) and § 12.50 (disaster or evacuation area: §§ 29.02 and 30.02, not §
29.03) can raise these grades. For an offense on or after February 6, 2024,
apply `TxLaw.Rules.PE.PunishmentIncreases.punishment` to the grade.
-/

namespace TxLaw.Rules.PE.RobberyAndBurglary

/-! ## 1. Types -/

/-- The culpable mental state with which a result was caused or a threat made. -/
inductive Mental where
  | intentional | knowing | reckless | negligent | none
  deriving DecidableEq, Repr

/-- "intentionally, knowingly, or recklessly" -/
def Mental.atLeastReckless : Mental → Bool
  | .intentional | .knowing | .reckless => true
  | _ => false

/-- "intentionally or knowingly" -/
def Mental.atLeastKnowing : Mental → Bool
  | .intentional | .knowing => true
  | _ => false

/-- When the violence or threat happened, measured against the theft. -/
inductive Timing where
  /-- during an attempt to commit theft -/
  | duringAttempt
  /-- during the commission of the theft -/
  | duringTheft
  /-- in immediate flight after the attempt or commission -/
  | immediateFlight
  /-- before any theft was attempted -/
  | beforeAnyAttempt
  /-- after the flight had ended -/
  | afterFlight
  deriving DecidableEq, Repr

/-- What happened to the other person's body. §§ 1.07(a)(8), (46) -/
structure Harm where
  physicalPain : Bool := false
  illness : Bool := false
  impairment : Bool := false
  substantialRiskOfDeath : Bool := false
  death : Bool := false
  seriousPermanentDisfigurement : Bool := false
  protractedLossOrImpairment : Bool := false
  deriving DecidableEq, Repr

/-- § 1.07(a)(46): bodily injury "that creates a substantial risk of death or
that causes death, serious permanent disfigurement, or protracted loss or
impairment of the function of any bodily member or organ". -/
def Harm.serious (h : Harm) : Bool :=
  h.substantialRiskOfDeath || h.death || h.seriousPermanentDisfigurement
    || h.protractedLossOrImpairment

/-- § 1.07(a)(8): "physical pain, illness, or any impairment of physical
condition". A serious bodily injury is one. -/
def Harm.bodily (h : Harm) : Bool :=
  h.physicalPain || h.illness || h.impairment || h.serious

/-- An object in the story: what it is, and what was done with it. -/
structure Weapon where
  /-- The actor (or a party) really had it. A claimed or pretended weapon that
  did not exist is `false`. -/
  possessed : Bool := false
  /-- "a firearm" -/
  firearm : Bool := false
  /-- "manifestly designed, made, or adapted for the purpose of inflicting death
  or serious bodily injury" -/
  designedToKill : Bool := false
  /-- "in the manner of its use or intended use is capable of causing death or
  serious bodily injury" -/
  capableAsUsed : Bool := false
  /-- Shown or visible to another: displayed, or openly worn or carried. -/
  shown : Bool := false
  /-- Wielded: pointed, swung, or applied to a person or thing. -/
  wielded : Bool := false
  /-- The actor spoke of having it while threatening. -/
  spokenOf : Bool := false
  /-- Merely having it helped the theft (kept at hand, for protection or to
  overawe). -/
  possessionHelped : Bool := false
  deriving DecidableEq, Repr

/-- § 1.07(a)(17): "a firearm or anything manifestly designed, made, or adapted
..." or "anything that in the manner of its use or intended use is capable of
causing death or serious bodily injury". -/
def Weapon.deadly (w : Weapon) : Bool := w.firearm || w.designedToKill || w.capableAsUsed

/-- "uses or exhibits": any employment that facilitates the felony, including
simple possession that does (*McCain*, *Herring*). -/
def Weapon.usedOrExhibited (w : Weapon) : Bool :=
  w.possessed && (w.shown || w.wielded || w.spokenOf || w.possessionHelped)

/-! ## 2. Robbery, § 29.02 -/

/-- What §§ 29.02 and 29.03 ask about, for one other person. -/
structure RobberyFacts where
  timing : Timing := .duringTheft
  /-- The actor meant to deprive the owner of the property (Chapter 31 theft). -/
  intendedToDeprive : Bool := true
  /-- The owner effectively consented to the actor's taking it. -/
  ownerConsented : Bool := false
  /-- § 29.02(a): "with intent to obtain or maintain control of the property",
  held when the actor caused the injury or made the threat. `false` if that intent
  arose only afterwards. This does not ask why the violence was used
  (`CaseLaw.violenceForTheTheft`). -/
  intendedToGetOrKeep : Bool := true
  harm : Harm := {}
  /-- The mental state with which the actor caused `harm`. -/
  harmMental : Mental := .none
  /-- Words or conduct threatening imminent bodily injury or death. -/
  threatened : Bool := false
  /-- Another was in fact put in fear of imminent bodily injury or death. -/
  putInFear : Bool := false
  /-- The mental state with which the actor threatened, or placed in fear. -/
  threatMental : Mental := .none
  weapon : Weapon := {}
  /-- The age of the person injured, threatened or put in fear. -/
  otherAge : Nat := 30
  /-- That person has "a mental, physical, or developmental disability". § 29.03(c) -/
  otherHasDisability : Bool := false
  /-- And "is substantially unable to protect himself from harm". § 29.03(c) -/
  otherUnableToProtectSelf : Bool := false
  deriving DecidableEq, Repr

/-- § 29.01(1): "conduct that occurs in an attempt to commit, during the
commission, or in immediate flight after the attempt or commission of theft".
The theft need not succeed. -/
def inCourseOfTheft (f : RobberyFacts) : Bool :=
  f.intendedToDeprive && !f.ownerConsented &&
    (f.timing == .duringAttempt || f.timing == .duringTheft || f.timing == .immediateFlight)

/-- The opening words of § 29.02(a): "in the course of committing theft ... and
with intent to obtain or maintain control of the property". -/
def theftNexus (f : RobberyFacts) : Bool := inCourseOfTheft f && f.intendedToGetOrKeep

/-- § 29.02(a)(1): "intentionally, knowingly, or recklessly causes bodily injury
to another". -/
def s2902a1 (f : RobberyFacts) : Bool :=
  theftNexus f && f.harm.bodily && f.harmMental.atLeastReckless

/-- § 29.02(a)(2): "intentionally or knowingly threatens or places another in
fear of imminent bodily injury or death". A threat needs no proof of fear. -/
def s2902a2 (f : RobberyFacts) : Bool :=
  theftNexus f && (f.threatened || f.putInFear) && f.threatMental.atLeastKnowing

/-- § 29.02(a): robbery, by either subdivision. -/
def robbery (f : RobberyFacts) : Bool := s2902a1 f || s2902a2 f

/-! ## 3. Aggravated robbery, § 29.03 -/

/-- § 29.03(a)(1): "causes serious bodily injury to another", in a robbery. -/
def s2903a1 (f : RobberyFacts) : Bool :=
  robbery f && f.harm.serious && f.harmMental.atLeastReckless

/-- § 29.03(a)(2): "uses or exhibits a deadly weapon", in a robbery. -/
def s2903a2 (f : RobberyFacts) : Bool :=
  robbery f && f.weapon.deadly && f.weapon.usedOrExhibited

/-- § 29.03(c): "disabled person" -/
def disabledPerson (f : RobberyFacts) : Bool :=
  f.otherHasDisability && f.otherUnableToProtectSelf

/-- § 29.03(a)(3): "causes bodily injury to another person or threatens or
places another person in fear ..., if the other person is: (A) 65 years of age
or older; or (B) a disabled person". In force from 1 September 1989. The actor's
knowledge of the age or disability is not asked (`CaseLaw.knowledgeOfAge`). -/
def s2903a3 (f : RobberyFacts) : Bool :=
  robbery f && (65 ≤ f.otherAge || disabledPerson f)

/-- § 29.03(a), current text. -/
def aggravatedRobbery (f : RobberyFacts) : Bool := s2903a1 f || s2903a2 f || s2903a3 f

/-- § 29.03(b): first degree felony; § 29.02(b): second degree felony; `none` if
the facts are not robbery. Current text. -/
def robberyGrade (f : RobberyFacts) : Option Grade :=
  if aggravatedRobbery f then some .first
  else if robbery f then some .second
  else none

/-! ## 4. Burglary, § 30.02 -/

/-- The place. §§ 30.01(1)–(2) -/
structure Premises where
  /-- "any enclosed structure" -/
  enclosed : Bool := false
  /-- "intended for use or occupation as a habitation or for some purpose of
  trade, manufacture, ornament, or use" -/
  intendedForUse : Bool := false
  /-- A vehicle, in the sense of propelling or moving persons or property. -/
  vehicle : Bool := false
  /-- The structure or vehicle (or the separately secured portion entered) "is
  adapted for the overnight accommodation of persons". -/
  adaptedForOvernight : Bool := false
  /-- A "structure appurtenant to or connected with" such a structure or
  vehicle, such as an attached garage. -/
  appurtenantToDwelling : Bool := false
  /-- The building, or portion entered, was then open to the public. -/
  openToPublic : Bool := false
  /-- "a commercial building in which a controlled substance is generally
  stored". § 30.02(c-1)(1) -/
  commercialDrugStore : Bool := false
  deriving DecidableEq, Repr

/-- § 30.01(1): "Habitation". -/
def Premises.habitation (p : Premises) : Bool :=
  p.adaptedForOvernight || p.appurtenantToDwelling

/-- § 30.01(2): "Building". A vehicle is not one (§ 30.04 covers vehicles). -/
def Premises.building (p : Premises) : Bool := !p.vehicle && p.enclosed && p.intendedForUse

/-- An offense someone meant to commit, committed or attempted. One offense may
be several of these: an aggravated assault is an assault and a felony; a felony
theft is a theft and a felony; a robbery is a felony and not a theft. -/
structure Aim where
  /-- A theft under Chapter 31, of any grade. -/
  theft : Bool := false
  /-- An assault. -/
  assault : Bool := false
  felony : Bool := false
  /-- The property to be stolen is a controlled substance. -/
  drugs : Bool := false
  deriving DecidableEq, Repr

/-- What § 30.02 asks about. -/
structure BurglaryFacts where
  premises : Premises := {}
  /-- The owner, or a person legally authorized to act for the owner, assented. -/
  consentGiven : Bool := false
  /-- § 1.07(a)(19)(A): the assent was "induced by force, threat, or fraud". -/
  consentByForceThreatFraud : Bool := false
  /-- (19)(B): given by a person the actor knew was not authorized. -/
  consenterKnownUnauthorized : Bool := false
  /-- (19)(C): given by a person the actor knew could not make reasonable
  decisions (youth, mental disease or defect, intoxication). -/
  consenterKnownIncapable : Bool := false
  /-- (19)(D): "given solely to detect the commission of an offense". -/
  consentOnlyToDetect : Bool := false
  /-- § 30.02(b)(1): "any part of the body" went in. -/
  bodyInside : Bool := false
  /-- § 30.02(b)(2): "any physical object connected with the body" went in. -/
  objectInside : Bool := false
  /-- The mental state with which the actor entered without effective consent.
  Asked only by § 30.02(a)(3), which names none: §§ 6.02(b)–(c). -/
  entryMental : Mental := .knowing
  /-- The actor stayed hidden inside. -/
  remainedConcealed : Bool := false
  /-- What the actor meant to commit when going in. -/
  intentOnEntry : List Aim := []
  /-- What the actor meant to commit while staying hidden. -/
  intentWhileConcealed : List Aim := []
  /-- What the actor committed or attempted inside, or on entering. -/
  committed : List Aim := []
  /-- What another party entered the place meaning to commit. § 30.02(d)(2) -/
  partyIntended : List Aim := []
  /-- What another party committed or attempted there. § 30.02(d)(2) -/
  partyCommitted : List Aim := []
  /-- A party was "armed with explosives or a deadly weapon". Former (d)(2),
  before 1 September 1994. -/
  armed : Bool := false
  /-- A party injured or attempted to injure anyone in effecting entry, inside,
  or in immediate flight. Former (d)(3), before 1 September 1994. -/
  injuredOrTried : Bool := false
  /-- While committing the offense the actor knowingly encouraged or induced a
  person to enter or remain in this country in violation of federal law "by
  concealing, harboring, or shielding that person from detection". §§ 20.05(a)(2),
  30.02(c-2) -/
  harboringWhileAtIt : Bool := false
  deriving DecidableEq, Repr

/-- The versions of § 30.02 modelled, oldest first. -/
inductive Version where
  | v1974 | v1994 | v1995 | v1999 | v2017 | v2024
  deriving DecidableEq, Repr

def Version.rank : Version → Nat
  | .v1974 => 0 | .v1994 => 1 | .v1995 => 2 | .v1999 => 3 | .v2017 => 4 | .v2024 => 5

/-- The day each version took effect. -/
def Version.since : Version → Day
  | .v1974 => date 1974 1 1 | .v1994 => date 1994 9 1 | .v1995 => date 1995 9 1
  | .v1999 => date 1999 9 1 | .v2017 => date 2017 9 1 | .v2024 => date 2024 2 6

/-- Is version `v` at least as late as `w`? -/
def Version.atLeast (v w : Version) : Bool := w.rank ≤ v.rank

def Version.all : List Version := [.v1974, .v1994, .v1995, .v1999, .v2017, .v2024]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- "without the effective consent of the owner". §§ 1.07(a)(19), 30.02(a) -/
def withoutConsent (f : BurglaryFacts) : Bool :=
  !(f.consentGiven && !(f.consentByForceThreatFraud || f.consenterKnownUnauthorized
      || f.consenterKnownIncapable || f.consentOnlyToDetect))

/-- § 30.02(b): "enter" means to intrude any part of the body, or any physical
object connected with the body. -/
def entered (f : BurglaryFacts) : Bool := f.bodyInside || f.objectInside

/-- "a felony, theft, or an assault"; "or an assault" from 1 September 1999. -/
def Aim.counts (a : Aim) (v : Version := .v2024) : Bool :=
  a.felony || a.theft || (v.atLeast .v1999 && a.assault)

/-- § 30.02(a)(1): "enters a habitation, or a building (or any portion of a
building) not then open to the public, with intent to commit a felony, theft, or
an assault". -/
def s3002a1 (f : BurglaryFacts) (v : Version := .v2024) : Bool :=
  withoutConsent f && entered f &&
    (f.premises.habitation || (f.premises.building && !f.premises.openToPublic)) &&
    f.intentOnEntry.any (·.counts v)

/-- § 30.02(a)(2): "remains concealed, with intent to commit a felony, theft, or
an assault, in a building or habitation". The building may be open to the public. -/
def s3002a2 (f : BurglaryFacts) (v : Version := .v2024) : Bool :=
  withoutConsent f && f.remainedConcealed &&
    (f.premises.building || f.premises.habitation) &&
    f.intentWhileConcealed.any (·.counts v)

/-- § 30.02(a)(3): "enters a building or habitation and commits or attempts to
commit a felony, theft, or an assault". No intent to commit the further offense
at the time of entry is asked, but the entry needs a culpable mental state:
"intent, knowledge, or recklessness suffices" (§ 6.02(c)). -/
def s3002a3 (f : BurglaryFacts) (v : Version := .v2024) : Bool :=
  withoutConsent f && entered f && f.entryMental.atLeastReckless &&
    (f.premises.building || f.premises.habitation) &&
    f.committed.any (·.counts v)

/-- § 30.02(a): burglary, by any subdivision. -/
def burglary (f : BurglaryFacts) (v : Version := .v2024) : Bool :=
  s3002a1 f v || s3002a2 f v || s3002a3 f v

/-- "a felony other than felony theft" -/
def Aim.otherFelony (a : Aim) : Bool := a.felony && !a.theft

/-- A party "entered the habitation with intent to commit a felony other than
felony theft". -/
def enteredForOtherFelony (f : BurglaryFacts) : Bool :=
  (entered f && f.intentOnEntry.any (·.otherFelony)) || f.partyIntended.any (·.otherFelony)

/-- § 30.02(d): first degree. Before 1 September 1994 the three grounds were
alternatives: a habitation; an armed party; injury or attempted injury. -/
def s3002d (f : BurglaryFacts) (v : Version := .v2024) : Bool :=
  match v with
  | .v1974 => f.premises.habitation || f.armed || f.injuredOrTried
  | .v1994 => f.premises.habitation && enteredForOtherFelony f
  | _ => f.premises.habitation &&
      (enteredForOtherFelony f || f.committed.any (·.otherFelony)
        || f.partyCommitted.any (·.otherFelony))

/-- § 30.02(c-1): third degree: a commercial building where a controlled
substance is stored, entered (or hidden in) to steal one. From 1 September 2017. -/
def s3002c1 (f : BurglaryFacts) (v : Version := .v2024) : Bool :=
  v.atLeast .v2017 && f.premises.building && f.premises.commercialDrugStore &&
    ((entered f && f.intentOnEntry.any fun a => a.theft && a.drugs) ||
     (f.remainedConcealed && f.intentWhileConcealed.any fun a => a.theft && a.drugs))

/-- § 30.02(c-2): third degree: a building other than a habitation, in the course
of an offense under § 20.05(a)(2). From 6 February 2024. -/
def s3002c2 (f : BurglaryFacts) (v : Version := .v2024) : Bool :=
  v.atLeast .v2024 && f.premises.building && !f.premises.habitation && f.harboringWhileAtIt

/-- The grade of a burglary under version `v`; `none` if the facts are not
burglary. (d), then (c-1) and (c-2), then (c): "Except as provided in Subsection
(c-1), (c-2), or (d)". Before 1 September 1994 every other burglary was second
degree. -/
def burglaryGrade (f : BurglaryFacts) (v : Version := .v2024) : Option Grade :=
  if burglary f v then
    some (if s3002d f v then .first
      else if s3002c1 f v || s3002c2 f v then .third
      else if f.premises.habitation || v == .v1974 then .second
      else .stateJail)
  else none

/-- One burglary per unlawful entry, however many people are attacked inside
(*Ex parte Cavazos*, 203 S.W.3d 333 (Tex. Crim. App. 2006); see
`CaseLaw.unitOfBurglary`). -/
def burglaryConvictions (unlawfulEntries _victimsInside : Nat) : Nat := unlawfulEntries

/-! ## 5. The law on the day of the offense -/

/-- § 29.03(a) as it stood on day `d`: (a)(3) from 1 September 1989. -/
def aggravatedRobberyOn (d : Day) (f : RobberyFacts) : Bool :=
  date 1974 1 1 ≤ d &&
    (s2903a1 f || s2903a2 f || (date 1989 9 1 ≤ d && s2903a3 f))

/-- § 29.02(a) on day `d`; the words have not changed since 1974. -/
def robberyOn (d : Day) (f : RobberyFacts) : Bool := date 1974 1 1 ≤ d && robbery f

/-- The robbery grade on day `d`; `none` if not robbery, or before 1974. -/
def robberyGradeOn (d : Day) (f : RobberyFacts) : Option Grade :=
  if aggravatedRobberyOn d f then some .first
  else if robberyOn d f then some .second
  else none

/-- § 30.02(a) on day `d`; `false` before 1974. -/
def burglaryOn (d : Day) (f : BurglaryFacts) : Bool :=
  match versionOn d with
  | some v => burglary f v
  | none => false

/-- The burglary grade on day `d`; `none` if not burglary, or before 1974. -/
def burglaryGradeOn (d : Day) (f : BurglaryFacts) : Option Grade :=
  (versionOn d).bind (burglaryGrade f ·)

/-! ## 6. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "1.07"), (.PE, "6.02"), (.PE, "20.05"), (.PE, "29.01"), (.PE, "29.02"),
   (.PE, "29.03"), (.PE, "30.01"), (.PE, "30.02")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The sections whose amendments since 1 January 1974 the dated rules account
for. -/
def versioned : List (Code × String) :=
  [(.PE, "6.02"), (.PE, "29.01"), (.PE, "29.02"), (.PE, "29.03"), (.PE, "30.01"),
   (.PE, "30.02")]

/-- Aggravated robbery is robbery with something more. -/
theorem aggravated_is_robbery (f : RobberyFacts) (h : aggravatedRobbery f = true) :
    robbery f = true := by
  unfold aggravatedRobbery s2903a1 s2903a2 s2903a3 at h
  cases hr : robbery f
  · simp [hr] at h
  · rfl

/-- With no injury, no threat and no one put in fear there is no robbery,
whatever weapon the thief carried. -/
theorem no_violence_no_robbery (f : RobberyFacts) (h : f.harm.bodily = false)
    (ht : f.threatened = false) (hf : f.putInFear = false) : robbery f = false := by
  simp [robbery, s2902a1, s2902a2, h, ht, hf]

/-- Without the intent to obtain or keep the property when the violence happened
there is no robbery: a theft thought of only afterwards is not one. -/
theorem afterthought_is_not_robbery (f : RobberyFacts) (h : f.intendedToGetOrKeep = false) :
    robbery f = false := by
  simp [robbery, s2902a1, s2902a2, theftNexus, h]

/-- An entry with no culpable mental state is not burglary under (a)(3). -/
theorem a3_needs_mental_state (f : BurglaryFacts) (v : Version) (h : f.entryMental = .none) :
    s3002a3 f v = false := by
  simp [s3002a3, h, Mental.atLeastReckless]

/-- The current text is what the dated rules give from 1 September 1989. -/
theorem robberyGradeOn_current (d : Day) (h : date 1989 9 1 ≤ d) (f : RobberyFacts) :
    robberyGradeOn d f = robberyGrade f := by
  have h74 : date 1974 1 1 ≤ d := by
    have h89 : (date 1989 9 1).n ≤ d.n := h
    have : (date 1974 1 1).n ≤ (date 1989 9 1).n := by decide
    exact Nat.le_trans this h89
  simp [robberyGradeOn, robberyGrade, aggravatedRobberyOn, aggravatedRobbery, robberyOn, h, h74]

/-- Since 1 September 1994 a burglary of a habitation is never a state jail felony. -/
theorem habitation_never_state_jail (f : BurglaryFacts) (v : Version)
    (h : f.premises.habitation = true) : burglaryGrade f v ≠ some .stateJail := by
  unfold burglaryGrade
  repeat' split
  all_goals simp_all

/-- Each version is the one in force on the day it took effect and not on the day
before. -/
theorem versionOn_boundaries :
    ([.v1974, .v1994, .v1995, .v1999, .v2017, .v2024] : List Version).all (fun v =>
      versionOn v.since == some v && versionOn ⟨v.since.n - 1⟩ != some v) = true ∧
    versionOn (date 1973 12 31) = none := by decide

/-! ### Worked cases -/

-- A pistol pointed at a clerk: aggravated robbery, first degree.
example : robberyGrade { threatened := true, threatMental := .intentional, weapon :=
    { possessed := true, firearm := true, shown := true, wielded := true } } = some .first := by
  decide
-- A knife the victim never saw, but the robber had and spoke of (Herring): first degree.
example : robberyGrade { threatened := true, threatMental := .intentional, weapon :=
    { possessed := true, capableAsUsed := true, spokenOf := true } } = some .first := by decide
-- "I have a gun" with no gun: robbery only.
example : robberyGrade { threatened := true, threatMental := .intentional, weapon :=
    { firearm := true, spokenOf := true } } = some .second := by decide
-- A wrist twisted in an attempted theft: the theft need not succeed.
example : robberyGrade
    { timing := .duringAttempt, harm := { physicalPain := true }, harmMental := .knowing }
      = some .second := by decide
-- Violence after the flight is over is not robbery.
example : robberyGrade
    { timing := .afterFlight, harm := { physicalPain := true }, harmMental := .intentional }
      = none := by decide
-- A 70 year old knocked down: second degree before 1 September 1989, first from then.
example :
    let f : RobberyFacts := { harm := { physicalPain := true }, harmMental := .reckless,
                              otherAge := 70 }
    robberyGradeOn (date 1989 8 31) f = some .second ∧
    robberyGradeOn (date 1989 9 1) f = some .first := by decide

/-- A house. -/
def house : Premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true }

/-- A store, closed for the night. -/
def closedStore : Premises := { enclosed := true, intendedForUse := true }

-- A hand through a window to steal from a house: second degree.
example : burglaryGrade
    { premises := house, bodyInside := true, intentOnEntry := [{ theft := true }] }
      = some .second := by decide
-- The same at a closed store: state jail felony; second degree before 1 September 1994.
example :
    let f : BurglaryFacts := { premises := closedStore, bodyInside := true,
                               intentOnEntry := [{ theft := true }] }
    burglaryGradeOn (date 1994 8 31) f = some .second ∧
    burglaryGradeOn (date 1994 9 1) f = some .stateJail := by decide
-- A shoplifter in an open store, hiding nowhere: (a)(1) fails for the open
-- store, but (a)(3) has no such words, so only consent keeps it from burglary.
example :
    let f : BurglaryFacts :=
      { premises := { closedStore with openToPublic := true }, bodyInside := true,
        intentOnEntry := [{ theft := true }], committed := [{ theft := true }] }
    s3002a1 f = false ∧ s3002a3 f = true ∧ burglary { f with consentGiven := true } = false := by
  decide
-- A theft inside a closed store: (a)(3) if the entry was reckless as to consent,
-- not if it was only negligent.
example :
    let f : BurglaryFacts := { premises := closedStore, bodyInside := true,
                               entryMental := .reckless, committed := [{ theft := true }] }
    s3002a3 f = true ∧ s3002a3 { f with entryMental := .negligent } = false := by decide
-- Entering a house to commit a misdemeanor assault: burglary only from 1 September 1999.
example :
    let f : BurglaryFacts := { premises := house, bodyInside := true,
                               intentOnEntry := [{ assault := true }] }
    burglaryGradeOn (date 1999 8 31) f = none ∧
    burglaryGradeOn (date 1999 9 1) f = some .second := by decide
-- A robbery committed inside a house, not intended on entry: first degree only from 1995.
example :
    let f : BurglaryFacts :=
      { premises := house, bodyInside := true,
        intentOnEntry := [{ theft := true }], committed := [{ felony := true }] }
    burglaryGradeOn (date 1995 8 31) f = some .second ∧
    burglaryGradeOn (date 1995 9 1) f = some .first := by decide
-- Felony theft in a house stays second degree.
example : burglaryGrade
    { premises := house, bodyInside := true, intentOnEntry := [{ theft := true, felony := true }] }
      = some .second := by decide
-- Two inhabitants assaulted after one break-in: one burglary.
example : burglaryConvictions 1 2 = 1 := by decide

/-- **(c-1) can lower a grade.** A hospital or nursing facility room that is also
a habitation, entered to steal drugs, is third degree under (c-1), which (c)
yields to; without the drugs it would be second degree. -/
theorem drug_theft_in_a_dwelling_is_third :
    let p : Premises := { house with commercialDrugStore := true }
    burglaryGrade
        { premises := p, bodyInside := true, intentOnEntry := [{ theft := true, drugs := true }] }
      = some .third ∧
    burglaryGrade
        { premises := p, bodyInside := true, intentOnEntry := [{ theft := true }] }
      = some .second := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- § 29.03(a)(3) states no mental state about the victim's age or disability. -/
def knowledgeOfAge : OpenQuestion where
  sections := [(.PE, "29.03")]
  question := "Must the State prove the actor knew the other person was 65 or older, or \
    disabled, under § 29.03(a)(3)?"
  assumed := "No: the person's actual age or condition is enough (`s2903a3`)."

/-- § 29.02(a) asks for the course of theft and an intent about the property. The
practice commentary, quoted in *Lane v. State* (Tex. Crim. App. 1989), also asks
that the violence be for the purpose of the theft. -/
def violenceForTheTheft : OpenQuestion where
  sections := [(.PE, "29.02")]
  question := "Must the violence or threat be for the purpose of the theft, or is it enough \
    that it happens in the course of the theft while the actor intends to obtain or keep the \
    property?"
  assumed := "It is enough (`theftNexus`): the words of § 29.02(a) name no purpose for the \
    violence, and Sorrells v. State, 343 S.W.3d 152 (Tex. Crim. App. 2011), holds that whether \
    the assault was meant to facilitate the theft is not itself an element."

/-- § 30.02(a)(3) names no culpable mental state. -/
def mentalStateForEntry : OpenQuestion where
  sections := [(.PE, "30.02"), (.PE, "6.02")]
  question := "In a burglary under § 30.02(a)(3), is a reckless entry enough?"
  assumed := "Yes, as § 6.02(c) is written (`s3002a3`). Day v. State, 532 S.W.2d 302 (Tex. \
    Crim. App. 1976), n.1, says the entry must be knowing or intentional. Later authority was \
    not checked."

/-- The words "uses or exhibits". -/
def usesOrExhibits : OpenQuestion where
  sections := [(.PE, "29.03")]
  question := "Does an actor who has a deadly weapon, never shown, and relies on it to \
    threaten or to facilitate the theft \"use or exhibit\" it?"
  assumed := "Yes (`Weapon.usedOrExhibited`), as McCain v. State, 22 S.W.3d 497 (Tex. Crim. \
    App. 2000), and Herring v. State, 202 S.W.3d 764 (Tex. Crim. App. 2006), read it."

def unitOfBurglary : OpenQuestion where
  sections := [(.PE, "30.02")]
  question := "When one unlawful entry is followed by offenses against several people, how \
    many burglaries are there?"
  assumed := "One for each unlawful entry (`burglaryConvictions`), as Ex parte Cavazos, \
    203 S.W.3d 333 (Tex. Crim. App. 2006), holds."

/-- (c-1) is not limited to places that are not habitations (`drug_theft_in_a_dwelling_is_third`). -/
def drugTheftInDwelling : OpenQuestion where
  sections := [(.PE, "30.02")]
  question := "Is a burglary to steal drugs from a commercial building that is also a \
    habitation a third degree felony under (c-1) rather than second degree under (c)(2)?"
  assumed := "Yes, as written: (c) applies \"except as provided in Subsection (c-1)\"."

theorem knowledgeOfAge_settled : Settled knowledgeOfAge := sorry

def violenceForTheTheft_ruling : Ruling violenceForTheTheft where
  citation := "Sorrells v. State, 343 S.W.3d 152, 157-58 (Tex. Crim. App. 2011)"
  opinion := 2538822
  court := .highest
  words := "The appellant’s motive in committing the assault — whether “[the appellant’s] assault of \
    Rice was intended to facilitate the theft” ... may be probative of the nexus element, but \
    it is not itself an element of the offense of robbery. The nexus element is that the \
    assault was committed “in the course of committing theft,” which is defined as “conduct \
    that occurs in an attempt to commit, during the commission, or in the immediate flight \
    after the attempt or commission of theft.”"
  holding := "The violence need not be for the purpose of the theft; it is enough that it occurs in the \
    course of committing theft. The intent to obtain or maintain control of the property \
    remains a separate requirement of 29.02(a)."
  changed := false
  currency := "PE 29.01 and 29.02 were last amended in 1993, before this opinion."

theorem mentalStateForEntry_settled : Settled mentalStateForEntry := sorry
def usesOrExhibits_ruling : Ruling usesOrExhibits where
  citation := "Herring v. State, 202 S.W.3d 764, 766 (Tex. Crim. App. 2006)"
  opinion := 1672847
  court := .highest
  words := "The Court of Appeals' holding that unless a complainant sees or feels the deadly weapon in \
    question, an admission of possession and a threat to kill are legally insufficient to \
    establish use of a deadly weapon is not supported by our case law."
  holding := "Yes. A weapon never seen or felt is \"used\" when its possession facilitates the offense, as \
    where the actor threatens to kill and takes the money while he has it."
  changed := false
  currency := "§§ 29.02 and 29.03 have not been amended since 1994."
def unitOfBurglary_ruling : Ruling unitOfBurglary where
  citation := "Ex parte Cavazos, 203 S.W.3d 333, 336-37 (Tex. Crim. App. 2006)"
  opinion := 1630968
  court := .highest
  words := "Thus, the complainant is not the appropriate allowable unit of prosecution in a burglary, \
    rather, the allowable unit of prosecution in a burglary is the unlawful entry. Applicant's \
    convictions violate double jeopardy because he was punished multiple times for a single \
    unlawful entry."
  holding := "One for each unlawful entry, however many people are inside; the complainant is not the \
    unit."
  changed := false
  currency := "Cavazos construed § 30.02(a) as it stood before assault was added to the intended or \
    committed offenses; that and the later changes to the grades in (c) and (d) leave the \
    offense defined by the entry or concealment."
theorem drugTheftInDwelling_settled : Settled drugTheftInDwelling := sorry

end CaseLaw

end TxLaw.Rules.PE.RobberyAndBurglary
