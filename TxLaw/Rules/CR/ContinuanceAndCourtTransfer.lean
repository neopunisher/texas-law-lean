import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure: transfer of indictments to inferior courts, and continuances

Arts. 21.26–21.30 and ch. 29 (arts. 29.01–29.14), with arts. 4.05–4.07, 4.11 and
4.14 for which court has jurisdiction, from the official text, current through
2025. Gov't Code § 26.045 is set beside art. 4.07. Gov't Code § 29.003(b) is
given effect together with art. 4.14(b): it expressly grants the municipal court
jurisdiction on city property in the extraterritorial jurisdiction, which art.
4.14(b) does not name but does not exclude either.

**Modelled.** When a district judge must transfer an indictment, to which court,
the clerk's duty and the costs (21.26–21.29); the re-transfer of a case sent to a
court without jurisdiction (21.30); continuance by operation of law, by
agreement and for cause (29.01–29.03); the continuance and the recess for a
religious holy day (29.011, 29.012); insufficient notice (29.035); what a
motion for an absent witness must state (29.04–29.07); the oath (29.08); the
controverting oath, hearing and argument (29.09–29.11); bail (29.12);
continuance after trial begins (29.13); and victims (29.14), with its 2009 text
for motions considered before 1 September 2025.

**Not modelled.** Transfers from county court under art. 4.17 (only cited as a
source of district jurisdiction); jurisdiction a special statute or the
Government Code gives a particular court or takes from it, county courts at law
included, and notably § 26.045(c), under which a county court in a county with a
criminal district court has no criminal jurisdiction (subject to (d) and (f));
whether art. 29.09's denial can be raised against an affidavit that art.
29.011(d) or 29.012(d) makes proof of its facts; which precinct or city a
justice or municipal court serves beyond the facts asked here; the timing of
pretrial motions (art. 28.01, which art. 29.035 overrides); legislative
continuances (Civ. Prac. & Rem. Code § 30.003); the text of art. 29.08 before 1
September 1981 (the defendant's own oath); preserving a denied continuance for
appeal and the harm an appellant must show, which are rules of the courts and
not of these articles. What is "sufficient cause", "good cause", "material",
"diligence" (beyond the subpoena rule), "as soon as practicable" and "without
delay" are findings. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.ContinuanceAndCourtTransfer

/-! ## Which court has jurisdiction (arts. 4.05–4.07, 4.11, 4.14) -/

/-- What the jurisdiction articles ask about the offense an indictment charges. -/
structure Offense where
  felony : Bool
  /-- Art. 4.05: a misdemeanor "involving official misconduct". -/
  officialMisconduct : Bool := false
  /-- Confinement or imprisonment is an authorized sanction. -/
  confinement : Bool := false
  /-- The largest fine the offense authorizes. -/
  maxFine : Cents
  /-- Art. 4.14(b)(1): arose within the municipality's territorial limits. -/
  inMunicipality : Bool := false
  /-- Art. 4.14(b)(2): arises "under Chapter 106, Alcoholic Beverage Code". -/
  chapter106 : Bool := false
  /-- Gov't Code § 29.003(b): arose on "property owned by the municipality located
  in the municipality's extraterritorial jurisdiction". -/
  onCityPropertyInETJ : Bool := false
  deriving DecidableEq, Repr

/-- The trial courts these articles name. -/
inductive TrialCourt where
  | district | county | justice | municipal
  deriving DecidableEq, Repr

/-- Art. 4.05, as to an indictment filed there: "criminal cases of the grade of
felony, of all misdemeanors involving official misconduct". (Cases transferred
under art. 4.17 arrive after filing elsewhere.) -/
def districtJurisdiction (o : Offense) : Bool := o.felony || o.officialMisconduct

/-- Art. 4.06: "Upon the trial of a felony case, the court shall hear and
determine the case as to any grade of offense included in the indictment,
whether the proof shows a felony or a misdemeanor." `included`: the grade the
proof shows is one the indictment includes. So an included misdemeanor is not
transferred out of a felony case (`included_misdemeanor_stays`). -/
def determinesGrade_4_06 (indicted : Offense) (included : Bool) : Bool := indicted.felony && included

/-- Art. 4.11(a): "(1) punishable by fine only or punishable by: (A) a fine; and
(B) as authorized by statute, a sanction not consisting of confinement or
imprisonment; or (2) arising under Chapter 106, Alcoholic Beverage Code, that do
not include confinement as an authorized sanction." Both heads come to a
misdemeanor with no confinement, so (2) needs no fact of its own here. -/
def justiceJurisdiction (o : Offense) : Bool := !o.felony && !o.confinement

/-- Art. 4.07: "all misdemeanors of which exclusive original jurisdiction is not
given to the justice court, and when the fine to be imposed shall exceed five
hundred dollars." **A choice:** the words after "and" do not cut down the first
class. A misdemeanor the justice court cannot take (one with confinement) is the
county court's whatever its fine (`CaseLaw.confinementLowFineInCountyCourt`); a
fine-only one is the county court's only if its fine can be more than $500
(`CaseLaw.fineOnlyInCountyCourt`). An official-misconduct misdemeanor is within
these words too: art. 4.05 does not make the district court's jurisdiction of it
exclusive. -/
def countyJurisdiction (o : Offense) : Bool :=
  !o.felony && (!justiceJurisdiction o || 500_00 < o.maxFine)

/-- Art. 4.07 with "when the fine to be imposed shall exceed five hundred
dollars" asked of every misdemeanor. Not the reading used; kept to show what it
does (`literal_4_07_leaves_no_court`). Gov't Code § 26.045(a) likewise leaves
"cases in which the highest fine that may be imposed is $500 or less" out of the
county court's exclusive jurisdiction. -/
def countyJurisdictionLiterally (o : Offense) : Bool := !o.felony && 500_00 < o.maxFine

/-- Art. 4.14(b), for a state-law offense: concurrent with the justice court
over cases that "(1) arise within the territorial limits of the municipality and
are punishable by fine only ... or (2) arise under Chapter 106, Alcoholic
Beverage Code, and do not include confinement as an authorized sanction".
Ordinance cases, which are not indicted, are left out. **A choice:** "within the
territorial limits" is written into head (1) only, and is not carried into head
(2); Gov't Code § 29.003(b) asks it of both (`municipal_29_003b`,
`CaseLaw.chapter106OutsideCity`).

Gov't Code § 29.003(b) also grants such cases that arise on "property owned by
the municipality located in the municipality's extraterritorial jurisdiction".
Art. 4.14(b) does not name that property, but it does not say "only" either, so
the two do not conflict and both grants are given effect. -/
def municipalJurisdiction (o : Offense) : Bool :=
  justiceJurisdiction o && (o.inMunicipality || o.onCityPropertyInETJ || o.chapter106)

/-- Gov't Code § 29.003(b): cases "that arise within the municipality's
territorial limits or property owned by the municipality located in the
municipality's extraterritorial jurisdiction and that: (1) are punishable only
by a fine ... or (2) arise under Chapter 106 ... and do not include
confinement". This is that subsection's grant alone; `municipalJurisdiction`
takes in all of it (`municipal_29_003b_reached`) and art. 4.14(b)(2) besides. -/
def municipal_29_003b (o : Offense) : Bool :=
  justiceJurisdiction o && (o.inMunicipality || o.onCityPropertyInETJ)

def hasJurisdiction (c : TrialCourt) (o : Offense) : Bool :=
  match c with
  | .district => districtJurisdiction o
  | .county => countyJurisdiction o
  | .justice => justiceJurisdiction o
  | .municipal => municipalJurisdiction o

def classC : Offense := { felony := false, maxFine := 500_00, inMunicipality := true }
def classB : Offense := { felony := false, confinement := true, maxFine := 2000_00 }

