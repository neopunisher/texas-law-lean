import TxLaw.Invalid

/-!
# Code of Criminal Procedure arts. 44.01, 14.01, 15.17 and 35.16

State's appeals, warrantless arrest for an offense within view, the magistrate
after an arrest, and challenges for cause. The words are the current official
text; where a court has said what they reach, the definition follows the court
and names the case. Older words come only from enrolled bills
(`data/raw/session-laws`) or an opinion quoting them.

**Art. 44.01 (§ 1).** Whether the State may appeal: the listed orders, sentences
and cross-points, the written signed order, no appeal from what is in substance
an acquittal, a mistrial that is in effect a new trial, the certification for a
suppression appeal, who may make the appeal and by when; release while it is
pending. Dated: no State appeal before 3 November 1987; 15 days before
1 September 2007, 20 after; (k), (l) and (a)(7) from their own dates. A last day
on a weekend or on a legal holiday the caller names is carried forward.

**Art. 14.01 (§ 2).** Who may arrest without a warrant for what. Text in force
since 28 August 1967; earlier words are not modelled. An arrest this article
does not authorize may still be lawful under arts. 14.03 or 14.04 or another
statute, none of which is read here. An officer outside the officer's
authority is not modelled.

**Art. 15.17 (§ 3).** Which county's magistrate, the 48 hours, the warnings, and
what courts do about a breach (nothing without a causal connection or harm).
"Without unnecessary delay" sets no number and is not computed. Dated: the
county rule by the day of the offense (1 September 2005); the 48 hours and the
procedures warning by the day of arrest (`shownInForceFrom`). Not modelled:
bail, emergency protection, mental health, records, fine-only release (b),
(d), (h), appointment of counsel.

**Art. 35.16 (§ 4).** Which ground for cause a juror's facts meet, which side
may raise it, which grounds cannot be waived, how a ruling fares on appeal and
when a wrong denial is preserved. Older texts number the grounds differently,
and the one quoted in *Esquivel v. State* (1980) put bodily defects among the
grounds that cannot be waived; the dated rules answer `none` before 26 August
1991. The words of (b)(1) reach more than *Witherspoon v. Illinois* lets the
State use for a death sentence (`witherspoon`). Not modelled: art. 44.46 (a
disqualified juror found after verdict), commitment questions, excuses under
art. 35.03.

Not legal advice.
-/

namespace TxLaw.Rules.CR.AppealsArrestAndStrikes

open TxLaw.Rules

def cites : List (Code × String) := [(.CR, "44.01"), (.CR, "14.01"), (.CR, "15.17"), (.CR, "35.16")]

#guard citesExist cites

/-! ## 1. Article 44.01: appeal by the State -/

/-- Before this day art. 44.01 read "The State shall have no right of appeal in
criminal actions" (quoted in *Ex parte Taylor*, 36 S.W.3d 883 (Tex. Crim. App.
2001)); the amendment and the constitutional amendment took effect together on
3 November 1987. -/
def stateAppealsFrom : Day := date 1987 11 3

/-- What the order does, as its own terms show. A habeas corpus order is entered
by its effect (*Alvarez v. Eighth Court of Appeals*, 977 S.W.2d 590): one that
ends the prosecution dismisses the charge. -/
inductive OrderKind where
  /-- Dismisses or quashes a charging instrument or any part of it, including
  enhancement paragraphs (*State v. Richardson*, 383 S.W.3d 544), or forces its
  alteration before trial and the State will not comply (*State v. Moreno*,
  807 S.W.2d 327). -/
  | dismissesCharge
  /-- Arrests the judgment. -/
  | arrestsJudgment
  /-- Changes a judgment already entered: reduces a sentence, grants or amends
  shock community supervision (*State v. Gutierrez*, 129 S.W.3d 113; *State v.
  Hanson*, 555 S.W.3d 578). -/
  | modifiesJudgment
  | grantsNewTrial
  /-- Sustains a claim of former jeopardy (*State v. Houth*, 845 S.W.2d 853). -/
  | sustainsFormerJeopardy
  /-- Grants a pretrial motion that suppresses evidence, a confession or an
  admission, on any ground (*State v. Medrano*, 67 S.W.3d 892). -/
  | grantsSuppression
  /-- Refuses to reconsider an earlier suppression order (*State v. Cowsert*,
  207 S.W.3d 347: "not an appealable order"). -/
  | refusesReconsideration
  /-- Declares a mistrial. Listed only where it is in effect a new trial
  (`mistrialIsNewTrial`). -/
  | declaresMistrial
  /-- Is issued under Chapter 64 (DNA testing). -/
  | underChapter64
  /-- Sets the amount of bail. -/
  | setsBail
  /-- Grants relief on an application under art. 11.072. -/
  | grants11072Relief
  /-- Exempts a person from Chapter 62 registration (Subchapter G or H). -/
  | exemptsFromRegistration
  /-- Terminates a duty to register (Subchapter I, Chapter 62). -/
  | terminatesRegistration
  /-- Orders discovery (*Powell v. Hocker* (Tex. Crim. App. 2017): not listed; mandamus). -/
  | ordersDiscovery
  /-- Any other ruling. -/
  | otherRuling
  deriving DecidableEq, Repr

/-- What (a)(7) asks about the charge of a defendant whose bail the State appeals. -/
structure BailCharge where
  /-- The day the instant offense was committed. -/
  committed : Day
  /-- Murder or capital murder, § 19.02 or § 19.03. (a)(7)(A)(i)-(ii) -/
  murder : Bool := false
  /-- Aggravated assault under § 22.02. (a)(7)(A)(iii) -/
  aggravatedAssault : Bool := false
  /-- "committed under Subsection (a)(1)": serious bodily injury. -/
  underSubsectionA1 : Bool := false
  /-- A firearm, club, knife or explosive weapon was used. -/
  usedListedWeapon : Bool := false
  /-- Charged under § 20.04, 29.03, 22.021, 21.11, 20A.02 or 20A.03. (a)(7)(A)(iv)-(ix) -/
  otherListedOffense : Bool := false
  /-- The instant offense is punishable as a felony. -/
  felony : Bool := true
  /-- On bail for a felony when the instant offense was committed. (a)(7)(B) -/
  onFelonyBailThen : Bool := false
  /-- The prosecuting attorney considers the amount insufficient. -/
  prosecutorCallsBailInsufficient : Bool := true
  deriving DecidableEq, Repr

/-- The order the State wants to appeal. The day it was entered is a separate
argument. -/
structure Order where
  kind : OrderKind
  /-- A written order the judge signed exists. An oral ruling is not enough
  (*State v. Sanavongxay*, 407 S.W.3d 252: "there is no written order from which
  to appeal"). -/
  signedInWriting : Bool := true
  /-- The order, whatever its label, finds the State's evidence insufficient or
  directs a verdict: "a resolution, correct or not, of some or all of the factual
  elements of the offense" (*State v. Moreno*, 294 S.W.3d 594; *State v.
  Blackshere* (Tex. Crim. App. 2011)). -/
  findsEvidenceInsufficient : Bool := false
  /-- The jury had been sworn when the court ruled. -/
  jurySworn : Bool := false
  /-- In a bench trial, the defendant had pleaded to the charge when the court
  ruled (*Ortiz v. State*, 933 S.W.2d 102). -/
  pleadedToBench : Bool := false
  /-- The order sets aside a verdict or finding of guilt already made and puts the
  case back where it stood before trial. Asked only of a mistrial. -/
  setsAsideGuilt : Bool := false
  /-- For an order setting bail. (a)(7) -/
  bail : Option BailCharge := none
  deriving DecidableEq, Repr

