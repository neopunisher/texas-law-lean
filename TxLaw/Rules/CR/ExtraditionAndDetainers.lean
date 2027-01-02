import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 51.13 and 51.14: extradition and detainers

The Uniform Criminal Extradition Act (art. 51.13) and the Interstate Agreement
on Detainers (art. 51.14), written from the official text as downloaded (current
through the 89th Legislature, 2025). Art. 51.14 was added in 1975 (eff. June 19,
1975) and its text shows no later amendment.

**Modelled, art. 51.13:** Secs. 1–8, 10–26: the duty to deliver, the form of a
demand, investigation, persons held elsewhere or who left involuntarily, acts
done outside the demanding state, the Governor's warrant and its one year, the
hearing before delivery, the penalty for skipping it, confinement en route,
arrest with and without a warrant before a requisition, commitment, bail,
extension and forfeiture, prosecutions pending here, inquiry into guilt, Texas
requisitions, expenses, immunity from civil process, waiver, and prosecution of
a person brought back. Sec. 10(a)'s justice of the peace (and Sec. 25a's) counts
only from June 14, 2013 (H.B. 1125, 83R, which has no other transition clause).

**Modelled, art. 51.14:** Art. II(a); Art. III(a)–(f); Art. IV(a)–(e); Art.
V(a)–(d), (f)–(h); Art. VI; Art. VIII; Art. IX(b), (d).

**Not modelled:** Sec. 9 (the arresting person's authority is that of a peace
officer executing criminal process, with penalties set elsewhere); of Sec. 22,
everything but the county the person is taken to; Sec. 12's
allocation of jail expense to the officer; Sec. 23, subd. 3's filing of the
copies in the Governor's office; Sec. 27 and Art. IX(a) (canons of
construction); the policy recitals of Art. I; Art. II(b), which only names the
sending state; Art. V(e) ("earliest practicable time"), a duty with no stated
measure; Art. VII and Art. IX(c), (e), (f) (duties of officials to make rules,
cooperate, designate and transmit); older versions of Sec. 22 (amended 1993),
Sec. 23 (1997) and of Secs. 10 and 25a before June 14, 2013 beyond the justice
of the peace; art. 51.05's and art. 51.07's ninety days except as noted at
Sec. 17; the federal Extradition Clause, 18 U.S.C. § 3182 and federal decisions
construing the Agreement, which is an interstate compact. This is a reading aid,
not legal advice.

**Counting.** The periods of art. 51.14 and the thirty days of Art. IV(a) are
carried past a weekend or legal holiday (Gov't Code § 311.014(b); a choice, see
`CaseLaw.weekendExtendsDetainerPeriods`). The times of confinement and the life
of a Governor's warrant under art. 51.13 are not extended: they limit how long
the State may hold or arrest, and arrests and releases happen any day (a choice,
see `CaseLaw.confinementPeriodsNotCarried` and `CaseLaw.warrantAnniversary`).
-/

namespace TxLaw.Rules.CR.ExtraditionAndDetainers

/-! ## Art. 51.13: Uniform Criminal Extradition Act -/

namespace Extradition

/-! ### Sec. 1: definitions -/

/-- Sec. 1: "Governor" "includes any person performing the functions of Governor
by authority of the laws of this State". -/
def isGovernor (holdsOffice performsByTexasLaw : Bool) : Bool := holdsOffice || performsByTexasLaw

/-- Where a place is. "State", referring to a State other than this State,
"includes any other State organized or unorganized of the United States of
America". -/
inductive Place where
  | thisState | otherState | unorganizedState | foreignCountry
  deriving DecidableEq, Repr

/-- Sec. 1: a "State" other than this State. -/
def isOtherState : Place → Bool
  | .otherState | .unorganizedState => true
  | .thisState | .foreignCountry => false

/-- Sec. 1: "Executive Authority" "includes the Governor, and any person
performing the functions of Governor in a State other than this State". -/
def isExecutiveAuthority (isTexasGovernor : Bool) (performsGovernorFunctionsIn : Option Place) : Bool :=
  isTexasGovernor || performsGovernorFunctionsIn.any isOtherState

#guard isGovernor false true && !isGovernor false false
#guard isExecutiveAuthority false (some .unorganizedState) && !isExecutiveAuthority false (some .foreignCountry)

/-! ### Sec. 2: the duty to deliver -/

/-- "treason, felony, or other crime" -/
inductive Crime where
  | treason | felony | otherCrime
  deriving DecidableEq, Repr

/-- Sec. 2: the Governor's duty to have arrested and delivered up "any person
charged in that State with treason, felony, or other crime, who has fled from
justice and is found in this State". It is "Subject to the provisions of this
Article" and to the Constitution and Acts of Congress, among them Sec. 3 (the
form of demand) and Sec. 19 (a prosecution pending here). -/
def sec2Duty (charged : Option Crime) (fledFromJustice foundInTexas : Bool) : Bool :=
  charged.isSome && fledFromJustice && foundInTexas

#guard sec2Duty (some .otherCrime) true true && !sec2Duty (some .felony) false true
#guard !sec2Duty none true true && !sec2Duty (some .treason) true false

/-! ### Sec. 3: the form of a demand -/

/-- "has escaped from confinement or has broken the terms of his bail,
probation or parole" -/
inductive Breach where
  | escapedConfinement | brokeBail | brokeProbation | brokeParole
  deriving DecidableEq, Repr

/-- What the demand is "accompanied by". -/
inductive Paper where
  /-- "a copy of an indictment found" -/
  | indictment
  /-- "by information supported by affidavit" -/
  | information (supportedByAffidavit : Bool)
  /-- "a copy of an affidavit before a magistrate there" -/
  | magistrateAffidavit
  /-- "a copy of a judgment of conviction or of a sentence imposed in execution
  thereof, together with a statement by the Executive Authority of the demanding
  State that the person claimed has escaped from confinement or has broken the
  terms of his bail, probation or parole". `none`: no such statement. -/
  | judgmentOrSentence (statement : Option Breach)
  deriving DecidableEq, Repr

/-- Where the act was done that resulted in the crime. Sec. 6 -/
inductive ActPlace where
  | demandingState | thisState | thirdState | elsewhere
  deriving DecidableEq, Repr

/-- Sec. 6: a case of "committing an act in this State, or in a third State,
intentionally resulting in a crime in the State whose Executive Authority is
making the demand". -/
def arisesUnderSec6 (act : ActPlace) (intentionallyResulting : Bool) : Bool :=
  (act == .thisState || act == .thirdState) && intentionallyResulting

structure Demand where
  /-- "unless in writing" -/
  inWriting : Bool := true
  /-- Where the act was done, and whether it was done "intentionally resulting
  in a crime in the State" demanding. Sec. 6 -/
  actPlace : ActPlace := .demandingState
  intentionallyResulting : Bool := true
  /-- The demand alleges "that the accused was present in the demanding State at
  the time of the commission of the alleged crime" -/
  allegesPresent : Bool := true
  /-- "and that thereafter he fled from the State" -/
  allegesFledAfter : Bool := true
  /-- What it is accompanied by; `none` if nothing of the kinds named. -/
  paper : Option Paper := some .indictment
  /-- A warrant "issued thereupon". -/
  warrantIssued : Bool := false
  warrantCopyAttached : Bool := false
  /-- The paper "substantially" charges the person "with having committed a
  crime under the law of that State". -/
  substantiallyCharges : Bool := true
  /-- The copies of the indictment, information, affidavit, judgment or sentence
  are "authenticated by the Executive Authority making the demand". -/
  authenticated : Bool := true
  /-- "all such copies of the aforesaid instruments shall be in duplicate" -/
  inDuplicate : Bool := true
  deriving DecidableEq, Repr

def Demand.sec6 (d : Demand) : Bool := arisesUnderSec6 d.actPlace d.intentionallyResulting

/-- "The indictment, information, or affidavit made before the magistrate must
substantially charge the person demanded"; the copy goes "together with a copy
of any warrant which issued thereupon". **A choice:** the warrant clause reaches
all three charging papers, not only the magistrate's affidavit it follows
(`CaseLaw.warrantCopyScope`). -/
def chargingPaperOk (d : Demand) : Bool :=
  d.substantiallyCharges && (!d.warrantIssued || d.warrantCopyAttached)

/-- Sec. 3: the supporting papers. The charge requirement is put on the three
charging papers only; a judgment or sentence instead needs the statement of
escape or breach. -/
def papersSuffice (d : Demand) : Bool :=
  match d.paper with
  | none => false
  | some .indictment => chargingPaperOk d
  | some (.information supported) => supported && chargingPaperOk d
  | some .magistrateAffidavit => chargingPaperOk d
  | some (.judgmentOrSentence statement) => statement.isSome

/-- Sec. 3: "No demand ... shall be recognized by the Governor unless" in
writing, with the allegation of presence and flight "except in cases arising
under Section 6", accompanied by the papers, authenticated, and "in duplicate".
**A choice:** the proviso's duplicate is a condition of recognition; the
delivery of one set to the defendant is a later duty, not a condition
(`CaseLaw.duplicateConditionsRecognition`). -/
def demandRecognized (d : Demand) : Bool :=
  d.inWriting && (d.sec6 || (d.allegesPresent && d.allegesFledAfter)) &&
    papersSuffice d && d.authenticated && d.inDuplicate

/-- The proviso: "one complete set of such instruments to be delivered to the
defendant or to his attorney". -/
def setDelivered (toDefendant toAttorney : Bool) : Bool := toDefendant || toAttorney

#guard demandRecognized {}
#guard !demandRecognized { inWriting := false }
#guard !demandRecognized { allegesFledAfter := false }
#guard demandRecognized { actPlace := .thirdState, allegesPresent := false, allegesFledAfter := false }
#guard !demandRecognized
  { actPlace := .thirdState, intentionallyResulting := false, allegesPresent := false,
    allegesFledAfter := false }
#guard !demandRecognized { paper := some (.information false) }
#guard demandRecognized { paper := some (.judgmentOrSentence (some .brokeParole)), substantiallyCharges := false }
#guard !demandRecognized { paper := some (.judgmentOrSentence none) }
#guard !demandRecognized { warrantIssued := true } && demandRecognized { warrantIssued := true, warrantCopyAttached := true }
#guard !demandRecognized { authenticated := false } && !demandRecognized { inDuplicate := false }
#guard setDelivered false true && !setDelivered false false

/-! ### Sec. 4: investigation -/

inductive Officer where
  | secretaryOfState | attorneyGeneral | prosecutingOfficerInTexas | other
  deriving DecidableEq, Repr

/-- Sec. 4: "When a demand shall be made" the Governor "may call upon the
Secretary of State, Attorney General or any prosecuting officer in this State"
to investigate and report "whether he ought to be surrendered". -/
def mayCallUpon (demandMade : Bool) (o : Officer) : Bool := demandMade && o != .other

#guard mayCallUpon true .attorneyGeneral && !mayCallUpon true .other && !mayCallUpon false .secretaryOfState

/-! ### Sec. 5: persons held elsewhere, or who left involuntarily -/

/-- Sec. 5, first paragraph: Texas may agree for early extradition of "a person
charged in this State with a crime" who "is imprisoned or is held under criminal
proceedings then pending against him in another State". -/
def mayAgreeEarlyReturn (chargedInTexas imprisonedThere proceedingsPendingThere : Bool) : Bool :=
  chargedInTexas && (imprisonedThere || proceedingsPendingThere)