#guard hasJurisdiction .justice classC && hasJurisdiction .municipal classC
#guard !hasJurisdiction .county classC && hasJurisdiction .county { classC with maxFine := 500_01 }
#guard hasJurisdiction .county classB && !hasJurisdiction .justice classB
#guard hasJurisdiction .municipal { felony := false, maxFine := 500_00, chapter106 := true }
#guard !hasJurisdiction .municipal { felony := false, maxFine := 500_00 }
#guard municipal_29_003b { felony := false, maxFine := 500_00, onCityPropertyInETJ := true }
-- A fine-only offense on city property in the extraterritorial jurisdiction.
#guard hasJurisdiction .municipal { felony := false, maxFine := 500_00, onCityPropertyInETJ := true }
#guard !hasJurisdiction .municipal { classB with onCityPropertyInETJ := true }
#guard determinesGrade_4_06 { felony := true, maxFine := 10000_00 } true
#guard !determinesGrade_4_06 classB true

/-! ## Art. 21.26: the order transferring the case -/

/-- "Upon the filing of an indictment in the district court which charges an
offense over which such court has no jurisdiction, the judge of such court shall
make an order transferring the same". -/
def mustTransfer (o : Offense) : Bool := !districtJurisdiction o

/-- "stating in such order the cause transferred and to what court transferred" -/
def transferOrderComplete (statesCause statesCourt : Bool) : Bool := statesCause && statesCourt

#guard mustTransfer classB && !mustTransfer { classB with officialMisconduct := true }
#guard !transferOrderComplete true false

/-! ## Art. 21.27: which justice -/

inductive JusticeSeat where
  /-- "a justice in said town or city" where the offense was committed -/
  | inTownOfOffense
  /-- "a justice of the peace at the county seat" -/
  | countySeat
  /-- "a justice of the precinct in which the same can be most conveniently
  tried" -/
  | convenientPrecinct
  deriving DecidableEq, Repr

structure Place where
  /-- It "appears to the judge that the offense has been committed in any
  incorporated town or city". -/
  committedInCity : Bool := false
  /-- "if there be one therein" -/
  justiceInThatCity : Bool := false
  deriving DecidableEq, Repr

/-- The justices a cause may go to: the county seat or, "in the discretion of
the judge", the most convenient precinct; but "the cause shall be transferred to
a justice in said town or city, if there be one therein". -/
def justiceSeats (p : Place) : List JusticeSeat :=
  if p.committedInCity && p.justiceInThatCity then [.inTownOfOffense]
  else [.countySeat, .convenientPrecinct]

inductive Destination where
  | county
  | justice (seat : JusticeSeat)
  | municipal
  deriving DecidableEq, Repr

def Destination.court : Destination → TrialCourt
  | .county => .county
  | .justice _ => .justice
  | .municipal => .municipal

/-- May the district judge send this cause there? Art. 21.26: "to such inferior
court as may have jurisdiction". **A choice:** where several inferior courts have
jurisdiction the judge may pick any of them, art. 21.27 limiting only which
justice (`CaseLaw.whichInferiorCourt`). -/
def mayTransferTo (o : Offense) (p : Place) (d : Destination) : Bool :=
  mustTransfer o && hasJurisdiction d.court o &&
    match d with
    | .justice s => (justiceSeats p).contains s
    | _ => true

#guard justiceSeats ⟨true, true⟩ == [.inTownOfOffense]
#guard justiceSeats ⟨true, false⟩ == [.countySeat, .convenientPrecinct]
#guard mayTransferTo classB {} .county && !mayTransferTo classB {} (.justice .countySeat)
#guard !mayTransferTo classC ⟨true, true⟩ (.justice .countySeat)

/-! ## Arts. 21.28 and 21.29: the clerk, the costs, the receiving court -/

/-- What the clerk does on a transfer. -/
structure Delivery where
  /-- "without delay" -/
  withoutDelay : Bool
  /-- "the indictments in all cases transferred" -/
  indictment : Bool
  /-- "together with all the papers relating to each case" -/
  allPapers : Bool
  /-- "to the proper court or justice, as directed in the order of transfer" -/
  toCourtDirected : Bool
  /-- "a certified copy of all the proceedings taken therein in the district
  court" -/
  certifiedProceedings : Bool
  /-- "a bill of the costs that have accrued therein in the district court" -/
  billOfCosts : Bool
  deriving DecidableEq, Repr

/-- Art. 21.28, first sentence. -/
def clerkDutyMet (d : Delivery) : Bool :=
  d.withoutDelay && d.indictment && d.allPapers && d.toCourtDirected && d.certifiedProceedings &&
    d.billOfCosts

/-- "The said costs shall be taxed in the court in which said cause is tried, in
the event of a conviction." -/
def districtCostsTaxed (accrued : Cents) (convicted : Bool) : Cents :=
  if convicted then accrued else 0

/-- Art. 21.29: "entered on the docket of the court to which it is transferred.
All process thereon shall be issued and the defendant tried as if the case had
originated in the court to which it was transferred." -/
inductive ReceivingDuty where
  | enterOnDocket | issueProcessAsOriginal | tryAsOriginal
  deriving DecidableEq, Repr

def receivingDuties : List ReceivingDuty :=
  [.enterOnDocket, .issueProcessAsOriginal, .tryAsOriginal]

#guard clerkDutyMet ⟨true, true, true, true, true, true⟩
#guard !clerkDutyMet ⟨true, true, true, true, true, false⟩
#guard districtCostsTaxed 45_00 true == 45_00 && districtCostsTaxed 45_00 false == 0
#guard receivingDuties.length == 3

/-! ## Art. 21.30: cause improvidently transferred -/

/-- "When a cause has been improvidently transferred to a court which has no
jurisdiction of the same, the court to which it has been transferred shall order
it to be re-transferred". The duty is the receiving court's. -/
def mustRetransfer (receiving : TrialCourt) (o : Offense) : Bool := !hasJurisdiction receiving o

/-- "to the proper court": one that has jurisdiction. The "same proceedings"
follow as on the original transfer (arts. 21.28, 21.29). -/
def properOnRetransfer (to_ : TrialCourt) (o : Offense) : Bool := hasJurisdiction to_ o

/-- "the defendant and the witnesses shall be held bound to appear before the
court to which the case has been re-transferred, the same as they were bound to
appear before the court so transferring the same." -/
def boundToAppearAfter (boundBefore : Bool) : Bool := boundBefore

#guard mustRetransfer .justice classB && !mustRetransfer .county classB
#guard properOnRetransfer .district { felony := true, confinement := true, maxFine := 10000_00 }
#guard boundToAppearAfter true && !boundToAppearAfter false

/-! ## Art. 29.01: continued by operation of law -/

inductive Defendant where
  | individual (arrested : Bool)
  /-- "A defendant corporation or association" -/
  | entity (summonsServed : Bool)
  deriving DecidableEq, Repr

/-- "(1) The individual defendant has not been arrested; (2) A defendant
corporation or association has not been served with summons; or (3) There is not
sufficient time for trial at that term of court." -/
def continuedByLaw (d : Defendant) (sufficientTimeThisTerm : Bool) : Bool :=
  (match d with
    | .individual arrested => !arrested
    | .entity served => !served) || !sufficientTimeThisTerm

#guard continuedByLaw (.individual false) true && continuedByLaw (.entity false) true
#guard continuedByLaw (.individual true) false && !continuedByLaw (.individual true) true

/-! ## Arts. 29.02 and 29.03: by agreement, and for cause -/

/-- "A continuance may be only for as long as is necessary." (29.02 and 29.03) -/
def lengthAllowed (grantedDays necessaryDays : Nat) : Bool := grantedDays ≤ necessaryDays

/-- Art. 29.02: "by consent of the parties thereto, in open court, at any time
on a showing of good cause". **A choice:** no written or sworn motion is needed
(`CaseLaw.agreedNeedsNoSwornMotion`). -/
def mayContinueByAgreement (stateConsents defendantConsents inOpenCourt goodCause : Bool) : Bool :=
  stateConsents && defendantConsents && inOpenCourt && goodCause