/-- Who signed or authorized the notice of appeal. -/
inductive Signer where
  /-- The county, district or criminal district attorney, by signature. -/
  | prosecutingAttorney
  /-- A subordinate the prosecuting attorney personally and expressly authorized
  to file this notice (*State v. Muller*, 829 S.W.2d 805). -/
  | expresslyAuthorized
  /-- An assistant acting on general authority. (i): "does not include an
  assistant prosecuting attorney". -/
  | assistantOnOwn
  /-- A special prosecutor appointed in place of a disqualified district attorney
  (*State v. Rosenbaum*, 852 S.W.2d 525). -/
  | specialProsecutor
  /-- A city attorney or other lawyer who does not have primary responsibility in
  the court hearing the case (*State v. Boseman*, 830 S.W.2d 588). -/
  | otherLawyer
  deriving DecidableEq, Repr

/-- The State's notice of appeal. -/
structure Notice where
  /-- The day the notice was filed. -/
  filed : Day
  signer : Signer := .prosecutingAttorney
  /-- The day the State certified to the trial court both statements of (a)(5).
  It need not be inside the notice (*State v. Johnson* (Tex. Crim. App. 2005)), need
  show no evidence (*State v. Chupik*, 343 S.W.3d 144) and its truth cannot be
  contested (*Johnson v. State*, 871 S.W.2d 744). -/
  certified : Option Day := none
  deriving DecidableEq, Repr

/-- "jeopardy has not attached in the case", negated. -/
def jeopardyAttached (o : Order) : Bool := o.jurySworn || o.pleadedToBench

/-- (a)(1) "dismisses an indictment, information, or complaint or any portion". -/
def s4401a1 (o : Order) : Bool := o.kind == .dismissesCharge

/-- (a)(2) "arrests or modifies a judgment". -/
def s4401a2 (o : Order) : Bool := o.kind == .arrestsJudgment || o.kind == .modifiesJudgment

/-- A mistrial that is "functionally indistinguishable from an order granting a new
trial": one ordered after a verdict or finding of guilt that sets it aside and
returns the case to its pretrial posture (*State v. Boyd*, 202 S.W.3d 393,
following *State v. Evans*, 843 S.W.2d 576). One declared before any verdict or
finding is not (*Rodriguez v. State*, 852 S.W.2d 516). A choice: nor is one that
leaves the finding of guilt standing, even if it sets aside a punishment already
assessed, which *Boyd* did not decide. See `CaseLaw.punishmentMistrial_settled`. -/
def mistrialIsNewTrial (o : Order) : Bool := o.kind == .declaresMistrial && o.setsAsideGuilt

/-- (a)(3) "grants a new trial", under that name or in effect. -/
def s4401a3 (o : Order) : Bool := o.kind == .grantsNewTrial || mistrialIsNewTrial o

/-- (a)(4) "sustains a claim of former jeopardy". -/
def s4401a4 (o : Order) : Bool := o.kind == .sustainsFormerJeopardy

/-- (a)(5) "grants a motion to suppress ... if jeopardy has not attached". The
certification is `certifiedInTime`. -/
def s4401a5 (o : Order) : Bool := o.kind == .grantsSuppression && !jeopardyAttached o

/-- (a)(6) "is issued under Chapter 64". -/
def s4401a6 (o : Order) : Bool := o.kind == .underChapter64

/-- (a)(7)(A): the listed offenses. -/
def s4401a7A (c : BailCharge) : Bool :=
  c.murder || (c.aggravatedAssault && (c.underSubsectionA1 || c.usedListedWeapon)) || c.otherListedOffense

/-- (a)(7) "grants bail, in an amount considered insufficient by the prosecuting
attorney". Added by S.B. 9 (2025), only for offenses committed on or after
1 September 2025 (its § 21). -/
def s4401a7 (o : Order) : Bool :=
  o.kind == .setsBail && o.bail.any fun c =>
    decide (date 2025 9 1 ≤ c.committed) && c.prosecutorCallsBailInsufficient &&
      (s4401a7A c || (c.felony && c.onFelonyBailThen))

/-- (k) "an order granting relief ... under Article 11.072", from 20 June 2003. -/
def s4401k (entered : Day) (o : Order) : Bool :=
  o.kind == .grants11072Relief && decide (date 2003 6 20 ≤ entered)

/-- (l) registration exemption and termination orders; H.B. 867 (2005) § 4.05:
"applies only to an appeal brought by the state on or after" 1 September 2005. -/
def s4401l (n : Notice) (o : Order) : Bool :=
  (o.kind == .exemptsFromRegistration || o.kind == .terminatesRegistration) &&
    decide (date 2005 9 1 ≤ n.filed)

/-- (d): 20 days; 15 for an order entered before 1 September 2007 (H.B. 1801
(2007) §§ 2, 4). -/
def daysToAppeal (entered : Day) : Nat := if date 2007 9 1 ≤ entered then 20 else 15

/-- The last day to file. "entered by the court" means the day the judge signed
(*State v. Rosenbaum*, 818 S.W.2d 398). A last day on a Saturday, Sunday or
legal holiday moves to the next day that is none of those
(`CaseLaw.weekendExtends`). `holiday` says which days are legal holidays; with
none given, only weekends are carried. -/
def lastDayToAppeal (entered : Day) (holiday : Holidays := noHolidays) : Day :=
  (entered.plus (daysToAppeal entered)).rollPast fun d => isWeekend d || holiday d

/-- (d) "may not make an appeal ... later than the 20th day". A limit on the
State's authority, not only a filing deadline: it cannot be cured afterwards
(*State v. Muller*; *State v. Riewe*, 13 S.W.3d 408). -/
def timely (entered : Day) (n : Notice) (holiday : Holidays := noHolidays) : Bool :=
  decide (n.filed ≤ lastDayToAppeal entered holiday)

/-- (i) and *State v. Muller*: was the appeal made by the prosecuting attorney? -/
def madeByProsecutor (n : Notice) : Bool :=
  match n.signer with
  | .prosecutingAttorney | .expresslyAuthorized | .specialProsecutor => true
  | .assistantOnOwn | .otherLawyer => false

/-- (a)(5): the certification, made within the time to appeal (*State v. Riewe*). -/
def certifiedInTime (entered : Day) (n : Notice) (holiday : Holidays := noHolidays) : Bool :=
  n.certified.any fun c => decide (c ≤ lastDayToAppeal entered holiday)

/-- Is the order, entered on `entered`, one the statute lets the State appeal? -/
def appealableOrder (entered : Day) (o : Order) (n : Notice) (holiday : Holidays := noHolidays) :
    Bool :=
  decide (stateAppealsFrom ≤ entered) && o.signedInWriting && !o.findsEvidenceInsufficient &&
    (s4401a1 o || s4401a2 o || s4401a3 o || s4401a4 o || (s4401a5 o && certifiedInTime entered n holiday) ||
      s4401a6 o || s4401a7 o || s4401k entered o || s4401l n o)

/-- May the State appeal the order: listed, made by the prosecuting attorney, in
time? The time limit is applied to (k) and (l) too (Tex. R. App. P. 26.2(b)). -/
def mayAppeal (entered : Day) (o : Order) (n : Notice) (holiday : Holidays := noHolidays) : Bool :=
  appealableOrder entered o n holiday && madeByProsecutor n && timely entered n holiday