/-- The agreement's condition: "that such person be returned to such other State
at the expense of this State as soon as the prosecution in this State is
terminated". -/
def agreementConditioned (returnPromised atTexasExpense : Bool) : Bool :=
  returnPromised && atTexasExpense

/-- Sec. 5, second paragraph: the Governor "may also surrender" a person here
"charged in the manner provided in Section 23 of this Act with having violated
the laws" of the demanding State, "even though such person left the demanding
State involuntarily". Whether he left voluntarily is therefore not asked. What
"in the manner provided in Section 23" asks of another State's charge is a
finding: Sec. 23 speaks of Texas applications. **A choice:** a demand under this
paragraph need not meet Sec. 3's allegation that he "fled", though Sec. 3
excepts only Section 6 (`CaseLaw.involuntaryDepartureAllegation`). -/
def sec5MaySurrender (demandMade chargedAsInSec23 inTexas : Bool) : Bool :=
  demandMade && chargedAsInSec23 && inTexas

#guard mayAgreeEarlyReturn true false true && !mayAgreeEarlyReturn true false false
#guard agreementConditioned true true && !agreementConditioned true false
#guard sec5MaySurrender true true true && !sec5MaySurrender true false true

/-! ### Sec. 6: persons not present in the demanding State -/

/-- Sec. 6: the Governor "may also surrender" a person here "charged in such
other State in the manner provided in Section 3" in a case of an act here or in
a third State, "even though the accused was not in that State at the time of the
commission of the crime, and has not fled therefrom". The other provisions "not
otherwise inconsistent, shall apply". `inTexas`: he is a "person in this
State". -/
def sec6MaySurrender (d : Demand) (inTexas : Bool) : Bool :=
  inTexas && d.sec6 && demandRecognized d

#guard sec6MaySurrender { actPlace := .thisState, allegesPresent := false, allegesFledAfter := false } true
#guard !sec6MaySurrender { actPlace := .thisState } false
#guard !sec6MaySurrender {} true

/-! ### Secs. 7, 8 and 21: the Governor's warrant -/

structure GovernorsWarrant where
  /-- "If the Governor decides that the demand should be complied with". Sec. 7 -/
  decidedToComply : Bool := true
  /-- "he shall sign a warrant of arrest" -/
  signed : Bool := true
  /-- "sealed with the state seal" -/
  sealed : Bool := true
  /-- "directed to any peace officer or other person" -/
  directed : Bool := true
  /-- "substantially recite the facts necessary to the validity of its
  issuance" -/
  recitesFacts : Bool := true
  /-- The date of the warrant. Sec. 21 -/
  issued : Day
  /-- The day the Governor recalled it, if he did. Sec. 21 -/
  recalled : Option Day := none
  deriving DecidableEq, Repr

/-- Sec. 7 -/
def warrantInForm (w : GovernorsWarrant) : Bool :=
  w.decidedToComply && w.signed && w.sealed && w.directed && w.recitesFacts

/-- Sec. 21: "Each warrant issued by the Governor shall expire and be of no force
and effect when not executed within one year from the date thereof." The last
day is the anniversary (`CaseLaw.warrantAnniversary`). -/
def lastDayToExecute (issued : Day) : Day := plusYears issued 1

/-- Sec. 8: the warrant authorizes arrest "at any time and any place where he may
be found within the State", while Sec. 21 leaves it in force: not recalled and
not past its year. -/
def mayArrestUnder (w : GovernorsWarrant) (today : Day) (foundInTexas : Bool) : Bool :=
  warrantInForm w && foundInTexas && decide (w.issued ≤ today) &&
    decide (today ≤ lastDayToExecute w.issued) && !w.recalled.any (fun r => decide (r ≤ today))

#guard mayArrestUnder { issued := date 2026 3 2 } (date 2027 3 2) true
#guard !mayArrestUnder { issued := date 2026 3 2 } (date 2027 3 3) true
#guard !mayArrestUnder { issued := date 2026 3 2 } (date 2026 4 1) false
#guard !mayArrestUnder { issued := date 2026 3 2, recalled := some (date 2026 3 20) } (date 2026 4 1) true
#guard !mayArrestUnder { issued := date 2026 3 2, sealed := false } (date 2026 4 1) true

/-! ### Sec. 10: the hearing before delivery (and Secs. 25a(b)–(c)) -/

/-- Before whom the person appears. -/
inductive Officiant where
  /-- "a judge of a court of record in this State" -/
  | judgeOfRecord
  /-- "a justice of the peace", with the county's border, the justice's being an
  attorney, and the training of Sec. 10(b). -/
  | justiceOfPeace (countyBordersAnotherState attorney trained : Bool)
  | otherMagistrate
  deriving DecidableEq, Repr

/-- H.B. 1125 (83R) took effect June 14, 2013 and added the justice of the peace. -/
def jpAuthorityDate : Day := date 2013 6 14

/-- Sec. 10(a)–(b): who may perform the function on `day`. A justice serving "a
precinct that is located in a county bordering another state"; one "who is not
an attorney" only after the training course. -/
def mayPerform (o : Officiant) (day : Day) : Bool :=
  match o with
  | .judgeOfRecord => true
  | .justiceOfPeace borders attorney trained =>
      decide (jpAuthorityDate ≤ day) && borders && (attorney || trained)
  | .otherMagistrate => false

#guard mayPerform .judgeOfRecord (date 2000 1 1)
#guard mayPerform (.justiceOfPeace true false true) (date 2013 6 14)
#guard !mayPerform (.justiceOfPeace true false true) (date 2013 6 13)
#guard !mayPerform (.justiceOfPeace true false false) (date 2026 1 5)
#guard mayPerform (.justiceOfPeace true true false) (date 2026 1 5)
#guard !mayPerform (.justiceOfPeace false true true) (date 2026 1 5)

/-- How the test of legality stands. -/
inductive WritStatus where
  /-- Time fixed or direction given, and still running. -/
  | timeRunning
  /-- The time passed without an application. -/
  | timeExpiredUnused
  | pending | denied | granted
  deriving DecidableEq, Repr

structure Appearance where
  before : Officiant := .judgeOfRecord
  day : Day
  /-- "unless he shall first be taken forthwith before" the officiant. The text
  does not measure "forthwith", so it is a finding. -/
  takenForthwith : Bool := true
  /-- "inform him of the demand made for his surrender" -/
  informedOfDemand : Bool := true
  /-- "and of the crime with which he is charged" -/
  informedOfCrime : Bool := true
  /-- "and that he has the right to demand and procure legal counsel" -/
  informedOfCounsel : Bool := true
  /-- "the prisoner or his counsel shall state that he or they desire to test the
  legality of his arrest"; if so, how the writ stands. -/
  test : Option WritStatus := none
  deriving DecidableEq, Repr

/-- What the officiant does when the prisoner wants to test the arrest. -/
inductive OnTest where
  /-- "the judge of the court of record shall fix a reasonable time" -/
  | fixReasonableTime
  /-- "or the justice of the peace shall direct the prisoner to a court of record" -/
  | directToCourtOfRecord
  deriving DecidableEq, Repr

def onTestRequest : Officiant → Option OnTest
  | .judgeOfRecord => some .fixReasonableTime
  | .justiceOfPeace .. => some .directToCourtOfRecord
  | .otherMagistrate => none

/-- Sec. 10(a): "No person arrested upon such warrant shall be delivered over to
the agent ... unless he shall first be taken forthwith before" a qualified
officiant and informed. **A choice:** when he asks to test the arrest, delivery
also waits until the time runs unused or the writ is denied
(`CaseLaw.deliveryWaitsForWrit`). -/
def mayDeliver (a : Appearance) : Bool :=
  a.takenForthwith && mayPerform a.before a.day && a.informedOfDemand && a.informedOfCrime &&
    a.informedOfCounsel && a.test.all (fun s => s == .timeExpiredUnused || s == .denied)

#guard mayDeliver { day := date 2026 1 5 }
#guard !mayDeliver { day := date 2026 1 5, informedOfCounsel := false }
#guard !mayDeliver { day := date 2026 1 5, takenForthwith := false }
#guard !mayDeliver { day := date 2026 1 5, test := some .timeRunning }
#guard mayDeliver { day := date 2026 1 5, test := some .denied }
#guard !mayDeliver { day := date 2026 1 5, test := some .granted }
#guard onTestRequest (.justiceOfPeace true true true) == some .directToCourtOfRecord

/-- Sec. 10(a): notice of the writ application and of the hearing goes "to the
prosecuting officer of the county in which the arrest is made and in which the
accused is in custody, and to the said agent of the demanding State". -/
def writNoticeGiven (toProsecutor toAgent : Bool) : Bool := toProsecutor && toAgent

/-- Secs. 10(c) and 25a(c): a justice of the peace ensures the proceeding "is
transcribed or videotaped" and the record "retained ... for at least 270 days". -/
def jpRecordMet (transcribed videotaped : Bool) (retainedDays : Nat) : Bool :=
  (transcribed || videotaped) && 270 ≤ retainedDays

#guard writNoticeGiven true true && !writNoticeGiven true false
#guard jpRecordMet false true 270 && !jpRecordMet true true 269 && !jpRecordMet false false 400

/-! ### Sec. 11: penalty -/

/-- Sec. 11: an officer who delivers "to the agent for extradition of the
demanding State a person in his custody under the Governor's warrant, in wilful
disobedience to Section 10". -/
def sec11Offense (underGovernorsWarrant deliveredToAgent wilfulDisobedienceOfSec10 : Bool) : Bool :=
  underGovernorsWarrant && deliveredToAgent && wilfulDisobedienceOfSec10

/-- "a misdemeanor": "fined not more than one thousand dollars or be imprisoned
not more than six months, or both". -/
def sec11SentenceAllowed (fine : Cents) (months : Nat) : Bool := fine ≤ 1_000_00 && months ≤ 6

#guard sec11Offense true true true && !sec11Offense true true false
#guard sec11SentenceAllowed 1_000_00 6 && !sec11SentenceAllowed 1_000_01 0 && !sec11SentenceAllowed 0 7

/-! ### Sec. 12: confinement on the way -/

/-- Sec. 12, first paragraph: those executing the Governor's warrant, or the
agent, "may, when necessary, confine the prisoner in the jail of any county or
city through which he may pass", and the keeper "must receive and safely keep"
him. -/
def mayConfineEnRoute (necessary : Bool) : Bool := necessary

/-- Sec. 12, second paragraph: an agent passing through Texas with a prisoner
received or who waived extradition in another State, "for the purpose of
immediately returning such prisoner to the demanding State", may confine him
when necessary, but "shall produce and show to the keeper of such jail
satisfactory written evidence of the fact that he is actually transporting such
prisoner to the demanding State after a requisition". **A choice:** the words
"after a requisition" bind the waiver case too
(`CaseLaw.throughTravelAfterWaiver`). -/
def mayConfinePassingThrough (necessary immediatelyReturning showsWrittenEvidence
    evidenceShowsRequisition : Bool) : Bool :=
  necessary && immediatelyReturning && showsWrittenEvidence && evidenceShowsRequisition

/-- "Such prisoner shall not be entitled to demand a new requisition while in
this State." -/
def mayDemandNewRequisitionPassingThrough : Bool := false

#guard !mayDemandNewRequisitionPassingThrough