/-- Art. 29.08's oath. -/
inductive Oath where
  | unsworn
  /-- Sworn to; by a person who does or does not have "personal knowledge of the
  facts relied on for the continuance". -/
  | sworn (personalKnowledge : Bool)
  deriving DecidableEq, Repr

/-- Art. 29.08: "All motions for continuance must be sworn to by a person having
personal knowledge of the facts relied on for the continuance." Any such person,
not only the party. -/
def swornAsRequired : Oath → Bool
  | .sworn true => true
  | _ => false

structure Motion where
  written : Bool
  oath : Oath
  /-- "which cause shall be fully set forth in the motion" -/
  causeFullySetForth : Bool
  deriving DecidableEq, Repr

/-- Arts. 29.03 and 29.08: "may be continued on the written motion of the State
or of the defendant, upon sufficient cause shown". `true` is permission, not a
duty. -/
def mayContinueForCause (m : Motion) (sufficientCause : Bool) : Bool :=
  m.written && swornAsRequired m.oath && m.causeFullySetForth && sufficientCause

#guard mayContinueByAgreement true true true true && !mayContinueByAgreement true false true true
#guard mayContinueForCause ⟨true, .sworn true, true⟩ true
#guard !mayContinueForCause ⟨false, .sworn true, true⟩ true
#guard !mayContinueForCause ⟨true, .sworn false, true⟩ true
#guard !mayContinueForCause ⟨true, .unsworn, true⟩ true
#guard lengthAllowed 7 7 && !lengthAllowed 8 7

/-! ## Arts. 29.011 and 29.012: religious holy days -/

/-- The day in question, as 29.011(a) and 29.012(a) define it. -/
structure HolyDay where
  /-- "an organization that meets the standards" of "Section 11.20, Tax Code" -/
  qualifyingOrganization : Bool
  /-- its tenets "prohibit its members from participating in secular activities,
  such as court proceedings" on this day -/
  tenetsProhibit : Bool
  deriving DecidableEq, Repr

/-- "Religious holy day", (a)(2) of both articles. -/
def isReligiousHolyDay (d : HolyDay) : Bool := d.qualifyingOrganization && d.tenetsProhibit

/-- The affidavit of 29.011(c) or 29.012(c). -/
structure HolyDayAffidavit where
  /-- "(1) the grounds for the continuance" (for a juror, "the recess") -/
  statesGrounds : Bool
  /-- "(2) that the person holds religious beliefs that prohibit him from taking
  part in a court proceeding on the day" -/
  statesBeliefs : Bool
  deriving DecidableEq, Repr

def affidavitComplete (a : HolyDayAffidavit) : Bool := a.statesGrounds && a.statesBeliefs

/-- 29.011(d) and 29.012(d): the affidavit "is proof of the facts stated and need
not be corroborated". Is a fact proved, as far as these subsections go? -/
def affidavitProves (statedInAffidavit _corroborated : Bool) : Bool := statedInAffidavit

/-- Who is required to appear on the day. -/
inductive Appearer where
  | defendant
  /-- "an attorney representing the defendant" -/
  | defenseAttorney
  /-- "an attorney representing the state" -/
  | stateAttorney
  /-- anyone else, a witness for example -/
  | other
  deriving DecidableEq, Repr

structure HolyDayRequest where
  who : Appearer
  /-- "required to appear at a court proceeding on" the day -/
  requiredToAppear : Bool
  day : HolyDay
  /-- "observed by the person" -/
  observedByPerson : Bool
  /-- The affidavit filed with the court, if one was. -/
  affidavit : Option HolyDayAffidavit
  deriving DecidableEq, Repr

/-- Art. 29.011(b)–(c): "the court shall continue the action". "A defendant or
attorney seeking a continuance must file with the court an affidavit". No cause
is weighed, and neither the notice of art. 29.035 nor a motion for an absent
witness is asked about. -/
def mustContinueForHolyDay (r : HolyDayRequest) : Bool :=
  r.who != .other && r.requiredToAppear && isReligiousHolyDay r.day && r.observedByPerson &&
    r.affidavit.any affidavitComplete

structure JurorRequest where
  /-- the juror "is required to appear at a court proceeding on" the day -/
  requiredToAppear : Bool
  day : HolyDay
  /-- "observed by the juror" -/
  observedByJuror : Bool
  affidavit : Option HolyDayAffidavit
  /-- The affidavit was filed "before the final selection of the jury". -/
  filedBeforeFinalSelection : Bool
  deriving DecidableEq, Repr

/-- Art. 29.012(b)–(c): "the court or the court's designee shall recess the
criminal action". -/
def mustRecessForJuror (r : JurorRequest) : Bool :=
  r.requiredToAppear && isReligiousHolyDay r.day && r.observedByJuror &&
    r.affidavit.any affidavitComplete && r.filedBeforeFinalSelection

/-- "until the next day the court is in session after the conclusion of the holy
day". `holyDayEnds` is the last calendar day of the holy day; the search looks a
year ahead at most. -/
def recessUntil (inSession : Day → Bool) (holyDayEnds : Day) : Day :=
  (holyDayEnds.plus 1).rollPast (fun d => !inSession d) 366

def observedDay : HolyDay := ⟨true, true⟩
def defenseHolyDay : HolyDayRequest :=
  ⟨.defenseAttorney, true, observedDay, true, some ⟨true, true⟩⟩

#guard mustContinueForHolyDay defenseHolyDay
#guard mustContinueForHolyDay { defenseHolyDay with who := .stateAttorney }
#guard !mustContinueForHolyDay { defenseHolyDay with who := .other }
#guard !mustContinueForHolyDay { defenseHolyDay with affidavit := none }
#guard !mustContinueForHolyDay { defenseHolyDay with affidavit := some ⟨true, false⟩ }
#guard !mustContinueForHolyDay { defenseHolyDay with day := ⟨false, true⟩ }
#guard affidavitProves true false && !affidavitProves false true
#guard mustRecessForJuror ⟨true, observedDay, true, some ⟨true, true⟩, true⟩
#guard !mustRecessForJuror ⟨true, observedDay, true, some ⟨true, true⟩, false⟩
-- A holy day ending Friday 15 January 2027: a court that sits on weekdays resumes Monday.
#guard recessUntil (fun d => !isWeekend d) (date 2027 1 15) == date 2027 1 18

/-! ## Art. 29.035: insufficient notice of hearing or trial -/

structure Setting where
  /-- The date of the hearing or trial that was set. -/
  hearing : Day
  /-- When notice reached the attorney for the state; `none` if never. -/
  stateNotice : Option Day := none
  /-- When notice reached the defendant. -/
  defendantNotice : Option Day := none
  /-- When notice reached the defendant's attorney. -/
  counselNotice : Option Day := none
  /-- "the date the trial begins", once it has. -/
  trialBegan : Option Day := none
  /-- "the date the judgment is entered", once it is. -/
  judgmentEntered : Option Day := none
  /-- When the continuance is moved for: the action is then pending. -/
  movedOn : Day
  deriving DecidableEq, Repr

/-- Added by Acts 2017, ch. 1005, which applies it to "a criminal action pending
before a trial court on or after" 1 September 2017. -/
def noticeArticleInForce (movedOn : Day) : Bool := date 2017 9 1 ≤ movedOn

/-- "notice of the hearing or trial at least three business days before the date
of the hearing or trial": at least three business days from the day of notice up
to, not including, the date set. **A choice:** notice on the third business day
before is in time; three whole business days between are not asked
(`CaseLaw.noticeDayCounting`). -/
def timelyNotice (holiday : Holidays) (hearing : Day) (notice : Option Day) : Bool :=
  notice.any fun n => 3 ≤ businessDaysBetween holiday (n.minus 1) (hearing.minus 1)

/-- (b): "This article does not apply during the period between: (1) the date the
trial begins; and (2) the date the judgment is entered." **A choice:** the test
is the date set, and both end days are inside the period
(`CaseLaw.trialPeriodEndpoints`). -/
def inTrialPeriod (s : Setting) : Bool :=
  s.trialBegan.any (· ≤ s.hearing) && s.judgmentEntered.all (s.hearing ≤ ·)