/-- What the State complains of under (b). -/
inductive SentenceComplaint where
  /-- The punishment set out in the sentence is one the law does not allow. -/
  | punishmentNotAllowedByLaw
  /-- How punishment was assessed, such as who assessed it (*State v. Baize*,
  981 S.W.2d 204: not the "sentence"). -/
  | howPunishmentWasAssessed
  /-- An order of deferred adjudication or deferred disposition (*State v. Ross*,
  953 S.W.2d 748; *State v. Cuarenta* (Tex. Crim. App. 2025): not a "sentence"). -/
  | deferredOrder
  deriving DecidableEq, Repr

/-- (b) "appeal a sentence in a case on the ground that the sentence is illegal",
"sentence" as in art. 42.02. -/
def mayAppealSentence (entered : Day) (n : Notice) (c : SentenceComplaint)
    (holiday : Holidays := noHolidays) : Bool :=
  decide (stateAppealsFrom ≤ entered) && c == .punishmentNotAllowedByLaw &&
    madeByProsecutor n && timely entered n holiday

/-- (c) "appeal a ruling on a question of law if the defendant is convicted in the
case and appeals the judgment". No notice of its own is needed (*Pfeiffer v.
State*, 363 S.W.3d 594). -/
def mayRaiseCrossPoint (judgment : Day) (convicted defendantAppeals : Bool) : Bool :=
  decide (stateAppealsFrom ≤ judgment) && convicted && defendantAppeals

/-- (g): where the defendant stays while the State's appeal is pending. -/
inductive PendingRelease where
  | existingBail | personalBond | heldInCustody | reasonableBail
  deriving DecidableEq, Repr

/-- (g), (g)(1), (g)(2). -/
def releasePending (onBail terminatesProsecution bailAmountAppeal : Bool) : PendingRelease :=
  if onBail then .existingBail
  else if terminatesProsecution then .personalBond
  else if bailAmountAppeal then .heldInCustody
  else .reasonableBail

/-! ## 2. Article 14.01: offense within view -/

/-- What the person arresting perceived before the arrest. -/
inductive Perceived where
  /-- Saw, heard or smelled the conduct that is the offense. -/
  | theOffense
  /-- Saw conduct not plainly criminal that matched reliable information or prior
  knowledge, together giving probable cause that an offense was then occurring
  (*Lunde v. State*, 736 S.W.2d 665; *McGee v. State*, 105 S.W.3d 609). -/
  | conductMatchingReport
  /-- Saw only innocent conduct that no reliable information tied to an offense
  (*Stull v. State*, 772 S.W.2d 449). -/
  | innocentConductOnly
  /-- Saw nothing; learned of the offense from others, or arrived afterwards. -/
  | nothingItself
  deriving DecidableEq, Repr

/-- A warrantless arrest, as art. 14.01 asks about it. -/
structure Arrest where
  peaceOfficer : Bool
  /-- The grade of the offense the arrest is for. -/
  offense : Grade
  perceived : Perceived
  /-- The conduct involved actual or threatened violence. -/
  violence : Bool := false
  /-- The conduct put others in danger, as dangerous drunken driving does. -/
  endangersOthers : Bool := false
  /-- The offense was still going on, or there was continuing danger of its
  renewal, when the arrest was made. -/
  stillGoingOn : Bool := true
  deriving DecidableEq, Repr

/-- "committed in his presence or within his view". -/
def inPresenceOrView (a : Arrest) : Bool :=
  a.perceived == .theOffense || a.perceived == .conductMatchingReport

/-- "an offense against the public peace": a breach of the peace by violence, a
threat or danger (*Woods v. State*, 213 S.W.2d 685; *Miles v. State*, 241 S.W.3d
28). See `CaseLaw.quietIntoxication`. -/
def againstPublicPeace (a : Arrest) : Bool := a.violence || a.endangersOthers

/-- (a): "A peace officer or any other person" may arrest for a felony or an
offense against the public peace. For the latter the right lasts only "while
there is continuing danger of its renewal" (*Woods*, followed in *Miles*). -/
def s1401a (a : Arrest) : Bool :=
  inPresenceOrView a && (a.offense.isFelony || (againstPublicPeace a && a.stillGoingOn))

/-- (b): "A peace officer may arrest an offender without a warrant for any offense
committed in his presence or within his view." -/
def s1401b (a : Arrest) : Bool := a.peaceOfficer && inPresenceOrView a

/-- Does art. 14.01 authorize the arrest? -/
def authorized1401 (a : Arrest) : Bool := s1401a a || s1401b a

/-! ## 3. Article 15.17: the magistrate -/

/-- Where the magistrate sat. -/
inductive MagistrateCounty where
  | countyOfArrest | borderingCounty | otherTexasCounty | outsideTexas
  deriving DecidableEq, Repr

/-- What the magistrate is to tell the person. -/
inductive Warning where
  | accusationAndAffidavit | rightToCounsel | rightToSilence | counselAtInterview
  | terminateInterview | appointedCounselIfIndigent | examiningTrial
  | statementNotRequiredAndUsable | howToRequestCounsel
  deriving DecidableEq, Repr

/-- What happened between arrest and magistrate. -/
structure Magistration where
  takenBeforeMagistrate : Bool := true
  /-- Whole hours from arrest to the magistrate. -/
  hours : Nat := 0
  /-- Minutes beyond those whole hours. -/
  minutes : Nat := 0
  county : MagistrateCounty := .countyOfArrest
  /-- Taken out of county "to provide more expeditiously ... the warnings". -/
  toExpedite : Bool := true
  /-- The warnings actually given, in these words or words of the same meaning
  (*Darden v. State*, 629 S.W.2d 46). -/
  warnings : List Warning := []
  /-- The day the offense was committed, the day of its first element if they
  fall on different days (H.B. 2120 (2005) § 51). `none`: the day of arrest. -/
  offenseCommitted : Option Day := none
  deriving DecidableEq, Repr

/-- The warnings in the text quoted in *Darden* (offense of February 1977), in
force for arrests from 28 August 1967. -/
def coreWarnings : List Warning :=
  [.accusationAndAffidavit, .rightToCounsel, .rightToSilence, .counselAtInterview,
   .terminateInterview, .appointedCounselIfIndigent, .examiningTrial, .statementNotRequiredAndUsable]

/-- The warnings of the 1965 text, quoted in *Charles v. State*, 424 S.W.2d 909
("at the time"): "the accusation against him and of any affidavit filed
therewith, of his right to retain counsel, of his right to request the
appointment of counsel if he is unable to obtain counsel, and of his right to
have an examining trial ... that he is not required to make a statement and that
any statement made by him may be used against him". It names no right to have an
attorney at an interview or to end it. That the amendment in force 28 August
1967 (ch. 659, § 12) added those is read from the section's history; the act
itself was not read. -/
def warnings1965 : List Warning :=
  [.accusationAndAffidavit, .rightToCounsel, .appointedCounselIfIndigent, .examiningTrial,
   .statementNotRequiredAndUsable]

/-- The 48 hours and "the procedures for requesting appointment of counsel" are
not in the older text quoted in *Darden*. H.B. 2120 (2005) § 3 prints both as
existing law, and the section's history shows no amendment of subsection (a)
between 2001 and that act, so they were law from 1 January 2002, the later
effective date of the 2001 amendments. Those amendments were not read: for an
earlier arrest neither is asked, which does not say that neither was yet law. -/
def shownInForceFrom : Day := date 2002 1 1

/-- (a): the warnings required on the day of arrest; the procedures sentence from
`shownInForceFrom`. Arrests before 1 January 1966, under the former Code, are
not modelled. -/
def requiredWarnings (arrested : Day) : List Warning :=
  if arrested < date 1967 8 28 then warnings1965
  else if shownInForceFrom ≤ arrested then coreWarnings ++ [.howToRequestCounsel] else coreWarnings