#guard mayConfineEnRoute true && !mayConfineEnRoute false
#guard mayConfinePassingThrough true true true true && !mayConfinePassingThrough true true false true

/-! ### Sec. 13: arrest on a warrant before requisition -/

/-- The two ways the accusation reaches a Texas judge or magistrate. -/
inductive ComplaintRoute where
  /-- "charged on the oath of any credible person before any judge or magistrate
  of this State" -/
  | oathHere (personWithinTexas : Bool)
  /-- "complaint ... setting forth on the affidavit of any credible person in
  another State", the accused "believed to be in this State" -/
  | affidavitElsewhere (believedInTexas : Bool)
  deriving DecidableEq, Repr

/-- What the person is said to have done. -/
inductive Basis where
  /-- Charged with "any crime" in another State, and whether he "has fled from
  justice". -/
  | charged (fled : Bool)
  /-- "having been convicted of a crime in that State and having escaped from
  confinement, or having broken the terms of his bail, probation or parole" -/
  | convicted (breach : Breach)
  deriving DecidableEq, Repr

structure Complaint where
  route : ComplaintRoute
  basis : Basis
  /-- The person swearing is "credible". -/
  credible : Bool := true
  /-- The case arises under Section 6. -/
  sec6 : Bool := false
  deriving DecidableEq, Repr

/-- Sec. 13: "the judge or magistrate shall issue a warrant". Flight is not
required "in cases arising under Section 6". **A choice:** "and is believed to be
in this State" applies to the whole second route, as "any person within this
State" does to the first, though it follows only the last alternative
(`CaseLaw.believedInStateScope`). -/
def sec13WarrantDue (c : Complaint) : Bool :=
  c.credible &&
    (match c.route with
     | .oathHere within_ => within_
     | .affidavitElsewhere believed => believed) &&
    (match c.basis with
     | .charged fled => c.sec6 || fled
     | .convicted _ => true)

/-- The warrant is "directed to any peace officer", commands him to bring the
person before a judge, magistrate or court to answer, and "a certified copy of
the sworn charge or complaint and affidavit ... shall be attached". -/
def sec13WarrantInForm (directedToOfficer commandsToBringBefore certifiedCopyAttached : Bool) : Bool :=
  directedToOfficer && commandsToBringBefore && certifiedCopyAttached

#guard sec13WarrantDue { route := .oathHere true, basis := .charged true }
#guard !sec13WarrantDue { route := .oathHere true, basis := .charged false }
#guard sec13WarrantDue { route := .oathHere true, basis := .charged false, sec6 := true }
#guard sec13WarrantDue { route := .affidavitElsewhere true, basis := .convicted .brokeBail }
#guard !sec13WarrantDue { route := .affidavitElsewhere false, basis := .charged true }
#guard !sec13WarrantDue { route := .oathHere true, basis := .charged true, credible := false }
#guard !sec13WarrantInForm true true false

/-! ### Sec. 14: arrest without a warrant -/

/-- The punishment the charged crime carries. -/
inductive MaxPenalty where
  | death | lifeImprisonment
  /-- The longest term of imprisonment, in months. -/
  | imprisonment (months : Nat)
  | fineOnly
  deriving DecidableEq, Repr

/-- "punishable by death or imprisonment for a term exceeding one year" -/
def deathOrOverAYear : MaxPenalty → Bool
  | .death | .lifeImprisonment => true
  | .imprisonment m => 12 < m
  | .fineOnly => false

/-- Sec. 14: "any peace officer or private person" may arrest without a warrant
"upon reasonable information that the accused stands charged in the courts of a
State" with such a crime. A person convicted and escaped is not named unless he
still "stands charged" (`CaseLaw.warrantlessAfterConviction`). -/
def mayArrestWithoutWarrant (reasonableInformation standsCharged : Bool) (p : MaxPenalty) : Bool :=
  reasonableInformation && standsCharged && deathOrOverAYear p

/-- Then the accused "must be taken before a judge or magistrate with all
practicable speed and complaint must be made against him under oath setting
forth the ground for the arrest as in the preceding section". -/
def warrantlessFollowUpMet (takenWithAllSpeed swornComplaint : Bool) : Bool :=
  takenWithAllSpeed && swornComplaint

#guard mayArrestWithoutWarrant true true (.imprisonment 13)
#guard !mayArrestWithoutWarrant true true (.imprisonment 12)
#guard !mayArrestWithoutWarrant true false .death
#guard !warrantlessFollowUpMet true false

/-! ### Secs. 15–17: commitment, bail and extension -/

/-- Sec. 15: "for such time not exceeding thirty days and specified in the
warrant". **A choice:** the thirty days are not carried past a weekend or
holiday (`CaseLaw.confinementPeriodsNotCarried`). -/
def commitmentTermOk (committed until_ : Day) : Bool := decide (until_ ≤ committed.plus 30)

/-- Sec. 16: the judge "may admit" to bail "Unless the offense ... is shown to be
an offense punishable by death or life imprisonment under the laws of the State
in which it was committed". `none`: nothing shown about the penalty. -/
def mayAdmitToBail : Option MaxPenalty → Bool
  | some .death | some .lifeImprisonment => false
  | _ => true

/-- Sec. 15: the judge "must ... commit him to the county jail" if the person
held is the person charged and, "except in cases arising under Section 6, ...
he has fled from justice", "unless the accused give bail as provided in the next
section". Bail offered where Sec. 16 allows none does not avoid commitment.
`penalty`: what is shown of the punishment, as in Sec. 16. -/
def mustCommit (isPersonCharged fled sec6 givesBail : Bool) (penalty : Option MaxPenalty) : Bool :=
  isPersonCharged && (sec6 || fled) && !(givesBail && mayAdmitToBail penalty)

/-- Sec. 16: the bond has "sufficient sureties", a sum the judge deems proper,
and is conditioned for appearance "at a time specified in such bond, and for his
surrender, to be arrested upon the warrant of the Governor". -/
def bondInForm (sufficientSureties conditionedToAppear timeSpecified conditionedToSurrender : Bool) :
    Bool :=
  sufficientSureties && conditionedToAppear && timeSpecified && conditionedToSurrender

#guard mustCommit true true false false none && !mustCommit true true false true none
#guard mustCommit true false true false none && !mustCommit true false false false none
#guard mustCommit true true false true (some .death)
#guard commitmentTermOk (date 2026 3 2) (date 2026 4 1) && !commitmentTermOk (date 2026 3 2) (date 2026 4 2)
#guard mayAdmitToBail none && mayAdmitToBail (some (.imprisonment 240)) && !mayAdmitToBail (some .lifeImprisonment)
#guard !bondInForm true true true false

/-- What Sec. 17 lets the judge or magistrate do. -/
inductive Sec17Action where
  | discharge | recommit | takeBailAgain
  deriving DecidableEq, Repr

/-- Sec. 17: "If the accused is not arrested under warrant of the Governor by the
expiration of the time specified in the warrant or bond, a judge or magistrate
may discharge him or may recommit him for a further period not to exceed sixty
days, or a judge or magistrate may again take bail for his appearance and
surrender, as provided in Section 16". So bail is not taken again where Sec. 16
allows none (`penalty`). An arrest on the last day is "by the expiration".
**A choice:** "a further period" is one period, so after it only discharge remains
(`CaseLaw.oneExtensionOnly`). **A choice:** art. 51.07's discharge of a fugitive
not arrested within ninety days is not applied here
(`CaseLaw.ninetyDayDischarge`). -/
def sec17Actions (today expires : Day) (arrestedOn : Option Day) (alreadyExtended : Bool)
    (penalty : Option MaxPenalty) : List Sec17Action :=
  if today ≤ expires || arrestedOn.any (fun a => decide (a ≤ expires)) then []
  else if alreadyExtended then [.discharge]
  else [.discharge, .recommit] ++ (if mayAdmitToBail penalty then [.takeBailAgain] else [])

/-- Sec. 17: "recommit him for a further period not to exceed sixty days". The
text does not say from when that period runs. **A choice:** a further period is
added to the first, so it runs from the day the time specified in the warrant or
bond expired, whenever the order is signed (`CaseLaw.furtherPeriodAnchor`). -/
def recommitTermOk (expired until_ : Day) : Bool := decide (until_ ≤ expired.plus 60)

/-- Sec. 17: bail taken again, "but within a period not to exceed sixty days
after the date of such new bond". -/
def newBondTermOk (bonded until_ : Day) : Bool := decide (until_ ≤ bonded.plus 60)

#guard sec17Actions (date 2026 4 1) (date 2026 4 1) none false none == []
#guard sec17Actions (date 2026 4 2) (date 2026 4 1) none false none ==
  [.discharge, .recommit, .takeBailAgain]
#guard sec17Actions (date 2026 4 2) (date 2026 4 1) none false (some .death) == [.discharge, .recommit]
#guard sec17Actions (date 2026 4 2) (date 2026 4 1) (some (date 2026 4 1)) false none == []
#guard sec17Actions (date 2026 6 2) (date 2026 6 1) none true none == [.discharge]
#guard recommitTermOk (date 2026 4 1) (date 2026 5 31) && !recommitTermOk (date 2026 4 1) (date 2026 6 1)
#guard newBondTermOk (date 2026 4 10) (date 2026 6 9) && !newBondTermOk (date 2026 4 10) (date 2026 6 10)

/-! ### Sec. 18: forfeiture of bail -/

/-- Sec. 18: the prisoner "admitted to bail" who "fails to appear and surrender
himself according to the conditions of his bond": the judge "shall declare the
bond forfeited". Failing either is failing to appear and surrender. -/
def mustForfeit (admittedToBail appeared surrendered : Bool) : Bool :=
  admittedToBail && !(appeared && surrendered)

/-- "and order his immediate arrest without warrant if he be within this
State". -/
def mustOrderArrest (admittedToBail appeared surrendered withinTexas : Bool) : Bool :=
  mustForfeit admittedToBail appeared surrendered && withinTexas

#guard mustForfeit true true false && !mustForfeit true true true && !mustForfeit false false false
#guard !mustOrderArrest true false false false

/-! ### Sec. 19: a prosecution pending here -/

inductive GovernorChoice where
  | surrender
  /-- "hold him until he has been tried and discharged or convicted and punished
  in this State" -/
  | holdForTexas
  deriving DecidableEq, Repr

/-- Sec. 19: if a Texas prosecution "has been instituted ... and is still
pending", the Governor, "in his discretion", may do either. With none pending the
section does not speak, and the list is empty: Sec. 2, 5 or 6 answers. -/
def sec19Choices (texasProsecutionPending : Bool) : List GovernorChoice :=
  if texasProsecutionPending then [.surrender, .holdForTexas] else []

#guard sec19Choices true == [.surrender, .holdForTexas] && sec19Choices false == []

/-! ### Sec. 20: guilt or innocence -/

/-- Sec. 20: guilt or innocence "may not be inquired into by the Governor or in
any proceeding after the demand ... accompanied by a charge of crime in legal
form ... shall have been presented to the Governor, except as it may be involved
in identifying the person held". -/
def guiltInquiryBarred (demandInLegalFormPresented neededToIdentify : Bool) : Bool :=
  demandInLegalFormPresented && !neededToIdentify

#guard guiltInquiryBarred true false && !guiltInquiryBarred true true && !guiltInquiryBarred false false

