import TxLaw.Rules.PE.SexualConductObscenityAndGambling
import TxLaw.Rules.PE.CombinationsBailJumpingAndDocuments
import TxLaw.Rules.PE.ChallengedOffenses

/-!
# Penal Code §§ 21.07, 21.09, 36.05 and 39.01: public lewdness, bestiality, tampering with a witness, and two definitions of abuse of office

From the official text, current through 2025. A reading aid, not legal advice.

Read with § 21.01(1)–(3), § 36.01(3), § 1.07(a)(9), (30), (40), § 39.02(a)
(where the two definitions of § 39.01 are used) and Family Code § 71.004 (named
by § 36.05(e-1)–(e-3)). Shared with other blocks: the parts of the body and
"deviate sexual intercourse" (`PE.SexualConductObscenityAndGambling`),
"benefit" of § 36.01(3) (`PE.CombinationsBailJumpingAndDocuments`) and the
threats of "coercion" (`PE.ChallengedOffenses`).

**Modelled.**
* § 21.07(a)–(b), with former (a)(4) (animals) for offenses before September 1,
  2017, and the grade before September 1, 2023.
* § 21.09(a)(1)–(10), (b), (c).
* § 36.05(a), (b), (c), (d), (e), (e-1), (e-2), (e-3), (f), with the grades
  before September 1, 2011 and before September 1, 2013.
* § 39.01(1)–(2).

**Dates and older texts.** The day to give is that of the first element of the
offense: each amending Act below leaves an offense with any element before its
effective date under the former law.
* § 21.07: S.B. 1232 (85th Leg.), September 1, 2017, moved the animal conduct of
  (a)(4) to § 21.09; S.B. 1179 (88th Leg.), September 1, 2023, added the felony
  for a civilly committed actor.
* § 21.09: added September 1, 2017 (S.B. 1232).
* § 36.05: H.B. 1856 (82nd Leg.), September 1, 2011, replaced the single state
  jail felony with (d)–(e) and added (f); S.B. 1360 (83rd Leg.), September 1,
  2013, added (e-1)–(e-3) and repunctuated (a).

**Not modelled.**
* What the former law allowed where conduct before September 1, 2011 was both
  tampering and another offense: `charges` gives no answer there.
* The text before September 1, 1994. The Act of 1997 (ch. 721) that amended
  § 36.05 was not read: the 1993 act as held prints (a)(5) as the prosecution "of
  another witness", so (a)(5) of an offense before September 1, 1997 may not be
  what is modelled here.
* § 36.06 (obstruction or retaliation), despite the file's name: it was not part
  of this block's task.
* § 39.02 itself (grades, aggregation, travel awards) and §§ 39.015–39.06; only
  the two definitions. See `PE.ChallengedOffenses` for § 39.02(a)(2) and a veto.
* Findings are inputs: who is a "witness or prospective witness", whether a
  proceeding is "official" (§ 1.07(a)(33)), whether an act is "family violence"
  (Fam. Code § 71.004) or a proceeding "involves" it, "serious bodily injury",
  whether a law "specifically applies" to public servants, intent.
* Other offenses the same conduct may be (§§ 21.08, 42.09, 42.092), registration,
  enhancement under § 12.42, and the defenses of chapters 8 and 9.
-/

namespace TxLaw.Rules.PE.RetaliationIndecencyAndOfficials

open TxLaw.Rules.PE.SexualConductObscenityAndGambling (BodyPart Deviate)
open TxLaw.Rules.PE.CombinationsBailJumpingAndDocuments (Gain)
open TxLaw.Rules.PE.ChallengedOffenses (Threat)

/-! ## 1. § 21.07: public lewdness -/

/-- § 1.07(a)(40): "Public place" means "any place to which the public or a
substantial group of the public has access and includes, but is not limited to,
streets, highways, and the common areas of schools, hospitals, apartment houses,
office buildings, transport facilities, and shops." -/
inductive Place where
  /-- "streets, highways" -/
  | streetOrHighway
  /-- "the common areas of schools, hospitals, apartment houses, office
  buildings, transport facilities, and shops" -/
  | commonArea
  /-- Any other place "to which the public or a substantial group of the public
  has access". -/
  | otherWithPublicAccess
  | noPublicAccess
  deriving DecidableEq, Repr

def Place.isPublic (p : Place) : Bool := p != .noPublicAccess

/-- Who touches whom. -/
inductive Parties where
  | actorTouchesOther | otherTouchesActor
  /-- The actor's touching of the actor's own body, with nobody else. -/
  | ownBody
  deriving DecidableEq, Repr

/-- A touching. -/
structure Contact where
  parties : Parties
  /-- The part of the body touched. -/
  touched : BodyPart
  /-- "with intent to arouse or gratify the sexual desire of any person" -/
  intentToArouse : Bool
  /-- Fabric lay between (`CaseLaw.throughClothing`): it makes no difference. -/
  throughClothing : Bool := false
  deriving DecidableEq, Repr

/-- § 21.01(2): "any touching of the anus, breast, or any part of the genitals of
another person with intent to arouse or gratify the sexual desire of any
person." A touching through clothing is a touching (*Resnick*,
`CaseLaw.throughClothing`). **A choice:** "another person" is a person other than
the one who touches, so one who is touched engages in the act too
(`CaseLaw.touchedByAnother`). -/
def sexualContact (c : Contact) : Bool :=
  c.parties != .ownBody && c.touched.listed && c.intentToArouse

/-- The parts of a person § 21.09(a)(1) and former § 21.07(a)(4) name. -/
inductive PersonPart where
  | mouth | anus | genitals | otherPart
  deriving DecidableEq, Repr

/-- The parts of an animal they name. -/
inductive AnimalPart where
  | mouth | anus | genitals | otherPart
  deriving DecidableEq, Repr

/-- The acts § 21.07(a) lists. -/
inductive LewdAct where
  /-- (a)(1): "act of sexual intercourse", § 21.01(3): "any penetration of the
  female sex organ by the male sex organ". -/
  | intercourse
  /-- (a)(2): "act of deviate sexual intercourse", § 21.01(1). -/
  | deviate (k : Deviate)
  /-- (a)(3): "act of sexual contact". -/
  | contact (c : Contact)
  /-- Former (a)(4): "act involving contact between the person's mouth or
  genitals and the anus or genitals of an animal or fowl." -/
  | animal (person : PersonPart) (animal : AnimalPart)
  deriving DecidableEq, Repr

