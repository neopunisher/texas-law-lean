import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 32.01, 11.09, 40.001 and 18.18: no indictment, misdemeanor habeas, new evidence, seized contraband

Written from the official text as downloaded (current through the 89th
Legislature, 2025), with transition clauses read from the enrolled bills where
they are on disk.

**Modelled.**

* **Art. 32.01** (§ 1): when a defendant held in custody or on bail is owed a
  dismissal and a discharge of bail because no indictment or information was
  presented in time, the court's contrary order, and the surety's motion under
  (b).
* **Art. 11.09** (§ 2): which judges a person accused or convicted of a
  misdemeanor may apply to, with art. 11.06 for the county the writ is
  returnable to, and the former text for applications filed before 1 September
  2023 (S.B. 1516, § 21).
* **Art. 40.001** (§ 3): the new trial on material evidence, for offenses all of
  whose elements occurred on or after 1 September 1993 (S.B. 1067, § 11.04).
* **Art. 18.18** (§ 4): every subsection: disposition after conviction (a),
  without one (b), the notice (c), its service (d), the appearance day (e), the
  hearing (f), the definitions (g) and the providers' immunity (h). Of (g), the
  criminal instrument (Penal Code § 16.01(b)(1)), the prohibited weapon (§
  46.05(a)), dog-fighting equipment and digital images are computed. H.B. 839,
  § 3 applies its changes "only to the disposition of obscene material or child
  pornography seized on or after September 1, 2005"; the child pornography
  category and the digital-image definition are dated by that.

**Not modelled.**

* Art. 32.01: which terms a court has (Gov't Code ch. 24 and local law; the
  last day of the next term is given); whether an instrument is the right one
  for the offense (a felony tried on an information needs a waiver); what "good
  cause" is (a finding); rearrest or a later indictment after a dismissal
  (art. 28.061 bars only a discharge on a speedy-trial motion); a dismissal by
  the State (art. 32.02); release from custody for delay (art. 17.151, in
  `TxLaw.Rules.CR.ReleaseBecauseOfDelay`, which is a different right with a
  different clock). Older texts: before 26 May 1997 (ch. 289, not on disk) the
  courts quote no 180-day alternative, and before 1 September 2005 the article
  spoke only of an accusation "before the district court" (H.B. 2767, § 6,
  which has no saving clause). § 1 computes the current text only.
* Art. 11.09: the writ power of other courts (art. 11.05, in
  `TxLaw.Rules.CR.CommunitySupervisionHabeas`); whether there is a restraint
  (art. 11.01); what the judge then does (arts. 11.10, 11.11); community
  supervision cases (art. 11.072); felonies (art. 11.08).
* Art. 40.001: the time to move for a new trial and to rule on the motion (Tex.
  R. App. P. 21); the other grounds of Tex. R. App. P. 21.3; due-process claims;
  actual innocence on habeas.
* Art. 18.18: the Penal Code's definitions of gambling devices, altered
  equipment and paraphernalia (§ 47.01(4)–(6)), of obscene material and
  devices (§ 43.21), and Bus. & Com. Code § 522.001 for scanning devices and
  re-encoders (what a thing is, is given as its `Kind`); the defenses to the
  Penal Code offenses, which do not change what a prohibited weapon is; older
  lists of prohibited weapons (S.B. 1596 of 2025 and earlier acts removed
  items, by offense date); explosive weapons, which an officer destroys under
  art. 18.181 after seizure; other weapons (art. 18.19, whose (a)(1) sends a
  prohibited weapon here); money held pending judgment (art. 18.183);
  forfeiture under ch. 59; whether a default under (e) needs a complete notice
  properly served, which the text does not say; whether the convicting court
  may still order a weapon's disposition after the 30th day.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.ReleaseNewTrialAndDisposition