/-! ### Sec. 22: Texas's own demand -/

/-- Sec. 22: the agent conveys the person to the proper officer of the county
"in which the offense was committed, or in which the prosecution for such offense
is then pending". Counties are numbered. -/
def sec22County (offenseCounty : Nat) (pendingCounty : Option Nat) (c : Nat) : Bool :=
  c == offenseCounty || pendingCounty == some c

/-- Art. 51.09, for comparison: the accused "shall be delivered up to the sheriff
of the county in which it is alleged he has committed the offense". -/
def art51_09County (offenseCounty c : Nat) : Bool := c == offenseCounty

#guard sec22County 101 (some 57) 57 && sec22County 101 (some 57) 101 && !sec22County 101 none 57

/-! ### Sec. 23: application for a requisition -/

inductive Applicant where
  /-- "the State's attorney" (subd. 1) -/
  | statesAttorney
  /-- "the prosecuting attorney of the county in which the offense was
  committed" (subd. 2) -/
  | offenseCountyProsecutor
  | paroleBoard
  /-- "the warden of the institution or sheriff of the county, from which escape
  was made": there is such an officer only where there was an escape. -/
  | wardenOrSheriffOfEscape
  | other
  deriving DecidableEq, Repr

inductive ReturnGround where
  /-- "a person charged with crime in this State" (subd. 1) -/
  | charged
  /-- convicted "and has escaped from confinement, or broken the terms of his
  bail, probation or parole" (subd. 2) -/
  | convicted (breach : Breach)
  deriving DecidableEq, Repr

/-- Subds. 1 and 2: who presents it. A State's attorney who is the prosecuting
attorney of the county of the offense is `offenseCountyProsecutor` under subd. 2. -/
def mayApply (who : Applicant) : ReturnGround → Bool
  | .charged => who == .statesAttorney || who == .offenseCountyProsecutor
  | .convicted breach =>
      who == .offenseCountyProsecutor || who == .paroleBoard ||
        (who == .wardenOrSheriffOfEscape && breach == .escapedConfinement)

#guard mayApply .wardenOrSheriffOfEscape (.convicted .escapedConfinement)
#guard !mayApply .wardenOrSheriffOfEscape (.convicted .brokeParole)
#guard mayApply .paroleBoard (.convicted .brokeBail) && !mayApply .statesAttorney (.convicted .brokeBail)

structure Application where
  applicant : Applicant
  ground : ReturnGround
  written : Bool := true
  /-- "the name of the person" -/
  namesPerson : Bool := true
  /-- The crime charged, or of which he was convicted. -/
  statesCrime : Bool := true
  /-- "time, place and circumstances" (subd. 1); the circumstances of escape or
  breach (subd. 2). -/
  statesCircumstances : Bool := true
  /-- The State he is believed to be in, "including the location". -/
  statesStateAndLocation : Bool := true
  /-- Subd. 1: certification that "the ends of justice require the arrest and
  return of the accused to this State for trial". -/
  certifiesEndsOfJustice : Bool := true
  /-- Subd. 1: "and that the proceeding is not instituted to enforce a private
  claim". -/
  certifiesNoPrivateClaim : Bool := true
  /-- Subd. 3: "verified by affidavit". -/
  verified : Bool := true
  /-- Subd. 3: "executed in duplicate". -/
  inDuplicate : Bool := true
  /-- Subd. 3: certified copies of the indictment, information and affidavit,
  complaint, judgment or sentence. -/
  certifiedCopies : Nat := 2
  deriving DecidableEq, Repr

/-- Sec. 23: an application complete in form. The certification is asked only of
subd. 1's motion. **A choice:** subd. 3's "The application" covers subd. 1's
"written motion" too (`CaseLaw.motionIsAnApplication`). -/
def applicationComplete (a : Application) : Bool :=
  mayApply a.applicant a.ground && a.written && a.namesPerson && a.statesCrime &&
    a.statesCircumstances && a.statesStateAndLocation &&
    (a.ground != .charged || (a.certifiesEndsOfJustice && a.certifiesNoPrivateClaim)) &&
    a.verified && a.inDuplicate && 2 ≤ a.certifiedCopies

#guard applicationComplete { applicant := .statesAttorney, ground := .charged }
#guard !applicationComplete { applicant := .statesAttorney, ground := .charged, certifiesNoPrivateClaim := false }
#guard applicationComplete
  { applicant := .paroleBoard, ground := .convicted .brokeParole, certifiesEndsOfJustice := false,
    certifiesNoPrivateClaim := false }
#guard !applicationComplete { applicant := .paroleBoard, ground := .charged }
#guard !applicationComplete { applicant := .statesAttorney, ground := .charged, certifiedCopies := 1 }

/-! ### Sec. 24: expenses -/

/-- Sec. 24: the commissioners court of the county of the alleged offense or of
the pending prosecution "may in its discretion, on request of the sheriff and the
recommendation of the prosecuting attorney, pay the actual and necessary
expenses" out of a fund "not otherwise pledged". -/
def mayPayExpenses (countyOfOffenseOrProsecution sheriffRequests prosecutorRecommends
    fundUnpledged : Bool) : Bool :=
  countyOfOffenseOrProsecution && sheriffRequests && prosecutorRecommends && fundUnpledged

#guard mayPayExpenses true true true true && !mayPayExpenses true true false true

/-! ### Sec. 25: immunity from civil process -/

inductive Outcome where
  | pending | convicted
  | acquitted (hadReasonableOpportunityToReturn : Bool)
  | dismissed
  deriving DecidableEq, Repr

/-- Sec. 25: a person brought here "by, or after waiver of, extradition" is not
"subject to service of personal process in civil actions arising out of the same
facts" "until he has been convicted ..., or if acquitted, until he has had
reasonable opportunity to return". **A choice:** a dismissal is neither, and on
the words the immunity does not end with it
(`CaseLaw.immunityAfterDismissal`). -/
def immuneFromService (broughtByExtraditionOrWaiver sameFacts : Bool) (o : Outcome) : Bool :=
  broughtByExtraditionOrWaiver && sameFacts &&
    match o with
    | .pending | .dismissed => true
    | .convicted => false
    | .acquitted had => !had

#guard immuneFromService true true .pending && !immuneFromService true true .convicted
#guard immuneFromService true true (.acquitted false) && !immuneFromService true true (.acquitted true)
#guard !immuneFromService true false .pending

/-! ### Sec. 25a: written waiver -/

structure Waiver where
  before : Officiant := .judgeOfRecord
  day : Day
  /-- Informed of the "right to the issuance and service of a warrant of
  extradition". Sec. 25a(a)(1) -/
  informedOfWarrantRight : Bool := true
  /-- And of the "right to obtain a writ of habeas corpus as provided for in
  Section 10". Sec. 25a(a)(2) -/
  informedOfHabeasRight : Bool := true
  /-- "a writing which states that the arrested person consents to return to the
  demanding State", executed or subscribed in the officiant's presence. -/
  writingConsents : Bool := true
  signedInPresence : Bool := true
  deriving DecidableEq, Repr

/-- Sec. 25a(a)–(b): does the writing waive the Governor's warrant and "all other
procedure incidental to extradition proceedings"? -/
def waiverEffective (w : Waiver) : Bool :=
  mayPerform w.before w.day && w.informedOfWarrantRight && w.informedOfHabeasRight &&
    w.writingConsents && w.signedInPresence

/-- The proviso: nothing "shall be deemed to limit the rights of the accused
person to return voluntarily and without formality", and waiver is not
"exclusive". So a person may go back whether or not a waiver is effective. -/
def mayReturnToDemandingState (w : Option Waiver) (returnsVoluntarily : Bool) : Bool :=
  returnsVoluntarily || w.any waiverEffective

/-- The duties once consent is "duly executed": it is "forthwith" forwarded to
the Governor and filed, the officer is directed "to deliver forthwith such
person" to the demanding State's agents, and they get "a copy of such consent". -/
def waiverCarriedOut (forwardedToGovernor deliveryDirected copyToAgents : Bool) : Bool :=
  forwardedToGovernor && deliveryDirected && copyToAgents

#guard waiverCarriedOut true true true && !waiverCarriedOut true true false

#guard waiverEffective { day := date 2026 1 5 }
#guard !waiverEffective { day := date 2026 1 5, informedOfHabeasRight := false }
#guard !waiverEffective { day := date 2026 1 5, before := .otherMagistrate }
#guard mayReturnToDemandingState none true && !mayReturnToDemandingState none false

/-! ### Secs. 25b and 26: no waiver by Texas, no specialty -/

/-- Sec. 25b: nothing in the Act, and no proceeding under it, waives Texas's
"right, power or privilege to try such demanded person for crime committed within
this State" or to regain custody. -/
def texasRightWaived (_extradited : Bool) : Bool := false

/-- Sec. 26: a person brought back "may be tried in this State for other crimes
which he may be charged with having committed here as well as that specified in
the requisition". -/
def mayTryInTexas (chargedHere _namedInRequisition : Bool) : Bool := chargedHere

#guard mayTryInTexas true false && mayTryInTexas true true && !texasRightWaived true

end Extradition

/-! ## Art. 51.14: Interstate Agreement on Detainers -/

namespace Detainers

/-! ### Art. II: "State" -/

inductive Sovereign where
  | stateOfUS | unitedStates | territoryOrPossession | districtOfColumbia | puertoRico | foreign
  deriving DecidableEq, Repr

/-- Art. II(a): "a state of the United States; the United States of America; a
territory or possession of the United States; the District of Columbia; the
Commonwealth of Puerto Rico". -/
def isState (s : Sovereign) : Bool := s != .foreign

#guard isState .unitedStates && isState .puertoRico && !isState .foreign

/-! ### Art. VIII: parties, and withdrawal -/

/-- Art. VIII: in force for a State "when such state has enacted the same into
law"; a withdrawal does "not affect the status of any proceedings already
initiated by inmates or by state officers at the time such withdrawal takes
effect". -/
def agreementReaches (enacted : Option Day) (withdrawalEffective : Option Day) (initiated : Day) :
    Bool :=
  enacted.any (fun e => decide (e ≤ initiated)) &&
    withdrawalEffective.all (fun w => decide (initiated < w))

/-- Texas: art. 51.14 took effect June 19, 1975. -/
def texasEnacted : Day := date 1975 6 19

#guard agreementReaches (some texasEnacted) none (date 2026 1 5)
#guard !agreementReaches (some texasEnacted) none (date 1975 6 18)
#guard agreementReaches (some texasEnacted) (some (date 2030 1 1)) (date 2029 12 31)
#guard !agreementReaches (some texasEnacted) (some (date 2030 1 1)) (date 2030 1 1)

/-! ### Art. VI: tolling and the mentally ill -/

/-- Art. VI(b): no provision or remedy of the agreement applies "to any person
who is adjudged to be mentally ill". The request, the two periods, honoring a
custody request, the waiver of extradition and dismissal ask it; the other
definitions of this Article say what a provision asks where the Agreement
applies. -/
def remediesApply (adjudgedMentallyIll : Bool) : Bool := !adjudgedMentallyIll

/-- Gov't Code § 311.014(b): a period ending on a Saturday, Sunday or legal
holiday runs to the next day that is none of those
(`CaseLaw.weekendExtendsDetainerPeriods`). -/
def carried (holiday : Holidays) (d : Day) : Day :=
  d.rollPast fun x => isWeekend x || holiday x