/-- (a): "to the attorney for the state and the defendant, or the defendant's
attorney": the State's attorney, and on the other side either of the two. -/
def noticeGiven (holiday : Holidays) (s : Setting) : Bool :=
  timelyNotice holiday s.hearing s.stateNotice &&
    (timelyNotice holiday s.hearing s.defendantNotice ||
      timelyNotice holiday s.hearing s.counselNotice)

/-- (a): the court "shall grant a continuance ... on oral or written motion of
the state or the defendant". No oath and no writing are asked, "Notwithstanding
... any other provision of this chapter". **A choice:** either side may move,
whichever side lacked notice (`CaseLaw.eitherSideMayMove`). -/
def mustContinueForNotice (holiday : Holidays) (s : Setting) (moved : Bool) : Bool :=
  noticeArticleInForce s.movedOn && moved && !inTrialPeriod s && !noticeGiven holiday s

/-- Notice on Monday 11 January 2027 for Thursday the 14th is in time; on
Tuesday the 12th it is not. -/
def thursdaySetting (n : Day) : Setting :=
  { hearing := date 2027 1 14, stateNotice := some n, counselNotice := some n,
    movedOn := date 2027 1 13 }

#guard !mustContinueForNotice noHolidays (thursdaySetting (date 2027 1 11)) true
#guard mustContinueForNotice noHolidays (thursdaySetting (date 2027 1 12)) true
#guard !mustContinueForNotice noHolidays (thursdaySetting (date 2027 1 12)) false
-- A Monday setting: Wednesday's notice is in time, Thursday's is not.
#guard timelyNotice noHolidays (date 2027 1 25) (some (date 2027 1 20))
#guard !timelyNotice noHolidays (date 2027 1 25) (some (date 2027 1 21))
-- A holiday is not a business day.
#guard !timelyNotice (· == date 2027 1 13) (date 2027 1 14) (some (date 2027 1 11))
#guard inTrialPeriod { hearing := date 2027 1 14, trialBegan := some (date 2027 1 12),
                       movedOn := date 2027 1 13 }
#guard !inTrialPeriod { hearing := date 2027 2 14, trialBegan := some (date 2027 1 12),
                        judgmentEntered := some (date 2027 1 15), movedOn := date 2027 2 1 }

/-! ## Arts. 29.04–29.07: a motion for want of a witness -/

inductive Side where
  | state | defendant
  deriving DecidableEq, Repr

/-- "his residence, if known, or that his residence is unknown" -/
inductive Residence where
  | given | statedUnknown | omitted
  deriving DecidableEq, Repr

/-- "The diligence which has been used to procure his attendance". -/
inductive Diligence where
  | notStated
  /-- Only "to have caused to be issued, or to have applied for, a subpoena". -/
  | subpoenaOnly
  /-- More than that. -/
  | more
  deriving DecidableEq, Repr

/-- What a motion for an absent witness states, and what appears to the court
about it. -/
structure WitnessMotion where
  name : Bool := true
  residence : Residence := .given
  diligence : Diligence := .more
  /-- "cases where the law authorized an attachment to issue" -/
  attachmentAuthorized : Bool := false
  /-- 29.04(3): "the testimony of the witness is believed by the applicant to be
  material for the State". -/
  believedMaterial : Bool := false
  /-- 29.05(1), 29.06(3): the facts expected to be proved. -/
  factsExpected : Bool := false
  /-- "it must appear to the court that they are material" -/
  appearMaterial : Bool := false
  /-- 29.05(2): expects to procure attendance "at the next term of the court". -/
  expectsAttendanceNextTerm : Bool := false
  /-- 29.05(3): "cannot be procured from any other source during the present
  term". -/
  noOtherSourceThisTerm : Bool := false
  /-- 29.06(4): "not absent by the procurement or consent of the defendant". -/
  notByDefendant : Bool := false
  /-- 29.06(5): "not made for delay". -/
  notForDelay : Bool := false
  /-- 29.06(6): no reasonable expectation of securing attendance "during the
  present term of court by a postponement". -/
  noAttendanceThisTerm : Bool := false
  /-- 29.07(1): cannot be procured "from any other source known to the
  defendant". -/
  noOtherKnownSource : Bool := false
  /-- 29.07(2): "reasonable expectation of procuring the same at the next
  term". -/
  expectsTestimonyNextTerm : Bool := false
  deriving DecidableEq, Repr

/-- "it shall not be considered sufficient diligence to have caused to be issued,
or to have applied for, a subpoena, in cases where the law authorized an
attachment to issue". Whether other diligence is enough is the court's
(29.06(6)). -/
def diligenceNotBarred (m : WitnessMotion) : Bool :=
  match m.diligence with
  | .notStated => false
  | .subpoenaOnly => !m.attachmentAuthorized
  | .more => true

/-- The name, residence and diligence that 29.04(1)–(2) and 29.06(1)–(2) both
ask for. -/
def witnessIdentified (m : WitnessMotion) : Bool :=
  m.name && m.residence != .omitted && diligenceNotBarred m

/-- Art. 29.04: the State's first motion, "sufficient" with (1)–(3). -/
def stateFirst (m : WitnessMotion) : Bool := witnessIdentified m && m.believedMaterial

/-- Art. 29.05: "in addition to the requisites in the preceding Article". -/
def stateSubsequent (m : WitnessMotion) : Bool :=
  stateFirst m && m.factsExpected && m.appearMaterial && m.expectsAttendanceNextTerm &&
    m.noOtherSourceThisTerm

/-- Art. 29.06(1)–(6). -/
def defendantFirst (m : WitnessMotion) : Bool :=
  witnessIdentified m && m.factsExpected && m.appearMaterial && m.notByDefendant && m.notForDelay &&
    m.noAttendanceThisTerm

/-- Art. 29.07: 29.06's requisites, and (1)–(2). -/
def defendantSubsequent (m : WitnessMotion) : Bool :=
  defendantFirst m && m.noOtherKnownSource && m.expectsTestimonyNextTerm

/-- Which article governs. `priorMotions` counts that side's earlier motions for
continuance. **A choice:** "the first motion ... for a continuance" counts
motions on any ground, so a first witness motion after a motion on another ground
is a subsequent one (`CaseLaw.firstMeansAnyGround`). -/
def requisitesMet (side : Side) (priorMotions : Nat) (m : WitnessMotion) : Bool :=
  match side, priorMotions with
  | .state, 0 => stateFirst m
  | .state, _ => stateSubsequent m
  | .defendant, 0 => defendantFirst m
  | .defendant, _ => defendantSubsequent m

def stateShort : WitnessMotion := { believedMaterial := true }
def defenseFull : WitnessMotion :=
  { factsExpected := true, appearMaterial := true, notByDefendant := true, notForDelay := true,
    noAttendanceThisTerm := true }

def stateFull : WitnessMotion :=
  { believedMaterial := true, factsExpected := true, appearMaterial := true,
    expectsAttendanceNextTerm := true, noOtherSourceThisTerm := true }
def defenseLater : WitnessMotion :=
  { factsExpected := true, appearMaterial := true, notByDefendant := true, notForDelay := true,
    noAttendanceThisTerm := true, noOtherKnownSource := true, expectsTestimonyNextTerm := true }

#guard requisitesMet .state 0 stateShort && !requisitesMet .state 1 stateShort
#guard requisitesMet .state 1 stateFull
#guard requisitesMet .defendant 0 defenseFull && !requisitesMet .defendant 1 defenseFull
#guard requisitesMet .defendant 1 defenseLater
#guard !requisitesMet .defendant 0 stateShort
#guard !requisitesMet .state 0 { stateShort with diligence := .subpoenaOnly, attachmentAuthorized := true }
#guard requisitesMet .state 0 { stateShort with diligence := .subpoenaOnly }
#guard requisitesMet .state 0 { stateShort with residence := .statedUnknown }