/-- A day that does not end a period: Gov't Code § 311.014(b) extends a period
whose last day is "a Saturday, Sunday, or legal holiday". -/
def closedDay (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-! ## 1. Art. 32.01: defendant in custody and no indictment presented -/

/-- "unless otherwise ordered by the court, for good cause shown, supported by
affidavit". "Good cause" is not defined. Art. 32.01(a) -/
structure ContraryOrder where
  goodCauseShown : Bool
  supportedByAffidavit : Bool
  deriving DecidableEq, Repr

structure Held where
  /-- The day of the defendant's "commitment", if committed. -/
  commitment : Option Day := none
  /-- The day of "admission to bail", if admitted. -/
  admittedToBail : Option Day := none
  /-- "the last day of the next term of the court which is held after the
  defendant's commitment or admission to bail". -/
  nextTermLastDay : Day
  /-- The day an indictment or information was "presented against the
  defendant", if one has been. -/
  presented : Option Day := none
  /-- A court order that the prosecution not be dismissed. -/
  order : Option ContraryOrder := none
  deriving DecidableEq, Repr

/-- The day the periods run from; `none` if the defendant was neither "detained
in custody" nor "held to bail". **A choice:** a defendant both committed and
later admitted to bail is counted from the earlier of the two days
(`CaseLaw.fromWhichDay`). -/
def startDay (h : Held) : Option Day :=
  match h.commitment, h.admittedToBail with
  | some c, some b => some (c.earlier b)
  | some c, none => some c
  | none, some b => some b
  | none, none => none

/-- "the 180th day after the date of commitment or admission to bail". **A
choice:** a 180th day that is a Saturday, Sunday or legal holiday is extended
under Gov't Code § 311.014(b) (`CaseLaw.weekendExtends`). The last day of a
term is a day the law of the court fixes, not a counted period, and is not
moved. -/
def day180 (holiday : Holidays) (start : Day) : Day :=
  (start.plus 180).rollPast (closedDay holiday)

/-- "on or before the last day of the next term ... or on or before the 180th
day after the date of commitment or admission to bail, whichever date is
later". -/
def deadline (holiday : Holidays) (termEnd start : Day) : Day :=
  termEnd.later (day180 holiday start)

/-- Presented "on or before" the deadline. -/
def presentedInTime (holiday : Holidays) (h : Held) (start : Day) : Bool :=
  h.presented.any fun p => decide (p ≤ deadline holiday h.nextTermLastDay start)

/-- The court ordered otherwise: both "good cause shown" and "supported by
affidavit". -/
def orderedOtherwise (h : Held) : Bool :=
  h.order.any fun o => o.goodCauseShown && o.supportedByAffidavit

/-- Art. 32.01(a) on its words, asked on day `asOf`: held, the deadline passed,
no indictment or information "presented against the defendant on or before" it,
and no contrary order. -/
def s32_01_a (holiday : Holidays) (h : Held) (asOf : Day) : Bool :=
  match startDay h with
  | none => false
  | some s =>
    decide (deadline holiday h.nextTermLastDay s < asOf) && !presentedInTime holiday h s
      && !orderedOtherwise h

/-- An indictment or information has been returned by day `asOf`, timely or
not. One returned on the day of the ruling is counted: days are not ordered
within. -/
def returnedBy (h : Held) (asOf : Day) : Bool := h.presented.any fun p => decide (p ≤ asOf)

/-- Relief when the court rules on day `asOf`. The words of (a) are met by a
missed deadline; the courts add that the complaint is moot once an indictment is
returned before the court rules (State v. Condran;
`CaseLaw.lateIndictmentMoots_ruling`). -/
def dismissalOwed (holiday : Holidays) (h : Held) (asOf : Day) : Bool :=
  s32_01_a holiday h asOf && !returnedBy h asOf

/-- Who moves. Art. 32.01(b) adds the surety. -/
inductive Movant where
  | defendant | surety
  deriving DecidableEq, Repr

/-- "the prosecution ... shall be dismissed and the bail discharged". -/
inductive Relief where
  | dismissProsecution | dischargeBail
  deriving DecidableEq, Repr

/-- (a), and (b): "A surety may file a motion under Subsection (a) for the
purpose of discharging the defendant's bail only." -/
def relief (holiday : Holidays) (h : Held) (movant : Movant) (asOf : Day) : List Relief :=
  if dismissalOwed holiday h asOf then
    (match movant with
      | .defendant => [.dismissProsecution]
      | .surety => [])
    ++ (if h.admittedToBail.isSome then [.dischargeBail] else [])
  else []

/-! ## 2. Art. 11.09: applicant accused or convicted of misdemeanor -/

inductive Conviction where
  | notConvicted
  /-- Convicted, and the conviction is not yet final. -/
  | convictedNotFinal
  | finallyConvicted
  deriving DecidableEq, Repr

/-- The information charging the applicant. -/
inductive Information where
  | notFiled
  /-- Pending in a court of `county`; `judgeAvailable`: "the judge of the court
  in which the information is pending" is available. -/
  | pending (county : String) (judgeAvailable : Bool)
  deriving DecidableEq, Repr

structure Accused where
  /-- The day the application is filed; picks the version of art. 11.09. -/
  applicationFiled : Day := date 2023 9 1
  conviction : Conviction := .notConvicted
  information : Information := .notFiled
  /-- County where an indictment is pending, for art. 11.06(b). -/
  indictedIn : Option String := none
  /-- County where "confined to the custody of the sheriff or other
  authority". Art. 11.06(a)(1) -/
  confinedIn : Option String := none
  /-- County where the applicant is alleged to have committed the offense.
  Art. 11.06(a)(2) -/
  allegedIn : Option String := none
  /-- County where "the action imposing a restraint on the applicant's liberty
  occurred". Art. 11.06(a)(3) -/
  restraintIn : String := ""
  /-- County of conviction. Art. 11.06(c) -/
  convictedIn : String := ""
  deriving DecidableEq, Repr

/-- The county of a pending indictment or information. -/
def chargedIn (a : Accused) : Option String :=
  match a.information with
  | .pending c _ => some c
  | .notFiled => a.indictedIn

/-- Art. 11.06, the counties "to which the writ is returnable": (a) before a
formal charge, where confined or where the offense is alleged, and only "if
neither Subdivision (1) nor (2) applies" where the restraint was imposed; (b)
charged and before any conviction, the county of the charge; (c) after final
misdemeanor conviction, the county of conviction. It names none for a
conviction that is not yet final. -/
def returnableCounties (a : Accused) : List String :=
  match a.conviction with
  | .finallyConvicted => [a.convictedIn]
  | .convictedNotFinal => []
  | .notConvicted =>
    match chargedIn a with
    | some c => [c]
    | none =>
      let l := a.confinedIn.toList ++ a.allegedIn.toList
      if l.isEmpty then [a.restraintIn] else l

structure Judge where
  /-- The county in which the judge's court sits. -/
  county : String
  /-- A "judge of a county court with criminal jurisdiction". Whether a judge
  of a statutory county court is one is taken as found. -/
  countyCriminal : Bool := false
  available : Bool := true
  /-- The judge of the court in which the information is pending. -/
  ofPendingCourt : Bool := false
  /-- "the judge of the court in which the applicant was convicted". -/
  ofConvictingCourt : Bool := false
  /-- Former text: "the county judge". -/
  countyJudge : Bool := false
  /-- Former text: the county judge "whose residence is nearest to the
  courthouse of the county in which the applicant is held in custody". -/
  nearestToCustodyCourthouse : Bool := false
  deriving DecidableEq, Repr

def informationPending (a : Accused) : Bool :=
  match a.information with
  | .pending _ _ => true
  | .notFiled => false

/-- (a)(2): "if an information charging the applicant has not been filed or the
judge of the court in which the information is pending is not available". -/
def s11_09_a2_open (a : Accused) : Bool :=
  match a.information with
  | .notFiled => true
  | .pending _ available => !available

/-- (a)(1): "to the judge of the court in which the information charging the
applicant is pending". (a) reaches one who "has not been convicted". -/
def s11_09_a1 (a : Accused) (j : Judge) : Bool :=
  a.conviction == .notConvicted && informationPending a && j.ofPendingCourt

/-- (a)(2)(A): "to any judge of a county court with criminal jurisdiction in a
county to which the writ is returnable". -/
def s11_09_a2A (a : Accused) (j : Judge) : Bool :=
  a.conviction == .notConvicted && s11_09_a2_open a && j.countyCriminal
    && (returnableCounties a).contains j.county

/-- Is there a judge of a county court with criminal jurisdiction "available in
a county described by Paragraph (A)"? **A choice:** where the writ is returnable
to more than one county, one such judge in any of them is enough to close (B)
(`CaseLaw.adjoiningWithSeveralCounties`). -/
def availableInReturnable (a : Accused) (bench : List Judge) : Bool :=
  bench.any fun k => k.countyCriminal && k.available && (returnableCounties a).contains k.county

/-- (a)(2)(B): "if there is no judge of a county court with criminal
jurisdiction available in a county described by Paragraph (A), to any judge of a
county court with criminal jurisdiction who presides over a court in any county
that adjoins a county described by Paragraph (A)". `adjoins x y`: county `x`
adjoins county `y`. -/
def s11_09_a2B (adjoins : String → String → Bool) (bench : List Judge) (a : Accused)
    (j : Judge) : Bool :=
  a.conviction == .notConvicted && s11_09_a2_open a && !availableInReturnable a bench
    && j.countyCriminal && (returnableCounties a).any fun c => adjoins j.county c

/-- (b): "After final conviction in any misdemeanor case, the applicant or
petitioner may apply to the judge of the court in which the applicant was
convicted." -/
def s11_09_b (a : Accused) (j : Judge) : Bool :=
  a.conviction == .finallyConvicted && j.ofConvictingCourt

/-- Does the current art. 11.09 name judge `j`? **A choice:** "may apply" does
not close other courts that art. 11.05 empowers, so `false` means only that
art. 11.09 does not name the judge (`CaseLaw.notExclusive`). -/
def s11_09 (adjoins : String → String → Bool) (bench : List Judge) (a : Accused)
    (j : Judge) : Bool :=
  s11_09_a1 a j || s11_09_a2A a j || s11_09_a2B adjoins bench a j || s11_09_b a j

/-- The text before 1 September 2023: "If a person is confined on a charge of
misdemeanor, he may apply to the county judge of the county in which the
misdemeanor is charged to have been committed, or if there be no county judge in
said county, then to the county judge whose residence is nearest to the
courthouse of the county in which the applicant is held in custody." -/
def former11_09 (bench : List Judge) (a : Accused) (j : Judge) : Bool :=
  a.conviction == .notConvicted && a.confinedIn.isSome && j.countyJudge &&
    match a.allegedIn with
    | none => false
    | some c =>
      j.county == c ||
        (!(bench.any fun k => k.countyJudge && k.county == c) && j.nearestToCustodyCourthouse)

/-- S.B. 1516, § 21: the changes "apply only to an application for a writ of
habeas corpus filed on or after" 1 September 2023. -/
def names11_09 (adjoins : String → String → Bool) (bench : List Judge) (a : Accused)
    (j : Judge) : Bool :=
  if date 2023 9 1 ≤ a.applicationFiled then s11_09 adjoins bench a j else former11_09 bench a j

/-! ## 3. Art. 40.001: new trial on material evidence -/

/-- What makes evidence "merely" of a lesser kind. -/
inductive LimitedValue where
  | cumulative | corroborative | collateral | impeaching
  deriving DecidableEq, Repr

structure NewEvidence where
  /-- The day the first element of the offense occurred. S.B. 1067, § 11.04(a):
  "an offense is committed before the effective date of this article if any
  element of the offense occurs before the effective date". -/
  firstElement : Day := date 2020 1 1
  /-- "favorable to the accused". -/
  favorable : Bool := true
  /-- The evidence was unknown or unavailable to the accused at the time of
  trial. -/
  unknownOrUnavailableAtTrial : Bool := true
  /-- The failure to discover or obtain it was due to a lack of diligence. -/
  lackOfDiligence : Bool := false
  admissible : Bool := true
  /-- `some k` if the evidence is merely of kind `k`. -/
  merely : Option LimitedValue := none
  probablyTrue : Bool := true
  /-- It will probably bring about a different result in another trial. -/
  probablyDifferentResult : Bool := true
  /-- The day the trial ended, and the day the evidence was discovered. Used by
  the words-alone reading only. -/
  trialEnded : Day := date 2021 1 1
  discovered : Day := date 2021 2 1
  deriving DecidableEq, Repr

/-- S.B. 1067, § 11.04(a): the change "applies only to a new trial for an
offense committed on or after" 1 September 1993. -/
def governs40_001 (e : NewEvidence) : Bool := date 1993 9 1 ≤ e.firstElement

/-- "material evidence ... discovered since trial". The article defines neither
"material" nor when evidence is "discovered since trial". **A choice:** both are
read as the four-part test Texas courts state: unknown or unavailable at trial,
not missed for lack of diligence, admissible and not merely cumulative,
corroborative, collateral or impeaching, and probably true and likely to change
the result (`CaseLaw.materialEvidenceTest`). -/
def materialEvidence (e : NewEvidence) : Bool :=
  e.unknownOrUnavailableAtTrial && !e.lackOfDiligence && e.admissible && e.merely.isNone
    && e.probablyTrue && e.probablyDifferentResult

/-- "A new trial shall be granted an accused where material evidence favorable
to the accused has been discovered since trial." `false` for an earlier offense
means only that this article does not reach it. -/
def s40_001 (e : NewEvidence) : Bool := governs40_001 e && e.favorable && materialEvidence e

/-- The words alone, with "material" left as a finding and "since trial" as a
date, for comparison. -/
def s40_001_words (material : Bool) (e : NewEvidence) : Bool :=
  governs40_001 e && material && e.favorable && decide (e.trialEnded < e.discovered)

/-! ## 4. Art. 18.18: gambling paraphernalia, prohibited weapons and other contraband -/

/-- The property (a), (b), (e) and (f) list. "gambling device or equipment" is
one kind. -/
inductive Kind where
  | gamblingDevice | alteredGamblingEquipment | gamblingParaphernalia | gamblingProceeds
  | prohibitedWeapon | obsceneDeviceOrMaterial | childPornography | scanningDeviceOrReencoder
  | criminalInstrument | dogFightingEquipment
  deriving DecidableEq, Repr

/-- The offense prosecuted, as (a) sorts it. -/
inductive Offense where
  /-- "for possession of a gambling device or equipment, altered gambling
  equipment, or gambling paraphernalia". -/
  | possessionOfGambling
  /-- "an offense involving a criminal instrument". -/
  | criminalInstrument
  | obsceneDeviceOrMaterial
  | childPornography
  | scanningDeviceOrReencoder
  | prohibitedWeapon
  | dogFighting
  /-- Any other offense, such as other gambling offenses or a pyramid scheme. -/
  | other
  deriving DecidableEq, Repr

/-- H.B. 839, § 3: material "seized before September 1, 2005, is covered by the
law in effect when the material or pornography was seized", which had no child
pornography category. -/
def childPornographyListed (seized : Day) : Bool := date 2005 9 1 ≤ seized

/-- Is the offense one (a) names? Obscene child pornography seized earlier is
reached only as `.obsceneDeviceOrMaterial`. -/
def enumerated (seized : Day) : Offense → Bool
  | .other => false
  | .childPornography => childPornographyListed seized
  | _ => true

/-- (a): what the court entering the judgment of conviction "shall order" to be
destroyed or forfeited: the first, second and fourth sentences. **A choice:** a
conviction reaches the property of its own kind, not every kind seized
(`CaseLaw.ownKindOnly`). With `s18_18_b_applies`, that leaves the other kinds
with no disposition (`other_kind_undisposed`), proceeds aside
(`s18_18_a_proceeds`). -/
def s18_18_a_reaches (seized : Day) (o : Offense) (k : Kind) : Bool :=
  match o with
  | .possessionOfGambling =>
    k == .gamblingDevice || k == .alteredGamblingEquipment || k == .gamblingParaphernalia
  | .criminalInstrument => k == .criminalInstrument
  | .obsceneDeviceOrMaterial => k == .obsceneDeviceOrMaterial
  | .childPornography => k == .childPornography && childPornographyListed seized
  | .scanningDeviceOrReencoder => k == .scanningDeviceOrReencoder
  | .prohibitedWeapon => k == .prohibitedWeapon
  | .dogFighting => k == .dogFightingEquipment
  | .other => false

/-- (a): "If gambling proceeds were seized, the court shall order them forfeited
to the state". **A choice:** "the court" is one entering a conviction (a) names,
of whichever kind (`CaseLaw.proceedsAfterAnyListed`). -/
def s18_18_a_proceeds (seized : Day) (o : Offense) (proceedsSeized : Bool) : Bool :=
  proceedsSeized && enumerated seized o

inductive Recipient where
  | state | politicalSubdivision | stateInstitutionOrAgency
  /-- "the law enforcement agency that initiated the complaint". (a) -/
  | initiatingAgency
  /-- "the law enforcement agency seizing the weapon". (b) -/
  | seizingAgency
  /-- "the grand jury of the county in which they were seized". (a) -/
  | grandJury
  | anyoneElse
  deriving DecidableEq, Repr

inductive Disposal where
  | destroy
  | forfeit (to_ : Recipient)
  deriving DecidableEq, Repr

/-- (a): which order the text allows for each kind: "destroyed or forfeited to
the state"; a prohibited weapon "destroyed or forfeited to the law enforcement
agency that initiated the complaint"; proceeds "forfeited to the state". -/
def permitted_a : Kind → Disposal → Bool
  | .gamblingProceeds, d => d == .forfeit .state
  | .prohibitedWeapon, d => d == .destroy || d == .forfeit .initiatingAgency
  | _, d => d == .destroy || d == .forfeit .state

/-- (a): "If forfeited, the court shall order the contraband delivered to the
state, any political subdivision of the state, or to any state institution or
agency." A prohibited weapon is "forfeited to the law enforcement agency that
initiated the complaint". **A choice:** that agency may then receive it, beside
the three named here (`CaseLaw.weaponDelivery`). -/
def deliveryAllowed (k : Kind) (r : Recipient) : Bool :=
  r == .state || r == .politicalSubdivision || r == .stateInstitutionOrAgency
    || (k == .prohibitedWeapon && r == .initiatingAgency)

/-- (a): the court "shall transmit" the proceeds "to the grand jury ..., or to
the state, any political subdivision of the state, or to any state institution
or agency". -/
def transmittalAllowed (r : Recipient) : Bool :=
  r == .grandJury || deliveryAllowed .gamblingProceeds r

/-- (a): on whose motion the weapon order is entered. -/
inductive Mover where
  | courtOwnMotion
  | prosecutor
  /-- "the law enforcement agency initiating the complaint on notice to the
  prosecuting attorney in the case if the prosecutor fails to move". -/
  | initiatingAgency (noticeToProsecutor prosecutorFailedToMove : Bool)
  | anyoneElse
  deriving DecidableEq, Repr

def properMover : Mover → Bool
  | .courtOwnMotion => true
  | .prosecutor => true
  | .initiatingAgency notice failed => notice && failed
  | .anyoneElse => false

/-- (a): "Not later than the 30th day after the final conviction of a person for
an offense involving a prohibited weapon", extended past a weekend or holiday by
Gov't Code § 311.014(b) (`CaseLaw.weekendExtends`). -/
def weaponDeadline (holiday : Holidays) (finalConviction : Day) : Day :=
  (finalConviction.plus 30).rollPast (closedDay holiday)

/-- (a): the convicting court's weapon order on day `d` is within the time. -/
def courtWeaponOrderInTime (holiday : Holidays) (finalConviction d : Day) : Bool :=
  decide (finalConviction ≤ d) && decide (d ≤ weaponDeadline holiday finalConviction)

/-- (a): "If the court fails to enter the order within the time required by this
subsection, any magistrate in the county in which the offense occurred may enter
the order." `courtEntered`: the day the convicting court entered it, if it
did. -/
def magistrateMayEnter (holiday : Holidays) (finalConviction : Day) (courtEntered : Option Day)
    (inOffenseCounty : Bool) (d : Day) : Bool :=
  decide (weaponDeadline holiday finalConviction < d) && inOffenseCounty &&
    !(courtEntered.any fun e => decide (e ≤ weaponDeadline holiday finalConviction))

inductive DogDestroyer where
  | texasLicensedVeterinarian
  | trainedHumaneSocietyOrShelterPersonnel
  | anyoneElse
  deriving DecidableEq, Repr

/-- (a): "Destruction of dogs, if necessary, must be carried out by a
veterinarian licensed in this state or, if one is not available, by trained
personnel of a humane society or an animal shelter." -/
def mayDestroyDog (necessary vetAvailable : Bool) (who : DogDestroyer) : Bool :=
  necessary &&
    match who with
    | .texasLicensedVeterinarian => true
    | .trainedHumaneSocietyOrShelterPersonnel => !vetAvailable
    | .anyoneElse => false

/-- Where a prosecution that followed the seizure stands. -/
inductive Status where
  | pending
  /-- Dismissed, acquitted or otherwise ended with no conviction. -/
  | endedWithoutConviction
  | deferredAdjudication
  | convictedNotFinal
  | finallyConvicted
  deriving DecidableEq, Repr

structure Prosecution where
  offense : Offense
  status : Status
  deriving DecidableEq, Repr

/-- (a) applies: "Following the final conviction" of a person for a named
offense. -/
def s18_18_a_applies (seized : Day) : Option Prosecution → Bool
  | none => false
  | some p => enumerated seized p.offense && p.status == .finallyConvicted

/-- (b): "If there is no prosecution or conviction following seizure". The words
are read as no prosecution or conviction of an offense (a) names, so a
prosecution or conviction for another offense does not close (b) (Burnom v.
State; `CaseLaw.whatCountsAsProsecution_ruling`). **A choice:** a deferred
adjudication for a named offense is not a "conviction", so (b) applies
(`CaseLaw.deferredAdjudication`). **A choice:** "no prosecution or conviction"
is asked of the seizure as a whole, by offense, not item by item, so a
conviction for one named offense closes (b) even for property (a) does not
reach (`CaseLaw.otherKindDisposition`). -/
def s18_18_b_applies (seized : Day) : Option Prosecution → Bool
  | none => true
  | some p =>
    !enumerated seized p.offense || p.status == .endedWithoutConviction
      || p.status == .deferredAdjudication

/-- (b), second sentence: "on the motion of the law enforcement agency seizing a
prohibited weapon, shall order the weapon destroyed or forfeited ..., unless a
person shows cause". -/
def weaponOrderRequired_b (motionBySeizingAgency causeShown : Bool) : Bool :=
  motionBySeizingAgency && !causeShown

/-- (b): the weapon order's two forms; forfeiture is to the seizing agency. -/
def permitted_b_weapon (d : Disposal) : Bool := d == .destroy || d == .forfeit .seizingAgency

/-- (b), third sentence: the agency "shall make a motion under this section in a
timely manner after the time at which the agency is informed in writing by the
attorney representing the state that no prosecution will arise". "Timely manner"
is not defined. -/
def dutyToMoveArisen (informedInWriting : Option Day) (d : Day) : Bool :=
  informedInWriting.any fun i => decide (i ≤ d)

/-- What the notice states. (c) -/
structure Notice where
  detailedDescription : Bool := true
  totalAllegedProceeds : Bool := false
  possessorName : Bool := true
  seizureAddress : Bool := true
  seizureDateAndTime : Bool := true
  deriving DecidableEq, Repr

/-- (c): "The magistrate shall include in the notice ...". **A choice:** the
total of alleged proceeds is required only where proceeds were seized, and a
name only where someone was found in possession
(`CaseLaw.noticeContentsWhereNothing`). -/
def s18_18_c (n : Notice) (proceedsSeized possessorFound : Bool) : Bool :=
  n.detailedDescription && (!proceedsSeized || n.totalAllegedProceeds)
    && (!possessorFound || n.possessorName) && n.seizureAddress && n.seizureDateAndTime

inductive Service where
  /-- "by registered or certified mail, return receipt requested, to the person
  found in possession at the address where the property or proceeds were
  seized". -/
  | mailToSeizureAddress
  /-- "post the notice on the courthouse door". -/
  | courthouseDoor
  deriving DecidableEq, Repr

/-- (d): "If no one was found in possession, or the possessor's address is
unknown, the magistrate shall post the notice on the courthouse door." -/
def s18_18_d (possessorFound addressKnown : Bool) : Service :=
  if !possessorFound || !addressKnown then .courthouseDoor else .mailToSeizureAddress

/-- (e): "the 20th day following the date the notice was mailed or posted",
extended past a weekend or holiday by Gov't Code § 311.014(b)
(`CaseLaw.weekendExtends`). -/
def appearanceDay (holiday : Holidays) (mailedOrPosted : Day) : Day :=
  (mailedOrPosted.plus 20).rollPast (closedDay holiday)

/-- (e): "must appear before the magistrate on the 20th day". **A choice:** the
words name one day, and an appearance is timely only if made on it; an earlier
appearance is not counted by itself (`CaseLaw.earlyAppearance`). -/
def timelyAppearance (holiday : Holidays) (mailedOrPosted : Day) (appeared : Option Day) : Bool :=
  appeared == some (appearanceDay holiday mailedOrPosted)

/-- The other reading of (e), for comparison: on or before the 20th day. -/
def appearedOnOrBefore (holiday : Holidays) (mailedOrPosted : Day) (appeared : Option Day) : Bool :=
  appeared.any fun d => decide (d ≤ appearanceDay holiday mailedOrPosted)

/-- (e): "Failure to timely appear forfeits any interest the person may have",
and that person may not "contest destruction or forfeiture". Asked on a day
`asOf`: the appearance day has passed without a timely appearance. -/
def s18_18_e_forfeited (holiday : Holidays) (mailedOrPosted : Day) (appeared : Option Day)
    (asOf : Day) : Bool :=
  decide (appearanceDay holiday mailedOrPosted < asOf)
    && !timelyAppearance holiday mailedOrPosted appeared

/-- What the person who appears proves "by a preponderance of the evidence". -/
structure Claim where
  /-- The property or proceeds "is not" any of the listed contraband. -/
  provesNotContraband : Bool
  /-- "and that he is entitled to possession". -/
  provesEntitled : Bool
  deriving DecidableEq, Repr

/-- (f): must the magistrate dispose of the property under (a)? "Unless the
person proves ... that the property or proceeds is not [contraband] and that he
is entitled to possession". One who did not timely appear has no hearing. -/
def s18_18_f_dispose (appearedTimely : Bool) (c : Claim) : Bool :=
  !(appearedTimely && c.provesNotContraband && c.provesEntitled)

/-- (g)(1), through Penal Code § 16.01(b)(1): "anything, the possession,
manufacture, or sale of which is not otherwise an offense, that is specially
designed, made, or adapted for use in the commission of an offense". -/
def isCriminalInstrument (otherwiseAnOffense speciallyAdaptedForCrime : Bool) : Bool :=
  !otherwiseAnOffense && speciallyAdaptedForCrime

/-- (g)(3), through Penal Code § 46.05(a)(1)–(6): the listed items. -/
inductive WeaponItem where
  | explosiveWeapon | machineGun | armorPiercingAmmunition | chemicalDispensingDevice | zipGun
  | tireDeflationDevice | improvisedExplosiveDevice
  deriving DecidableEq, Repr

/-- What § 46.05(a)(1) excepts for explosive weapons and machine guns. -/
structure Registration where
  /-- "registered in the National Firearms Registration and Transfer
  Record". -/
  registered : Bool := false
  /-- "otherwise not subject to that registration requirement". -/
  notSubjectToRegistration : Bool := false
  /-- "classified as a curio or relic by the United States Department of
  Justice". -/
  curioOrRelic : Bool := false
  deriving DecidableEq, Repr

/-- (g)(3): "prohibited weapon" as § 46.05(a) now lists it. The three "unless"
clauses belong to (a)(1) only. -/
def isProhibitedWeapon (i : WeaponItem) (r : Registration) : Bool :=
  match i with
  | .explosiveWeapon | .machineGun =>
    !(r.registered || r.notSubjectToRegistration || r.curioOrRelic)
  | _ => true

/-- What (g)(4) asks about an item or a dog. -/
structure DogItem where
  /-- (A): "used for training or handling a fighting dog". -/
  usedForTrainingOrHandling : Bool := false
  /-- (B): "used for transporting a fighting dog". -/
  usedForTransporting : Bool := false
  /-- (B): a vehicle or appurtenance "intended to be used as a vehicle for
  transporting a fighting dog". -/
  vehicleIntendedForTransporting : Bool := false
  /-- (C): "used to promote or advertise an exhibition of dog fighting". -/
  usedToPromote : Bool := false
  isDog : Bool := false
  /-- (D): "trained, being trained, or intended to be used to fight with
  another dog". -/
  trainedOrIntendedToFight : Bool := false
  deriving DecidableEq, Repr

/-- (g)(4): "dog-fighting equipment" means (A), (B), (C) or (D). -/
def isDogFightingEquipment (x : DogItem) : Bool :=
  x.usedForTrainingOrHandling || x.usedForTransporting || x.vehicleIntendedForTransporting
    || x.usedToPromote || (x.isDog && x.trainedOrIntendedToFight)

/-- The form in which material is held. -/
inductive Holding where
  | tangibleItem | digitalImage | storageMedia | storageEquipment
  deriving DecidableEq, Repr

/-- (g)(8): "obscene material" and "child pornography" include digital images
and the media and equipment on which those images are stored. Added with H.B.
839, so for material seized from 1 September 2005. -/
def s18_18_g8 (seized : Day) (k : Kind) (h : Holding) : Bool :=
  (k == .obsceneDeviceOrMaterial || k == .childPornography) && h != .tangibleItem
    && childPornographyListed seized

/-- (h): "No provider of an electronic communication service or of a remote
computing service to the public shall be held liable for an offense involving
obscene material or child pornography under this section on account of any
action taken in good faith in providing that service." -/
def s18_18_h (providerOfEitherServiceToPublic involvesObsceneOrChildPornography
    goodFaithInProvidingService : Bool) : Bool :=
  providerOfEitherServiceToPublic && involvesObsceneOrChildPornography
    && goodFaithInProvidingService

/-! ## 5. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "32.01"), (.CR, "32.02"), (.CR, "28.061"), (.CR, "17.151"),
   (.CR, "11.05"), (.CR, "11.06"), (.CR, "11.08"), (.CR, "11.09"), (.CR, "11.10"),
   (.CR, "11.11"), (.CR, "40.001"),
   (.CR, "18.18"), (.CR, "18.181"), (.CR, "18.19"), (.CR, "18.183"),
   (.PE, "16.01"), (.PE, "43.21"), (.PE, "46.01"), (.PE, "46.05"), (.PE, "47.01"),
   (.PE, "47.06"), (.BC, "522.001"), (.GV, "311.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The dated rules above account for the amendments to these articles that they
name. -/
def versioned : List (Code × String) := [(.CR, "11.09")]

/-- **No one is owed a dismissal before the 181st day**, however early the next
term ends. -/
theorem not_before_day_181 (holiday : Holidays) (h : Held) (asOf : Day)
    (hs : s32_01_a holiday h asOf = true) :
    ∃ s, startDay h = some s ∧ s.plus 180 < asOf := by
  unfold s32_01_a at hs
  split at hs
  · exact absurd hs (by simp)
  · rename_i s hstart
    refine ⟨s, hstart, ?_⟩
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hs
    have h1 : s.plus 180 ≤ day180 holiday s := Day.le_rollPast _ _ _
    have h2 : day180 holiday s ≤ deadline holiday h.nextTermLastDay s := by
      have := Day.later_n h.nextTermLastDay (day180 holiday s)
      simp only [deadline, Day.le_def]; omega
    have h3 := hs.1.1
    simp only [Day.le_def, Day.lt_def] at h1 h2 h3 ⊢
    omega

/-- **A surety never obtains a dismissal**, only a discharge of bail. -/
theorem surety_never_dismisses (holiday : Holidays) (h : Held) (asOf : Day) :
    Relief.dismissProsecution ∉ relief holiday h .surety asOf := by
  unfold relief
  cases dismissalOwed holiday h asOf <;> cases h.admittedToBail <;> simp

/-- **A defendant owed relief gets the dismissal.** -/
theorem defendant_gets_dismissal (holiday : Holidays) (h : Held) (asOf : Day)
    (hd : dismissalOwed holiday h asOf = true) :
    Relief.dismissProsecution ∈ relief holiday h .defendant asOf := by
  simp [relief, hd]

/-- **The words of (a) and the mootness rule give two answers** for an
indictment returned late but before the court rules. -/
theorem late_indictment_two_readings :
    ∃ (h : Held) (asOf : Day),
      s32_01_a noHolidays h asOf = true ∧ dismissalOwed noHolidays h asOf = false :=
  ⟨{ commitment := some (date 2026 3 2), nextTermLastDay := date 2026 6 30,
     presented := some (date 2026 9 15) }, date 2026 10 1, by decide +kernel⟩

/-- **A contrary order needs both good cause and an affidavit.** -/
theorem order_needs_both (h : Held) (g a : Bool) (hh : h.order = some ⟨g, a⟩) :
    orderedOtherwise h = (g && a) := by
  simp [orderedOtherwise, hh]

/-- **No judge is named between conviction and finality**: (a) reaches one not
convicted and (b) one finally convicted. -/
theorem no_judge_before_finality (adjoins : String → String → Bool) (bench : List Judge)
    (a : Accused) (j : Judge) (h : a.conviction = .convictedNotFinal) :
    s11_09 adjoins bench a j = false := by
  simp [s11_09, s11_09_a1, s11_09_a2A, s11_09_a2B, s11_09_b, h]

/-- **After final conviction only the convicting court's judge is named.** -/
theorem after_final_conviction (adjoins : String → String → Bool) (bench : List Judge)
    (a : Accused) (j : Judge) (h : a.conviction = .finallyConvicted) :
    s11_09 adjoins bench a j = j.ofConvictingCourt := by
  simp [s11_09, s11_09_a1, s11_09_a2A, s11_09_a2B, s11_09_b, h]

/-- **While the information is pending before an available judge, that judge is
the only one named.** -/
theorem only_pending_court (adjoins : String → String → Bool) (bench : List Judge)
    (a : Accused) (j : Judge) (c : String) (hc : a.conviction = .notConvicted)
    (hi : a.information = .pending c true) :
    s11_09 adjoins bench a j = j.ofPendingCourt := by
  simp [s11_09, s11_09_a1, s11_09_a2A, s11_09_a2B, s11_09_b, s11_09_a2_open, informationPending,
    hc, hi]

/-- **An adjoining county is a fallback only.** -/
theorem adjoining_is_fallback (adjoins : String → String → Bool) (bench : List Judge)
    (a : Accused) (j : Judge) (h : availableInReturnable a bench = true) :
    s11_09_a2B adjoins bench a j = false := by
  simp [s11_09_a2B, h]

/-- **Lack of diligence defeats art. 40.001**, however strong the evidence. -/
theorem diligence_required (e : NewEvidence) (h : e.lackOfDiligence = true) :
    s40_001 e = false := by
  simp [s40_001, materialEvidence, h]

/-- **Impeaching, cumulative, corroborative or collateral evidence alone never
requires a new trial.** -/
theorem merely_limited_never (e : NewEvidence) (k : LimitedValue) (h : e.merely = some k) :
    s40_001 e = false := by
  simp [s40_001, materialEvidence, h]

/-- **The four-part test and the words alone give different answers** both
ways: evidence known at trial but then unavailable, and evidence found later
that only impeaches. -/
theorem material_two_readings :
    (∃ e : NewEvidence, s40_001 e = true ∧ s40_001_words true e = false) ∧
    (∃ e : NewEvidence, s40_001 e = false ∧ s40_001_words true e = true) :=
  ⟨⟨{ discovered := date 2020 6 1 }, by decide +kernel⟩,
   ⟨{ merely := some .impeaching }, by decide +kernel⟩⟩

/-- **(a) and (b) never both apply** to one seizure and one prosecution. -/
theorem a_and_b_exclusive (seized : Day) (p : Option Prosecution) :
    (s18_18_a_applies seized p && s18_18_b_applies seized p) = false := by
  cases p with
  | none => rfl
  | some p =>
    obtain ⟨o, st⟩ := p
    cases st <;> simp [s18_18_a_applies, s18_18_b_applies]

/-- **Neither applies while a prosecution for a named offense is pending or its
conviction is not final.** -/
theorem neither_while_open (seized : Day) (o : Offense) (h : enumerated seized o = true)
    (st : Status) (hst : st = .pending ∨ st = .convictedNotFinal) :
    s18_18_a_applies seized (some ⟨o, st⟩) = false ∧
    s18_18_b_applies seized (some ⟨o, st⟩) = false := by
  rcases hst with rfl | rfl <;> simp [s18_18_a_applies, s18_18_b_applies, h]

/-- **Contraband with no disposition**: after a final conviction for a weapon
offense, neither (a) nor (b) reaches a gambling device seized with the weapon,
on the choices of `s18_18_a_reaches` and `s18_18_b_applies`. See
`CaseLaw.otherKindDisposition`. -/
theorem other_kind_undisposed (seized : Day) :
    s18_18_a_reaches seized .prohibitedWeapon .gamblingDevice = false ∧
    s18_18_a_applies seized (some ⟨.prohibitedWeapon, .finallyConvicted⟩) = true ∧
    s18_18_b_applies seized (some ⟨.prohibitedWeapon, .finallyConvicted⟩) = false :=
  ⟨rfl, rfl, rfl⟩

/-- **A conviction for an unnamed offense leaves (b) open** and never triggers
(a). -/
theorem unnamed_offense (seized : Day) (st : Status) :
    s18_18_a_applies seized (some ⟨.other, st⟩) = false ∧
    s18_18_b_applies seized (some ⟨.other, st⟩) = true := by
  simp [s18_18_a_applies, s18_18_b_applies, enumerated]

/-- **A forfeited prohibited weapon goes to a different agency under (a) than
under (b)**: the one that initiated the complaint, or the one that seized. -/
theorem weapon_recipients_differ :
    permitted_a .prohibitedWeapon (.forfeit .seizingAgency) = false ∧
    permitted_b_weapon (.forfeit .initiatingAgency) = false := by
  decide

/-- **(b) and (f) set two standards for a weapon.** A person who "shows cause"
stops the order under (b), yet without proving that the thing is not a
prohibited weapon fails (f). See `CaseLaw.weaponStandard`. -/
theorem weapon_two_standards :
    weaponOrderRequired_b true true = false ∧ s18_18_f_dispose true ⟨false, true⟩ = true := by
  decide

/-- **The owner carries the burden on both points**: property is released only
to one who timely appeared and proved both. -/
theorem released_iff (t : Bool) (c : Claim) :
    s18_18_f_dispose t c = false ↔
      t = true ∧ c.provesNotContraband = true ∧ c.provesEntitled = true := by
  simp [s18_18_f_dispose, and_assoc]

/-- **An early appearance alone is timely on one reading and not the other.** -/
theorem early_appearance_two_readings :
    ∃ (sent : Day) (appeared : Option Day),
      timelyAppearance noHolidays sent appeared = false ∧
      appearedOnOrBefore noHolidays sent appeared = true :=
  ⟨date 2026 3 2, some (date 2026 3 9), by decide +kernel⟩

/-- **A magistrate never acts while the court's own time is running.** -/
theorem magistrate_waits (holiday : Holidays) (conv d : Day) (e : Option Day) (c : Bool)
    (h : courtWeaponOrderInTime holiday conv d = true) :
    magistrateMayEnter holiday conv e c d = false := by
  simp only [courtWeaponOrderInTime, Bool.and_eq_true, decide_eq_true_eq] at h
  have : ¬ weaponDeadline holiday conv < d := by
    have h2 := h.2
    simp only [Day.le_def, Day.lt_def] at h2 ⊢; omega
  simp [magistrateMayEnter, this]

/-! ## 6. Worked cases -/

-- Art. 32.01. Committed Monday 2 March 2026; the next term ends 30 June. The
-- 180th day is Saturday 29 August, so the last day is Monday 31 August.
#guard day180 noHolidays (date 2026 3 2) == date 2026 8 31
#guard deadline noHolidays (date 2026 6 30) (date 2026 3 2) == date 2026 8 31
-- A later term end governs instead.
#guard deadline noHolidays (date 2026 12 31) (date 2026 3 2) == date 2026 12 31
#guard startDay
  { commitment := some (date 2026 3 2), admittedToBail := some (date 2026 3 9),
    nextTermLastDay := date 2026 6 30 } == some (date 2026 3 2)
#guard startDay { nextTermLastDay := date 2026 6 30 } == none
-- Nothing presented: not yet on 31 August, owed on 1 September.
#guard !dismissalOwed noHolidays
  { commitment := some (date 2026 3 2), nextTermLastDay := date 2026 6 30 } (date 2026 8 31)
#guard dismissalOwed noHolidays
  { commitment := some (date 2026 3 2), nextTermLastDay := date 2026 6 30 } (date 2026 9 1)
-- Presented on the last day is in time.
#guard presentedInTime noHolidays
  { commitment := some (date 2026 3 2), nextTermLastDay := date 2026 6 30,
    presented := some (date 2026 8 31) } (date 2026 3 2)
#guard !s32_01_a noHolidays
  { commitment := some (date 2026 3 2), nextTermLastDay := date 2026 6 30,
    presented := some (date 2026 8 31) } (date 2026 12 1)
#guard returnedBy { nextTermLastDay := date 2026 6 30, presented := some (date 2026 9 15) }
  (date 2026 10 1)
#guard !orderedOtherwise { nextTermLastDay := date 2026 6 30, order := some ⟨false, true⟩ }
#guard closedDay noHolidays (date 2026 8 29) && !closedDay noHolidays (date 2026 8 31)
-- Good cause without an affidavit does not stop the dismissal; with one it does.
#guard dismissalOwed noHolidays
  { commitment := some (date 2026 3 2), nextTermLastDay := date 2026 6 30,
    order := some ⟨true, false⟩ } (date 2026 9 1)
#guard !dismissalOwed noHolidays
  { commitment := some (date 2026 3 2), nextTermLastDay := date 2026 6 30,
    order := some ⟨true, true⟩ } (date 2026 9 1)
#guard relief noHolidays
  { admittedToBail := some (date 2026 3 2), nextTermLastDay := date 2026 6 30 } .defendant
  (date 2026 9 1) == [.dismissProsecution, .dischargeBail]
#guard relief noHolidays
  { admittedToBail := some (date 2026 3 2), nextTermLastDay := date 2026 6 30 } .surety
  (date 2026 9 1) == [.dischargeBail]

-- Art. 11.09. Charged by information in Travis County.
#guard returnableCounties { information := .pending "Travis" true } == ["Travis"]
#guard returnableCounties
  { confinedIn := some "Bexar", allegedIn := some "Travis", restraintIn := "Hays" }
    == ["Bexar", "Travis"]
#guard returnableCounties { restraintIn := "Hays" } == ["Hays"]
#guard s11_09 (fun _ _ => false) [] { information := .pending "Travis" true }
  { county := "Travis", ofPendingCourt := true }
#guard !s11_09 (fun _ _ => false) [] { information := .pending "Travis" true }
  { county := "Travis", countyCriminal := true }
#guard s11_09 (fun _ _ => false) [] { information := .pending "Travis" false }
  { county := "Travis", countyCriminal := true }
-- Nobody available in Travis: a judge of adjoining Hays County is named.
#guard s11_09 (fun x y => x == "Hays" && y == "Travis")
  [{ county := "Travis", countyCriminal := true, available := false }]
  { allegedIn := some "Travis" } { county := "Hays", countyCriminal := true }
#guard !s11_09 (fun x y => x == "Hays" && y == "Travis")
  [{ county := "Travis", countyCriminal := true }]
  { allegedIn := some "Travis" } { county := "Hays", countyCriminal := true }
#guard s11_09 (fun _ _ => false) [] { conviction := .finallyConvicted, convictedIn := "Travis" }
  { county := "Travis", ofConvictingCourt := true }
#guard informationPending { information := .pending "Travis" true }
  && !s11_09_a2_open { information := .pending "Travis" true }
#guard s11_09_a1 { information := .pending "Travis" true }
  { county := "Travis", ofPendingCourt := true }
#guard s11_09_a2A { allegedIn := some "Travis" } { county := "Travis", countyCriminal := true }
#guard s11_09_b { conviction := .finallyConvicted }
  { county := "Travis", ofConvictingCourt := true }
-- Filed on 31 August 2023 the former text governs; on 1 September the current one.
#guard names11_09 (fun _ _ => false) []
  { applicationFiled := date 2023 8 31, confinedIn := some "Travis", allegedIn := some "Travis" }
  { county := "Travis", countyJudge := true }
#guard !names11_09 (fun _ _ => false) []
  { applicationFiled := date 2023 9 1, confinedIn := some "Travis", allegedIn := some "Travis" }
  { county := "Travis", countyJudge := true }
#guard former11_09 [] { confinedIn := some "Hays", allegedIn := some "Travis" }
  { county := "Hays", countyJudge := true, nearestToCustodyCourthouse := true }

-- Art. 40.001.
#guard governs40_001 {} && materialEvidence {}
#guard !materialEvidence { admissible := false }
#guard !materialEvidence { unknownOrUnavailableAtTrial := false }
#guard s40_001 {}
#guard !s40_001 { favorable := false }
#guard !s40_001 { probablyDifferentResult := false }
#guard !s40_001 { firstElement := date 1993 8 31 }
#guard s40_001 { firstElement := date 1993 9 1 }

-- Art. 18.18(a).
#guard s18_18_a_reaches (date 2026 1 1) .possessionOfGambling .gamblingParaphernalia
#guard !s18_18_a_reaches (date 2026 1 1) .other .gamblingParaphernalia
#guard !s18_18_a_reaches (date 2005 8 31) .childPornography .childPornography
#guard s18_18_a_reaches (date 2005 9 1) .childPornography .childPornography
#guard enumerated (date 2026 1 1) .dogFighting && !enumerated (date 2026 1 1) .other
#guard permitted_b_weapon (.forfeit .seizingAgency) && !permitted_b_weapon (.forfeit .state)
#guard s18_18_a_proceeds (date 2026 1 1) .possessionOfGambling true
#guard !s18_18_a_proceeds (date 2026 1 1) .other true
#guard permitted_a .prohibitedWeapon (.forfeit .initiatingAgency)
#guard !permitted_a .prohibitedWeapon (.forfeit .state)
#guard permitted_a .gamblingParaphernalia .destroy
#guard !permitted_a .gamblingProceeds .destroy
#guard deliveryAllowed .gamblingDevice .politicalSubdivision
#guard !deliveryAllowed .gamblingDevice .grandJury
#guard deliveryAllowed .prohibitedWeapon .initiatingAgency
#guard !deliveryAllowed .gamblingDevice .initiatingAgency
#guard transmittalAllowed .grandJury && !transmittalAllowed .anyoneElse
#guard properMover (.initiatingAgency true true) && !properMover (.initiatingAgency true false)
-- Final conviction Thursday 5 March 2026: the 30th day is Saturday 4 April, so
-- the court has through Monday 6 April, and a magistrate may act from the 7th.
#guard weaponDeadline noHolidays (date 2026 3 5) == date 2026 4 6
#guard courtWeaponOrderInTime noHolidays (date 2026 3 5) (date 2026 4 6)
#guard !magistrateMayEnter noHolidays (date 2026 3 5) none true (date 2026 4 6)
#guard magistrateMayEnter noHolidays (date 2026 3 5) none true (date 2026 4 7)
#guard !magistrateMayEnter noHolidays (date 2026 3 5) (some (date 2026 4 1)) true (date 2026 4 7)
#guard !magistrateMayEnter noHolidays (date 2026 3 5) none false (date 2026 4 7)
#guard mayDestroyDog true false .trainedHumaneSocietyOrShelterPersonnel
#guard !mayDestroyDog true true .trainedHumaneSocietyOrShelterPersonnel

-- Art. 18.18(b)–(f).
#guard s18_18_b_applies (date 2026 1 1) none
#guard s18_18_b_applies (date 2026 1 1) (some ⟨.prohibitedWeapon, .endedWithoutConviction⟩)
#guard !s18_18_b_applies (date 2026 1 1) (some ⟨.prohibitedWeapon, .finallyConvicted⟩)
#guard s18_18_a_applies (date 2026 1 1) (some ⟨.prohibitedWeapon, .finallyConvicted⟩)
#guard weaponOrderRequired_b true false && !weaponOrderRequired_b false false
#guard dutyToMoveArisen (some (date 2026 1 5)) (date 2026 1 5) && !dutyToMoveArisen none (date 2026 1 5)
#guard s18_18_c {} false true && !s18_18_c {} true true
#guard s18_18_d true true == .mailToSeizureAddress && s18_18_d true false == .courthouseDoor
  && s18_18_d false true == .courthouseDoor
-- Mailed Monday 2 March 2026: appear Monday 23 March (the 20th day is Sunday).
#guard appearanceDay noHolidays (date 2026 3 2) == date 2026 3 23
#guard timelyAppearance noHolidays (date 2026 3 2) (some (date 2026 3 23))
#guard s18_18_e_forfeited noHolidays (date 2026 3 2) none (date 2026 3 24)
#guard !s18_18_e_forfeited noHolidays (date 2026 3 2) none (date 2026 3 23)
#guard s18_18_f_dispose true ⟨true, false⟩ && !s18_18_f_dispose true ⟨true, true⟩

-- Art. 18.18(g)–(h).
#guard isCriminalInstrument false true && !isCriminalInstrument true true
#guard isProhibitedWeapon .machineGun {} && !isProhibitedWeapon .machineGun { registered := true }
#guard isProhibitedWeapon .zipGun { curioOrRelic := true }
#guard isDogFightingEquipment { isDog := true, trainedOrIntendedToFight := true }
#guard !isDogFightingEquipment { isDog := true }
#guard s18_18_g8 (date 2026 1 1) .childPornography .storageEquipment
#guard !s18_18_g8 (date 2026 1 1) .gamblingDevice .storageMedia
#guard s18_18_h true true true && !s18_18_h true true false

namespace CaseLaw

/-- `dismissalOwed`, `relief` and `late_indictment_two_readings` depend on
this. -/
def lateIndictmentMoots : OpenQuestion where
  sections := [(.CR, "32.01")]
  question := "If no indictment or information was presented by the art. 32.01 deadline, \
    but one is returned before the court rules, is the defendant still owed a dismissal and \
    discharge of bail?"
  assumed := "No: the complaint is moot (`dismissalOwed`), though the words of (a) were met \
    (`s32_01_a`)."

/-- `startDay` depends on this. -/
def fromWhichDay : OpenQuestion where
  sections := [(.CR, "32.01")]
  question := "For a defendant committed and later admitted to bail, do the next term and the \
    180 days run from the commitment or from the admission to bail?"
  assumed := "From the earlier of the two (`startDay`)."

/-- `day180`, `weaponDeadline` and `appearanceDay` depend on this. -/
def weekendExtends : OpenQuestion where
  sections := [(.CR, "32.01"), (.CR, "18.18"), (.GV, "311.014")]
  question := "Is the 180th day of art. 32.01(a), the 30th day of art. 18.18(a) and the 20th \
    day of art. 18.18(e) moved to the next business day under Gov't Code § 311.014(b) when it \
    is a Saturday, Sunday or legal holiday?"
  assumed := "Yes (`day180`, `weaponDeadline`, `appearanceDay`)."

/-- `availableInReturnable` depends on this. -/
def adjoiningWithSeveralCounties : OpenQuestion where
  sections := [(.CR, "11.09"), (.CR, "11.06")]
  question := "Where the writ is returnable to two counties and a county-court judge with \
    criminal jurisdiction is available in one but not the other, may the applicant go to a \
    county adjoining the other under art. 11.09(a)(2)(B)?"
  assumed := "No: one available judge in any returnable county closes (B)."

/-- The reading of `s11_09`'s `false` depends on this. Courts have called art.
11.09 permissive (State ex rel. Rodriguez v. Onion, 741 S.W.2d 433, 434 (Tex.
Crim. App. 1987), decided under the former words); the opinion is not among the
candidates on disk, so the stub stays. -/
def notExclusive : OpenQuestion where
  sections := [(.CR, "11.09"), (.CR, "11.05")]
  question := "Does art. 11.09 take away the power of other courts named in art. 11.05, such \
    as a district court, to issue the writ in a misdemeanor case?"
  assumed := "No: \"may apply\" is permissive, and `s11_09` answers only whom art. 11.09 names."

/-- `materialEvidence` and `s40_001` depend on this. Courts state the test
citing Keeter v. State, 74 S.W.3d 31, 36-37 (Tex. Crim. App. 2002), which is not
on disk; no candidate opinion on disk decides it for art. 40.001. -/
def materialEvidenceTest : OpenQuestion where
  sections := [(.CR, "40.001")]
  question := "Does \"material evidence favorable to the accused has been discovered since \
    trial\" require evidence unknown or unavailable at trial, diligence, admissibility and \
    more than cumulative, corroborative, collateral or impeaching value, and probable truth \
    and a probably different result?"
  assumed := "Yes (`materialEvidence`)."

/-- `s18_18_b_applies` and `unnamed_offense` depend on this. -/
def whatCountsAsProsecution : OpenQuestion where
  sections := [(.CR, "18.18")]
  question := "In art. 18.18(b), \"If there is no prosecution or conviction following \
    seizure\": does a prosecution or conviction for an offense not named in (a) keep the State \
    from proceeding under (b)?"
  assumed := "No: only a prosecution or conviction of a named offense counts \
    (`s18_18_b_applies`)."

/-- `s18_18_b_applies` depends on this. -/
def deferredAdjudication : OpenQuestion where
  sections := [(.CR, "18.18")]
  question := "After deferred adjudication for an offense named in art. 18.18(a), is there a \
    \"conviction\", or may the State proceed under (b)?"
  assumed := "No conviction: (b) applies (`s18_18_b_applies`)."

/-- `s18_18_a_reaches` depends on this. -/
def ownKindOnly : OpenQuestion where
  sections := [(.CR, "18.18")]
  question := "Does a conviction for one offense named in art. 18.18(a) reach seized property \
    of another listed kind, such as gambling devices after a criminal instrument conviction?"
  assumed := "No: each conviction reaches the property of its own kind."

/-- `s18_18_b_applies` and `other_kind_undisposed` depend on this. -/
def otherKindDisposition : OpenQuestion where
  sections := [(.CR, "18.18")]
  question := "After a final conviction for one offense named in art. 18.18(a), may the State \
    proceed under (b) against seized property of another listed kind that the conviction does \
    not reach under (a)?"
  assumed := "No: a conviction for a named offense closes (b) for the whole seizure \
    (`s18_18_b_applies`), so that property has no disposition (`other_kind_undisposed`)."

/-- `deliveryAllowed` depends on this. -/
def weaponDelivery : OpenQuestion where
  sections := [(.CR, "18.18")]
  question := "Art. 18.18(a) lets a prohibited weapon be forfeited to the agency that initiated \
    the complaint, then says forfeited contraband is delivered to the state, a political \
    subdivision, or a state institution or agency. May the weapon be delivered to the \
    initiating agency?"
  assumed := "Yes, and to the three named as well (`deliveryAllowed`)."

/-- `s18_18_a_proceeds` depends on this. -/
def proceedsAfterAnyListed : OpenQuestion where
  sections := [(.CR, "18.18")]
  question := "After which convictions must the court forfeit seized gambling proceeds under \
    art. 18.18(a): any offense the subsection names, or only a gambling offense?"
  assumed := "Any offense the subsection names (`s18_18_a_proceeds`)."

/-- `s18_18_c` depends on this. -/
def noticeContentsWhereNothing : OpenQuestion where
  sections := [(.CR, "18.18")]
  question := "Must the art. 18.18(c) notice state a total of alleged gambling proceeds when \
    none were seized, or a possessor's name when no one was found in possession?"
  assumed := "No (`s18_18_c`)."

/-- `timelyAppearance`, `s18_18_e_forfeited` and `early_appearance_two_readings`
depend on this. -/
def earlyAppearance : OpenQuestion where
  sections := [(.CR, "18.18")]
  question := "Under art. 18.18(e), must the interested person appear on the 20th day itself, \
    or is an appearance or answer before it enough?"
  assumed := "On the 20th day (`timelyAppearance`)."

/-- `s18_18_f_dispose` and `weapon_two_standards` depend on this. -/
def weaponStandard : OpenQuestion where
  sections := [(.CR, "18.18")]
  question := "At a hearing on a seized prohibited weapon where there was no prosecution, is it \
    enough that a person \"shows cause\" under art. 18.18(b), or must the person prove under \
    (f) that it is not a prohibited weapon and that he is entitled to it?"
  assumed := "(f) governs the hearing (`s18_18_f_dispose`); `weaponOrderRequired_b` states the \
    second sentence of (b) as written."

def lateIndictmentMoots_ruling : Ruling lateIndictmentMoots where
  citation := "State v. Condran, 951 S.W.2d 178, 192 (Tex. App.—Dallas 1997), pet. dism'd, \
    improvidently granted, 977 S.W.2d 144 (Tex. Crim. App. 1998) (per curiam)"
  opinion := 2382205
  court := .appeals
  words := "Because the State can proceed with its case against an accused and seek an \
    indictment after a dismissal under article 32.01, a defendant must obtain a ruling on his \
    article 32.01 motion before the grand jury returns an indictment or the question is moot."
  holding := "No. The defendant must obtain a ruling before the indictment is returned; \
    afterwards the art. 32.01 complaint is moot."
  changed := false
  currency := "The court reached this after holding art. 28.061 unconstitutional as applied to \
    art. 32.01, so that the State could prosecute again; Acts 1997, ch. 289 (eff. May 26, \
    1997) then removed art. 32.01 from art. 28.061, so that premise holds under the current \
    text. Art. 32.01 was amended by the same act and in 2005 and 2015; none of those texts \
    says what a late indictment does to a pending complaint. Ex parte Lawson, 966 S.W.2d 532 \
    (Tex. App.—San Antonio 1996), held otherwise while art. 28.061 still barred refiling. The \
    Court of Criminal Appeals granted review of Condran and on 7 October 1998 dismissed the \
    petitions as improvidently granted, without deciding either point; the dissent of three \
    judges said that court's precedent, Tatum v. State, 505 S.W.2d 548, 550 (Tex. Crim. App. \
    1974), indicates that an art. 32.01 objection becomes moot after indictment."

def whatCountsAsProsecution_ruling : Ruling whatCountsAsProsecution where
  citation := "Burnom v. State, 55 S.W.3d 752, 753 (Tex. App.—Houston [14th Dist.] 2001, no \
    pet.), stating the holding of State v. Dugar, 553 S.W.2d 102, 104 (Tex. 1977)"
  opinion := 2336160
  court := .appeals
  words := "The court held that the phrase \"if there is no prosecution or conviction \
    following seizure\" means no prosecution or conviction of one of the enumerated offenses \
    in Article 18.18(a). Thus, where the property owner has been convicted of an offense not \
    enumerated in Article 18.18(a), the contraband may be forfeited under the authority of \
    Article 18.18(b)."
  holding := "No. Only a prosecution or conviction of an offense named in (a) counts; after a \
    conviction for another offense the property may be forfeited under (b)."
  changed := false
  currency := "Art. 18.18 was amended after 2001 (Acts 2003, 2005, 2007), adding to the \
    offenses and property listed and moving definitions; the words of (b) the court read, 'If \
    there is no prosecution or conviction following seizure', are unchanged."

theorem fromWhichDay_settled : Settled fromWhichDay := sorry
theorem weekendExtends_settled : Settled weekendExtends := sorry
theorem adjoiningWithSeveralCounties_settled : Settled adjoiningWithSeveralCounties := sorry
theorem notExclusive_settled : Settled notExclusive := sorry

def materialEvidenceTest_ruling : Ruling materialEvidenceTest where
  citation := "Keeter v. State, 74 S.W.3d 31, 36-37 (Tex. Crim. App. 2002)"
  opinion := 1384262
  court := .highest
  words := "(1) the newly discovered evidence was unknown or unavailable to the movant at the time of \
    his trial; (2) the movant's failure to discover or obtain the evidence was not due to a \
    lack of diligence; ... (3) the new evidence is admissible and is not merely cumulative, \
    corroborative, collateral, or impeaching; and, (4) the new evidence is probably true and \
    will probably bring about a different result on another trial. ... Thus, we interpret the \
    new statute in conformity with our prior caselaw and continue to adhere to the four-part \
    test."
  holding := "Art. 40.001 carries the four-part newly-discovered-evidence test: unknown or unavailable \
    at trial; no lack of diligence; admissible and not merely cumulative, corroborative, \
    collateral or impeaching; and probably true and likely to bring about a different result \
    (Keeter, five judges). Wallace v. State, 106 S.W.3d 103, 108 (Tex. Crim. App. 2003), \
    restates it."
  changed := false
  currency := "Art. 40.001 was added in 1993 and has not been amended."

theorem deferredAdjudication_settled : Settled deferredAdjudication := sorry
theorem ownKindOnly_settled : Settled ownKindOnly := sorry
theorem otherKindDisposition_settled : Settled otherKindDisposition := sorry
theorem weaponDelivery_settled : Settled weaponDelivery := sorry
theorem proceedsAfterAnyListed_settled : Settled proceedsAfterAnyListed := sorry
theorem noticeContentsWhereNothing_settled : Settled noticeContentsWhereNothing := sorry
theorem earlyAppearance_settled : Settled earlyAppearance := sorry
theorem weaponStandard_settled : Settled weaponStandard := sorry

end CaseLaw

end TxLaw.Rules.CR.ReleaseNewTrialAndDisposition