/-- (a): the required warnings not given. -/
def missingWarnings (arrested : Day) (m : Magistration) : List Warning :=
  (requiredWarnings arrested).filter fun w => !m.warnings.contains w

/-- The day whose law governs the county. H.B. 2120 (2005) § 51: the change to
art. 15.17 applies "only to an offense committed on or after" 1 September 2005,
and an earlier offense stays under "the law in effect when the offense was
committed". -/
def offenseDay (arrested : Day) (m : Magistration) : Day := m.offenseCommitted.getD arrested

/-- (a): was the magistrate in a county the text allowed? For an offense from
1 September 2005 (H.B. 2120 § 3) any county of this state, to expedite; for an
earlier one, whenever the arrest, the struck words allowed "a county bordering
the county in which the arrest was made", a clause whose starting day is not
established here (`none`); the older text quoted in *Darden* names only the
county of arrest, and so does the 1965 text quoted in *Charles* (`some false`
for an arrest before 28 August 1967). -/
def countyAllowed (arrested : Day) (m : Magistration) : Option Bool :=
  match m.county with
  | .countyOfArrest => some true
  | .outsideTexas => some false
  | .borderingCounty =>
    if date 2005 9 1 ≤ offenseDay arrested m then some m.toExpedite
    else if arrested < date 1967 8 28 then some false else none
  | .otherTexasCounty => some (decide (date 2005 9 1 ≤ offenseDay arrested m) && m.toExpedite)

/-- (a) "not later than 48 hours after the person is arrested", to the minute. -/
def s1517a_over48Hours (m : Magistration) : Bool := 48 * 60 < m.hours * 60 + m.minutes

/-- Any departure from (a) that is modelled: not taken, over 48 hours, a county
not allowed, or a warning left out. The 48 hours are counted for arrests from
`shownInForceFrom`. -/
def breached (arrested : Day) (m : Magistration) : Bool :=
  !m.takenBeforeMagistrate || (decide (shownInForceFrom ≤ arrested) && s1517a_over48Hours m) ||
    countyAllowed arrested m == some false || !(missingWarnings arrested m).isEmpty

/-- Is a confession suppressed for the breach? Only on a causal connection:
"Absent a showing of a causal connection between a failure to take an accused
before a magistrate and the accused's confession, the validity of a confession
is not affected" (*Waller v. State*, 648 S.W.2d 308). `causalConnectionShown`:
the record shows the statement came of the failure. -/
def confessionSuppressed (failureToComply causalConnectionShown : Bool) : Bool :=
  failureToComply && causalConnectionShown

/-- Is a judgment reversed for the breach? "failure to comply does not constitute
reversible error if no harm occurred to the defendant". The sentence is Judge
Douglas's, concurring in *Williams v. State*, 522 S.W.2d 488, citing *Perbetsky*,
429 S.W.2d 471, *Dockall*, 476 S.W.2d 290, and *Shadrick*, 491 S.W.2d 681 (not
read here); the court itself decided only an art. 26.13 point. -/
def reversedFor1517 (failureToComply harmShown : Bool) : Bool := failureToComply && harmShown

/-- "The Sixth Amendment right to trial counsel is triggered by judicial
arraignment or Article 15.17 magistration" (*Pecina v. State* (Tex. Crim. App.
2012)),
for the offense he is told he is accused of. -/
def sixthAmendmentAttaches (m : Magistration) : Bool :=
  m.takenBeforeMagistrate && m.warnings.contains .accusationAndAffidavit

/-- May police start an interrogation after magistration, and use a statement
given after a Miranda waiver? Asking the magistrate for a lawyer does not invoke
the Fifth Amendment right (*Pecina* (2012)). Two Sixth Amendment bars on
police-initiated questioning on the same offense ended with *Montejo v.
Louisiana* (26 May 2009): after a request for counsel (*Michigan v. Jackson*),
and once the accused is represented, except through counsel (*Holloway v.
State*, 780 S.W.2d 787; *Upton v. State* (Tex. Crim. App. 1993)).

`decided` is the day of the decision applying the law, not the day of
questioning: *Pecina* (2012) applied *Montejo* to questioning from years before
it, and *Upton* (1993) applied *Holloway* (1989) to questioning of 1985. For a
decision older than *Jackson* or *Holloway* the bars are applied as they stand;
the law of that day is not checked. *Upton* also calls a represented accused's
"unilateral waiver" invalid; contact the suspect began is not treated as barred
here. -/
def policeMayApproach (decided : Day) (askedMagistrateForLawyer sameOffense
    suspectInitiated invokedAfterMiranda : Bool) (representedByCounsel : Bool := false) : Bool :=
  !invokedAfterMiranda &&
    !(decide (decided < date 2009 5 26) && sameOffense && !suspectInitiated &&
      (askedMagistrateForLawyer || representedByCounsel))

/-! ## 4. Article 35.16: challenges for cause -/

inductive Side where
  | state | defense
  deriving DecidableEq, Repr

/-- The grounds, by subsection and number. -/
inductive Ground where
  | a1 | a2 | a3 | a4 | a5 | a6 | a7 | a8 | a9 | a10 | a11
  | b1 | b2 | b3
  | c1 | c2
  deriving DecidableEq, Repr

/-- (a) "either the state or the defense"; (b) the State; (c) the defense. -/
def Ground.openTo : Ground → Side → Bool
  | .b1, s | .b2, s | .b3, s => s == .state
  | .c1, s | .c2, s => s == .defense
  | _, _ => true

/-- "No juror shall be impaneled when it appears that the juror is subject to the
second, third or fourth grounds ..., although both parties may consent." -/
def Ground.absolute : Ground → Bool
  | .a2 | .a3 | .a4 => true
  | _ => false

/-- The kind of offense in a juror's past or present. -/
inductive MatterOffense where
  | misdemeanorTheft | felony | otherMisdemeanor
  deriving DecidableEq, Repr

/-- Where it stands on the day of service. -/
inductive MatterStatus where
  | convicted
  /-- Indictment, information or complaint pending, valid or not (*Thomas v.
  State*, 796 S.W.2d 196). -/
  | charged
  /-- On deferred adjudication: still pending (*Thomas*). -/
  | deferredRunning
  /-- Deferred adjudication completed and the case dismissed (*Payton v. State*,
  572 S.W.2d 677; *Walker v. State*, 645 S.W.2d 294). -/
  | deferredCompleted
  /-- Charged, then dismissed or acquitted. -/
  | ended
  deriving DecidableEq, Repr

structure Matter where
  offense : MatterOffense
  status : MatterStatus
  deriving DecidableEq, Repr