/-- Former § 21.07(a)(4). The person's anus is not named. -/
def formerAnimalContact (p : PersonPart) (a : AnimalPart) : Bool :=
  (p == .mouth || p == .genitals) && (a == .anus || a == .genitals)

/-- Is the act one § 21.07(a) listed on day `d`? -/
def listedAct (d : Day) : LewdAct → Bool
  | .intercourse => true
  | .deviate _ => true
  | .contact c => sexualContact c
  | .animal p a => decide (d < date 2017 9 1) && formerAnimalContact p a

structure Lewdness where
  act : LewdAct
  /-- "knowingly engages" -/
  mental : Culpability := .knowing
  place : Place
  /-- The actor's mental state about "whether another is present who will be
  offended or alarmed by the person's" act; `none` if the actor gave it no
  culpable thought. **A choice:** nobody need in fact be present
  (`CaseLaw.anotherMustBePresent`). -/
  aboutPresence : Option Culpability := none
  /-- "civilly committed as a sexually violent predator under Chapter 841,
  Health and Safety Code" -/
  civilCommitted : Bool := false
  firstElement : Day := date 2026 1 1
  deriving DecidableEq, Repr

/-- "in a public place or, if not in a public place, the person is reckless about
whether another is present who will be offended or alarmed". In a public place
nothing is asked about who is there. **A choice:** "knowingly" does not ask that
the actor know the place is public (`CaseLaw.knowsPlaceIsPublic`). -/
def lewdSetting (x : Lewdness) : Bool :=
  x.place.isPublic || x.aboutPresence.any (·.proves .reckless)

/-- § 21.07(a); `none` before September 1, 1994. -/
def offense2107 (x : Lewdness) : Option Bool :=
  if x.firstElement < date 1994 9 1 then none
  else some (x.mental.proves .knowing && listedAct x.firstElement x.act && lewdSetting x)

/-- § 21.07(b): "a Class A misdemeanor, except that the offense is a felony of
the third degree if the actor is civilly committed as a sexually violent
predator". The exception is for offenses on or after September 1, 2023. -/
def grade2107 (x : Lewdness) : Option Grade :=
  if offense2107 x == some true then
    some (if x.civilCommitted && decide (date 2023 9 1 ≤ x.firstElement) then .third else .classA)
  else none

private def kiss : Contact := { parties := .actorTouchesOther, touched := .breast, intentToArouse := true }
private def inStreet : Lewdness := { act := .contact kiss, place := .streetOrHighway }

#guard Place.isPublic .commonArea && !Place.isPublic .noPublicAccess
#guard sexualContact kiss && sexualContact { kiss with throughClothing := true }
#guard sexualContact { kiss with parties := .otherTouchesActor }
#guard !sexualContact { kiss with parties := .ownBody, touched := .genitals }
#guard !sexualContact { kiss with touched := .other } && !sexualContact { kiss with intentToArouse := false }
#guard grade2107 inStreet == some .classA
#guard grade2107 { inStreet with civilCommitted := true } == some .third
#guard grade2107 { inStreet with civilCommitted := true, firstElement := date 2023 8 31 } == some .classA
-- Not in a public place: recklessness about another's presence is needed.
#guard offense2107 { inStreet with place := .noPublicAccess } == some false
#guard offense2107 { inStreet with place := .noPublicAccess, aboutPresence := some .reckless } == some true
#guard offense2107 { inStreet with place := .noPublicAccess, aboutPresence := some .criminalNegligence }
  == some false
#guard offense2107 { inStreet with mental := .reckless } == some false
#guard offense2107 { act := .intercourse, place := .commonArea } == some true
#guard offense2107 { act := .deviate .penetrationWithObject, place := .otherWithPublicAccess } == some true
-- Former (a)(4): on August 31, 2017, not on September 1.
#guard offense2107 { act := .animal .mouth .genitals, place := .commonArea, firstElement := date 2017 8 31 }
  == some true
#guard offense2107 { act := .animal .mouth .genitals, place := .commonArea, firstElement := date 2017 9 1 }
  == some false
#guard offense2107 { act := .animal .anus .genitals, place := .commonArea, firstElement := date 2017 8 31 }
  == some false
#guard offense2107 { inStreet with firstElement := date 1994 8 31 } == none

/-- **In a public place the actor's thought about onlookers is irrelevant.** -/
theorem public_place_needs_no_onlooker (x : Lewdness) (h : x.place.isPublic = true)
    (m : Option Culpability) : offense2107 { x with aboutPresence := m } = offense2107 x := by
  simp [offense2107, lewdSetting, h]

/-- **A touching of one's own body alone is never sexual contact.** -/
theorem own_body_is_no_contact (c : Contact) (h : c.parties = .ownBody) : sexualContact c = false := by
  simp [sexualContact, h]

/-- **Every public lewdness is a Class A misdemeanor or a third degree felony.** -/
theorem grade2107_two_grades (x : Lewdness) (g : Grade) (h : grade2107 x = some g) :
    g = .classA ∨ g = .third := by
  unfold grade2107 at h
  split at h
  · split at h <;> simp at h <;> simp [← h]
  · simp at h

/-! ## 2. § 21.09: bestiality -/

/-- "a generally accepted and otherwise lawful animal husbandry or veterinary
practice". (a)(2), (a)(4), (c) -/
structure Practice where
  husbandryOrVeterinary : Bool := false
  generallyAccepted : Bool := false
  otherwiseLawful : Bool := false
  deriving DecidableEq, Repr

def Practice.qualifies (p : Practice) : Bool :=
  p.husbandryOrVeterinary && p.generallyAccepted && p.otherwiseLawful

/-- What is done with an animal. -/
inductive Physical where
  /-- (a)(1) -/
  | contact (person : PersonPart) (animal : AnimalPart)
  /-- (a)(2): "fondles or touches", "including touching through clothing". -/
  | touching (animal : AnimalPart) (throughClothing : Bool)
  /-- (a)(3): "causes an animal to contact the seminal fluid of the person" -/
  | seminalFluid
  /-- (a)(4): "inserts any part of a person's body or any object into" it. -/
  | insertion (animal : AnimalPart)
  deriving DecidableEq, Repr

structure Deed where
  physical : Physical
  /-- The manner in which it is done. -/
  manner : Practice := {}
  deriving DecidableEq, Repr

/-- "the anus or genitals of an animal" -/
def AnimalPart.anusOrGenitals (a : AnimalPart) : Bool := a == .anus || a == .genitals