/-- The last day of a period of `days` from `start`, with Art. VI(a): "the
running of said time periods shall be tolled whenever and for as long as the
prisoner is unable to stand trial, as determined by the court". `unableDays` is
the number of days of the period the court so determines. -/
def lastDay (holiday : Holidays) (start : Day) (days unableDays : Nat) : Day :=
  carried holiday (start.plus (days + unableDays))

/-! ### Arts. III(a) and IV(c): continuances -/

structure Continuance where
  /-- "for good cause shown" -/
  goodCause : Bool := true
  /-- "in open court" -/
  inOpenCourt : Bool := true
  /-- "the prisoner or his counsel being present" -/
  prisonerOrCounselPresent : Bool := true
  /-- "the court having jurisdiction of the matter" -/
  courtHasJurisdiction : Bool := true
  /-- "any necessary or reasonable continuance" -/
  necessaryOrReasonable : Bool := true
  granted : Day
  /-- The day to which trial is put off. -/
  until_ : Day
  deriving DecidableEq, Repr

def Continuance.proper (c : Continuance) : Bool :=
  c.goodCause && c.inOpenCourt && c.prisonerOrCounselPresent && c.courtHasJurisdiction &&
    c.necessaryOrReasonable

/-- The last day for trial after one continuance. **A choice:** a continuance
must be granted while the period still runs; one granted later does not revive it
(`CaseLaw.continuanceAfterExpiry`). **A choice:** the day trial is put off to
replaces the last day if later, so days tolled under Art. VI(a) are not added on
top of it (`CaseLaw.continuanceAbsorbsTolling`). -/
def continued (last : Day) (c : Continuance) : Day :=
  if c.proper && decide (c.granted ≤ last) then last.later c.until_ else last

/-- The continuances in the order granted. -/
def withContinuances (last : Day) (cs : List Continuance) : Day := cs.foldl continued last

/-! ### Art. III: the prisoner's request -/

/-- The certificate of Arts. III(a) and IV(b). -/
structure Certificate where
  /-- "the term of commitment under which the prisoner is being held" -/
  termOfCommitment : Bool := true
  /-- "the time already served" -/
  timeServed : Bool := true
  /-- "the time remaining to be served on the sentence" -/
  timeRemaining : Bool := true
  /-- "the amount of good time earned" -/
  goodTimeEarned : Bool := true
  /-- "the time of parole eligibility" -/
  paroleEligibility : Bool := true
  /-- "any decision of the state parole agency relating to the prisoner" -/
  paroleDecisions : Bool := true
  deriving DecidableEq, Repr

def Certificate.complete (c : Certificate) : Bool :=
  c.termOfCommitment && c.timeServed && c.timeRemaining && c.goodTimeEarned &&
    c.paroleEligibility && c.paroleDecisions

/-- How the notice is mailed. -/
inductive Mail where
  | registered | certified | ordinary
  deriving DecidableEq, Repr

/-- Who sends the notice and request on to the prosecutor and the court. -/
inductive Route where
  /-- Art. III(b): the prisoner gives or sends it to the official having custody,
  who forwards it. -/
  | viaCustodian
  /-- The prisoner or his counsel sends it straight to the prosecutor and the
  court. -/
  | direct
  deriving DecidableEq, Repr

structure Request where
  /-- "has entered upon a term of imprisonment in a penal or correctional
  institution of a party state" -/
  servingTermInPartyState : Bool := true
  /-- An "untried indictment, information, or complaint" is pending in another
  party state "during the continuance of the term". -/
  untriedChargePending : Bool := true
  /-- "on the basis of which a detainer has been lodged" -/
  detainerLodged : Bool := true
  /-- The day the written notice and request were "delivered to the prosecuting
  officer" -/
  deliveredToProsecutor : Option Day
  /-- "and the appropriate court of the prosecuting officer's jurisdiction" -/
  deliveredToCourt : Option Day
  /-- Art. VI(b). -/
  adjudgedMentallyIll : Bool := false
  route : Route := .viaCustodian
  /-- The certificate that came with the request; `none` if there was none. -/
  certificate : Option Certificate := some {}
  /-- How the request was mailed, and whether return receipt was requested. Read
  only on the direct route. -/
  mail : Mail := .certified
  returnReceipt : Bool := true
  deriving DecidableEq, Repr

/-- What *Huff v. State*, 467 S.W.3d 11 (Tex. App.-San Antonio 2015), asks of a
prisoner or counsel who sends the request straight to the prosecutor and the
court: the certificate with all the information Art. III(a) lists, sent "by
registered or certified mail, return receipt requested". The court assumed,
without deciding, that the request may be sent that way at all
(`CaseLaw.directRequestAllowed`). -/
def Request.directFormMet (r : Request) : Bool :=
  r.certificate.any Certificate.complete && r.mail != .ordinary && r.returnReceipt

/-- Art. III(a): the day the 180 days run from, when both deliveries have been
made, so the later of the two; `none` if the Article is not yet engaged. **A
choice:** a request sent straight to the prosecutor and the court by the prisoner
or counsel counts, though Art. III(b) has the prisoner give or send it to the
official having custody (`CaseLaw.directRequestAllowed`). It must also meet
`Request.directFormMet` (`CaseLaw.directRequestRequirements`).
On a request the custodian forwards, the certificate is the custodian's act; **a
choice:** the period does not wait for it (`CaseLaw.certificateAndClock`). -/
def requestStart (r : Request) : Option Day :=
  if remediesApply r.adjudgedMentallyIll && r.servingTermInPartyState && r.untriedChargePending &&
      r.detainerLodged && (r.route == .viaCustodian || r.directFormMet) then
    match r.deliveredToProsecutor, r.deliveredToCourt with
    | some p, some c => some (p.later c)
    | _, _ => none
  else none

/-- Art. III(a): "he shall be brought to trial within 180 days after" delivery. -/
def artIIILastDay (holiday : Holidays) (r : Request) (unableDays : Nat) (cs : List Continuance) :
    Option Day :=
  (requestStart r).map fun s => withContinuances (lastDay holiday s 180 unableDays) cs

/-- Saturday 29 August 2026 is the 180th day after Monday 2 March 2026; with
§ 311.014(b) the last day is Monday the 31st. -/
def sampleRequest : Request :=
  { deliveredToProsecutor := some (date 2026 2 27), deliveredToCourt := some (date 2026 3 2) }

#guard requestStart sampleRequest == some (date 2026 3 2)
#guard requestStart { sampleRequest with deliveredToCourt := none } == none
#guard requestStart { sampleRequest with detainerLodged := false } == none
#guard requestStart { sampleRequest with adjudgedMentallyIll := true } == none
-- Sent straight by counsel, complete and by certified mail: the period runs.
#guard requestStart { sampleRequest with route := .direct } == some (date 2026 3 2)
-- As in *Huff*: counsel's own filing with no certificate and no return receipt
-- starts nothing.
#guard requestStart
  { sampleRequest with route := .direct, certificate := none, returnReceipt := false } == none
-- Either defect alone is enough, and so is a certificate that omits an item.
#guard requestStart { sampleRequest with route := .direct, certificate := none } == none
#guard requestStart { sampleRequest with route := .direct, mail := .ordinary } == none
#guard requestStart { sampleRequest with route := .direct, returnReceipt := false } == none
#guard requestStart { sampleRequest with route := .direct, certificate := some { timeServed := false } }
  == none
-- Forwarded by the custodian without the certificate: still counted.
#guard requestStart { sampleRequest with certificate := none } == some (date 2026 3 2)
#guard artIIILastDay noHolidays sampleRequest 0 [] == some (date 2026 8 31)
#guard artIIILastDay noHolidays sampleRequest 10 [] == some (date 2026 9 8)
#guard artIIILastDay noHolidays sampleRequest 0 [{ granted := date 2026 8 31, until_ := date 2026 10 5 }]
  == some (date 2026 10 5)
#guard artIIILastDay noHolidays sampleRequest 0 [{ granted := date 2026 9 1, until_ := date 2026 10 5 }]
  == some (date 2026 8 31)
#guard artIIILastDay noHolidays sampleRequest 0
  [{ inOpenCourt := false, granted := date 2026 6 1, until_ := date 2026 10 5 }] == some (date 2026 8 31)

/-- Art. III(b): the prisoner gives the notice to the official having custody,
"who shall promptly forward it together with the certificate to the appropriate
prosecuting official and court by registered or certified mail, return receipt
requested". -/
def forwardedProperly (promptly withCertificate toProsecutor toCourt : Bool) (by_ : Mail)
    (returnReceipt : Bool) : Bool :=
  promptly && withCertificate && toProsecutor && toCourt && by_ != .ordinary && returnReceipt

/-- Art. III(c): the custodian "shall promptly inform him of the source and
contents of any detainer" and of "his right to make a request". -/
def custodianInformed (promptly ofSource ofContents ofRightToRequest : Bool) : Bool :=
  promptly && ofSource && ofContents && ofRightToRequest

#guard forwardedProperly true true true true .certified true && !forwardedProperly true true true true .ordinary true
#guard !custodianInformed true true true false

/-- A charge another party state holds against the prisoner. States are numbered. -/
structure Charge where
  state : Nat
  untried : Bool := true
  detainerLodged : Bool := true
  deriving DecidableEq, Repr

/-- Art. III(d): a request reaches "all untried indictments, informations, or
complaints on the basis of which detainers have been lodged against the prisoner
from the state to whose prosecuting official the request ... is specifically
directed". -/
def coveredByRequest (directedToState : Nat) (c : Charge) : Bool :=
  c.state == directedToState && c.untried && c.detainerLodged

/-- Art. III(d): the custodian "shall forthwith notify all appropriate prosecuting
officers and courts" in that state, with copies of the notice, request and
certificate. -/
def otherOfficersNotified (forthwith allOfficersAndCourts withCopies : Bool) : Bool :=
  forthwith && allOfficersAndCourts && withCopies

#guard otherOfficersNotified true true true && !otherOfficersNotified true false true

/-- Arts. III(d) and IV(e): trial "is not had ... prior to the return of the
prisoner to the original place of imprisonment": the charge is dismissed with
prejudice. Days are whole. **A choice:** a trial on the day of return is taken to
have come first (`CaseLaw.trialOnDayOfReturn`). Under Art. IV(e) the return is
one "pursuant to Paragraph (e) of Article V". The text states no exception. -/
def returnedUntried (returned trialHad : Option Day) : Bool :=
  match returned with
  | none => false
  | some r => trialHad.all (fun t => decide (r < t))

#guard coveredByRequest 7 { state := 7 } && !coveredByRequest 7 { state := 8 }
#guard !coveredByRequest 7 { state := 7, detainerLodged := false }
#guard returnedUntried (some (date 2026 5 1)) none && !returnedUntried none none
#guard !returnedUntried (some (date 2026 5 1)) (some (date 2026 5 1))
#guard returnedUntried (some (date 2026 5 1)) (some (date 2026 5 2))

/-- Art. III(e): the request is "a waiver of extradition" as to any charge it
contemplates or includes by Paragraph (d), and to serve any sentence there
imposed after the term in the sending state; and consent to be produced in court
and returned. It reaches no other charge, and Art. VI(b) denies it to a person
adjudged mentally ill. -/
def requestWaivesExtradition (adjudgedMentallyIll requestMade chargeCoveredOrIncluded : Bool) :
    Bool :=
  remediesApply adjudgedMentallyIll && requestMade && chargeCoveredOrIncluded