/-- What a venire member says on voir dire that he or she would do. -/
inductive Stance where
  /-- Would never vote for, or answer so as to impose, a death sentence. -/
  | neverDeath
  /-- Would always impose death on a finding of guilt; would not consider life. -/
  | alwaysDeath
  /-- Has qualms about the death penalty but could follow the instructions. -/
  | qualmsButWouldFollow
  /-- Could not consider the minimum punishment the law provides. -/
  | wouldNotConsiderMinimum
  /-- Could not consider the maximum punishment the law provides. -/
  | wouldNotConsiderMaximum
  /-- Would never convict on a kind of evidence the law allows, such as
  circumstantial evidence alone (*Barnard v. State*, 730 S.W.2d 703). Refusing
  to convict on one witness out of one's own view of reasonable doubt is
  `ownThresholdOfReasonableDoubt`. -/
  | neverConvictOnKindOfEvidence
  /-- Would want more evidence than the legal minimum before finding future
  dangerousness (*Garrett v. State*, 851 S.W.2d 853: not a ground). -/
  | wantsMoreProofOfDangerousness
  /-- Would not treat a particular kind of evidence as mitigating (*Standefer v.
  State*, 59 S.W.3d 177: not a ground). -/
  | evidenceNotMitigating
  /-- Would lean a little toward a class of witnesses, such as police (*Jones v.
  State*, 982 S.W.2d 386: not a ground). -/
  | slightlyFavorsWitnessClass
  /-- Holds an extreme or absolute position on a class of witnesses' credibility
  and is not persuadable (*Feldman v. State*, 71 S.W.3d 738). -/
  | fixedOnWitnessCredibility
  /-- Would count the defendant's not testifying against him. -/
  | holdsSilenceAgainstDefendant
  /-- Would not hold the State to proof beyond a reasonable doubt (*Fuller v.
  State*, 363 S.W.3d 583: such a juror "would thus be challengeable"). -/
  | wouldNotRequireReasonableDoubt
  /-- Would not convict, or answer a punishment question against the defendant,
  though convinced beyond a reasonable doubt: wants all doubt removed, "one
  hundred per cent" (the juror's words in *Drew v. State* (Tex. Crim. App.
  1987), which follows *Sawyers v. State*, 724 S.W.2d 24; see also *Hughes v.
  State*, 562 S.W.2d 857; *Cook v. State* (1993)). -/
  | requiresMoreThanReasonableDoubt
  /-- Would need more than the legally sufficient minimum, such as a second
  witness, before being convinced beyond a reasonable doubt, "predicated on his
  reasonable understanding" of that standard (*Castillo v. State*, 913 S.W.2d
  529: not a ground, overruling *Caldwell v. State*, 818 S.W.2d 790, which held
  otherwise until 29 November 1995; applied to a 1992 ruling). -/
  | ownThresholdOfReasonableDoubt
  /-- Would require proof of what is no element, such as motive or premeditation
  (*Esquivel v. State*, 595 S.W.2d 516). -/
  | requiresProofOfNonElement
  /-- Would weigh parole in answering the punishment questions though instructed
  not to (*Felder v. State*, 758 S.W.2d 760). -/
  | weighsParoleAgainstInstructions
  /-- Would answer a punishment special issue yes from the finding of guilt
  alone, taking "intentionally" to settle "deliberately" (*Felder*). -/
  | answersSpecialIssueFromGuiltAlone
  deriving DecidableEq, Repr

/-- "bias or prejudice against any phase of the law upon which the State is
entitled to rely". (b)(3) -/
def Stance.againstStateLaw : Stance → Bool
  | .neverDeath | .wouldNotConsiderMinimum | .wouldNotConsiderMaximum
  | .neverConvictOnKindOfEvidence | .fixedOnWitnessCredibility
  | .requiresMoreThanReasonableDoubt | .requiresProofOfNonElement => true
  | _ => false

/-- "bias or prejudice against any of the law applicable to the case upon which
the defense is entitled to rely". (c)(2); both sides may insist on the full
range of punishment (*Smith v. State*, 573 S.W.2d 763). -/
def Stance.againstDefenseLaw : Stance → Bool
  | .alwaysDeath | .wouldNotConsiderMinimum | .wouldNotConsiderMaximum
  | .fixedOnWitnessCredibility | .holdsSilenceAgainstDefendant | .wouldNotRequireReasonableDoubt
  | .weighsParoleAgainstInstructions | .answersSpecialIssueFromGuiltAlone => true
  | _ => false

/-- Where a conclusion about guilt came from. -/
inductive Source where
  /-- "newspaper accounts, communications, statements or reports or mere rumor or hearsay". -/
  | hearsayOrReports
  | other
  deriving DecidableEq, Repr

/-- An opinion on guilt the juror already holds. (a)(10) -/
structure Conclusion where
  source : Source := .hearsayOrReports
  /-- Asked first: will it influence the verdict? -/
  saysWillInfluence : Bool
  /-- Says he or she can nevertheless render an impartial verdict. -/
  saysCanBeImpartial : Bool := false
  /-- The court is satisfied the juror is impartial. -/
  courtSatisfied : Bool := false
  deriving DecidableEq, Repr

/-- The trial the juror is called for. -/
structure Trial where
  capital : Bool := false
  stateSeeksDeath : Bool := false
  deriving DecidableEq, Repr

structure Juror where
  qualifiedVoter : Bool := true
  matters : List Matter := []
  insane : Bool := false
  /-- A defect in feeling or hearing, or a bodily or mental defect or disease,
  that keeps the juror from doing the work of a juror. (a)(5) -/
  unfittingDefect : Bool := false
  /-- Best corrected eye: 20 over this number. -/
  acuityDenominator : Nat := 20
  /-- Widest diameter of the visual field, in degrees. -/
  visualFieldDegrees : Nat := 180
  courtSatisfiedSightSuffices : Bool := false
  witnessInCase : Bool := false
  satOnThisGrandJury : Bool := false
  satOnFormerTrialJury : Bool := false
  /-- Admits a bias for or against the defendant. -/
  biasTowardDefendant : Bool := false
  conclusion : Option Conclusion := none
  canReadAndWrite : Bool := true
  /-- Degree of consanguinity or affinity, if related. -/
  kinToDefendant : Option Nat := none
  kinToInjuredOrProsecutor : Option Nat := none
  stances : List Stance := []
  /-- Gives inconsistent or equivocal answers about following the law. -/
  vacillates : Bool := false
  /-- Though some answers point the other way, the voir dire as a whole leaves no
  real doubt, as the reviewing court reads it: a single assent among repeated
  statements of bias (*Burke v. State* (Tex. Crim. App. 2012), unpublished:
  deference "is not absolute"), or a willingness to answer the punishment
  questions on the evidence that does not withdraw a refusal to consider the
  full range (*Smith v. State*, 573 S.W.2d 763; *Cuevas v. State*, 575 S.W.2d
  543). -/
  clearOnWholeRecord : Bool := false
  /-- Some other personal matter leaves the juror unable to attend to the case,
  such as money worries or wedding plans. -/
  preoccupied : Bool := false
  deriving DecidableEq, Repr

/-- (a) "legally blind": not more than 20/200 in the better eye with correction,
or a field no greater than 20 degrees. -/
def legallyBlind (j : Juror) : Bool := 200 ≤ j.acuityDenominator || j.visualFieldDegrees ≤ 20

/-- (a)(10): is the juror with a conclusion to be discharged? -/
def a10Discharged (c : Conclusion) : Bool :=
  c.saysWillInfluence || !c.courtSatisfied || (c.source == .hearsayOrReports && !c.saysCanBeImpartial)

def theftOrFelony (m : Matter) : Bool := m.offense != .otherMisdemeanor

/-- (b)(1), what the words reach: "conscientious scruples in regard to the
infliction of the punishment of death", of any strength. `groundApplies` uses
only `neverDeath`; see `witherspoon`. -/
def b1WordsReach (t : Trial) (j : Juror) : Bool :=
  t.capital && t.stateSeeksDeath &&
    (j.stances.contains .neverDeath || j.stances.contains .qualmsButWouldFollow)

/-- *Witherspoon* on (b)(1): as applied only. A juror who would never vote for
death may still be challenged. -/
def witherspoon : Invalidation :=
  { target := (.CR, "35.16")
    provision := "(b)(1)"
    citation := "Witherspoon v. Illinois, 391 U.S. 510 (1968)"
    court := .scotus
    decided := date 1968 6 3
    facial := false
    words := "a sentence of death cannot be carried out if the jury that imposed or recommended it was chosen by excluding veniremen for cause simply because they voiced general objections to the death penalty or expressed conscientious or religious scruples against its infliction"
    holding := "Scruples or general objections alone cannot be used to excuse a venire member from a jury that is to assess death, though the words of (b)(1) reach them." }