/-- (a)(1)(A): "the person's mouth, anus, or genitals and the anus or genitals of
an animal". -/
def s2109a1A (p : PersonPart) (a : AnimalPart) : Bool := p != .otherPart && a.anusOrGenitals

/-- (a)(1)(B): "the person's anus or genitals and the mouth of the animal". -/
def s2109a1B (p : PersonPart) (a : AnimalPart) : Bool := (p == .anus || p == .genitals) && a == .mouth

/-- Which of Subdivisions (1)–(4) the deed is "conduct described by". (1) and (3)
carry no qualification for husbandry or veterinary practice; (2) and (4) do. -/
def Deed.subdivisions (d : Deed) : List Nat :=
  match d.physical with
  | .contact p a => if s2109a1A p a || s2109a1B p a then [1] else []
  | .touching a _ => if a.anusOrGenitals && !d.manner.qualifies then [2] else []
  | .seminalFluid => [3]
  | .insertion a => if a.anusOrGenitals && !d.manner.qualifies then [4] else []

/-- "conduct described by Subdivision (1), (2), (3), or (4)" -/
def Deed.described (d : Deed) : Bool := !d.subdivisions.isEmpty

/-- The actor's part. -/
inductive Role where
  /-- (1)–(4), and (9) "in the presence of a child younger than 18 years of age";
  the age of the youngest child present. **A choice:** "knowingly" does not ask
  that the actor know of the child (`CaseLaw.knowsChildPresent`). -/
  | engages (d : Deed) (youngestChildPresent : Option Nat)
  /-- (5): "possesses, sells, transfers, purchases, or otherwise obtains an animal
  with the intent that the animal be used for" it. -/
  | obtains (intended : Deed) (intentForThatUse : Bool)
  /-- (6): "organizes, promotes, conducts, or participates as an observer of" it. -/
  | organizesOrObserves (d : Deed)
  /-- (7): "causes a person to engage or aids a person in engaging in" it. -/
  | causesOrAids (d : Deed)
  /-- (8): "permits" it "to occur on any premises under the person's control". -/
  | permits (d : Deed) (premisesUnderControl : Bool)
  /-- (10): "advertises, offers, or accepts the offer of an animal with the intent
  that the animal be used in this state for" it. Only (10) says "in this state". -/
  | advertises (intended : Deed) (intentForThatUse : Bool) (inThisState : Bool)
  deriving DecidableEq, Repr

/-- What came to the animal. (b) -/
inductive Harm where
  | none | lesser | seriousBodilyInjury | death
  deriving DecidableEq, Repr

structure Bestiality where
  role : Role
  mental : Culpability := .knowing
  /-- The practice "the conduct engaged in by the actor" is, where that conduct
  is not itself the deed (Subdivisions (5)–(8) and (10)). -/
  ownConduct : Practice := {}
  harm : Harm := .none
  firstElement : Day := date 2026 1 1
  deriving DecidableEq, Repr

/-- § 21.09(c): "It is an exception to the application of this section that the
conduct engaged in by the actor is a generally accepted and otherwise lawful
animal husbandry or veterinary practice." It reaches every subdivision, (1) and
(3) among them. -/
def exception2109 (x : Bestiality) : Bool :=
  x.ownConduct.qualifies ||
    match x.role with
    | .engages d _ => d.manner.qualifies
    | _ => false

/-- The subdivisions of § 21.09(a) the role makes out. -/
def roleSubdivisions : Role → List Nat
  | .engages d child =>
    d.subdivisions ++ (if d.described && child.any (· < 18) then [9] else [])
  | .obtains d intent => if intent && d.described then [5] else []
  | .organizesOrObserves d => if d.described then [6] else []
  | .causesOrAids d => if d.described then [7] else []
  | .permits d control => if control && d.described then [8] else []
  | .advertises d intent inState => if intent && inState && d.described then [10] else []

/-- § 21.09(a) and (c): the subdivisions violated. -/
def subdivisions2109 (x : Bestiality) : List Nat :=
  if x.mental.proves .knowing && !exception2109 x then roleSubdivisions x.role else []

/-- § 21.09(b), for an offense under Subdivision `n`: "a state jail felony, unless
the offense is committed under Subsection (a)(9) or results in serious bodily
injury or death of the animal, in which event ... the second degree". -/
def gradeUnder (n : Nat) (h : Harm) : Grade :=
  if n == 9 || h == .seriousBodilyInjury || h == .death then .second else .stateJail

/-- The highest grade the facts make out; `none` without an offense or for one
begun before September 1, 2017. -/
def grade2109 (x : Bestiality) : Option Grade :=
  if x.firstElement < date 2017 9 1 then none
  else match subdivisions2109 x with
    | [] => none
    | l => some (if l.any (gradeUnder · x.harm == .second) then .second else .stateJail)

private def oral : Deed := { physical := .contact .mouth .genitals }
private def vet : Practice := { husbandryOrVeterinary := true, generallyAccepted := true, otherwiseLawful := true }

#guard oral.subdivisions == [1]
#guard (Deed.mk (.contact .genitals .mouth) {}).described
#guard !(Deed.mk (.contact .mouth .mouth) {}).described
#guard !(Deed.mk (.contact .otherPart .genitals) {}).described
#guard (Deed.mk (.touching .genitals true) {}).subdivisions == [2]
#guard !(Deed.mk (.touching .genitals false) vet).described
#guard (Deed.mk (.touching .genitals false) { vet with otherwiseLawful := false }).described
#guard (Deed.mk .seminalFluid {}).subdivisions == [3]
#guard (Deed.mk (.insertion .anus) {}).subdivisions == [4]
#guard !(Deed.mk (.insertion .mouth) {}).described
#guard subdivisions2109 { role := .engages oral none } == [1]
#guard subdivisions2109 { role := .engages oral (some 17) } == [1, 9]
#guard subdivisions2109 { role := .engages oral (some 18) } == [1]
#guard subdivisions2109 { role := .obtains oral true } == [5]
#guard subdivisions2109 { role := .obtains oral false } == []
#guard subdivisions2109 { role := .organizesOrObserves oral } == [6]
#guard subdivisions2109 { role := .causesOrAids oral } == [7]
#guard subdivisions2109 { role := .permits oral true } == [8]
#guard subdivisions2109 { role := .permits oral false } == []
#guard subdivisions2109 { role := .advertises oral true true } == [10]
#guard subdivisions2109 { role := .advertises oral true false } == []
#guard subdivisions2109 { role := .engages oral none, mental := .reckless } == []
-- (c) reaches (3), which has no qualification of its own.
#guard subdivisions2109 { role := .engages { physical := .seminalFluid, manner := vet } none } == []
#guard subdivisions2109 { role := .organizesOrObserves oral, ownConduct := vet } == []
#guard grade2109 { role := .engages oral none } == some .stateJail
#guard grade2109 { role := .engages oral (some 10) } == some .second
#guard grade2109 { role := .engages oral none, harm := .lesser } == some .stateJail
#guard grade2109 { role := .engages oral none, harm := .seriousBodilyInjury } == some .second
#guard grade2109 { role := .obtains oral true, harm := .death } == some .second
#guard grade2109 { role := .engages oral none, firstElement := date 2017 8 31 } == none
#guard grade2109 { role := .engages oral none, firstElement := date 2017 9 1 } == some .stateJail