/-- A continuance for an absent witness: arts. 29.03 and 29.08, and the
requisites of arts. 29.04–29.07. Art. 29.06(6): "The truth of the first, or any
subsequent motion, as well as the merit of the ground set forth therein and its
sufficiency shall be addressed to the sound discretion of the court ... and shall
not be granted as a matter of right." So `true` is permission only. -/
def mayContinueForWitness (side : Side) (priorMotions : Nat) (w : WitnessMotion) (m : Motion)
    (courtFindsSufficient : Bool) : Bool :=
  requisitesMet side priorMotions w && mayContinueForCause m courtFindsSufficient

#guard mayContinueForWitness .defendant 0 defenseFull ⟨true, .sworn true, true⟩ true
#guard !mayContinueForWitness .defendant 0 defenseFull ⟨true, .sworn true, true⟩ false
#guard !mayContinueForWitness .defendant 1 defenseFull ⟨true, .sworn true, true⟩ true

/-- Art. 29.06(6), last sentence: overruled, defendant convicted, and it
"appear[s] upon the trial that the evidence of the witness or witnesses named in
the motion was of a material character, and that the facts set forth in said
motion were probably true": "a new trial should be granted, and the cause
continued or postponed to a future day of the same term." **A choice:** only the
defendant's motion counts, the sentence standing in the article on his motion
(`CaseLaw.newTrialOnStateMotion`). **A choice:** the motion must have stated what
arts. 29.06 or 29.07 ask and met arts. 29.03 and 29.08
(`CaseLaw.newTrialNeedsMotionInOrder`); whether the testimony is material is
judged on the trial, so `w.appearMaterial`, the court's view when it ruled, is
not asked. -/
def newTrialShouldBeGranted (side : Side) (priorMotions : Nat) (w : WitnessMotion) (m : Motion)
    (overruled convicted evidenceMaterial probablyTrue : Bool) : Bool :=
  side == .defendant && requisitesMet side priorMotions { w with appearMaterial := true } &&
    mayContinueForCause m true && overruled && convicted && evidenceMaterial && probablyTrue

#guard newTrialShouldBeGranted .defendant 0 defenseFull ⟨true, .sworn true, true⟩ true true true true
#guard newTrialShouldBeGranted .defendant 0 { defenseFull with appearMaterial := false }
  ⟨true, .sworn true, true⟩ true true true true
#guard !newTrialShouldBeGranted .state 0 stateShort ⟨true, .sworn true, true⟩ true true true true
#guard !newTrialShouldBeGranted .defendant 1 defenseFull ⟨true, .sworn true, true⟩ true true true true
#guard !newTrialShouldBeGranted .defendant 0 defenseFull ⟨true, .unsworn, true⟩ true true true true
#guard !newTrialShouldBeGranted .defendant 0 defenseFull ⟨true, .sworn true, true⟩ true false true true

/-! ## Arts. 29.09–29.11: controverting, deciding and arguing the motion -/

structure Denial where
  /-- Who moved for the continuance. -/
  movant : Side
  /-- The party who denies; `none` for someone who is not a party. -/
  deniedBy : Option Side
  /-- "Any material fact stated" -/
  factMaterial : Bool
  /-- "affecting diligence" -/
  affectsDiligence : Bool
  written : Bool
  /-- "supported by the oath of some credible person" -/
  credibleOath : Bool
  /-- "filed as soon as practicable after the filing of such motion" -/
  asSoonAsPracticable : Bool
  deriving DecidableEq, Repr

/-- "may be denied in writing by the adverse party" -/
def byAdverseParty (d : Denial) : Bool := d.deniedBy.any (· != d.movant)

/-- Art. 29.09. A denial that meets this puts the issue to the judge, who "shall
hear testimony by affidavits, and grant or refuse continuance, according to the
law and facts of the case" (art. 29.10). -/
def denialPutsInIssue (d : Denial) : Bool :=
  byAdverseParty d && d.factMaterial && d.affectsDiligence && d.written && d.credibleOath &&
    d.asSoonAsPracticable

/-- Art. 29.11: "No argument shall be heard on a motion for a continuance, unless
requested by the judge". -/
def argumentHeard (judgeRequests : Bool) : Bool := judgeRequests

/-- "the applicant shall have the right to open and conclude it": who opens and
who closes, when there is argument. -/
def opensAndConcludes (applicant : Side) (judgeRequests : Bool) : Option Side :=
  if argumentHeard judgeRequests then some applicant else none

#guard denialPutsInIssue ⟨.defendant, some .state, true, true, true, true, true⟩
#guard !denialPutsInIssue ⟨.defendant, some .state, true, false, true, true, true⟩
#guard !denialPutsInIssue ⟨.defendant, some .defendant, true, true, true, true, true⟩
#guard !denialPutsInIssue ⟨.state, none, true, true, true, true, true⟩
#guard opensAndConcludes .defendant true == some .defendant && opensAndConcludes .state false == none

/-! ## Art. 29.12: bail resulting from continuance -/

structure BailAsk where
  capital : Bool
  defendantDemandsTrial : Bool
  /-- Continuances granted to the State. -/
  grantedToState : Nat
  /-- "that the defendant has not before applied for a continuance" -/
  defendantAppliedBefore : Bool
  /-- A material State witness was kept away "by the procurement of the defendant
  or some person acting in his behalf", made to appear to the court's
  satisfaction. -/
  witnessKeptAway : Bool
  deriving DecidableEq, Repr

/-- "more than one continuance": two or more. -/
def entitledToBail (b : BailAsk) : Bool :=
  b.capital && b.defendantDemandsTrial && 1 < b.grantedToState && !b.defendantAppliedBefore &&
    !b.witnessKeptAway

#guard entitledToBail ⟨true, true, 2, false, false⟩
#guard !entitledToBail ⟨true, true, 1, false, false⟩
#guard !entitledToBail ⟨true, true, 2, true, false⟩ && !entitledToBail ⟨true, true, 2, false, true⟩

/-! ## Art. 29.13: continuance after trial is begun -/

structure Surprise where
  trialBegan : Day
  /-- When the occurrence happened. -/
  occurred : Day
  unexpected : Bool
  /-- "which no reasonable diligence could have anticipated" -/
  diligenceCouldAnticipate : Bool
  /-- "so taken by surprise that a fair trial cannot be had" -/
  fairTrialImpossible : Bool
  deriving DecidableEq, Repr

/-- "by some unexpected occurrence since the trial began". The motion is sworn
(art. 29.08, "All motions"). **A choice:** it must also be in writing, as art.
29.03 says of a motion for cause (`CaseLaw.midTrialMotionWritten`). -/
def mayContinueAfterTrialBegun (m : Motion) (s : Surprise) : Bool :=
  m.written && swornAsRequired m.oath && s.trialBegan ≤ s.occurred && s.unexpected &&
    !s.diligenceCouldAnticipate && s.fairTrialImpossible

def sworeMotion : Motion := ⟨true, .sworn true, true⟩
def midTrial : Surprise := ⟨date 2027 1 11, date 2027 1 12, true, false, true⟩

#guard mayContinueAfterTrialBegun sworeMotion midTrial
#guard !mayContinueAfterTrialBegun sworeMotion { midTrial with occurred := date 2027 1 8 }
#guard !mayContinueAfterTrialBegun sworeMotion { midTrial with diligenceCouldAnticipate := true }
#guard !mayContinueAfterTrialBegun { sworeMotion with written := false } midTrial

/-! ## Art. 29.14: impact on certain victims -/

/-- The kind of offense against the person said to be a victim. -/
inductive Harm where
  | sexualAssault | assault | other
  deriving DecidableEq, Repr

structure Person where
  harm : Harm
  /-- Completed years. **A choice:** on the day the motion is considered
  (`CaseLaw.victimAgeWhenConsidered`). -/
  age : Nat
  /-- The case "involves family violence as defined by Section 71.004, Family
  Code". -/
  familyViolence : Bool := false
  deriving DecidableEq, Repr