/-- Do the juror's facts meet the ground? -/
def groundApplies (t : Trial) (j : Juror) : Ground → Bool
  | .a1 => !j.qualifiedVoter
  | .a2 => j.matters.any fun m => theftOrFelony m && m.status == .convicted
  | .a3 => j.matters.any fun m => theftOrFelony m && (m.status == .charged || m.status == .deferredRunning)
  | .a4 => j.insane
  | .a5 => j.unfittingDefect || (legallyBlind j && !j.courtSatisfiedSightSuffices)
  | .a6 => j.witnessInCase
  | .a7 => j.satOnThisGrandJury
  | .a8 => j.satOnFormerTrialJury
  | .a9 => j.biasTowardDefendant || j.stances.contains .fixedOnWitnessCredibility
  | .a10 => j.conclusion.any a10Discharged
  | .a11 => !j.canReadAndWrite
  | .b1 => t.capital && t.stateSeeksDeath && j.stances.contains .neverDeath
  | .b2 => j.kinToDefendant.any (· ≤ 3)
  | .b3 => j.stances.any fun s => s.againstStateLaw && (s != .neverDeath || (t.capital && t.stateSeeksDeath))
  | .c1 => j.kinToInjuredOrProsecutor.any (· ≤ 3)
  | .c2 => j.stances.any Stance.againstDefenseLaw

/-- Every ground. -/
def allGrounds : List Ground :=
  [.a1, .a2, .a3, .a4, .a5, .a6, .a7, .a8, .a9, .a10, .a11, .b1, .b2, .b3, .c1, .c2]

/-- May this side challenge the juror for cause? Art. 35.16 is "a complete list of
challenges for cause" (*Butler v. State*, 830 S.W.2d 125). -/
def challengeable (t : Trial) (j : Juror) (s : Side) : Bool :=
  allGrounds.any fun g => g.openTo s && groundApplies t j g

/-- May the juror not sit even if both sides consent? Also the only case in which
the court should excuse a juror nobody challenged (*Esquivel v. State*, 595
S.W.2d 516). -/
def absolutelyDisqualified (t : Trial) (j : Juror) : Bool :=
  allGrounds.any fun g => g.absolute && groundApplies t j g

/-- Before *Butler* (6 May 1992) a challenge could rest on unfitness the article
does not list (*Nichols v. State*, 754 S.W.2d 185). `decided`: the day of the
ruling under review. -/
def otherUnfitnessIsCause (decided : Day) (j : Juror) : Bool :=
  j.preoccupied && decide (decided < date 1992 5 6)

/-- `challengeable` for a ruling on or after 26 August 1991; `none` before. The
later amendments are a conforming change in a 1995 codification act (ch. 76,
§ 5.95(27)) and S.B. 451 (2005), which turned "theft or any felony" into
"misdemeanor theft or a felony" and otherwise reworded without changing reach. -/
def challengeableOn (ruled : Day) (t : Trial) (j : Juror) (s : Side) : Option Bool :=
  if date 1991 8 26 ≤ ruled then some (challengeable t j s || otherUnfitnessIsCause ruled j) else none

/-- The answers leave the matter in doubt. Whether the reviewing court then
defers on a challenge is `deferenceOwed`. -/
def defersToTrialCourt (j : Juror) : Bool := j.vacillates && !j.clearOnWholeRecord

/-- The grounds that turn on what the juror says about being impartial or
following the law: bias about the defendant (a9), a conclusion on guilt (a10),
scruples (b1) and bias against the law (b3, c2). -/
def Ground.turnsOnAnswers : Ground → Bool
  | .a9 | .a10 | .b1 | .b3 | .c2 => true
  | _ => false

/-- (a)(10): "If the juror answers in the affirmative, the juror shall be
discharged without further interrogation by either party or the court." -/
def affirmsInfluence (j : Juror) : Bool := j.conclusion.any (·.saysWillInfluence)

/-- Is deference owed on this side's challenge? When the juror "vacillates or
equivocates on his ability to follow the law", the appellate court defers
(*Granados v. State*, 85 S.W.3d 217), but not where the record as a whole is
clear (`clearOnWholeRecord`). A choice: nor where the juror meets a ground open
to that side that does not turn on those answers, such as kinship, service on
the grand jury or a felony conviction (`CaseLaw.deferenceReach`). So deference
never saves seating an absolutely disqualified juror. Nor is any owed where (a)(10)
requires discharge on the juror's own affirmative answer (`affirmsInfluence`). -/
def deferenceOwed (t : Trial) (j : Juror) (s : Side) : Bool :=
  defersToTrialCourt j && !affirmsInfluence j &&
    !(allGrounds.any fun g => g.openTo s && !g.turnsOnAnswers && groundApplies t j g)

/-- Is the trial court's ruling on a challenge upheld? It is where deference is
owed; otherwise the ruling must match the ground. -/
def rulingUpheld (t : Trial) (j : Juror) (s : Side) (granted : Bool) : Bool :=
  if deferenceOwed t j s then true else granted == challengeable t j s

/-- What the complaining side did after its challenge was denied. -/
structure Preservation where
  clearSpecificChallenge : Bool := true
  usedAllPeremptories : Bool
  askedForMore : Bool
  refusedMore : Bool
  /-- An identified objectionable juror sat. -/
  objectionableJurorSat : Bool
  /-- Peremptory strikes the court granted beyond the statutory number. -/
  extraStrikesGranted : Nat := 0
  /-- Challenges for cause shown, or assumed, to have been wrongly denied,
  counting the one asked about. -/
  erroneousDenials : Nat := 1
  /-- The day of the appellate decision, when it matters; `none` applies the
  later rules. -/
  decided : Option Day := none
  deriving DecidableEq, Repr

/-- *Smith v. State*, 573 S.W.2d 763 (rehearing denied 15 November 1978),
reversed on strikes used up, one of them granted extra, and the challenged juror
sitting, with no further strike asked for and refused. Up to that day neither the
request nor the count of extra strikes is asked. When between then and
*Demouchette v. State*, 731 S.W.2d 75 (1986), each became necessary is not
established here; the later rule is applied. -/
def smithEraPreservation (p : Preservation) : Bool :=
  p.decided.any fun d => decide (d ≤ date 1978 11 15)

/-- The steps that preserve error from a denied challenge (*Colella v. State*, 915
S.W.2d 834; *Sanchez v. State*, 165 S.W.3d 707). -/
def preserved (p : Preservation) : Bool :=
  p.clearSpecificChallenge && p.usedAllPeremptories &&
    (smithEraPreservation p || (p.askedForMore && p.refusedMore)) && p.objectionableJurorSat

/-- Harm: with n extra strikes granted, at least n + 1 wrong denials must be
shown (*Green v. State* and *Renteria v. State* (Tex. Crim. App. 2012, 2011);
*McCall v. State* (2023), unpublished). A case-law rule, not words of art.
35.16. -/
def harmShown (p : Preservation) : Bool :=
  smithEraPreservation p || decide (p.extraStrikesGranted < p.erroneousDenials)

/-- Does denying the challenge reverse the case? The juror was challengeable, no
deference is owed, and the error was preserved and harmful. -/
def denialReverses (t : Trial) (j : Juror) (p : Preservation) (s : Side) : Bool :=
  challengeable t j s && !deferenceOwed t j s && preserved p && harmShown p