/-- **Every contact former § 21.07(a)(4) reached is within § 21.09(a)(1).** The
converse fails: the person's anus and the animal's mouth are new. -/
theorem former_lewdness_contact_within_bestiality (p : PersonPart) (a : AnimalPart)
    (h : formerAnimalContact p a = true) : (Deed.mk (.contact p a) {}).subdivisions = [1] := by
  cases p <;> cases a <;> first | rfl | exact absurd h (by decide)

/-- **The same act is a state jail felony under (a)(1) and a second degree felony
under (a)(9)** when a child is there: (b) grades by the subdivision. -/
theorem child_present_two_grades :
    gradeUnder 1 .none = .stateJail ∧ gradeUnder 9 .none = .second ∧
      subdivisions2109 { role := .engages oral (some 5) } = [1, 9] := by decide

/-- **The exception leaves nothing**, whatever the role. -/
theorem practice_excepts (x : Bestiality) (h : exception2109 x = true) : subdivisions2109 x = [] := by
  simp [subdivisions2109, h]

/-! ## 3. § 36.05: tampering with a witness -/

/-- What the witness is to do. (a)(1)–(5) -/
inductive Aim where
  /-- (1): "to testify falsely" -/
  | testifyFalsely
  /-- (2): "to withhold any testimony, information, document, or thing" -/
  | withhold
  /-- (3): "to elude legal process summoning him to testify or supply evidence" -/
  | eludeProcess
  /-- (4): "to absent himself from an official proceeding to which he has been
  legally summoned" -/
  | absent
  /-- (5): "to abstain from, discontinue, or delay the prosecution of another" -/
  | abandonProsecution
  deriving DecidableEq, Repr

/-- Only (4) asks that the witness "has been legally summoned". -/
def Aim.available (legallySummoned : Bool) (a : Aim) : Bool := a != .absent || legallySummoned

/-- "a witness or prospective witness in an official proceeding" -/
inductive WitnessStatus where
  | witness | prospectiveWitness | neither
  deriving DecidableEq, Repr

/-- The recipient of the influence. -/
structure Target where
  status : WitnessStatus
  /-- The proceeding is an "official proceeding", § 1.07(a)(33). -/
  officialProceeding : Bool := true
  legallySummoned : Bool := false
  deriving DecidableEq, Repr

def Target.covered (t : Target) : Bool := t.status != .neither && t.officialProceeding

/-- "offers, confers, or agrees to confer". (a) -/
inductive Tender where
  | offers | confers | agreesToConfer
  deriving DecidableEq, Repr

/-- Whether an attorney for the state helped negotiate. (c)(2) -/
inductive StateAttorney where
  | assisted | acquiesced | tookNoPart
  deriving DecidableEq, Repr

/-- The facts of the defense. (c) -/
structure Restitution where
  /-- "reasonable restitution for damages suffered by the complaining witness as a
  result of the offense" -/
  reasonableForDamagesFromOffense : Bool
  attorney : StateAttorney
  /-- The attorney "represented the state in the case". -/
  attorneyRepresentedStateInCase : Bool
  /-- The defense speaks of "the benefit received". -/
  received : Bool := true
  deriving DecidableEq, Repr

/-- § 36.05(c): both (1) and (2). **A choice:** a benefit only offered or agreed
on is not "the benefit received" (`CaseLaw.restitutionNotYetReceived`). -/
def restitutionDefense (r : Restitution) : Bool :=
  r.received && r.reasonableForDamagesFromOffense && r.attorney != .tookNoPart
    && r.attorneyRepresentedStateInCase

/-- Convictions "of an offense involving family violence" shown at trial. (e-2) -/
inductive PriorFamilyViolence where
  | none
  /-- "under the laws of this state" -/
  | thisState
  /-- "or another state" -/
  | anotherState
  /-- Federal, tribal or foreign: (e-2) does not name them. -/
  | otherJurisdiction
  deriving DecidableEq, Repr

def PriorFamilyViolence.counts (p : PriorFamilyViolence) : Bool := p == .thisState || p == .anotherState

/-- The underlying official proceeding. (d)–(e-2) -/
structure Proceeding where
  /-- "the most serious offense charged", where the proceeding "is part of the
  prosecution of a criminal case"; `none` where it is not. -/
  mostSeriousCharged : Option Grade := none
  /-- "the underlying official proceeding involves family violence, as defined by
  Section 71.004, Family Code" -/
  familyViolence : Bool := false
  prior : PriorFamilyViolence := .none
  deriving DecidableEq, Repr

/-- The offense of (a). -/
structure Approach where
  /-- "with intent to influence the witness" -/
  intentToInfluence : Bool
  target : Target
  /-- The benefit offered, conferred or agreed on, if any. -/
  tender : Option (Tender × Gain) := none
  /-- The threat of § 1.07(a)(9), if any. -/
  threat : Threat := .noThreat
  /-- "commits an act of family violence as defined by Section 71.004, Family
  Code". (e-3) -/
  actOfFamilyViolence : Bool := false
  /-- "perpetrated, in part, with the intent to cause the witness's or prospective
  witness's unavailability or failure to comply". (e-3) -/
  intentToCauseUnavailability : Bool := false
  /-- What the actor sought. -/
  aims : List Aim
  restitution : Option Restitution := none
  proceeding : Proceeding := {}
  firstElement : Day := date 2026 1 1
  deriving DecidableEq, Repr