#guard requestWaivesExtradition false true true && !requestWaivesExtradition false true false
#guard !requestWaivesExtradition true true true

/-- Art. III(e): "Nothing in this paragraph shall prevent the imposition of a
concurrent sentence if otherwise permitted by law." -/
def concurrentSentenceAllowed (otherwisePermitted : Bool) : Bool := otherwisePermitted

#guard concurrentSentenceAllowed true && !concurrentSentenceAllowed false

/-- Art. III(f): "Escape from custody by the prisoner subsequent to his execution
of the request ... shall void the request." **A choice:** days are whole, and an
escape on the day of execution is taken as subsequent
(`CaseLaw.escapeOnDayOfExecution`). -/
def requestVoided (executed : Day) (escaped : Option Day) : Bool :=
  escaped.any (fun e => decide (executed ≤ e))

#guard requestVoided (date 2026 3 2) (some (date 2026 4 1)) && !requestVoided (date 2026 3 2) (some (date 2026 3 1))

/-! ### Art. IV: the prosecutor's request -/

structure CustodyRequest where
  /-- The officer has "lodged a detainer". -/
  detainerLodged : Bool := true
  /-- The prisoner "is serving a term of imprisonment in any party state". -/
  servingTermInPartyState : Bool := true
  /-- An "untried indictment, information, or complaint is pending" in the
  officer's jurisdiction. -/
  untriedChargePending : Bool := true
  /-- Art. VI(b). -/
  adjudgedMentallyIll : Bool := false
  /-- "a written request for temporary custody or availability" -/
  written : Bool := true
  /-- The court having jurisdiction has "duly approved, recorded, and
  transmitted the request". -/
  courtApproved : Bool := true
  courtRecorded : Bool := true
  courtTransmitted : Bool := true
  /-- The day of "receipt by the appropriate authorities". -/
  received : Day
  /-- The day the governor of the sending state disapproved, "either upon his
  own motion or upon motion of the prisoner". -/
  governorDisapproved : Option Day := none
  deriving DecidableEq, Repr

/-- Art. IV(a): the last day of the "period of 30 days after receipt ... before
the request be honored". -/
def lastDayOfWait (holiday : Holidays) (received : Day) : Day := carried holiday (received.plus 30)

/-- Art. IV(a): may the request be honored on `today`? Only after the thirty days,
and not if the governor disapproved "within which period". A later disapproval is
not within it. -/
def mayHonor (holiday : Holidays) (r : CustodyRequest) (today : Day) : Bool :=
  remediesApply r.adjudgedMentallyIll && r.untriedChargePending && r.detainerLodged &&
    r.servingTermInPartyState && r.written && r.courtApproved && r.courtRecorded &&
    r.courtTransmitted && decide (lastDayOfWait holiday r.received < today) &&
    !r.governorDisapproved.any (fun g => decide (g ≤ lastDayOfWait holiday r.received))

#guard !mayHonor noHolidays { received := date 2026 3 2 } (date 2026 4 1)
#guard mayHonor noHolidays { received := date 2026 3 2 } (date 2026 4 2)
#guard !mayHonor noHolidays { received := date 2026 3 2, governorDisapproved := some (date 2026 4 1) }
  (date 2026 4 2)
#guard mayHonor noHolidays { received := date 2026 3 2, governorDisapproved := some (date 2026 4 2) }
  (date 2026 4 3)
#guard !mayHonor noHolidays { courtApproved := false, received := date 2026 3 2 } (date 2026 4 2)
#guard !mayHonor noHolidays { untriedChargePending := false, received := date 2026 3 2 } (date 2026 4 2)
#guard !mayHonor noHolidays { adjudgedMentallyIll := true, received := date 2026 3 2 } (date 2026 4 2)

/-- Art. IV(b): on receipt the custodial authorities furnish the officer a
certificate, and "simultaneously shall furnish all other officers and appropriate
courts in the receiving state who have lodged detainers" similar certificates and
notices of the request and reasons. -/
def artIVFurnished (toOfficer : Certificate) (othersGotCertificates othersGotNotice
    simultaneously : Bool) : Bool :=
  toOfficer.complete && othersGotCertificates && othersGotNotice && simultaneously

#guard artIVFurnished {} true true true && !artIVFurnished { timeServed := false } true true true
#guard !artIVFurnished {} true true false

/-- Art. IV(c): "trial shall be commenced within 120 days of the arrival of the
prisoner in the receiving state", with continuances as above. `none`: Art. VI(b)
keeps the Article from applying. -/
def artIVLastDay (holiday : Holidays) (adjudgedMentallyIll : Bool) (arrived : Day) (unableDays : Nat)
    (cs : List Continuance) : Option Day :=
  if remediesApply adjudgedMentallyIll then
    some (withContinuances (lastDay holiday arrived 120 unableDays) cs)
  else none

#guard artIVLastDay noHolidays false (date 2026 6 1) 0 [] == some (date 2026 9 29)
#guard artIVLastDay noHolidays true (date 2026 6 1) 0 [] == none

/-- Art. IV(d): delivery "may not be opposed or denied on the ground that the
executing authority of the sending state has not affirmatively consented to or
ordered such delivery". Other grounds of contest are untouched. -/
inductive Ground where
  | noAffirmativeConsent | otherGround
  deriving DecidableEq, Repr

def groundBarred (g : Ground) : Bool := g == .noAffirmativeConsent

#guard groundBarred .noAffirmativeConsent && !groundBarred .otherGround

/-! ### Art. V: temporary custody and dismissal -/

/-- Art. V(a): the sending state "shall offer to deliver temporary custody"; on a
prisoner's request the offer "shall accompany the written notice". -/
def offerInOrder (offered prisonerRequested accompaniesNotice : Bool) : Bool :=
  offered && (!prisonerRequested || accompaniesNotice)

inductive Arrangement where
  | temporaryCustody
  /-- "the prisoner's presence in federal custody at the place of trial" -/
  | federalCustodyAtTrial
  deriving DecidableEq, Repr

/-- Art. V(a): for a federal prisoner, either arrangement, "whichever ... may be
approved by the custodian"; otherwise temporary custody. -/
def arrangementAllowed (federalPrisoner custodianApproves : Bool) : Arrangement → Bool
  | .temporaryCustody => !federalPrisoner || custodianApproves
  | .federalCustodyAtTrial => federalPrisoner && custodianApproves

/-- Art. V(b): the accepting officer "shall present the following upon demand":
identification and evidence of authority, and "a duly certified copy of the
indictment, information, or complaint". With no demand, nothing is owed. -/
def presentationOk (demanded identificationAndAuthority certifiedCopy : Bool) : Bool :=
  !demanded || (identificationAndAuthority && certifiedCopy)

#guard !offerInOrder true true false && offerInOrder true false false
#guard arrangementAllowed true true .federalCustodyAtTrial && !arrangementAllowed false true .federalCustodyAtTrial
#guard !presentationOk true true false && presentationOk true true true
#guard presentationOk false false false

/-- A prisoner's request under Art. III that has been delivered. -/
structure PrisonerRequest where
  /-- The day the prisoner executed it. Art. III(f) -/
  executed : Day
  /-- The day Art. III's 180 days run from (`requestStart`). -/
  start : Day
  deriving DecidableEq, Repr

/-- One charge on which a detainer is lodged, as Art. V(c) looks at it. -/
structure Case where
  /-- Art. VI(b). -/
  adjudgedMentallyIll : Bool := false
  /-- "the appropriate authority shall refuse or fail to accept temporary
  custody". -/
  custodyRefusedOrNotAccepted : Bool := false
  /-- The prisoner's request, if he made one. -/
  requested : Option PrisonerRequest := none
  /-- The day he escaped from custody, if he did. Art. III(f) -/
  escaped : Option Day := none
  /-- The officer asked for temporary custody under Art. IV, whether or not the
  prisoner has arrived. -/
  requestedUnderIV : Bool := false
  /-- The day he arrived in the receiving state on the officer's request under
  Art. IV. -/
  arrivedUnderIV : Option Day := none
  /-- The day trial was commenced. -/
  trial : Option Day := none
  /-- Days unable to stand trial (Art. VI(a)). -/
  unableDays : Nat := 0
  continuances : List Continuance := []
  /-- The day returned to the original place of imprisonment. -/
  returned : Option Day := none
  deriving DecidableEq, Repr

/-- The period ran out: trial after the last day, or none and that day past. -/
def missed (last : Day) (trial : Option Day) (today : Day) : Bool :=
  match trial with
  | some t => decide (last < t)
  | none => decide (last < today)

/-- The day the prisoner's 180 days run from, unless Art. III(f) voids the
request. -/
def liveRequest (c : Case) : Option Day :=
  c.requested.bind fun q => if requestVoided q.executed c.escaped then none else some q.start

def missedIII (holiday : Holidays) (c : Case) (today : Day) : Bool :=
  remediesApply c.adjudgedMentallyIll && (liveRequest c).any fun s =>
    missed (withContinuances (lastDay holiday s 180 c.unableDays) c.continuances) c.trial today

def missedIV (holiday : Holidays) (c : Case) (today : Day) : Bool :=
  c.arrivedUnderIV.any fun a =>
    (artIVLastDay holiday c.adjudgedMentallyIll a c.unableDays c.continuances).any fun last =>
      missed last c.trial today

/-- Arts. III(d), IV(e) and V(c): must the "appropriate court" dismiss the charge
"with prejudice" (and any detainer on it cease), as of `today`? The return rule
reaches only a charge "contemplated hereby": one under a live request or under
Art. IV. Art. V(c)'s refusal or failure to accept custody likewise answers a
request under one of those Articles (Art. V(a)), so a request voided by escape
does not carry it. **A choice:** when both Articles were invoked, each period
binds, and missing either is enough (`CaseLaw.bothPeriodsBind`). -/
def mustDismiss (holiday : Holidays) (c : Case) (today : Day) : Bool :=
  remediesApply c.adjudgedMentallyIll &&
    ((c.custodyRefusedOrNotAccepted &&
        ((liveRequest c).isSome || c.requestedUnderIV || c.arrivedUnderIV.isSome)) ||
      missedIII holiday c today || missedIV holiday c today ||
      (((liveRequest c).isSome || c.arrivedUnderIV.isSome) && returnedUntried c.returned c.trial))

/-- A request executed and delivered on Monday 2 March 2026. -/
def marchRequest : PrisonerRequest := { executed := date 2026 3 2, start := date 2026 3 2 }

#guard !mustDismiss noHolidays { requested := some marchRequest } (date 2026 8 31)
#guard mustDismiss noHolidays { requested := some marchRequest } (date 2026 9 1)
#guard !mustDismiss noHolidays { requested := some marchRequest, trial := some (date 2026 8 31) } (date 2027 1 5)
#guard mustDismiss noHolidays { arrivedUnderIV := some (date 2026 6 1), trial := some (date 2026 9 30) }
  (date 2026 9 30)
#guard mustDismiss noHolidays { custodyRefusedOrNotAccepted := true, requestedUnderIV := true }
  (date 2026 3 2)
#guard mustDismiss noHolidays { custodyRefusedOrNotAccepted := true, requested := some marchRequest }
  (date 2026 3 2)