/-- "younger than 17 years of age or whose case involves family violence" -/
def youngOrFamilyViolence (p : Person) : Bool := p.age < 17 || p.familyViolence

/-- (a) as added in 2009: "the victim of an assault or sexual assault who is
younger than 17 years of age or whose case involves family violence". -/
def victim2009 (p : Person) : Bool :=
  (p.harm == .assault || p.harm == .sexualAssault) && youngOrFamilyViolence p

/-- (a) as amended by Acts 2025, ch. 365: "a victim of sexual assault or a victim
of assault who is younger than 17 years of age or whose case involves family
violence". **A choice:** the age and family-violence words go with assault only.
The sentence can also be read with them qualifying both victims, which would
give the same people as the 2009 words
(`CaseLaw.victimQualifiersAssaultOnly`). -/
def victim2025 (p : Person) : Bool :=
  p.harm == .sexualAssault || (p.harm == .assault && youngOrFamilyViolence p)

/-- The definition in force. The 2009 act applies "only to a criminal proceeding
that commences on or after" 1 September 2009. The 2025 act gives art. 29.14 no
transition rule. **A choice:** its text governs a motion considered on or after
1 September 2025 (`CaseLaw.victimVersionByConsideration`). -/
def isVictim (proceedingCommenced considered : Day) (p : Person) : Bool :=
  date 2009 9 1 ≤ proceedingCommenced &&
    (if date 2025 9 1 ≤ considered then victim2025 p else victim2009 p)

/-- (b), first sentence: "On request by the attorney representing the state, a
court that considers a motion for continuance on the part of the defendant shall
also consider the impact of the continuance on the victim." -/
def mustConsiderImpact (movant : Side) (stateRequests victim : Bool) : Bool :=
  victim && movant == .defendant && stateRequests

/-- (b), second sentence: "On request by the attorney representing the state or
by counsel for the defendant, the court shall state on the record the reason for
granting or denying the continuance." **A choice:** "the continuance" is the
defendant's motion in a case with a victim (`CaseLaw.reasonOnlyForVictimCases`). -/
def mustStateReason (movant : Side) (stateRequests counselRequests victim : Bool) : Bool :=
  victim && movant == .defendant && (stateRequests || counselRequests)

def adultSurvivor : Person := { harm := .sexualAssault, age := 30 }

#guard isVictim (date 2025 1 1) (date 2025 9 1) adultSurvivor
#guard !isVictim (date 2025 1 1) (date 2025 8 31) adultSurvivor
#guard !isVictim (date 2009 8 31) (date 2025 9 1) adultSurvivor
#guard victim2025 { harm := .assault, age := 16 } && !victim2025 { harm := .assault, age := 17 }
#guard victim2025 { harm := .assault, age := 40, familyViolence := true }
#guard mustConsiderImpact .defendant true true && !mustConsiderImpact .state true true
#guard mustStateReason .defendant false true true && !mustConsiderImpact .defendant false true

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CR, "4.05"), (.CR, "4.06"), (.CR, "4.07"), (.CR, "4.11"), (.CR, "4.14"), (.CR, "4.17"), (.CR, "21.26"),
   (.CR, "21.27"), (.CR, "21.28"), (.CR, "21.29"), (.CR, "21.30"), (.CR, "28.01"),
   (.CR, "29.01"), (.CR, "29.02"), (.CR, "29.03"), (.CR, "29.011"),
   (.CR, "29.012"), (.CR, "29.035"), (.CR, "29.04"),
   (.CR, "29.05"), (.CR, "29.06"), (.CR, "29.07"), (.CR, "29.08"), (.CR, "29.09"),
   (.CR, "29.10"), (.CR, "29.11"), (.CR, "29.12"), (.CR, "29.13"), (.CR, "29.14"),
   (.FA, "71.004"), (.TX, "11.20"), (.GV, "26.045"), (.GV, "29.003")]

#guard citesExist cites

/-- **No case is left without a court**, as arts. 4.07 and 4.11 are read here: a
district judge who must transfer has an inferior court to send the cause to. It
rests on the choice in `countyJurisdiction` (see `literal_4_07_leaves_no_court`),
and it leaves out Gov't Code § 26.045(c). -/
theorem transfer_has_somewhere_to_go (o : Offense) (h : mustTransfer o = true) :
    hasJurisdiction .county o = true ∨ hasJurisdiction .justice o = true := by
  have hf : o.felony = false := by
    simp [mustTransfer, districtJurisdiction] at h; exact h.1
  cases hj : justiceJurisdiction o <;> simp [hasJurisdiction, countyJurisdiction, hf, hj]

/-- **Read the other way, art. 4.07 leaves a case with no trial court**: a
misdemeanor with confinement and a fine of at most $500 must be transferred, and
neither the county, the justice nor the municipal court could take it. -/
theorem literal_4_07_leaves_no_court :
    let o : Offense :=
      { felony := false, confinement := true, maxFine := 500_00, inMunicipality := true }
    mustTransfer o = true ∧ countyJurisdictionLiterally o = false ∧
      justiceJurisdiction o = false ∧ municipalJurisdiction o = false ∧
      countyJurisdiction o = true := by decide

/-- **The two readings of art. 4.07 part only there.** -/
theorem county_readings_differ_iff (o : Offense) :
    countyJurisdiction o ≠ countyJurisdictionLiterally o ↔
      o.felony = false ∧ o.confinement = true ∧ o.maxFine ≤ 500_00 := by
  obtain ⟨f, om, c, fine, m, ch, etj⟩ := o
  cases f <;> cases c <;>
    simp [countyJurisdiction, countyJurisdictionLiterally, justiceJurisdiction, Nat.not_lt]

/-- **Two answers for a Chapter 106 offense outside the city and off its
property**: art. 4.14(b)(2) as read here reaches it, and Gov't Code § 29.003(b)
does not. -/
theorem municipal_two_answers :
    let o : Offense := { felony := false, maxFine := 500_00, chapter106 := true }
    municipalJurisdiction o = true ∧ municipal_29_003b o = false := by decide

/-- **Whatever Gov't Code § 29.003(b) grants, the municipal court has**, city
property in the extraterritorial jurisdiction included. -/
theorem municipal_29_003b_reached (o : Offense) (h : municipal_29_003b o = true) :
    hasJurisdiction .municipal o = true := by
  simp only [municipal_29_003b, Bool.and_eq_true] at h
  simp only [hasJurisdiction, municipalJurisdiction, h.1, h.2, Bool.true_and, Bool.true_or]

/-- **An official-misconduct misdemeanor has two courts and no transfer** under
art. 21.26: art. 4.07's words reach it, but art. 21.26 moves only what the
district court cannot try. Whether Const. art. V § 17 has the indictment
certified down all the same is `CaseLaw.officialMisconductCertified` in
`CN.CourtsAndJuries`. -/
theorem official_misconduct_two_courts :
    let o : Offense :=
      { felony := false, officialMisconduct := true, confinement := true, maxFine := 4000_00 }
    hasJurisdiction .district o = true ∧ hasJurisdiction .county o = true ∧
      mustTransfer o = false := by decide

/-- **An included misdemeanor is tried where the felony indictment is.** -/
theorem included_misdemeanor_stays (o : Offense) (h : determinesGrade_4_06 o true = true) :
    mustTransfer o = false := by
  simp [determinesGrade_4_06] at h
  simp [mustTransfer, districtJurisdiction, h]

/-- **The recess always runs past the holy day.** -/
theorem recess_after_holy_day (inSession : Day → Bool) (ends : Day) :
    ends < recessUntil inSession ends :=
  Nat.lt_of_lt_of_le (Nat.lt_succ_self ends.n)
    (Day.le_rollPast (fun d => !inSession d) (ends.plus 1) 366)

/-- **Timely notice does not stop a holy-day continuance.** -/
theorem holy_day_despite_notice :
    mustContinueForNotice noHolidays (thursdaySetting (date 2027 1 11)) true = false ∧
      mustContinueForHolyDay defenseHolyDay = true := by decide