/-- § 36.05(e-3): an act of family violence with that intent is coercion, if "the
offense is punishable under Subsection (e-1) or (e-2)", that is, the proceeding
involves family violence. For offenses on or after September 1, 2013. **A
choice:** that last clause is a condition of the deeming
(`CaseLaw.deemedCoercionNeedsProceeding`). **A further choice:** the condition is
tested by family violence in the proceeding alone, so a capital charge does not
undo the deeming, although `grade3605` punishes that case under (e) and not
under (e-1) or (e-2) (`CaseLaw.deemedCoercionCapitalCharge`). -/
def deemedCoercion (x : Approach) : Bool :=
  decide (date 2013 9 1 ≤ x.firstElement) && x.actOfFamilyViolence && x.intentToCauseUnavailability
    && x.proceeding.familyViolence

/-- The other reading of "punishable under Subsection (e-1) or (e-2)" for a
capital charge: the offense is punishable under (e), so nothing is deemed. -/
def deemedCoercionPunishableOnly (x : Approach) : Bool :=
  deemedCoercion x && x.proceeding.mostSeriousCharged != some .capital

/-- "he coerces": a threat of § 1.07(a)(9), or (e-3). -/
def coerces (x : Approach) : Bool := x.threat != .noThreat || deemedCoercion x

/-- "offers, confers, or agrees to confer any benefit", § 36.01(3). -/
def offersBenefit (x : Approach) : Bool := x.tender.any fun t => t.2.isBenefit

/-- (c): "a defense to prosecution under Subsection (a)(5)". -/
def defended (x : Approach) : Bool := x.restitution.any restitutionDefense

/-- The aims on which (a) is made out. **A choice:** the defense answers only the
benefit, not a threat made for the same end (`CaseLaw.restitutionWithCoercion`).
And (e-3) supplies the coercion only, so the intent to influence and one of
(1)–(5) are still needed (`CaseLaw.deemedCoercionOtherElements`). -/
def aimsMadeOut (x : Approach) : List Aim :=
  if x.intentToInfluence && x.target.covered then
    x.aims.filter fun a =>
      a.available x.target.legallySummoned &&
        (coerces x || (offersBenefit x && !(a == .abandonProsecution && defended x)))
  else []

/-- § 36.05(a). -/
def offense3605a (x : Approach) : Bool := !(aimsMadeOut x).isEmpty

/-- "solicits, accepts, or agrees to accept". (b) -/
inductive Taking where
  | solicits | accepts | agreesToAccept
  deriving DecidableEq, Repr

/-- The witness's offense. (b) -/
structure Acceptance where
  witness : Target
  /-- "if he knowingly ..." -/
  mental : Culpability := .knowing
  taking : Taking
  gain : Gain := {}
  /-- What the witness represented or understood the witness would do. -/
  understoodAims : List Aim
  restitution : Option Restitution := none
  proceeding : Proceeding := {}
  firstElement : Day := date 2026 1 1
  deriving DecidableEq, Repr

/-- § 36.05(b): "any of the things specified in Subsection (a)". No intent to
influence is asked. **A choice:** the defense of (c) is to prosecution "under
Subsection (a)(5)" and does not reach (b)
(`CaseLaw.restitutionDefenseForWitness`). -/
def offense3605b (y : Acceptance) : Bool :=
  y.witness.covered && y.mental.proves .knowing && y.gain.isBenefit
    && y.understoodAims.any (·.available y.witness.legallySummoned)

/-- The greater of a floor and "the most serious offense charged in the criminal
case", if there is a criminal case. (e-1), (e-2) -/
def greaterOf (floor : Grade) : Option Grade → Grade
  | none => floor
  | some c => if floor ≤ c then c else floor

/-- § 36.05(d): third degree, but in the prosecution of a criminal case "the same
category of offense as the most serious offense charged". -/
def gradeD (p : Proceeding) : Grade := p.mostSeriousCharged.getD .third

/-- (e-1) and (e-2) as written, for a proceeding that involves family violence. -/
def gradeFamily (p : Proceeding) : Grade :=
  greaterOf (if p.prior.counts then .second else .third) p.mostSeriousCharged

/-- § 36.05(d)–(e-2) on the day of the offense; `none` before September 1, 1994.
Before September 1, 2011, a state jail felony. (e-1) and (e-2) are for offenses
on or after September 1, 2013. **A choice:** with a capital charge, (e) governs
over (e-1) and (e-2), which would give "the most serious offense charged"
(`CaseLaw.capitalFamilyViolence`). -/
def grade3605 (d : Day) (p : Proceeding) : Option Grade :=
  if d < date 1994 9 1 then none
  else if d < date 2011 9 1 then some .stateJail
  else if p.mostSeriousCharged == some .capital then some .first
  else if date 2013 9 1 ≤ d ∧ p.familyViolence = true then some (gradeFamily p)
  else some (gradeD p)

/-- The grade of the actor's offense under (a). -/
def punishment3605a (x : Approach) : Option Grade :=
  if offense3605a x then grade3605 x.firstElement x.proceeding else none

/-- The grade of the witness's offense under (b). -/
def punishment3605b (y : Acceptance) : Option Grade :=
  if offense3605b y then grade3605 y.firstElement y.proceeding else none

/-- What the actor may be prosecuted under. -/
inductive Charge where
  | only3605 | onlyOther | both
  deriving DecidableEq, Repr

/-- § 36.05(f): "may be prosecuted under this section, the other law, or both",
where the conduct "also constitutes an offense under any other law". Added
September 1, 2011 (H.B. 1856, § 2: an offense with any element before that date
is governed by the former law). `d` is the day of the first element; `none`: an
overlap before then, which (f) does not answer. -/
def charges (d : Day) (alsoOtherOffense : Bool) : Option (List Charge) :=
  if !alsoOtherOffense then some [.only3605]
  else if date 2011 9 1 ≤ d then some [.only3605, .onlyOther, .both]
  else none

private def wit : Target := { status := .witness }
private def paid : Approach :=
  { intentToInfluence := true, target := wit, tender := some (.offers, {}), aims := [.testifyFalsely] }
private def settled5 : Restitution :=
  { reasonableForDamagesFromOffense := true, attorney := .acquiesced, attorneyRepresentedStateInCase := true }
private def drop : Approach :=
  { intentToInfluence := true, target := wit, tender := some (.confers, {}), aims := [.abandonProsecution],
    restitution := some settled5 }