#guard !mustDismiss noHolidays
  { custodyRefusedOrNotAccepted := true, requestedUnderIV := true, adjudgedMentallyIll := true }
  (date 2026 3 2)
#guard !mustDismiss noHolidays
  { custodyRefusedOrNotAccepted := true, requested := some marchRequest,
    escaped := some (date 2026 4 1) }
  (date 2026 4 2)
-- An escape after the request was executed voids it.
#guard !mustDismiss noHolidays { requested := some marchRequest, escaped := some (date 2026 4 1) }
  (date 2026 9 1)
#guard mustDismiss noHolidays { requested := some marchRequest, escaped := some (date 2026 3 1) }
  (date 2026 9 1)
#guard !mustDismiss noHolidays { returned := some (date 2026 5 1) } (date 2026 9 1)

/-- Art. IX(b): "appropriate court" means "a court of record with criminal
jurisdiction". -/
def appropriateCourt (ofRecord criminalJurisdiction : Bool) : Bool := ofRecord && criminalJurisdiction

#guard appropriateCourt true true && !appropriateCourt false true && !appropriateCourt true false

/-- Art. V(d): temporary custody is only for prosecution on the charges that form
the basis of the detainer "or for prosecution on any other charge or charges
arising out of the same transaction". -/
def mayProsecute (basisOfDetainer sameTransaction : Bool) : Bool := basisOfDetainer || sameTransaction

/-- Art. V(d): "Except for his attendance at court and while being transported",
the prisoner is held "in a suitable jail or other facility regularly used for
persons awaiting prosecution". -/
def holdingPlaceOk (atCourtOrInTransit suitableJailOrPretrialFacility : Bool) : Bool :=
  atCourtOrInTransit || suitableJailOrPretrialFacility

#guard mayProsecute false true && !mayProsecute false false
#guard holdingPlaceOk true false && !holdingPlaceOk false false

/-- Art. V(f): time served "shall continue to run but good time shall be earned
by the prisoner only if, and to the extent that, the law and practice of the
jurisdiction which imposed the sentence may allow". Returns days served and good
time. -/
def creditWhileAway (days goodTimeSentencingLawAllows : Nat) : Nat × Nat :=
  (days, goodTimeSentencingLawAllows)

#guard creditWhileAway 90 0 == (90, 0)

inductive Purpose where
  /-- The prosecution for which temporary custody is exercised. -/
  | thePermittedProsecution
  | anythingElse
  deriving DecidableEq, Repr

inductive Custodian where
  | sendingState | receivingState
  deriving DecidableEq, Repr

/-- Art. V(g): "For all purposes other than that for which temporary custody ...
is exercised, the prisoner shall be deemed to remain in the custody of and
subject to the jurisdiction of the sending state". -/
def custodyFor : Purpose → Custodian
  | .thePermittedProsecution => .receivingState
  | .anythingElse => .sendingState

/-- Art. V(h): the state where the charges are pending is responsible and pays
"all costs of transporting, caring for, keeping, and returning the prisoner"
unless a supplementary agreement provides otherwise (`some who`). -/
def costsFallOn (supplementary : Option Custodian) : Custodian :=
  supplementary.getD .receivingState

#guard custodyFor .anythingElse == .sendingState
#guard costsFallOn none == .receivingState && costsFallOn (some .sendingState) == .sendingState

/-- Art. IX(d): a prisoner who "escapes from lawful custody while in another
state as a result of the application of this article shall be punished as though
such escape had occurred within this state". -/
def punishedAsTexasEscape (lawfulCustody inAnotherState becauseOfThisArticle : Bool) : Bool :=
  lawfulCustody && inAnotherState && becauseOfThisArticle

#guard punishedAsTexasEscape true true true && !punishedAsTexasEscape true false true

end Detainers

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CR, "51.05"), (.CR, "51.07"), (.CR, "51.09"), (.CR, "51.13"), (.CR, "51.14"),
   (.GV, "311.002"), (.GV, "311.014")]

#guard citesExist cites

section
open Extradition

/-- **The grade of the crime does not matter to Sec. 2's duty.** -/
theorem sec2_any_crime (a b : Crime) (fled found : Bool) :
    sec2Duty (some a) fled found = sec2Duty (some b) fled found := rfl

/-- **Nothing is recognized without authentication or duplicates.** -/
theorem recognition_needs_authentication (d : Demand) (h : demandRecognized d = true) :
    d.inWriting = true ∧ d.authenticated = true ∧ d.inDuplicate = true := by
  simp only [demandRecognized, Bool.and_eq_true] at h
  exact ⟨h.1.1.1.1, h.1.2, h.2⟩

/-- **Outside Sec. 6, both presence and flight must be alleged.** -/
theorem presence_and_flight_outside_sec6 (d : Demand) (h : demandRecognized d = true)
    (h6 : d.sec6 = false) : d.allegesPresent = true ∧ d.allegesFledAfter = true := by
  simp only [demandRecognized, h6, Bool.false_or, Bool.and_eq_true] at h
  exact h.1.1.1.2

/-- **An unintended result is not reached by Sec. 6**, wherever the act was. -/
theorem unintended_not_sec6 (a : ActPlace) : arisesUnderSec6 a false = false := by
  simp [arisesUnderSec6]

/-- **Two answers for a demand that does not allege flight**: Sec. 3 says it
shall not be recognized, and Sec. 5 reaches a person who left involuntarily. -/
theorem sec3_and_sec5 :
    demandRecognized { allegesFledAfter := false } = false ∧
      sec5MaySurrender true true true = true := by decide

/-- **A justice of the peace who is not an attorney and is untrained never
qualifies**, so cannot clear the way to delivery. -/
theorem untrained_jp_cannot (b : Bool) (a : Appearance)
    (h : a.before = .justiceOfPeace b false false) : mayDeliver a = false := by
  simp [mayDeliver, h, mayPerform]