/-! ## Dated rules -/

/-- Art. 44.01's amendments are dated in § 1 ((a)(6) alone is not). Art. 14.01 is
unchanged since 1967. Art. 15.17: the county, warnings and 48-hour rules are
dated in § 3, and the other amendments concern duties not modelled. Art. 35.16:
`challengeableOn` answers only for days whose words reach the same. -/
def versioned : List (Code × String) := cites

/-! ## Examples and theorems -/

/-- A suppression order signed Monday 3 June 2013, notice and certification 20
days later (a Sunday, so Monday 24 June is still in time). -/
example :
    mayAppeal (date 2013 6 3) { kind := .grantsSuppression }
      { filed := date 2013 6 24, certified := some (date 2013 6 24) } = true := by decide

/-- The same without the certification. -/
example : mayAppeal (date 2013 6 3) { kind := .grantsSuppression } { filed := date 2013 6 10 } = false := by
  decide

/-- Twenty days was too late before September 2007. -/
example : mayAppeal (date 2006 3 1) { kind := .dismissesCharge } { filed := date 2006 3 21 } = false ∧
    mayAppeal (date 2009 3 2) { kind := .dismissesCharge } { filed := date 2009 3 20 } = true := by decide

/-- An assistant district attorney on general authority (*State v. Muller*). -/
example : mayAppeal (date 1990 1 8) { kind := .dismissesCharge }
    { filed := date 1990 1 10, signer := .assistantOnOwn } = false := by decide

/-- Day 20 after 5 December 2024 is Christmas, so the 26th is in time. -/
example : mayAppeal (date 2024 12 5) { kind := .dismissesCharge } { filed := date 2024 12 26 }
      (· == date 2024 12 25) = true ∧
    lastDayToAppeal (date 2024 12 5) (· == date 2024 12 25) = date 2024 12 26 ∧
    mayAppeal (date 2024 12 5) { kind := .dismissesCharge } { filed := date 2024 12 26 } = false := by
  decide

/-- *Boyd*: a mistrial granted after the jury found the defendant guilty, setting
the verdict aside for a retrial, may be appealed. One declared before any verdict
may not (*Rodriguez*). The days are made up. -/
example :
    mayAppeal (date 2005 6 6) { kind := .declaresMistrial, jurySworn := true, setsAsideGuilt := true }
      { filed := date 2005 6 13 } = true ∧
    mayAppeal (date 2005 6 6) { kind := .declaresMistrial, jurySworn := true }
      { filed := date 2005 6 13 } = false := by decide

/-- *Cuarenta*: deferred disposition is not a sentence. -/
example : mayAppealSentence (date 2023 1 9) { filed := date 2023 1 11 } .deferredOrder = false := by decide

/-- Before 3 November 1987 the State could appeal no order. -/
theorem no_state_appeal_before_1987 (d : Day) (o : Order) (n : Notice) (hol : Holidays)
    (h : ¬ stateAppealsFrom ≤ d) : mayAppeal d o n hol = false := by
  simp [mayAppeal, appealableOrder, h]

/-- What is in substance an acquittal is never appealable, whatever it is called. -/
theorem acquittal_not_appealable (d : Day) (o : Order) (n : Notice) (hol : Holidays)
    (h : o.findsEvidenceInsufficient = true) : mayAppeal d o n hol = false := by
  simp [mayAppeal, appealableOrder, h]

/-- A citizen may arrest for drunken driving that endangers others (*Miles*). -/
example : authorized1401
    { peaceOfficer := false, offense := .classB, perceived := .theOffense, endangersOthers := true } = true := by
  decide

/-- But not for a quiet misdemeanor, which an officer may. -/
example : authorized1401 { peaceOfficer := false, offense := .classB, perceived := .theOffense } = false ∧
    authorized1401 { peaceOfficer := true, offense := .classB, perceived := .theOffense } = true := by
  decide

/-- Whatever a private person may arrest for, an officer may too. -/
theorem officer_may_if_citizen_may (a : Arrest) (h : s1401a a = true) :
    s1401b { a with peaceOfficer := true } = true := by
  simp only [s1401a, Bool.and_eq_true] at h
  simpa [s1401b, inPresenceOrView] using h.1

/-- *Darden*: the warnings of the older text, given in full. -/
example : breached (date 1977 2 15) { warnings := coreWarnings } = false := by decide

/-- H.B. 2120 § 51: arrested in March 2006 for an offense of August 2005, so the
former law applies and a county that does not border is not allowed. -/
example : countyAllowed (date 2006 3 1)
      { county := .otherTexasCounty, offenseCommitted := some (date 2005 8 1) } = some false ∧
    breached (date 2006 3 1)
      { county := .otherTexasCounty, offenseCommitted := some (date 2005 8 1),
        warnings := coreWarnings ++ [.howToRequestCounsel] } = true ∧
    countyAllowed (date 2006 3 1) { county := .otherTexasCounty } = some true := by decide

/-- In June 2005 the 48 hours and the procedures for requesting counsel were
already law. -/
example : breached (date 2005 6 1)
      { hours := 96, warnings := coreWarnings ++ [.howToRequestCounsel] } = true ∧
    missingWarnings (date 2005 6 1) { warnings := coreWarnings } = [.howToRequestCounsel] := by decide

/-- 48 hours and 45 minutes is later than 48 hours; 48 hours exactly is not. -/
example : s1517a_over48Hours { hours := 48, minutes := 45 } = true ∧
    s1517a_over48Hours { hours := 48 } = false := by decide

/-- A breach alone suppresses nothing. -/
theorem breach_without_causation_suppresses_nothing (b : Bool) : confessionSuppressed b false = false := by
  cases b <;> rfl

/-- A juror on deferred adjudication for theft cannot sit even by consent
(*Thomas v. State*). -/
example : absolutelyDisqualified {} { matters := [⟨.felony, .deferredRunning⟩] } = true := by decide

/-- *Garrett*: wanting more than the legal minimum is no ground. -/
example : challengeable { capital := true, stateSeeksDeath := true }
    { stances := [.wantsMoreProofOfDangerousness] } .state = false := by decide

/-- The 1965 warnings, given in full, breach nothing in January 1967. -/
example : breached (date 1967 1 19) { warnings := warnings1965 } = false ∧
    breached (date 1967 8 28) { warnings := warnings1965 } = true := by decide

/-- Represented, and police start the talk: barred when decided in 1993, not
after *Montejo*. -/
example : policeMayApproach (date 1993 4 7) false true false false true = false ∧
    policeMayApproach (date 2012 1 25) true true false false true = true := by decide

/-- *Castillo*'s line: his own threshold is no ground, more than reasonable
doubt is. -/
example : challengeable {} { stances := [.ownThresholdOfReasonableDoubt] } .state = false ∧
    challengeable {} { stances := [.requiresMoreThanReasonableDoubt] } .state = true := by decide

/-- Scruples alone meet the words of (b)(1) but not the ground as applied. -/
example : b1WordsReach { capital := true, stateSeeksDeath := true } { stances := [.qualmsButWouldFollow] } = true ∧
    challengeable { capital := true, stateSeeksDeath := true } { stances := [.qualmsButWouldFollow] } .state
      = false := by decide

/-- With two extra strikes, two wrong denials are harmless and three are not. -/
example :
    harmShown
      { usedAllPeremptories := true, askedForMore := true, refusedMore := true,
        objectionableJurorSat := true, extraStrikesGranted := 2, erroneousDenials := 2 } = false := by
  decide