#guard Aim.available false .withhold && !Aim.available false .absent && Aim.available true .absent
#guard wit.covered && !({ wit with status := .neither }).covered
#guard !({ wit with officialProceeding := false }).covered
#guard offense3605a paid
#guard !offense3605a { paid with intentToInfluence := false }
#guard !offense3605a { paid with tender := none }
#guard offense3605a { paid with tender := none, threat := .bodilyInjury }
#guard offense3605a { paid with tender := some (.agreesToConfer, { goesTo := .personOfDirectInterest }) }
#guard !offense3605a { paid with tender := some (.offers, { goesTo := .someoneElse }) }
#guard !offense3605a { paid with aims := [.absent] }
#guard offense3605a { paid with aims := [.absent], target := { wit with legallySummoned := true } }
#guard !offense3605a { paid with aims := [] }
-- (c): restitution negotiated with the State's attorney answers (a)(5) alone.
#guard restitutionDefense settled5 && !restitutionDefense { settled5 with attorney := .tookNoPart }
#guard !restitutionDefense { settled5 with attorneyRepresentedStateInCase := false }
#guard !restitutionDefense { settled5 with reasonableForDamagesFromOffense := false }
#guard !offense3605a drop
#guard aimsMadeOut { drop with aims := [.testifyFalsely, .abandonProsecution] } == [.testifyFalsely]
#guard offense3605a { drop with threat := .accuse }
#guard offense3605a { drop with restitution := some { settled5 with received := false } }
#guard offense3605b { witness := wit, taking := .accepts, understoodAims := [.abandonProsecution],
                      restitution := some settled5 }
#guard offense3605b { witness := wit, taking := .solicits, understoodAims := [.withhold] }
#guard !offense3605b { witness := wit, taking := .solicits, mental := .reckless, understoodAims := [.withhold] }
#guard !offense3605b { witness := wit, taking := .accepts, gain := { pecuniary := false },
                       understoodAims := [.withhold] }
-- (e-3): family violence is coercion only in a proceeding that involves it.
private def beating : Approach :=
  { intentToInfluence := true, target := wit, actOfFamilyViolence := true,
    intentToCauseUnavailability := true, aims := [.absent, .eludeProcess],
    proceeding := { familyViolence := true } }
#guard offense3605a beating && punishment3605a beating == some .third
#guard !offense3605a { beating with proceeding := {} }
#guard !offense3605a { beating with firstElement := date 2013 8 31 }
#guard offense3605a { beating with firstElement := date 2013 9 1 }
-- (d)–(e-2)
#guard grade3605 (date 2026 1 1) {} == some .third
#guard grade3605 (date 2026 1 1) { mostSeriousCharged := some .classC } == some .classC
#guard grade3605 (date 2026 1 1) { mostSeriousCharged := some .first } == some .first
#guard grade3605 (date 2026 1 1) { mostSeriousCharged := some .capital } == some .first
#guard grade3605 (date 2026 1 1) { mostSeriousCharged := some .classA, familyViolence := true }
  == some .third
#guard grade3605 (date 2026 1 1) { mostSeriousCharged := some .classA, familyViolence := true,
                                   prior := .anotherState } == some .second
#guard grade3605 (date 2026 1 1) { mostSeriousCharged := some .classA, familyViolence := true,
                                   prior := .otherJurisdiction } == some .third
#guard grade3605 (date 2026 1 1) { mostSeriousCharged := some .first, familyViolence := true,
                                   prior := .thisState } == some .first
-- A prior conviction alone, in a proceeding without family violence, does nothing.
#guard grade3605 (date 2026 1 1) { prior := .thisState } == some .third
#guard grade3605 (date 2011 8 31) { mostSeriousCharged := some .first } == some .stateJail
#guard grade3605 (date 2011 9 1) { mostSeriousCharged := some .first } == some .first
#guard grade3605 (date 2013 8 31) { familyViolence := true, prior := .thisState } == some .third
#guard grade3605 (date 2013 9 1) { familyViolence := true, prior := .thisState } == some .second
#guard grade3605 (date 1994 8 31) {} == none
-- (e-3) with a capital charge: deemed on the reading taken, graded under (e).
private def capitalBeating : Approach :=
  { beating with proceeding := { mostSeriousCharged := some .capital, familyViolence := true } }
#guard offense3605a capitalBeating && punishment3605a capitalBeating == some .first
#guard deemedCoercionPunishableOnly beating && !deemedCoercionPunishableOnly capitalBeating
-- (f)
#guard charges (date 2011 9 1) true == some [.only3605, .onlyOther, .both]
#guard charges (date 2011 8 31) true == none
#guard charges (date 2011 8 31) false == some [.only3605]
#guard charges (date 2026 1 1) false == some [.only3605]

/-- **Without intent to influence there is no offense under (a)**, family violence
or not. -/
theorem needs_intent (x : Approach) (h : x.intentToInfluence = false) : offense3605a x = false := by
  simp [offense3605a, aimsMadeOut, h]

/-- **The restitution defense never answers a charge under (1)–(4)**: where the
actor offered a benefit for one of them, it changes nothing. -/
theorem restitution_only_a5 (x : Approach) (a : Aim) (h : a ∈ x.aims) (h5 : a ≠ .abandonProsecution)
    (ho : a.available x.target.legallySummoned = true) (hi : x.intentToInfluence = true)
    (hc : x.target.covered = true) (hb : offersBenefit x = true) : a ∈ aimsMadeOut x := by
  simp [aimsMadeOut, hi, hc, hb, h, ho, h5]

/-- **Family violence never lowers the grade.** -/
theorem familyViolence_never_lowers (d : Day) (p : Proceeding) (g g' : Grade)
    (h : grade3605 d { p with familyViolence := false } = some g)
    (h' : grade3605 d { p with familyViolence := true } = some g') : g ≤ g' := by
  obtain ⟨c, fv, prior⟩ := p
  unfold grade3605 at h h'
  by_cases a : d < date 1994 9 1
  · simp [a] at h
  by_cases b : d < date 2011 9 1
  · simp [a, b] at h h'; subst h h'; exact Nat.le_refl _
  by_cases e : date 2013 9 1 ≤ d
  · cases c with
    | none =>
      cases prior <;> simp [a, b, e, gradeD, gradeFamily, greaterOf, PriorFamilyViolence.counts] at h h' <;>
        subst h h' <;> decide
    | some c =>
      cases c <;> cases prior <;>
        simp [a, b, e, gradeD, gradeFamily, greaterOf, PriorFamilyViolence.counts] at h h' <;>
        subst h h' <;> decide
  · simp only [a, b, e, false_and, ite_false] at h h'
    have : g = g' := by
      cases c with
      | none => simp [gradeD] at h h'; rw [← h, ← h']
      | some c => cases c <;> simp [gradeD] at h h' <;> rw [← h, ← h']
    subst this; exact Nat.le_refl _