/-- **A State's overruled motion never earns the defendant this new trial.** -/
theorem state_motion_no_new_trial (n : Nat) (w : WitnessMotion) (m : Motion) (a b c d : Bool) :
    newTrialShouldBeGranted .state n w m a b c d = false := by
  simp [newTrialShouldBeGranted]

/-- **The two readings of the 2025 words part for an adult sexual assault victim
with no family violence**: read to qualify both, they say what the 2009 words
did. -/
theorem victim_two_readings :
    victim2025 adultSurvivor = true ∧ victim2009 adultSurvivor = false := by decide

/-- **A felony indictment is never transferred down.** -/
theorem felony_stays (o : Offense) (h : o.felony = true) : mustTransfer o = false := by
  simp [mustTransfer, districtJurisdiction, h]

/-- **One cause, three proper courts**: a fine-only city offense with a fine over
$500 may go to the county court, a justice or the municipal court. -/
theorem three_destinations :
    let o : Offense := { felony := false, maxFine := 2000_00, inMunicipality := true }
    mayTransferTo o {} .county = true ∧ mayTransferTo o {} (.justice .countySeat) = true ∧
      mayTransferTo o {} .municipal = true := by decide

/-- **A transfer the district judge may make never has to be undone** under art.
21.30. -/
theorem allowed_transfer_stays (o : Offense) (p : Place) (d : Destination)
    (h : mayTransferTo o p d = true) : mustRetransfer d.court o = false := by
  simp only [mayTransferTo, Bool.and_eq_true] at h
  simp [mustRetransfer, h.1.2]

/-- **A justice in the town of the offense takes the cause from the county
seat.** -/
theorem town_justice_exclusive (p : Place) (h₁ : p.committedInCity = true)
    (h₂ : p.justiceInThatCity = true) : justiceSeats p = [.inTownOfOffense] := by
  simp [justiceSeats, h₁, h₂]

/-- **An unsworn motion never supports a continuance for cause.** -/
theorem unsworn_never (m : Motion) (c : Bool) (h : m.oath = .unsworn) :
    mayContinueForCause m c = false := by simp [mayContinueForCause, swornAsRequired, h]