/-- **A warrant never outlives its year.** -/
theorem warrant_dead_after_a_year (w : GovernorsWarrant) (today : Day) (f : Bool)
    (h : lastDayToExecute w.issued < today) : mayArrestUnder w today f = false := by
  have h' : ¬ today ≤ lastDayToExecute w.issued := by
    simp only [Day.le_def, Day.lt_def] at *; omega
  simp [mayArrestUnder, h']

/-- **Thirty days and then sixty are ninety**, the cap art. 51.05 puts on holding
or bailing a fugitive under this title (art. 51.07 discharges after ninety), when
a further period runs from the end of the first (`CaseLaw.furtherPeriodAnchor`). -/
theorem commitment_within_ninety (committed first second : Day)
    (h1 : commitmentTermOk committed first = true) (h2 : recommitTermOk first second = true) :
    second ≤ committed.plus 90 := by
  simp only [commitmentTermOk, recommitTermOk, decide_eq_true_eq, Day.le_def, Day.plus] at *; omega

/-- **But a new bond taken late can pass ninety days** from a commitment of 2
March: Sec. 17 counts its sixty days from the new bond, while art. 51.05 says
ninety. -/
theorem late_new_bond_passes_ninety :
    newBondTermOk (date 2026 4 10) (date 2026 6 9) = true ∧
      ¬ date 2026 6 9 ≤ (date 2026 3 2).plus 90 := by decide

/-- **Nothing is open to the judge until the time has run.** -/
theorem no_sec17_action_early (today expires : Day) (a : Option Day) (e : Bool)
    (p : Option MaxPenalty) (h : today ≤ expires) : sec17Actions today expires a e p = [] := by
  simp [sec17Actions, h]

/-- **No new bail where Sec. 16 allows none.** -/
theorem no_new_bail_where_none_allowed (today expires : Day) (a : Option Day) (e : Bool)
    (p : Option MaxPenalty) (h : mayAdmitToBail p = false) :
    Sec17Action.takeBailAgain ∉ sec17Actions today expires a e p := by
  unfold sec17Actions
  split
  · simp
  · split <;> simp [h]

/-- **Two county rules for a person brought back.** A prosecution moved from
county 101, where the offense was committed, to county 57: Sec. 22 allows county
57; art. 51.09 names only the sheriff of county 101. -/
theorem return_county_two_rules :
    sec22County 101 (some 57) 57 = true ∧ art51_09County 101 57 = false := by decide

/-- **The requisition does not limit what Texas may try.** -/
theorem no_specialty (charged a b : Bool) : mayTryInTexas charged a = mayTryInTexas charged b := rfl

end

section
open Detainers

/-- **A continuance never shortens the time.** -/
theorem continued_not_earlier (last : Day) (c : Continuance) : last ≤ continued last c := by
  unfold continued; split
  · exact Day.le_later _ _
  · exact Nat.le_refl _

/-- **The period is never shorter than its number of days**: tolling and
§ 311.014(b) only lengthen it. -/
theorem lastDay_not_early (holiday : Holidays) (start : Day) (days unable : Nat) :
    start.plus days ≤ lastDay holiday start days unable := by
  have h := Day.le_rollPast (fun x => isWeekend x || holiday x) (start.plus (days + unable)) 31
  simp only [lastDay, carried, Day.le_def, Day.plus] at *; omega

/-- **The agreement gives nothing to a person adjudged mentally ill.** -/
theorem mentally_ill_no_dismissal (holiday : Holidays) (c : Case) (today : Day)
    (h : c.adjudgedMentallyIll = true) : mustDismiss holiday c today = false := by
  simp [mustDismiss, remediesApply, h]

/-- **A return before trial forfeits the charge**, however much of the 180 or 120
days was left. -/
theorem return_before_trial_dismisses (holiday : Holidays) (c : Case) (today r a : Day)
    (h : c.adjudgedMentallyIll = false) (hiv : c.arrivedUnderIV = some a) (hr : c.returned = some r)
    (ht : c.trial = none) : mustDismiss holiday c today = true := by
  simp [mustDismiss, remediesApply, h, returnedUntried, hiv, hr, ht]

/-- **The two periods can disagree.** The request was delivered 2 March, so the
180 days end Monday 31 August, and trial is on that day. With the prisoner
arriving on the prosecutor's request 1 June (120th day 29 September) neither
period is missed. Had he arrived 1 April (120th day 30 July), the 180 days would
still be met but the 120 missed, and `mustDismiss` dismisses. -/
theorem two_periods_two_answers :
    let c : Case :=
      { requested := some marchRequest, arrivedUnderIV := some (date 2026 6 1),
        trial := some (date 2026 8 31) }
    let late : Case := { c with arrivedUnderIV := some (date 2026 4 1) }
    mustDismiss noHolidays c (date 2026 8 31) = false ∧
      missedIII noHolidays late (date 2026 8 31) = false ∧
      missedIV noHolidays late (date 2026 8 31) = true ∧
      mustDismiss noHolidays late (date 2026 8 31) = true := by decide +kernel

end

namespace CaseLaw

/-- `chargingPaperOk`. -/
def warrantCopyScope : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "Art. 51.13, Sec. 3 lists an indictment, an information and a magistrate's affidavit, \
    'together with a copy of any warrant which issued thereupon'. Is the warrant copy required with \
    an indictment or information, or only with the magistrate's affidavit?"
  assumed := "With any of the three, whenever a warrant issued on it."

theorem warrantCopyScope_settled : Settled warrantCopyScope := sorry

/-- `demandRecognized`. -/
def duplicateConditionsRecognition : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "Sec. 3's proviso requires the copies 'in duplicate, one complete set of such \
    instruments to be delivered to the defendant or to his attorney'. Does a demand without \
    duplicates, or a failure to deliver the defendant's set, defeat the demand?"
  assumed := "The duplicate is a condition of recognition; delivery of the defendant's set is not."

theorem duplicateConditionsRecognition_settled : Settled duplicateConditionsRecognition := sorry

/-- `sec5MaySurrender`, `demandRecognized`. -/
def involuntaryDepartureAllegation : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "Sec. 3 requires a demand to allege that the accused 'fled from the State', excepting \
    only cases under Section 6. Sec. 5 allows surrender of a person who left the demanding State \
    involuntarily. Must a demand under Sec. 5 allege flight?"
  assumed := "No: sec5MaySurrender asks for a demand and the charge, not Sec. 3's allegations."

theorem involuntaryDepartureAllegation_settled : Settled involuntaryDepartureAllegation := sorry

/-- `sec13WarrantDue`. -/
def believedInStateScope : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "In Sec. 13's second route, does 'and is believed to be in this State' qualify every \
    complaint on an out-of-state affidavit, or only one alleging a conviction and escape or breach?"
  assumed := "Every complaint on an out-of-state affidavit."

theorem believedInStateScope_settled : Settled believedInStateScope := sorry

/-- `mayDeliver`. -/
def deliveryWaitsForWrit : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "Sec. 10(a) bars delivery only until the person has been taken before a judge or \
    justice and informed, and separately gives time to apply for habeas corpus. May he be \
    delivered while that time runs or the writ is pending?"
  assumed := "No: delivery waits until the time runs unused or the writ is denied."

theorem deliveryWaitsForWrit_settled : Settled deliveryWaitsForWrit := sorry

/-- `mayConfinePassingThrough`. -/
def throughTravelAfterWaiver : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "Sec. 12 covers a prisoner delivered after waiving extradition, but asks the agent \
    for written evidence that he is transporting the prisoner 'after a requisition'. What must an \
    agent show when the prisoner waived and no requisition was made?"
  assumed := "Evidence of a requisition is still required."

theorem throughTravelAfterWaiver_settled : Settled throughTravelAfterWaiver := sorry

/-- `mayArrestWithoutWarrant`. -/
def warrantlessAfterConviction : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "Sec. 14 allows arrest without a warrant on reasonable information that the accused \
    'stands charged' with a serious crime. Does it reach a person convicted elsewhere who escaped \
    or broke parole?"
  assumed := "Only if he still stands charged; the section does not name convicted persons."

theorem warrantlessAfterConviction_settled : Settled warrantlessAfterConviction := sorry

/-- `sec17Actions`. -/
def oneExtensionOnly : OpenQuestion where
  sections := [(.CR, "51.13"), (.CR, "51.05")]
  question := "Sec. 17 lets the judge recommit 'for a further period not to exceed sixty days'. \
    May he do so more than once?"
  assumed := "No: one further period, after which only discharge remains."

theorem oneExtensionOnly_settled : Settled oneExtensionOnly := sorry

/-- `recommitTermOk`, `commitment_within_ninety`. -/
def furtherPeriodAnchor : OpenQuestion where
  sections := [(.CR, "51.13"), (.CR, "51.05")]
  question := "Sec. 17 lets the judge recommit 'for a further period not to exceed sixty days' and \
    says from when only for a new bond. Do the sixty days of a recommitment run from the end of the \
    first period or from the order?"
  assumed := "From the end of the first period."

theorem furtherPeriodAnchor_settled : Settled furtherPeriodAnchor := sorry

/-- `sec17Actions`, `late_new_bond_passes_ninety`. -/
def ninetyDayDischarge : OpenQuestion where
  sections := [(.CR, "51.13"), (.CR, "51.05"), (.CR, "51.07")]
  question := "Art. 51.07 discharges a fugitive not arrested under the Governor's warrant within \
    ninety days of his commitment or bail, and art. 51.05 bars commitment or bail for longer. Do \
    they limit what Sec. 17 of art. 51.13 allows?"
  assumed := "sec17Actions and newBondTermOk do not apply the ninety days."

theorem ninetyDayDischarge_settled : Settled ninetyDayDischarge := sorry

/-- `commitmentTermOk`, `recommitTermOk`, `newBondTermOk`. -/
def confinementPeriodsNotCarried : OpenQuestion where
  sections := [(.CR, "51.13"), (.GV, "311.002"), (.GV, "311.014")]
  question := "Does a 30-day or 60-day time of commitment or bond under Secs. 15 and 17 that ends \
    on a weekend or legal holiday run on to the next business day?"
  assumed := "No: it limits how long the State may hold, and is not extended."

theorem confinementPeriodsNotCarried_settled : Settled confinementPeriodsNotCarried := sorry

/-- `lastDayToExecute`. -/
def warrantAnniversary : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "A Governor's warrant expires 'when not executed within one year from the date \
    thereof'. May it be executed on the anniversary, and does a weekend extend the year?"
  assumed := "The anniversary is the last day, and a weekend does not extend it."

theorem warrantAnniversary_settled : Settled warrantAnniversary := sorry

/-- `applicationComplete`. -/
def motionIsAnApplication : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "Sec. 23, subd. 3 requires 'The application' to be verified, duplicated and \
    accompanied by certified copies. Does it govern the State's attorney's 'written motion' of \
    subd. 1?"
  assumed := "Yes: the motion is an application for a requisition."

theorem motionIsAnApplication_settled : Settled motionIsAnApplication := sorry

/-- `immuneFromService`. -/
def immunityAfterDismissal : OpenQuestion where
  sections := [(.CR, "51.13")]
  question := "Sec. 25's immunity from civil process lasts until conviction or, if acquitted, until \
    a reasonable opportunity to return. Does it end when the charge is dismissed?"
  assumed := "Not by the words: dismissal is neither event."

theorem immunityAfterDismissal_settled : Settled immunityAfterDismissal := sorry

/-- `carried`, `lastDay`, `lastDayOfWait`. -/
def weekendExtendsDetainerPeriods : OpenQuestion where
  sections := [(.CR, "51.14"), (.GV, "311.014")]
  question := "Does Gov't Code § 311.014(b) carry the 180-day, 120-day and 30-day periods of the \
    Agreement past a weekend or legal holiday?"
  assumed := "Yes."

theorem weekendExtendsDetainerPeriods_settled : Settled weekendExtendsDetainerPeriods := sorry

/-- `requestStart`, a request the custodian forwards. -/
def certificateAndClock : OpenQuestion where
  sections := [(.CR, "51.14")]
  question := "Art. III(a) says the request 'shall be accompanied by a certificate' of the \
    custodian, and Art. III(b) has the custodian forward the two together. Where the prisoner \
    gave his request to the custodian and it reaches the prosecutor and court without the \
    certificate, do the 180 days run?"
  assumed := "Yes: on a request forwarded by the custodian the period runs from delivery of the \
    notice and request, with or without the certificate. How the custodian mailed it is not \
    asked either."

theorem certificateAndClock_settled : Settled certificateAndClock := sorry

/-- `requestStart`, `Route.direct`. -/
def directRequestAllowed : OpenQuestion where
  sections := [(.CR, "51.14")]
  question := "Art. III(b) says the prisoner's notice and request 'shall be given or sent by the \
    prisoner' to the official having custody of him, who forwards them. Does a request that the \
    prisoner or his counsel sends straight to the prosecutor and court start the 180 days at all?"
  assumed := "Yes, if it carries the complete certificate and goes by registered or certified mail, \
    return receipt requested. Huff v. State, 467 S.W.3d 11, reports that several courts of appeals \
    have allowed direct delivery, but only assumed it without deciding."

theorem directRequestAllowed_settled : Settled directRequestAllowed := sorry

/-- `Request.directFormMet`, `requestStart`. -/
def directRequestRequirements : OpenQuestion where
  sections := [(.CR, "51.14")]
  question := "Where the prisoner or his counsel sends the request straight to the prosecutor and \
    court, do the 180 days begin without the custodian's certificate and its information, or \
    without registered or certified mail, return receipt requested?"
  assumed := "No: both are needed before the period begins."

def directRequestRequirements_ruling : Ruling directRequestRequirements where
  citation := "Huff v. State, 467 S.W.3d 11 (Tex. App.—San Antonio 2015)"
  opinion := 3082607
  court := .appeals
  words := "If the prisoner or his authorized counsel does not include the certificate with the \
    necessary information, or fails to send the request by registered or certified mail, \
    return receipt requested, the 180-day period does not begin to run"
  holding := "No. When the prisoner or counsel sends the request straight to the prosecutor and court, \
    the 180 days do not begin without the certificate and its information, or without \
    registered or certified mail, return receipt requested. The court assumed, without deciding, \
    that a request may be sent that way at all."
  changed := true
  currency := "Art. 51.14 is unchanged since its 1975 enactment."

/-- `continued`. -/
def continuanceAfterExpiry : OpenQuestion where
  sections := [(.CR, "51.14")]
  question := "May a good-cause continuance granted after the 180 or 120 days have run keep the \
    charge alive?"
  assumed := "No: it must be granted while the period still runs."

theorem continuanceAfterExpiry_settled : Settled continuanceAfterExpiry := sorry

/-- `continued`. -/
def continuanceAbsorbsTolling : OpenQuestion where
  sections := [(.CR, "51.14")]
  question := "Art. VI(a) tolls the periods while the prisoner is unable to stand trial, and a \
    continuance may put trial off to a later day. Are days of inability added to that day?"
  assumed := "No: the later of the extended last day and the day trial is put off to governs."

theorem continuanceAbsorbsTolling_settled : Settled continuanceAbsorbsTolling := sorry

/-- `requestVoided`. -/
def escapeOnDayOfExecution : OpenQuestion where
  sections := [(.CR, "51.14")]
  question := "Art. III(f) voids the request on an escape 'subsequent to his execution' of it. Where \
    only the days are known, does an escape on the day of execution void it?"
  assumed := "Yes."

theorem escapeOnDayOfExecution_settled : Settled escapeOnDayOfExecution := sorry

/-- `returnedUntried`. -/
def trialOnDayOfReturn : OpenQuestion where
  sections := [(.CR, "51.14")]
  question := "A charge is dismissed if trial is not had 'prior to' the prisoner's return. Where \
    only the days are known, was a trial on the day of return prior to it?"
  assumed := "Yes."

theorem trialOnDayOfReturn_settled : Settled trialOnDayOfReturn := sorry

/-- `Continuance.proper`. -/
def goodCauseOnRecord : OpenQuestion where
  sections := [(.CR, "51.14")]
  question := "Good cause for a continuance must be shown 'in open court'. Does the Agreement also \
    put on the trial court a duty to have the showing recorded?"
  assumed := "No: Continuance.proper asks for no record."

theorem goodCauseOnRecord_settled : Settled goodCauseOnRecord := sorry

/-- `mustDismiss`. -/
def bothPeriodsBind : OpenQuestion where
  sections := [(.CR, "51.14")]
  question := "When the prisoner has requested final disposition and the prosecutor has also \
    obtained him under Article IV, must trial meet both the 180-day and the 120-day periods?"
  assumed := "Yes: missing either requires dismissal."

theorem bothPeriodsBind_settled : Settled bothPeriodsBind := sorry

end CaseLaw

end TxLaw.Rules.CR.ExtraditionAndDetainers