/-- **A capital charge in a family violence proceeding has two answers**: (e) says
first degree, (e-1) read alone says the category charged, capital. -/
theorem capital_family_violence_two_answers :
    let p : Proceeding := { mostSeriousCharged := some .capital, familyViolence := true }
    grade3605 (date 2026 1 1) p = some .first ∧ gradeFamily p = .capital := by decide

/-- **A capital charge gives (e-3) two answers**: family violence is coercion if
a family violence proceeding is enough, and is not if the offense must be graded
under (e-1) or (e-2). -/
theorem capital_deemed_coercion_two_answers :
    let x : Approach :=
      { intentToInfluence := true, target := { status := .witness }, actOfFamilyViolence := true,
        intentToCauseUnavailability := true, aims := [.eludeProcess],
        proceeding := { mostSeriousCharged := some .capital, familyViolence := true } }
    deemedCoercion x = true ∧ deemedCoercionPunishableOnly x = false := by decide

/-! ## 4. § 39.01: definitions for abuse of office -/

/-- § 1.07(a)(30): "Law" means "the constitution or a statute of this state or of
the United States, a written opinion of a court of record, a municipal ordinance,
an order of a county commissioners court, or a rule authorized by and lawfully
adopted under a statute." -/
inductive LawSource where
  | constitution | statute | courtOpinion | municipalOrdinance | commissionersCourtOrder
  /-- "a rule authorized by and lawfully adopted under a statute" -/
  | ruleUnderStatute
  /-- A policy, handbook, or anything else. -/
  | notLaw
  deriving DecidableEq, Repr

def LawSource.isLaw (s : LawSource) : Bool := s != .notLaw

/-- "directly or indirectly" -/
inductive Reaching where
  | directly | indirectly | notAtAll
  deriving DecidableEq, Repr

structure Provision where
  source : LawSource
  /-- It "specifically applies to a person acting in the capacity of a public
  servant". -/
  specificallyForPublicServants : Bool
  /-- (A): "imposes a duty on the public servant" -/
  imposesDuty : Reaching := .notAtAll
  /-- (B): "governs the conduct of the public servant" -/
  governsConduct : Reaching := .notAtAll
  deriving DecidableEq, Repr

/-- § 39.01(1): "Law relating to a public servant's office or employment". -/
def lawRelatingToOffice (p : Provision) : Bool :=
  p.source.isLaw && p.specificallyForPublicServants
    && (p.imposesDuty != .notAtAll || p.governsConduct != .notAtAll)

/-- What the dealing is said to be contrary to. § 39.01(2) -/
inductive Standard where
  /-- (A): "an agreement under which the public servant holds the property" -/
  | holdingAgreement
  /-- (B): "a contract of employment or oath of office of a public servant" -/
  | contractOrOath
  /-- (C): "a law, including provisions of the General Appropriations Act
  specifically relating to government property, that prescribes the manner of
  custody or disposition of the property" -/
  | law (source : LawSource) (prescribesCustodyOrDisposition : Bool)
  /-- (D): "a limited purpose for which the property is delivered or received" -/
  | limitedPurpose
  /-- Anything else: good practice, a supervisor's wish. -/
  | other
  deriving DecidableEq, Repr

def Standard.counts : Standard → Bool
  | .holdingAgreement => true
  | .contractOrOath => true
  | .law s prescribes => s.isLaw && prescribes
  | .limitedPurpose => true
  | .other => false

/-- § 39.01(2): "Misuse" means "to deal with property contrary to" one of (A)–(D).
**A choice:** "property" takes in the "services, personnel, or any other thing of
value" that § 39.02(a)(2) says a public servant "misuses"
(`CaseLaw.misuseOfServices`). -/
def misuse (dealsWith : Bool) (contraryTo : List Standard) : Bool :=
  dealsWith && contraryTo.any Standard.counts

#guard lawRelatingToOffice { source := .statute, specificallyForPublicServants := true,
                             imposesDuty := .directly }
#guard lawRelatingToOffice { source := .municipalOrdinance, specificallyForPublicServants := true,
                             governsConduct := .indirectly }
#guard !lawRelatingToOffice { source := .statute, specificallyForPublicServants := false,
                              imposesDuty := .directly }
#guard !lawRelatingToOffice { source := .notLaw, specificallyForPublicServants := true,
                              imposesDuty := .directly }
#guard !lawRelatingToOffice { source := .statute, specificallyForPublicServants := true }
#guard misuse true [.holdingAgreement] && misuse true [.contractOrOath] && misuse true [.limitedPurpose]
#guard misuse true [.law .statute true] && !misuse true [.law .statute false]
#guard !misuse true [.law .notLaw true] && !misuse true [.other] && !misuse true []
#guard !misuse false [.holdingAgreement]

/-- **A law that binds everyone alike is not one "relating to" the office**,
whatever duty it imposes. -/
theorem general_law_is_not (p : Provision) (h : p.specificallyForPublicServants = false) :
    lawRelatingToOffice p = false := by
  simp [lawRelatingToOffice, h]

/-- **One standard is enough for misuse**: adding standards never undoes it. -/
theorem misuse_mono (l m : List Standard) (h : misuse true l = true) : misuse true (l ++ m) = true := by
  simp only [misuse, Bool.true_and] at *
  simp [List.any_append, h]

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.PE, "21.07"), (.PE, "21.09"), (.PE, "36.05"), (.PE, "39.01"), (.PE, "21.01"),
   (.PE, "36.01"), (.PE, "1.07"), (.PE, "39.02"), (.FA, "71.004")]

#guard citesExist cites

/-! ## Open questions -/

namespace CaseLaw

/-- `Contact.throughClothing`, `sexualContact`. -/
def throughClothing : OpenQuestion where
  sections := [(.PE, "21.07"), (.PE, "21.01")]
  question := "Is a touching through clothing an act of sexual contact for public lewdness?"
  assumed := "Yes: skin need not touch skin."

def throughClothing_ruling : Ruling throughClothing where
  citation := "Resnick v. State, 574 S.W.2d 558, 559-60 (Tex. Crim. App. 1978)"
  opinion := 1569110
  court := .highest
  words := "It is a matter of the commonest knowledge that the interposition of a layer of fabric \
    between a person’s hand and an object upon which the hand is placed will not prevent that person \
    from feeling the object thus concealed."
  holding := "A hand on the outside of another's trousers over the genitals is a touching, and so \
    sexual contact under § 21.07."
  changed := false
  currency := "§ 21.01(2) has since been amended as to whose breast counts and to except §§ 21.11 \
    and 21.12, and § 21.07 as to animals and civil commitment; 'any touching' and 'act of sexual \
    contact' are unchanged."