/-- **Two answers for one oral, unsworn request**: arts. 29.03 and 29.08 do not
allow it, and art. 29.035 requires the continuance when notice was short. The
later article says it controls ("Notwithstanding ... any other provision of this
chapter"). -/
theorem notice_overrides_oath :
    mayContinueForCause ⟨false, .unsworn, true⟩ true = false ∧
      mustContinueForNotice noHolidays (thursdaySetting (date 2027 1 12)) true = true := by decide

/-- **Notice to the State alone is never enough.** -/
theorem defense_needs_notice (holiday : Holidays) (s : Setting) (h₁ : s.defendantNotice = none)
    (h₂ : s.counselNotice = none) : noticeGiven holiday s = false := by
  simp [noticeGiven, timelyNotice, h₁, h₂]

/-- **A later motion always needs at least what a first one does.** -/
theorem subsequent_needs_more (side : Side) (n : Nat) (m : WitnessMotion)
    (h : requisitesMet side (n + 1) m = true) : requisitesMet side 0 m = true := by
  cases side
  · simp only [requisitesMet, stateSubsequent, Bool.and_eq_true] at h ⊢; exact h.1.1.1.1
  · simp only [requisitesMet, defendantSubsequent, Bool.and_eq_true] at h ⊢; exact h.1.1

/-- **A subpoena alone never shows diligence where attachment would lie**,
whoever moves and however often before. -/
theorem subpoena_not_enough (side : Side) (n : Nat) (m : WitnessMotion)
    (h₁ : m.diligence = .subpoenaOnly) (h₂ : m.attachmentAuthorized = true) :
    requisitesMet side n m = false := by
  have hw : witnessIdentified m = false := by
    simp [witnessIdentified, diligenceNotBarred, h₁, h₂]
  cases side <;> cases n <;>
    simp [requisitesMet, stateFirst, stateSubsequent, defendantFirst, defendantSubsequent, hw]

/-- **One continuance to the State never frees a capital defendant on bail.** -/
theorem one_continuance_no_bail (b : BailAsk) (h : b.grantedToState ≤ 1) :
    entitledToBail b = false := by
  have : ¬ 1 < b.grantedToState := by omega
  simp [entitledToBail, this]

/-- **The 2025 text drops no one**: every victim under the 2009 words is one
now. -/
theorem victim_2025_widens (p : Person) (h : victim2009 p = true) : victim2025 p = true := by
  obtain ⟨harm, age, fv⟩ := p
  cases harm <;> simp_all [victim2009, victim2025]

namespace CaseLaw

/-- `countyJurisdiction`. -/
def fineOnlyInCountyCourt : OpenQuestion where
  sections := [(.CR, "4.07"), (.CR, "4.11"), (.CR, "21.26")]
  question := "Art. 4.07 gives county courts 'all misdemeanors of which exclusive original \
    jurisdiction is not given to the justice court, and when the fine to be imposed shall exceed \
    five hundred dollars'. Has a county court jurisdiction of a fine-only misdemeanor whose fine \
    cannot exceed $500, so that a district judge may transfer it there?"
  assumed := "No: a fine-only misdemeanor is the county court's only if its fine can exceed $500."

theorem fineOnlyInCountyCourt_settled : Settled fineOnlyInCountyCourt := sorry

/-- `countyJurisdiction`, `literal_4_07_leaves_no_court`. -/
def confinementLowFineInCountyCourt : OpenQuestion where
  sections := [(.CR, "4.07"), (.CR, "4.11"), (.GV, "26.045")]
  question := "Has a county court jurisdiction of a misdemeanor that authorizes confinement but a \
    fine of no more than $500, which the justice court cannot try, although art. 4.07 says 'and \
    when the fine to be imposed shall exceed five hundred dollars'?"
  assumed := "Yes: otherwise no trial court could try it."

theorem confinementLowFineInCountyCourt_settled : Settled confinementLowFineInCountyCourt := sorry

/-- `municipalJurisdiction`, `municipal_29_003b`. -/
def chapter106OutsideCity : OpenQuestion where
  sections := [(.CR, "4.14"), (.GV, "29.003")]
  question := "Has a municipal court jurisdiction of a Chapter 106 offense without confinement \
    that arose outside the municipality's territorial limits? Art. 4.14(b)(2) names no limit; \
    Gov't Code § 29.003(b) asks that the case arise within the limits or on city property in the \
    extraterritorial jurisdiction."
  assumed := "Yes, as art. 4.14(b)(2) is written."

theorem chapter106OutsideCity_settled : Settled chapter106OutsideCity := sorry

/-- `municipalJurisdiction`, `municipal_29_003b_reached`. -/
def cityPropertyInETJ : OpenQuestion where
  sections := [(.CR, "4.14"), (.GV, "29.003")]
  question := "Has a municipal court jurisdiction of a state-law offense punishable by fine only, \
    or under Chapter 106 without confinement, that arose on city property in the extraterritorial \
    jurisdiction? Gov't Code § 29.003(b) says so; art. 4.14(b) does not name such property."
  assumed := "Gov't Code § 29.003(b) also applies: the court has such cases arising on city property in \
    the extraterritorial jurisdiction; first written as art. 4.14(b) alone, that property \
    giving no jurisdiction."

def cityPropertyInETJ_statute : StatuteAnswer cityPropertyInETJ where
  citation := "Tex. Gov't Code § 29.003(b)"
  code := .GV
  sect := "29.003"
  words := "The municipal court has concurrent jurisdiction with the justice court of a precinct in \
    which the municipality is located in all criminal cases arising under state law that arise \
    within the municipality's territorial limits or property owned by the municipality located \
    in the municipality's extraterritorial jurisdiction"
  holding := "The municipal court has jurisdiction, for fine-only offenses and for Chapter 106 offenses \
    without confinement, on city property in the extraterritorial jurisdiction. This is an \
    express grant. Art. 4.14(b) grants jurisdiction within the territorial limits but does not \
    say \"only\", so the two do not conflict and both are given effect."
  changed := true

/-- `mayTransferTo`. -/
def whichInferiorCourt : OpenQuestion where
  sections := [(.CR, "21.26"), (.CR, "21.27")]
  question := "When more than one inferior court has jurisdiction of the offense, may the district \
    judge choose among them, and does art. 21.27's town-justice rule bind only the choice among \
    justices?"
  assumed := "Yes to both."

theorem whichInferiorCourt_settled : Settled whichInferiorCourt := sorry

/-- `mayContinueByAgreement`. -/
def agreedNeedsNoSwornMotion : OpenQuestion where
  sections := [(.CR, "29.02"), (.CR, "29.08")]
  question := "Art. 29.08 asks that 'all motions for continuance' be sworn. Must a continuance \
    by consent in open court under art. 29.02 rest on a sworn motion?"
  assumed := "No: art. 29.02 asks for consent, open court and good cause, not a motion."

theorem agreedNeedsNoSwornMotion_settled : Settled agreedNeedsNoSwornMotion := sorry

/-- `mustContinueForNotice`. -/
def eitherSideMayMove : OpenQuestion where
  sections := [(.CR, "29.035")]
  question := "May a side that had three business days' notice obtain the mandatory continuance \
    because the other side did not?"
  assumed := "Yes: the court shall grant it on motion of the state or the defendant."

theorem eitherSideMayMove_settled : Settled eitherSideMayMove := sorry

/-- `timelyNotice`. -/
def noticeDayCounting : OpenQuestion where
  sections := [(.CR, "29.035")]
  question := "Is notice given on the third business day before the date set 'at least three \
    business days before' it, or must three whole business days come between?"
  assumed := "Notice on the third business day before is enough."

def noticeDayCounting_statute : StatuteAnswer noticeDayCounting where
  citation := "Tex. Gov't Code § 311.014(a)"
  code := .GV
  sect := "311.014"
  words := "In computing a period of days, the first day is excluded and the last day is included."
  holding := "Yes. Counting back from the date set, that date is excluded and the third business day \
    before it is included (Gov't Code § 311.014(a); ch. 311 reaches art. 29.035, added in \
    2017, under § 311.002(2)), so notice given on that day is \"at least three business days \
    before\" the date. Three whole business days between the notice and the setting are not \
    required."
  changed := false

/-- `inTrialPeriod`. -/
def trialPeriodEndpoints : OpenQuestion where
  sections := [(.CR, "29.035")]
  question := "Is the period 'between' the day trial begins and the day judgment is entered \
    measured by the date set, and does it include both days?"
  assumed := "Yes to both."

theorem trialPeriodEndpoints_settled : Settled trialPeriodEndpoints := sorry

/-- `requisitesMet`. -/
def firstMeansAnyGround : OpenQuestion where
  sections := [(.CR, "29.04"), (.CR, "29.05"), (.CR, "29.06"), (.CR, "29.07")]
  question := "Is a side's first motion for want of a witness a 'subsequent' motion when that \
    side moved for a continuance before on another ground?"
  assumed := "Yes: the first motion is the first motion for a continuance, on any ground."

def firstMeansAnyGround_statute : StatuteAnswer firstMeansAnyGround where
  citation := "Tex. Code Crim. Proc. art. 29.06"
  code := .CR
  sect := "29.06"
  words := "In the first motion by the defendant for a continuance, it shall be necessary, if the same \
    be on account of the absence of a witness"
  holding := "\"First\" counts motions for a continuance on any ground; absence of a witness is a \
    separate condition on that first motion. A later motion for want of a witness is therefore \
    a subsequent one. Arts. 29.04 and 29.05 are worded the same way for the State."
  changed := false

/-- `newTrialShouldBeGranted`. -/
def newTrialNeedsMotionInOrder : OpenQuestion where
  sections := [(.CR, "29.06"), (.CR, "29.08")]
  question := "Does the new-trial sentence of art. 29.06 reach an overruled motion that omitted \
    a requisite or was not sworn?"
  assumed := "No: the motion must have stated what art. 29.06 or 29.07 asks and met arts. 29.03 \
    and 29.08, materiality being judged on the trial."

theorem newTrialNeedsMotionInOrder_settled : Settled newTrialNeedsMotionInOrder := sorry

/-- `newTrialShouldBeGranted`'s `side`. -/
def newTrialOnStateMotion : OpenQuestion where
  sections := [(.CR, "29.06")]
  question := "The new-trial sentence says 'a motion for continuance'. Does it reach a motion of \
    the State that was overruled?"
  assumed := "No: it stands in the article on the defendant's motion."

theorem newTrialOnStateMotion_settled : Settled newTrialOnStateMotion := sorry

/-- `mayContinueAfterTrialBegun`. -/
def midTrialMotionWritten : OpenQuestion where
  sections := [(.CR, "29.13"), (.CR, "29.03"), (.CR, "29.08")]
  question := "Art. 29.13 says 'on the motion of the State or defendant' without saying written. \
    Must a motion for continuance made after trial begins be in writing?"
  assumed := "Yes, as art. 29.03 says of a motion for cause."

def midTrialMotionWritten_ruling : Ruling midTrialMotionWritten where
  citation := "Minx v. State, 615 S.W.2d 748, 749 (Tex. Crim. App. 1981)"
  opinion := 2449492
  court := .highest
  words := "In appellant's second ground of error, he complains that the trial court erred in failing \
    to grant his oral motion for continuance which was made during the trial and was based on \
    the unavailability of a witness ... Appellant's motion for continuance was neither in \
    writing nor was it sworn to by appellant ... Accordingly, nothing is presented for review"
  holding := "Yes. Denial of a continuance sought during trial cannot be complained of unless the motion \
    was written and sworn; an oral one preserves nothing (Minx). Dewberry v. State, 4 S.W.3d \
    735, 755-56 (Tex. Crim. App. 1999), says the same of oral motions during trial, including \
    one in the State's case-in-chief. Neither discusses the wording of art. 29.13."
  changed := false
  currency := "Arts. 29.13 (1965) and 29.03 (last 1977) are unchanged. Art. 29.08 was amended in 1981 to \
    change who may swear the motion; the writing requirement is the same."

/-- `Person.age`. -/
def victimAgeWhenConsidered : OpenQuestion where
  sections := [(.CR, "29.14")]
  question := "Is a victim 'younger than 17 years of age' judged by age when the motion is \
    considered, or when the offense was committed?"
  assumed := "When the motion is considered."

theorem victimAgeWhenConsidered_settled : Settled victimAgeWhenConsidered := sorry

/-- `victim2025`. -/
def victimQualifiersAssaultOnly : OpenQuestion where
  sections := [(.CR, "29.14")]
  question := "In 'a victim of sexual assault or a victim of assault who is younger than 17 years \
    of age or whose case involves family violence', do the age and family-violence words qualify \
    only the victim of assault?"
  assumed := "Yes: every victim of sexual assault is a victim."

theorem victimQualifiersAssaultOnly_settled : Settled victimQualifiersAssaultOnly := sorry

/-- `isVictim`. -/
def victimVersionByConsideration : OpenQuestion where
  sections := [(.CR, "29.14")]
  question := "The 2025 amendment of art. 29.14(a) has no transition rule. Does it govern a motion \
    considered on or after 1 September 2025 in a proceeding that began before?"
  assumed := "Yes."

theorem victimVersionByConsideration_settled : Settled victimVersionByConsideration := sorry

/-- `mustStateReason`. -/
def reasonOnlyForVictimCases : OpenQuestion where
  sections := [(.CR, "29.14")]
  question := "Must the court state its reason on request only for a defendant's motion in a case \
    with a victim, or for any continuance?"
  assumed := "Only for a defendant's motion in a case with a victim."

theorem reasonOnlyForVictimCases_settled : Settled reasonOnlyForVictimCases := sorry

end CaseLaw

end TxLaw.Rules.CR.ContinuanceAndCourtTransfer