example :
    harmShown
      { usedAllPeremptories := true, askedForMore := true, refusedMore := true,
        objectionableJurorSat := true, extraStrikesGranted := 2, erroneousDenials := 3 } = true := by
  decide

/-- Only the State may challenge for scruples against death, and only when it
seeks death. -/
example : challengeable { capital := true, stateSeeksDeath := true } { stances := [.neverDeath] } .state = true ∧
    challengeable { capital := true, stateSeeksDeath := true } { stances := [.neverDeath] } .defense = false ∧
    challengeable { capital := true } { stances := [.neverDeath] } .state = false := by decide

/-- Every ground that cannot be waived is open to both sides. -/
theorem absolute_open_to_both (g : Ground) (s : Side) (h : g.absolute = true) : g.openTo s = true := by
  cases g <;> simp [Ground.absolute] at h <;> rfl

/-- For an absolutely disqualified juror the ruling is never saved by deference. -/
theorem no_deference_if_absolutely_disqualified (t : Trial) (j : Juror) (s : Side)
    (h : absolutelyDisqualified t j = true) : deferenceOwed t j s = false := by
  obtain ⟨g, hg, hga⟩ := List.any_eq_true.mp h
  rw [Bool.and_eq_true] at hga
  have ho := absolute_open_to_both g s hga.1
  have ht : g.turnsOnAnswers = false := by
    have ha := hga.1
    cases g <;> simp [Ground.absolute] at ha <;> rfl
  have hany : (allGrounds.any fun g => g.openTo s && !g.turnsOnAnswers && groundApplies t j g) = true :=
    List.any_eq_true.mpr ⟨g, hg, by simp [ho, ht, hga.2]⟩
  simp [deferenceOwed, hany]

/-- A juror related to the defendant: equivocation about the law does not save
the denial of the State's challenge. -/
example : rulingUpheld {} { kinToDefendant := some 1, vacillates := true } .state false = false ∧
    denialReverses {} { kinToDefendant := some 1, vacillates := true }
      { usedAllPeremptories := true, askedForMore := true, refusedMore := true,
        objectionableJurorSat := true } .state = true := by decide

/-- Nor the denial of a challenge to a convicted felon. -/
example : denialReverses {} { matters := [⟨.felony, .convicted⟩], vacillates := true }
    { usedAllPeremptories := true, askedForMore := true, refusedMore := true,
      objectionableJurorSat := true } .defense = true := by decide

/-- (a)(10): a juror who says the conclusion will influence the verdict is
discharged; equivocation elsewhere does not save the denial. -/
example : rulingUpheld {} { conclusion := some { saysWillInfluence := true }, vacillates := true }
    .defense false = false := by decide

/-! ## Questions for case law -/

/-- *Miles* (2007) said treating all drunkenness and drunken driving as offenses
against the public peace "may be too broad", and did not decide it. -/
def quietIntoxication : OpenQuestion where
  sections := [(.CR, "14.01")]
  question := "Is public intoxication or driving while intoxicated that threatens no one an offense against the public peace?"
  assumed := "No: there must be violence, a threat or danger."

def mistrialAsNewTrial : OpenQuestion where
  sections := [(.CR, "44.01")]
  question := "May the State appeal an order declaring a mistrial as one granting a new trial?"
  assumed := "Only a mistrial granted after a verdict or finding of guilty that returns the case to its \
    pretrial posture; first written as no mistrial being on the list."

/-- Art. 35.16(a) opens "alleging some fact which renders the juror incapable
or unfit" and then lists reasons "for any one of" which a challenge may be made.
*Butler v. State*, 830 S.W.2d 125, held the list complete; *Granados*, note 37,
citing *Mason v. State*, 905 S.W.2d 570, 577 (not read here), says the State may
still assert unlisted facts showing unfitness, and applied it to no one. -/
def unlistedUnfitness : OpenQuestion where
  sections := [(.CR, "35.16")]
  question := "After Butler, may a challenge for cause rest on unfitness art. 35.16 does not list?"
  assumed := "No: the list is complete (Butler), so otherUnfitnessIsCause stops at 6 May 1992."

def weekendExtends : OpenQuestion where
  sections := [(.CR, "44.01")]
  question := "When the last day of art. 44.01(d) is a Saturday, Sunday or legal holiday, may the State file on the next day that is none of those?"
  assumed := "Yes, by Tex. R. App. P. 4.1(a)."

def deferenceReach : OpenQuestion where
  sections := [(.CR, "35.16")]
  question := "Which grounds for challenge does the deference owed for a vacillating juror's answers reach?"
  assumed := "Those that turn on the answers: a9, a10 (but not once the juror answers that the conclusion will influence the verdict), b1, b3 and c2. Not one the answers have no bearing on, such as qualification, conviction or charge, insanity, defect, witness or earlier jury service, literacy or kinship."

namespace CaseLaw

theorem quietIntoxication_settled : Settled quietIntoxication := sorry

def mistrialAsNewTrial_ruling : Ruling mistrialAsNewTrial where
  citation := "State v. Boyd, 202 S.W.3d 393 (Tex. App.—Dallas 2006)"
  opinion := 1673077
  court := .appeals
  words := "the trial court’s order granting Boyd’s motion for a mistrial is functionally \
    indistinguishable from an order granting a new trial, and this Court has jurisdiction over \
    the State’s appeal"
  holding := "Yes where the mistrial is granted after a verdict or finding of guilty, sets it aside and \
    returns the case to its pretrial posture: it is then functionally an order granting a new \
    trial under art. 44.01(a)(3). A mistrial declared before any verdict or finding is not one \
    (see Rodriguez v. State, 852 S.W.2d 516, distinguishing State v. Garza, 774 S.W.2d 724)."
  changed := true
  currency := "Art. 44.01 has been amended since (through 2025), but subsection (a)(3), 'grants a new \
    trial', is unchanged. Subsequent appellate history was not checked."

/-- *Boyd* (`mistrialAsNewTrial_ruling`) concerned a mistrial that set aside the
verdict of guilty. It did not reach one that sets aside only the punishment. -/
def punishmentMistrial : OpenQuestion where
  sections := [(.CR, "44.01")]
  question := "May the State appeal a mistrial that sets aside only an assessment of punishment, as one granting a new trial on punishment?"
  assumed := "No: mistrialIsNewTrial asks that the verdict or finding of guilt be set aside."

theorem punishmentMistrial_settled : Settled punishmentMistrial := sorry

def weekendExtends_ruling : Ruling weekendExtends where
  citation := "State v. White, 248 S.W.3d 310, 312-13 (Tex. App.—Austin 2007, no pet.)"
  opinion := 1382619
  court := .appeals
  words := "The plain language of article 44.01(d) does not preclude the application of rule 4.1 in \
    calculating whether the State’s notice of appeal was filed timely ... Applying rule 4.1(b), \
    the State’s notice of appeal was timely filed on January 18, 2007."
  holding := "Yes. Tex. R. App. P. 4.1 applies to the time art. 44.01(d) allows, so a notice filed on the \
    next day that is not a Saturday, Sunday or legal holiday is timely. The court also held that \
    this does not move the day by which the elected prosecutor must personally make the decision \
    to appeal."
  changed := false
  currency := "H.B. 1801 (2007) lengthened the period in art. 44.01(d) from 15 to 20 days and left the form \
    of the limit (\"may not make an appeal ... later than\") as it was; the 2017 and 2025 \
    amendments changed other parts of the article."
theorem unlistedUnfitness_settled : Settled unlistedUnfitness := sorry
theorem deferenceReach_settled : Settled deferenceReach := sorry

end CaseLaw

end TxLaw.Rules.CR.AppealsArrestAndStrikes