/-- `Lewdness.aboutPresence`, `lewdSetting`. -/
def anotherMustBePresent : OpenQuestion where
  sections := [(.PE, "21.07")]
  question := "Outside a public place, must another person in fact be present, or is it enough that \
    the actor is reckless about whether one is?"
  assumed := "Recklessness is enough (`lewdSetting`)."

theorem anotherMustBePresent_settled : Settled anotherMustBePresent := sorry

/-- `lewdSetting`. -/
def knowsPlaceIsPublic : OpenQuestion where
  sections := [(.PE, "21.07"), (.PE, "1.07")]
  question := "Must the actor who 'knowingly engages' in the act in a public place also know that \
    the place is public?"
  assumed := "No: 'knowingly' goes to the act, and the place is asked only to be public."

theorem knowsPlaceIsPublic_settled : Settled knowsPlaceIsPublic := sorry

/-- `sexualContact`. -/
def touchedByAnother : OpenQuestion where
  sections := [(.PE, "21.07"), (.PE, "21.01"), (.PE, "1.07")]
  question := "Does an actor engage in an 'act of sexual contact' by letting another person touch \
    the actor, given that § 21.01(2) speaks of the anus, breast or genitals 'of another person' and \
    § 1.07(a)(5) makes 'another' a person other than the actor?"
  assumed := "Yes: 'another person' is read as other than the one touching, so both take part."

theorem touchedByAnother_settled : Settled touchedByAnother := sorry

/-- `Role.engages`, `roleSubdivisions`. -/
def knowsChildPresent : OpenQuestion where
  sections := [(.PE, "21.09")]
  question := "For § 21.09(a)(9), must the actor know that a child is present?"
  assumed := "No knowledge of the child is asked: a child younger than 18 in fact present suffices."

theorem knowsChildPresent_settled : Settled knowsChildPresent := sorry

/-- `restitutionDefense`. -/
def restitutionNotYetReceived : OpenQuestion where
  sections := [(.PE, "36.05")]
  question := "Does the defense of § 36.05(c), which speaks of 'the benefit received', reach \
    restitution that was only offered or agreed on?"
  assumed := "No: the benefit must have been received."

theorem restitutionNotYetReceived_settled : Settled restitutionNotYetReceived := sorry

/-- `aimsMadeOut`. -/
def restitutionWithCoercion : OpenQuestion where
  sections := [(.PE, "36.05")]
  question := "Where the actor both paid negotiated restitution and coerced the witness to drop a \
    prosecution, does § 36.05(c) defeat the prosecution under (a)(5) altogether?"
  assumed := "No: it answers the benefit, and the coercion remains an offense."

theorem restitutionWithCoercion_settled : Settled restitutionWithCoercion := sorry

/-- `offense3605b`. -/
def restitutionDefenseForWitness : OpenQuestion where
  sections := [(.PE, "36.05")]
  question := "May a complaining witness prosecuted under § 36.05(b) for accepting negotiated \
    restitution to drop a case rely on § 36.05(c)?"
  assumed := "No: (c) is a defense to prosecution under Subsection (a)(5) only."

theorem restitutionDefenseForWitness_settled : Settled restitutionDefenseForWitness := sorry

/-- `deemedCoercion`. -/
def deemedCoercionNeedsProceeding : OpenQuestion where
  sections := [(.PE, "36.05")]
  question := "Is 'and the offense is punishable under Subsection (e-1) or (e-2)' in § 36.05(e-3) a \
    condition, so that family violence is deemed coercion only where the underlying proceeding \
    involves family violence?"
  assumed := "Yes."

theorem deemedCoercionNeedsProceeding_settled : Settled deemedCoercionNeedsProceeding := sorry

/-- `deemedCoercion`, `deemedCoercionPunishableOnly`. -/
def deemedCoercionCapitalCharge : OpenQuestion where
  sections := [(.PE, "36.05")]
  question := "Where the proceeding involves family violence but the most serious offense charged \
    is capital, so that § 36.05(e) fixes the grade, is the offense still 'punishable under \
    Subsection (e-1) or (e-2)', so that (e-3) deems the family violence to be coercion?"
  assumed := "Yes: a proceeding that involves family violence is enough (`deemedCoercion`)."

theorem deemedCoercionCapitalCharge_settled : Settled deemedCoercionCapitalCharge := sorry

/-- `aimsMadeOut` with `deemedCoercion`. -/
def deemedCoercionOtherElements : OpenQuestion where
  sections := [(.PE, "36.05")]
  question := "Where § 36.05(e-3) deems family violence to be coercion, must the State still prove \
    intent to influence the witness and one of the ends of (a)(1)-(5)?"
  assumed := "Yes: (e-3) supplies the coercion only."

def deemedCoercionOtherElements_statute : StatuteAnswer deemedCoercionOtherElements where
  citation := "Tex. Penal Code § 36.05(a), (e-3)"
  code := .PE
  sect := "36.05"
  words := "For purposes of Subsection (a), a person is considered to coerce a witness or prospective \
    witness if"
  holding := "(e-3) deems only one thing, that the person 'coerce[s]', and only for purposes of (a). \
    Subsection (a) still requires 'intent to influence the witness' and coercion toward one of \
    the ends in (1)-(5). Nothing in (e-3) supplies or displaces those."
  changed := false

/-- `grade3605`. -/
def capitalFamilyViolence : OpenQuestion where
  sections := [(.PE, "36.05")]
  question := "Where the most serious offense charged is capital and the proceeding involves family \
    violence, does § 36.05(e) (first degree) govern, or (e-1) and (e-2) (the greater, which is the \
    offense charged)?"
  assumed := "(e): a felony of the first degree."

theorem capitalFamilyViolence_settled : Settled capitalFamilyViolence := sorry

/-- `misuse`. -/
def misuseOfServices : OpenQuestion where
  sections := [(.PE, "39.01"), (.PE, "39.02")]
  question := "§ 39.01(2) defines 'misuse' as a way of dealing with property. Does it also govern \
    the misuse of government services and personnel under § 39.02(a)(2)?"
  assumed := "Yes: the same standards apply to whatever § 39.02(a)(2) names."

theorem misuseOfServices_settled : Settled misuseOfServices := sorry

end CaseLaw

end TxLaw.Rules.PE.RetaliationIndecencyAndOfficials
