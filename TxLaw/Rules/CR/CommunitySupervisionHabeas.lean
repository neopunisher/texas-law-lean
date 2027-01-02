import TxLaw.Rules.CR.HabeasCorpus

/-!
# Code of Criminal Procedure arts. 11.05 and 11.072: who issues the writ, and habeas corpus in community supervision cases

From the official text, current through 2025, with the amendments read from the
enrolled bills: S.B. 354 (2013), H.B. 3774 (2021) and S.B. 1516 (2023).

**What it computes.**

* Which courts and judges art. 11.05 names, and when their duty to issue the writ
  arises (read with the exception in art. 11.15).
* Whether art. 11.072 reaches a case (§ 1), where and by whom an application may
  be filed (§§ 2, 3), and whether the writ issues by operation of law (§ 4).
* Service, the State's answer and its one extension, the trial court's day to
  rule, hearings and appointees (§§ 5, 6).
* The form of the order, the clerk's copies and who may appeal (§§ 7, 8).
* The bar on a subsequent application and its one exception (§ 9).
* What becomes of each ground in an application (`screenGround`).

**Shared with `TxLaw.Rules.CR.HabeasCorpus`** (arts. 11.07 and 11.071), which
this file imports: what the trial court did (`Judgment`), and the tests for a
factual or legal basis that was unavailable, which § 9(b)–(c) states in the same
words as art. 11.07 § 4(b)–(c). Art. 11.073(c) says when a claim on new science
could not have been presented before: enter that day as `factAscertainable`.

**Dates.** Art. 11.072 was added effective 20 June 2003; for an application filed
before that day `screenGround` answers `wrongArticle`. The enacting act is not on
disk, so its transition clause has not been read. Electronic service of the
application (§ 5(a)(3)–(4)) reaches applications filed from 1 September 2021;
the clerk may send the order by secure electronic mail from 18 May 2013. S.B.
1516 reworded art. 11.05 for applications filed from 1 September 2023 without
changing who is named.

**Not modelled.** Whether any ground is true or relief is due; the burden of
proof; deference to findings; laches; whether a person discharged from
community supervision still suffers a restraint or collateral consequence (art.
11.01 and case law); the rule that a claim which could have been raised on appeal
is forfeited, beyond what § 3(a) says (`lapsedAppeal`); Tex. R. App. P. 25.2 and
31, and the State's time to appeal (art. 44.01(d), in
`TxLaw.Rules.CR.AppealsArrestAndStrikes`); the amount of an appointed attorney's
fee and who is excluded from it, such as a public defender (art. 26.05(a)); the rest of chapter 11, including to whom a person accused or
convicted applies (arts. 11.08, 11.09), a writ issued without an application
(art. 11.16) and counsel (art. 11.074); the habeas power of the supreme court and
courts of appeals in civil cases (Gov't Code §§ 22.002(e), 22.221(d)).

No `Ruling` is recorded: none of the opinions on disk that were read for arts.
11.05 and 11.072 is a published majority that decides one of the questions below.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.CommunitySupervisionHabeas

def cites : List (Code × String) :=
  [(.CR, "11.05"), (.CR, "11.072"), (.CR, "11.07"), (.CR, "11.073"), (.CR, "11.15"),
   (.CR, "26.05"), (.CR, "44.01"), (.CR, "44.02"), (.GV, "25.0003"), (.GV, "80.003"),
   (.GV, "311.002"), (.GV, "311.014")]

#guard citesExist cites

/-- The dated rules below account for the amendments to these two articles. -/
def versioned : List (Code × String) := [(.CR, "11.072"), (.CR, "11.05")]

/-! ## 1. Art. 11.05: by whom the writ may be issued -/

/-- The kind of court. -/
inductive CourtKind where
  | criminalAppeals | district
  /-- The constitutional county court. -/
  | county
  /-- A county court at law or other statutory county court. -/
  | statutoryCounty
  | supreme | appeals | justiceOrMunicipal
  deriving DecidableEq, Repr

structure Issuer where
  court : CourtKind
  /-- One judge acting, not the court. -/
  singleJudge : Bool := false
  deriving DecidableEq, Repr

/-- "The court of criminal appeals, the district courts, the county courts, or
any judge of those courts may issue the writ of habeas corpus". A statutory
county court has the jurisdiction "prescribed by law for county courts" (Gov't
Code § 25.0003(a)); a choice: it and its judge are counted
(`statutoryCountyCourt`). `false` means only that art. 11.05 does not name the
court: other law gives the supreme court and courts of appeals a power in civil
cases. Before 1 September 2023 the words were "have power to issue". -/
def named1105 (i : Issuer) : Bool :=
  match i.court with
  | .criminalAppeals | .district | .county | .statutoryCounty => true
  | .supreme | .appeals | .justiceOrMunicipal => false

/-- "and it is their duty, on proper application, to issue the writ under the
rules prescribed by law". One such rule is art. 11.15: the writ issues "unless it
be manifest from the application itself, or some documents annexed to it, that
the applicant is not entitled to any relief". "Proper application" is not
defined. -/
def dutyToIssue (i : Issuer) (properApplication manifestlyNoRelief : Bool) : Bool :=
  named1105 i && properApplication && !manifestlyNoRelief

example : named1105 ⟨.district, false⟩ = true ∧ named1105 ⟨.county, true⟩ = true ∧
    named1105 ⟨.statutoryCounty, false⟩ = true ∧ named1105 ⟨.justiceOrMunicipal, true⟩ = false ∧
    named1105 ⟨.appeals, false⟩ = false := by decide

example : dutyToIssue ⟨.district, true⟩ true false = true ∧
    dutyToIssue ⟨.district, true⟩ false false = false ∧
    dutyToIssue ⟨.district, true⟩ true true = false := by decide

/-- A judge of a named court stands as the court does. -/
theorem judge_as_court (c : CourtKind) : named1105 ⟨c, true⟩ = named1105 ⟨c, false⟩ := rfl

/-! ## 2. Art. 11.072 §§ 1–3: the application -/

/-- The day art. 11.072 took effect (Acts 2003, 78th Leg., ch. 587). -/
def enacted : Day := date 2003 6 20

/-- § 1: "a felony or misdemeanor case in which the applicant seeks relief from
an order or a judgment of conviction ordering community supervision". Deferred
adjudication is such an order. Once supervision is revoked and a sentence put
into effect the judgment is `.sentence` and is not reached
(`revokedSupervision`). -/
def s1 (j : HabeasCorpus.Judgment) : Bool :=
  j.disposition == .communitySupervision || j.disposition == .deferredAdjudication

/-- What a ground challenges. § 2(b). -/
inductive Target where
  /-- (1) "the conviction for which or order in which community supervision was imposed". -/
  | convictionOrOrder
  /-- (2) "the conditions of community supervision". -/
  | conditions
  /-- Neither, such as only how a condition is being applied or another case. -/
  | other
  deriving DecidableEq, Repr

structure Ground where
  target : Target := .convictionOrOrder
  /-- The ground is constitutional. § 3(c) does not define "constitutional grounds". -/
  constitutional : Bool := true
  /-- What § 9 asks about the ground: presented before, and when its factual or
  legal basis became available. -/
  claim : HabeasCorpus.Claim := {}
  /-- § 9(a): "the application contains sufficient specific facts establishing"
  the exception for this ground. -/
  specificFacts : Bool := false

/-- Whether an appeal "under Article 44.02 and Rule 25.2" can give the requested
relief, as things stand on the filing day. -/
inductive AppealRemedy where
  /-- No appeal could give it, then or earlier. -/
  | unavailable
  /-- An appeal is pending or the time to appeal is still running. -/
  | open
  /-- An appeal could have given it, but the time has passed. -/
  | lapsed
  deriving DecidableEq, Repr

/-- How an earlier application ended. -/
inductive Disposal where
  /-- Relief granted or denied on the merits. -/
  | merits
  /-- Denied as frivolous under § 7(a). -/
  | frivolous
  /-- Dismissed without a ruling on the relief. -/
  | dismissed
  deriving DecidableEq, Repr

structure Prior where
  filed : Day
  /-- Filed under art. 11.072 in the same case. -/
  underThisArticle : Bool := true
  /-- The day the disposition became final; `none` while it is not. -/
  finalOn : Option Day
  how : Disposal := .merits

/-- A court, as a number the case gives it (the 75th District Court may be 75). -/
abbrev CourtNo := Nat

structure Application where
  /-- The day the application was filed. -/
  filed : Day
  judgment : HabeasCorpus.Judgment := { disposition := .communitySupervision }
  /-- The court with whose clerk it was filed. -/
  filedWith : CourtNo := 1
  /-- The court that imposed community supervision. -/
  imposedBy : CourtNo := 1
  /-- The day community supervision began; `none` if it never did. -/
  supervisionBegan : Option Day
  grounds : List Ground := [{}]
  appeal : AppealRemedy := .unavailable
  /-- The day the applicant filed a motion to amend the conditions, if ever. -/
  motionToAmend : Option Day := none
  priors : List Prior := []

/-- § 2(a): "must be filed with the clerk of the court in which community
supervision was imposed". -/
def s2a (a : Application) : Bool := a.filedWith == a.imposedBy

/-- § 2(b): "At the time the application is filed, the applicant must be, or have
been, on community supervision". Supervision that has ended counts. -/
def beenSupervised (a : Application) : Bool := a.supervisionBegan.any fun d => decide (d ≤ a.filed)

/-- § 2(b): "the application must challenge the legal validity of" (1) or (2). -/
def challengesValidity (a : Application) : Bool := a.grounds.any fun g => g.target != .other

def s2b (a : Application) : Bool := beenSupervised a && challengesValidity a

/-- § 3(a): "An application may not be filed under this article if the applicant
could obtain the requested relief by means of an appeal under Article 44.02 and
Rule 25.2". `true`: this does not forbid it. A choice: "could obtain" is read as
of the filing day, so a lapsed appeal does not bring the application within
§ 3(a) (`lapsedAppeal`). -/
def s3a (a : Application) : Bool := a.appeal != .open

/-- § 3(b): "to challenge a particular condition of community supervision but not
the legality of the conviction for which or the order in which community
supervision was imposed". -/
def conditionOnly (a : Application) : Bool :=
  a.grounds.any (fun g => g.target == .conditions) &&
    !a.grounds.any (fun g => g.target == .convictionOrOrder)

/-- § 3(b): such an applicant "must first attempt to gain relief by filing a
motion to amend the conditions of community supervision". A choice: filing the
motion is the attempt, with no ruling asked for, and a motion filed the day of
the application came first (`motionNeedsRuling`). It applies as written after
supervision has ended (`conditionAfterSupervision`). -/
def s3b (a : Application) : Bool :=
  !conditionOnly a || a.motionToAmend.any fun m => decide (m ≤ a.filed)

/-- § 3(c): "may challenge a condition of community supervision under this
article only on constitutional grounds". -/
def s3c (g : Ground) : Bool := g.target != .conditions || g.constitutional

/-! ## 3. § 4: the writ and the file number -/

/-- The application is one "filed under this article": the article exists and
reaches the case, §§ 2(a)–(b) are met and § 3(a) does not forbid it. -/
def filedUnderArticle (a : Application) : Bool :=
  decide (enacted ≤ a.filed) && s1 a.judgment && s2a a && s2b a && s3a a

/-- § 4(a): "When an application is filed under this article, a writ of habeas
corpus issues by operation of law." No one decides to issue it, and art. 11.15's
exception for a manifestly meritless application does not stop it: § 7(a) has
that application denied. A choice: an application that § 2 or § 3(a) does not
allow draws no writ, while one that fails § 3(b) or (c) does
(`writOnDefectiveFiling`). -/
def writIssues (a : Application) : Bool := filedUnderArticle a

structure FileNumber where
  assigned : Day
  /-- The cause number the new number is ancillary to. -/
  ancillaryTo : Nat

/-- § 4(b): "At the time the application is filed, the clerk of the court shall
assign the case a file number ancillary to that of the judgment of conviction or
order being challenged." -/
def s4b (filed : Day) (challengedCause : Nat) (n : Option FileNumber) : Bool :=
  n.any fun n => decide (n.assigned = filed) && n.ancillaryTo == challengedCause

private def filed2022 : Application :=
  { filed := date 2022 3 1, supervisionBegan := some (date 2020 6 1) }

example : s1 { disposition := .deferredAdjudication, felony := false } = true ∧
    s1 { disposition := .sentence } = false ∧ s1 { disposition := .death } = false := by decide
example : s2a filed2022 = true ∧ s2a { filed2022 with filedWith := 2 } = false := by decide
-- Supervision that has ended still counts; supervision not yet begun does not.
example : beenSupervised filed2022 = true ∧
    beenSupervised { filed2022 with supervisionBegan := none } = false ∧
    beenSupervised { filed2022 with supervisionBegan := some (date 2022 3 1) } = true ∧
    beenSupervised { filed2022 with supervisionBegan := some (date 2022 3 2) } = false := by decide
example : s2b filed2022 = true ∧ challengesValidity { filed2022 with grounds := [{ target := .other }] } = false := by
  decide
example : s3a filed2022 = true ∧ s3a { filed2022 with appeal := .open } = false ∧
    s3a { filed2022 with appeal := .lapsed } = true := by decide
-- A condition alone needs a motion to amend first; with the conviction attacked too, it does not.
example : s3b { filed2022 with grounds := [{ target := .conditions }] } = false ∧
    s3b { filed2022 with grounds := [{ target := .conditions }],
                         motionToAmend := some (date 2022 2 1) } = true ∧
    s3b { filed2022 with grounds := [{ target := .conditions }],
                         motionToAmend := some (date 2022 4 1) } = false ∧
    s3b { filed2022 with grounds := [{ target := .conditions }, {}] } = true := by decide
example : s3c { target := .conditions, constitutional := false } = false ∧
    s3c { target := .conditions } = true ∧ s3c { constitutional := false } = true := by decide
-- The district court need not issue a manifestly meritless writ under art. 11.15,
-- but under § 4(a) this one issues by operation of law.
example : writIssues filed2022 = true ∧ dutyToIssue ⟨.district, false⟩ true true = false := by decide
example : writIssues { filed2022 with appeal := .open } = false ∧
    writIssues { filed2022 with filed := date 2003 6 19, supervisionBegan := some (date 2001 1 1) } = false := by
  decide
example : s4b (date 2022 3 1) 4711 (some ⟨date 2022 3 1, 4711⟩) = true ∧
    s4b (date 2022 3 1) 4711 (some ⟨date 2022 3 2, 4711⟩) = false ∧
    s4b (date 2022 3 1) 4711 none = false := by decide

/-! ## 4. § 5: service and the State's answer -/

inductive ServiceMethod where
  /-- "certified mail, return receipt requested" -/
  | certifiedMail
  | personal
  /-- "the electronic filing manager authorized by Rule 21, Texas Rules of Civil Procedure" -/
  | electronicFilingManager
  /-- "a secure electronic transmission to the attorney's e-mail address";
  `toFiledAddress`: the one "filed with the electronic filing system as required
  under Section 80.003, Government Code". -/
  | secureTransmission (toFiledAddress : Bool)
  /-- Anything else, such as first-class mail or fax. -/
  | other
  deriving DecidableEq, Repr

/-- The ways of § 5(a)(1)–(4) for an application filed on `filed`. H.B. 3774
(2021) § 8.04 applies (3) and (4) to applications filed from 1 September 2021;
before, "either certified mail, return receipt requested, or personal service". -/
def methodAllowed (filed : Day) : ServiceMethod → Bool
  | .certifiedMail | .personal => true
  | .electronicFilingManager => decide (date 2021 9 1 ≤ filed)
  | .secureTransmission toFiledAddress => decide (date 2021 9 1 ≤ filed) && toFiledAddress
  | .other => false

/-- § 5(a): "Immediately on filing an application, the applicant shall serve a
copy". "Immediately" is not defined. -/
def s5a (filed : Day) (m : ServiceMethod) (immediately : Bool) : Bool :=
  immediately && methodAllowed filed m

/-- A day that a period may not end on, Gov't Code § 311.014(b) (which reaches
amendments of a code, § 311.002(2)). -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- § 5(c): "may not file an answer after the 30th day after the date of service,
except that for good cause the convicting court may grant the state one 30-day
extension". A choice: the extension runs 30 days from the 30th day, whenever the
court grants it, and only the end of the period is carried past a weekend or
holiday (`extensionTiming`). -/
def answerLastDay (served : Day) (extensionGranted goodCause : Bool)
    (holiday : Holidays := noHolidays) : Day :=
  (served.plus (if extensionGranted && goodCause then 60 else 30)).rollPast (closed holiday)

/-- § 5(b): "The state may file an answer within the period established by
Subsection (c), but is not required to file an answer." -/
def mayFileAnswer (served answered : Day) (extensionGranted goodCause : Bool)
    (holiday : Holidays := noHolidays) : Bool :=
  decide (answered ≤ answerLastDay served extensionGranted goodCause holiday)

/-- § 5(d): the State's "answer, motion, or other document" is served "by
certified mail, return receipt requested, or by personal service". H.B. 3774
did not add electronic means here. -/
def s5d (m : ServiceMethod) : Bool := m == .certifiedMail || m == .personal

/-- What the State did about one matter alleged. -/
inductive Response where
  | admitted | denied | silent
  deriving DecidableEq, Repr

/-- § 5(e): "Matters alleged in the application not admitted by the state are
considered to have been denied." With no answer every matter is `silent`. -/
def consideredDenied (r : Response) : Bool := r != .admitted

example : s5a (date 2022 3 1) .electronicFilingManager true = true ∧
    s5a (date 2021 8 31) .electronicFilingManager true = false ∧
    s5a (date 2021 9 1) (.secureTransmission true) true = true ∧
    s5a (date 2021 9 1) (.secureTransmission false) true = false ∧
    s5a (date 2010 1 1) .certifiedMail true = true ∧
    s5a (date 2022 3 1) .personal false = false ∧
    s5a (date 2022 3 1) .other true = false := by decide
-- Served Tuesday 1 March 2022: the 30th day is Thursday 31 March; the 60th is
-- Saturday 30 April, carried to Monday 2 May.
example : answerLastDay (date 2022 3 1) false false = date 2022 3 31 ∧
    answerLastDay (date 2022 3 1) true true = date 2022 5 2 ∧
    answerLastDay (date 2022 3 1) true false = date 2022 3 31 := by decide
example : closed noHolidays (date 2022 4 30) = true ∧ closed noHolidays (date 2022 3 31) = false := by
  decide
example : mayFileAnswer (date 2022 3 1) (date 2022 3 31) false false = true ∧
    mayFileAnswer (date 2022 3 1) (date 2022 4 1) false false = false ∧
    mayFileAnswer (date 2022 3 1) (date 2022 4 1) true true = true := by decide
example : s5d .personal = true ∧ s5d .electronicFilingManager = false := by decide
example : consideredDenied .silent = true ∧ consideredDenied .denied = true ∧
    consideredDenied .admitted = false := by decide

/-! ## 5. § 6: the determination -/

/-- § 6(a): "Not later than the 60th day after the day on which the state's
answer is filed, the trial court shall enter a written order granting or denying
the relief". A choice: the text names no other starting day, so with no answer
there is no day (`noAnswerDeadline`), and an answer filed out of time starts the
period from the day it was filed (`lateAnswer`). -/
def orderDue (answerFiled : Option Day) (holiday : Holidays := noHolidays) : Option Day :=
  answerFiled.map fun d => (d.plus 60).rollPast (closed holiday)

/-- What the court may use to decide. -/
inductive Means where
  | affidavits | depositions | interrogatories | hearing | personalRecollection
  /-- Something § 6(b) does not name. -/
  | other
  deriving DecidableEq, Repr

/-- § 6(b): "the court may order affidavits, depositions, interrogatories, or a
hearing, and may rely on the court's personal recollection". `false` means not
named here, not forbidden. -/
def named6b (m : Means) : Bool := m != .other

/-- § 6(c): "the hearing may not be held before the eighth day after the day on
which the applicant and the state are provided notice". A choice: where the two
get notice on different days, the count is from the later (`hearingNotice`). -/
def hearingAllowed (noticeApplicant noticeState hearing : Day) : Bool :=
  decide ((noticeApplicant.later noticeState).plus 8 ≤ hearing)

inductive Appointee where
  | attorney | magistrate | other
  deriving DecidableEq, Repr

/-- § 6(d): "The court may appoint an attorney or magistrate to hold a hearing
ordered under this section and make findings of fact." -/
def mayAppoint (x : Appointee) (hearingOrdered : Bool) : Bool := hearingOrdered && x != .other

/-- § 6(d): "An attorney appointed under this subsection is entitled to
compensation as provided by Article 26.05." The subsection gives a magistrate
none. -/
def entitledToCompensation (x : Appointee) : Bool := x == .attorney

example : orderDue (some (date 2022 3 31)) = some (date 2022 5 30) ∧
    orderDue (some (date 2022 3 31)) (· == date 2022 5 30) = some (date 2022 5 31) ∧
    orderDue none = none := by decide
example : named6b .personalRecollection = true ∧ named6b .other = false := by decide
-- Notice on 1 and 3 April: not before the 11th.
example : hearingAllowed (date 2022 4 1) (date 2022 4 3) (date 2022 4 11) = true ∧
    hearingAllowed (date 2022 4 1) (date 2022 4 3) (date 2022 4 10) = false := by decide
example : mayAppoint .magistrate true = true ∧ mayAppoint .attorney false = false ∧
    mayAppoint .other true = false := by decide
example : entitledToCompensation .attorney = true ∧ entitledToCompensation .magistrate = false := by
  decide

/-! ## 6. §§ 7–8: the order and the appeal -/

inductive Relief where
  | granted
  /-- Granted in part and denied in part. -/
  | grantedInPart
  | denied
  deriving DecidableEq, Repr

structure Order where
  written : Bool := true
  relief : Relief
  /-- It denies the application "as frivolous". -/
  asFrivolous : Bool := false
  findingsAndConclusions : Bool := false

/-- § 7(a): if "the applicant is manifestly entitled to no relief" as determined
"from the face of an application or documents attached", "a written order denying
the application as frivolous. In any other case ... a written order including
findings of fact and conclusions of law." `manifest` is the court's
determination from those papers alone. -/
def s7a (manifest : Bool) (o : Order) : Bool :=
  o.written &&
    (if manifest then o.relief == .denied && o.asFrivolous else o.findingsAndConclusions)

/-- § 7(a): "The court may require the prevailing party to submit a proposed order." -/
def mayRequireProposedOrder (prevailing : Bool) : Bool := prevailing

inductive CopyMethod where
  | certifiedMail | secureEmail | other
  deriving DecidableEq, Repr

/-- The means of § 7(b) for a copy sent on `sent`. "or by secure electronic mail"
was added by S.B. 354 (2013), for documents delivered from 18 May 2013. -/
def copyMethodAllowed (sent : Day) : CopyMethod → Bool
  | .certifiedMail => true
  | .secureEmail => decide (date 2013 5 18 ≤ sent)
  | .other => false

/-- § 7(b): "the clerk of the court shall immediately ... send a copy of the
order to the applicant and to the state". `none`: none sent to that one. -/
def s7b (sent : Day) (toApplicant toState : Option CopyMethod) (immediately : Bool) : Bool :=
  immediately && toApplicant.any (copyMethodAllowed sent) && toState.any (copyMethodAllowed sent)

/-- § 8: "If the application is denied in whole or part, the applicant may appeal
under Article 44.02 and Rule 31". -/
def applicantMayAppeal (r : Relief) : Bool := r == .denied || r == .grantedInPart

/-- § 8: "If the application is granted in whole or part, the state may appeal
under Article 44.01 and Rule 31". Art. 44.01(k) says the same of "an order
granting relief"; who files for the State and by when is art. 44.01. -/
def stateMayAppeal (r : Relief) : Bool := r == .granted || r == .grantedInPart

example : s7a true { relief := .denied, asFrivolous := true } = true ∧
    s7a false { relief := .denied, asFrivolous := true } = false ∧
    s7a false { relief := .denied, findingsAndConclusions := true } = true ∧
    s7a false { relief := .granted, findingsAndConclusions := true } = true ∧
    s7a true { relief := .denied, findingsAndConclusions := true } = false := by decide
example : mayRequireProposedOrder true = true ∧ mayRequireProposedOrder false = false := by decide
example : s7b (date 2022 6 1) (some .certifiedMail) (some .secureEmail) true = true ∧
    s7b (date 2012 6 1) (some .certifiedMail) (some .secureEmail) true = false ∧
    s7b (date 2022 6 1) (some .certifiedMail) none true = false := by decide
example : applicantMayAppeal .grantedInPart = true ∧ stateMayAppeal .grantedInPart = true ∧
    applicantMayAppeal .granted = false ∧ stateMayAppeal .denied = false := by decide

/-! ## 7. § 9: subsequent applications -/

/-- § 9(a): is `p` "an initial application under this article" that had its
"final disposition" before `filed`? A choice: a ruling on the relief counts, a
denial as frivolous included, and a dismissal does not (`finalDisposition`).
Art. 11.07 § 4(a) says "challenging the same conviction"; § 9(a) does not speak
of what the earlier application challenged, so one that attacked only conditions
counts (`priorOnConditions`). -/
def Prior.closes (p : Prior) (filed : Day) : Bool :=
  p.underThisArticle && p.how != .dismissed && p.finalOn.any fun d => decide (d < filed)

/-- "a subsequent application ... filed after final disposition of an initial
application under this article". -/
def subsequent (a : Application) : Bool := a.priors.any fun p => p.closes a.filed

/-- "the date the applicant filed the previous application". A choice: the latest
filing among the applications that had a final disposition, as `Prior.closes`
has it; a later one still pending, or dismissed, does not move the date
(`whichPreviousApplication`). -/
def previousFiled (a : Application) : Day :=
  HabeasCorpus.lastFiled (fun _ => true)
    ((a.priors.filter fun p => p.closes a.filed).map fun p => { filed := p.filed })

/-- § 9(b): a legal basis is unavailable "if the legal basis was not recognized by
and could not have been reasonably formulated from a final decision of the United
States Supreme Court, a court of appeals of the United States, or a court of
appellate jurisdiction of this state on or before that date". -/
def s9b (c : HabeasCorpus.Claim) (d : Day) : Bool := HabeasCorpus.legalUnavailable c d

/-- § 9(c): a factual basis is unavailable "if the factual basis was not
ascertainable through the exercise of reasonable diligence on or before that
date". -/
def s9c (c : HabeasCorpus.Claim) (d : Day) : Bool := HabeasCorpus.factUnavailable c d

/-- § 9(a): "sufficient specific facts establishing that the current claims and
issues have not been and could not have been presented previously ... because the
factual or legal basis for the claim was unavailable". A choice: a claim
already presented is not revived here by a new basis. That is no longer the
reading of the like words of arts. 11.07 and 11.071
(`HabeasCorpus.representedOnNewBasis_ruling`), and no case found applies those
decisions to art. 11.072 (`CaseLaw.representedOnNewBasis11072`). -/
def meetsException (a : Application) (g : Ground) : Bool :=
  g.specificFacts && HabeasCorpus.newBasis g.claim (previousFiled a)

/-- § 9(a): "a court may not consider the merits of or grant relief based on the
subsequent application unless" the exception is met. A choice: the exception is
tested ground by ground, so a ground that meets it is heard beside one that does
not (`barByGround`). -/
def barred (a : Application) (g : Ground) : Bool := subsequent a && !meetsException a g

/-- The other reading of "the subsequent application unless the application
contains ... facts establishing that the current claims and issues": one ground
that fails the exception bars the whole application. -/
def barredApplicationWide (a : Application) : Bool :=
  subsequent a && !a.grounds.all (meetsException a)

private def denied2019 : Prior := { filed := date 2018 5 1, finalOn := some (date 2019 2 1) }

example : denied2019.closes (date 2022 3 1) = true ∧ denied2019.closes (date 2019 2 1) = false ∧
    { denied2019 with how := Disposal.dismissed }.closes (date 2022 3 1) = false ∧
    { denied2019 with how := Disposal.frivolous }.closes (date 2022 3 1) = true ∧
    { denied2019 with underThisArticle := false }.closes (date 2022 3 1) = false ∧
    { denied2019 with finalOn := none }.closes (date 2022 3 1) = false := by decide
example : subsequent { filed2022 with priors := [denied2019] } = true ∧ subsequent filed2022 = false := by
  decide
example : previousFiled { filed2022 with priors := [denied2019, { denied2019 with filed := date 2016 1 1 }] }
    = date 2018 5 1 := by decide
-- A rule first recognized in June 2020 was unavailable to a 2018 application.
example : s9b { legalBasis := some ⟨some (date 2020 6 1), some (date 2020 6 1)⟩ } (date 2018 5 1) = true ∧
    s9b { legalBasis := some ⟨some (date 2020 6 1), some (date 2017 1 1)⟩ } (date 2018 5 1) = false := by
  decide
-- Facts that diligence would have found on the day itself were available.
example : s9c { factAscertainable := some (date 2018 5 2) } (date 2018 5 1) = true ∧
    s9c { factAscertainable := some (date 2018 5 1) } (date 2018 5 1) = false := by decide
example : barred { filed2022 with priors := [denied2019] } {} = true ∧
    barred { filed2022 with priors := [denied2019] }
      { specificFacts := true, claim := { factAscertainable := some (date 2021 1 1) } } = false ∧
    barred { filed2022 with priors := [denied2019] }
      { claim := { factAscertainable := some (date 2021 1 1) } } = true := by decide
example : meetsException { filed2022 with priors := [denied2019] }
    { specificFacts := true, claim := { factAscertainable := some (date 2018 1 1) } } = false := by decide

-- A later application still pending does not move the date: facts ascertainable
-- in 2019, before it was filed in 2020, still count as unavailable.
private def pending2020 : Prior := { filed := date 2020 6 1, finalOn := none }

example : previousFiled { filed2022 with priors := [denied2019, pending2020] } = date 2018 5 1 ∧
    barred { filed2022 with priors := [denied2019, pending2020] }
      { specificFacts := true, claim := { factAscertainable := some (date 2019 1 1) } } = false := by
  decide

/-! ## 8. One ground of one application -/

inductive Screen where
  /-- Not a community supervision case, or filed before the article existed. -/
  | wrongArticle
  /-- § 2(a). -/
  | wrongClerk
  /-- § 2(b). -/
  | neverSupervised
  /-- § 2(b): the ground challenges neither the conviction or order nor a condition. -/
  | notAChallenge
  /-- § 3(a). -/
  | appealAvailable
  /-- § 3(b). -/
  | motionToAmendFirst
  /-- § 9(a). -/
  | subsequentBarred
  /-- § 3(c). -/
  | conditionNotConstitutional
  /-- The court may consider the merits. -/
  | merits
  deriving DecidableEq, Repr

def screenGround (a : Application) (g : Ground) : Screen :=
  if !(decide (enacted ≤ a.filed) && s1 a.judgment) then .wrongArticle
  else if !s2a a then .wrongClerk
  else if !beenSupervised a then .neverSupervised
  else if g.target == .other then .notAChallenge
  else if !s3a a then .appealAvailable
  else if !s3b a then .motionToAmendFirst
  else if barred a g then .subsequentBarred
  else if !s3c g then .conditionNotConstitutional
  else .merits

/-- Every ground in the application, in order. -/
def screen (a : Application) : List Screen := a.grounds.map (screenGround a)

example : screen filed2022 = [.merits] := by decide
example : screen { filed2022 with judgment := { disposition := .sentence } } = [.wrongArticle] := by decide
example : screen { filed2022 with filedWith := 2 } = [.wrongClerk] := by decide
example : screen { filed2022 with supervisionBegan := none } = [.neverSupervised] := by decide
example : screen { filed2022 with appeal := .open } = [.appealAvailable] := by decide
example : screen { filed2022 with grounds := [{ target := .conditions }] } = [.motionToAmendFirst] := by decide
-- A conviction attacked together with a condition on a statutory ground: the
-- first is heard, the second is not.
example : screen { filed2022 with grounds := [{}, { target := .conditions, constitutional := false }] }
    = [.merits, .conditionNotConstitutional] := by decide
example : screen { filed2022 with priors := [denied2019] } = [.subsequentBarred] := by decide

private def oneNewOneOld : Application :=
  { filed2022 with
    priors := [denied2019]
    grounds := [{ specificFacts := true, claim := { factAscertainable := some (date 2021 1 1) } }, {}] }

-- One new ground and one old: ground by ground the first is heard; read for the
-- whole application, neither is.
example : screen oneNewOneOld = [.merits, .subsequentBarred] ∧
    barredApplicationWide oneNewOneOld = true := by decide

/-! ## 9. Statements -/

/-- § 1 reaches exactly the judgments `HabeasCorpus.vehicle` sends to art. 11.072. -/
theorem s1_iff_vehicle (j : HabeasCorpus.Judgment) :
    s1 j = true ↔ HabeasCorpus.vehicle j = .art11072 := by
  cases hd : j.disposition <;> cases hf : j.felony <;> simp [s1, HabeasCorpus.vehicle, hd, hf]

/-- A ground that may be decided belongs to an application on which the writ issued. -/
theorem merits_has_writ (a : Application) (g : Ground) (hg : g ∈ a.grounds)
    (h : screenGround a g = .merits) : writIssues a = true := by
  unfold screenGround at h
  repeat' split at h
  all_goals try contradiction
  have c : challengesValidity a = true := by
    simp only [challengesValidity, List.any_eq_true]
    exact ⟨g, hg, by simp_all⟩
  simp_all [writIssues, filedUnderArticle, s2b]

/-- § 3(c): a condition is decided only on a constitutional ground. -/
theorem condition_merits_constitutional (a : Application) (g : Ground)
    (h : screenGround a g = .merits) (ht : g.target = .conditions) : g.constitutional = true := by
  unfold screenGround at h
  repeat' split at h
  all_goals try contradiction
  simp_all [s3c]

/-- § 3(b) asks nothing of an application that also challenges the conviction or order. -/
theorem mixed_needs_no_motion (a : Application) (g : Ground) (hg : g ∈ a.grounds)
    (ht : g.target = .convictionOrOrder) : s3b a = true := by
  have : a.grounds.any (fun g => g.target == .convictionOrOrder) = true := by
    simp only [List.any_eq_true]; exact ⟨g, hg, by simp [ht]⟩
  simp [s3b, conditionOnly, this]

/-- The ground-by-ground reading never bars more than the application-wide one. -/
theorem barred_ground_barred_wide (a : Application) (g : Ground) (hg : g ∈ a.grounds)
    (h : barred a g = true) : barredApplicationWide a = true := by
  simp only [barred, Bool.and_eq_true, Bool.not_eq_true'] at h
  have : a.grounds.all (meetsException a) = false := by
    simp only [List.all_eq_false]
    exact ⟨g, hg, by simp [h.2]⟩
  simp [barredApplicationWide, h.1, this]

/-- A first application is never barred. -/
theorem first_not_barred (a : Application) (g : Ground) (h : a.priors = []) : barred a g = false := by
  simp [barred, subsequent, h]

/-- While no earlier application has a final disposition, nothing is barred. -/
theorem pending_does_not_bar (a : Application) (g : Ground) (h : ∀ p ∈ a.priors, p.finalOn = none) :
    barred a g = false := by
  have : subsequent a = false := by
    simp only [subsequent, List.any_eq_false]
    intro p hp; simp [Prior.closes, h p hp]
  simp [barred, this]

/-- § 9 has no exception for innocence, unlike art. 11.07 § 4(a)(2): pleading it
changes nothing. -/
theorem no_innocence_route (a : Application) (g : Ground) (v i : Bool) :
    barred a { g with claim := { g.claim with pleadsViolation := v, pleadsInnocence := i } }
      = barred a g := rfl

/-- The State's last day is never before the 30th day. -/
theorem answer_at_least_30 (served : Day) (x y : Bool) (holiday : Holidays) :
    served.plus 30 ≤ answerLastDay served x y holiday := by
  refine Nat.le_trans ?_ (Day.le_rollPast _ _ _)
  split <;> simp only [Day.plus] <;> omega

/-- The two sides' electronic options differ: an applicant filing from September
2021 may serve through the filing manager, the State may not. -/
theorem state_may_not_eserve (filed : Day) (h : date 2021 9 1 ≤ filed) :
    methodAllowed filed .electronicFilingManager = true ∧ s5d .electronicFilingManager = false := by
  exact ⟨decide_eq_true h, rfl⟩

/-- §§ 6(a) and (c) can collide: if either side gets notice of the hearing later
than 52 days after the answer, no lawful hearing day falls by the 60th day
itself. When that day is a weekend or holiday the order is due later
(`orderDue`), and a hearing may still come by then. -/
theorem late_notice_passes_60th (answered na ns hearing : Day)
    (late : answered.plus 52 < na ∨ answered.plus 52 < ns)
    (ok : hearingAllowed na ns hearing = true) : answered.plus 60 < hearing := by
  simp only [hearingAllowed, decide_eq_true_eq] at ok
  simp only [Day.le_def, Day.lt_def, Day.plus, Day.later_n] at *
  omega

/-- The collision is complete when the 60th day is not a weekend or holiday: such
late notice leaves no lawful hearing day by the day the order is due. -/
theorem late_notice_passes_orderDue (answered na ns hearing due : Day) (holiday : Holidays)
    (late : answered.plus 52 < na ∨ answered.plus 52 < ns)
    (ok : hearingAllowed na ns hearing = true)
    (open60 : closed holiday (answered.plus 60) = false)
    (hdue : orderDue (some answered) holiday = some due) : due < hearing := by
  have unmoved : (answered.plus 60).rollPast (closed holiday) = answered.plus 60 := by
    show LawCore.Day.rollPast (closed holiday) (answered.plus 60) (30 + 1) = _
    simp only [LawCore.Day.rollPast, open60, Bool.false_eq_true, ↓reduceIte]
  simp only [orderDue, Option.map_some, unmoved, Option.some.injEq] at hdue
  rw [← hdue]
  exact late_notice_passes_60th answered na ns hearing late ok

-- Answered 1 March 2022, the 60th day is Saturday 30 April and the order is due
-- Monday 2 May; notice on 24 April still allows a hearing on 2 May.
example : orderDue (some (date 2022 3 1)) = some (date 2022 5 2) ∧
    (date 2022 3 1).plus 52 < date 2022 4 24 ∧
    hearingAllowed (date 2022 4 24) (date 2022 4 24) (date 2022 5 2) = true := by decide

/-- § 8: every order leaves someone an appeal, and only a split one leaves both. -/
theorem someone_may_appeal (r : Relief) :
    (applicantMayAppeal r || stateMayAppeal r) = true ∧
      ((applicantMayAppeal r && stateMayAppeal r) = true ↔ r = .grantedInPart) := by
  cases r <;> decide

/-- A proper frivolous denial is one the applicant may appeal and the State may not. -/
theorem frivolous_appeal (o : Order) (h : s7a true o = true) :
    applicantMayAppeal o.relief = true ∧ stateMayAppeal o.relief = false := by
  simp [s7a] at h
  obtain ⟨-, hr, -⟩ := h
  rw [hr]; decide

/-! ## 10. Questions only case law can settle -/

def statutoryCountyCourt : OpenQuestion where
  sections := [(.CR, "11.05"), (.GV, "25.0003")]
  question := "Are a statutory county court and its judge among \"the county courts, or any judge of those courts\" that may issue the writ under art. 11.05?"
  assumed := "Yes, by Gov't Code § 25.0003(a)."

def revokedSupervision : OpenQuestion where
  sections := [(.CR, "11.072"), (.CR, "11.07")]
  question := "May a person whose community supervision was revoked and sentence put into effect attack the original conviction or order under art. 11.072, having \"been\" on community supervision?"
  assumed := "No: § 1 speaks of an order or judgment \"ordering community supervision\"; a felony goes to art. 11.07."

def lapsedAppeal : OpenQuestion where
  sections := [(.CR, "11.072"), (.CR, "44.02")]
  question := "Does § 3(a) forbid an application for relief that an appeal could have given when the time to appeal has passed?"
  assumed := "No: \"could obtain\" speaks of the filing day."

def motionNeedsRuling : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "Under § 3(b), is filing the motion to amend enough, or must the court have refused it before the application is filed?"
  assumed := "Filing is enough, on or before the day of the application."

def conditionAfterSupervision : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "May a person no longer on community supervision, who never moved to amend, challenge only a condition of it, no motion to amend being possible any longer?"
  assumed := "No: § 3(b) applies as written."

def writOnDefectiveFiling : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "Does the writ issue by operation of law on an application that § 2 or § 3(a) does not allow, or that has not met § 3(b) or (c)?"
  assumed := "Not on one that § 2 or § 3(a) does not allow; yes on one that fails only § 3(b) or (c)."

def extensionTiming : OpenQuestion where
  sections := [(.CR, "11.072"), (.GV, "311.014")]
  question := "May the State's one 30-day extension under § 5(c) be granted after the 30th day, and from which day do its 30 days run when the 30th is a Saturday, Sunday or legal holiday?"
  assumed := "It may be granted at any time; it runs from the 30th day, and only the final end is carried to a business day."

def noAnswerDeadline : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "When the State files no answer, as § 5(b) allows, by what day must the court rule under § 6(a)?"
  assumed := "The text sets none."

def lateAnswer : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "Does an answer filed after the period of § 5(c) start the 60 days of § 6(a)?"
  assumed := "Yes, from the day it was filed."

def hearingNotice : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "When the applicant and the State receive notice of the hearing on different days, from which does § 6(c) count?"
  assumed := "From the later."

def finalDisposition : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "Which endings of an initial application are a \"final disposition\" under § 9(a)?"
  assumed := "A final ruling on the relief, a denial as frivolous included; not a dismissal."

def priorOnConditions : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "Does a final ruling on an application that challenged only conditions make a later attack on the conviction or order a subsequent application under § 9?"
  assumed := "Yes: § 9(a) speaks of \"an initial application under this article\", without \"challenging the same conviction\"."

def barByGround : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "Is the exception of § 9(a) tested claim by claim, or does one claim that could have been presented before bar the whole subsequent application?"
  assumed := "Claim by claim (`barred`)."

def whichPreviousApplication : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "Which is \"the previous application\" whose filing date § 9(a) measures availability against, when one filed after the last finally decided application is still pending or was dismissed?"
  assumed := "The latest filed that had a ruling on the relief, a denial as frivolous included (`previousFiled`)."

namespace CaseLaw

theorem statutoryCountyCourt_settled : Settled statutoryCountyCourt := sorry
theorem revokedSupervision_settled : Settled revokedSupervision := sorry
theorem lapsedAppeal_settled : Settled lapsedAppeal := sorry
theorem motionNeedsRuling_settled : Settled motionNeedsRuling := sorry
theorem conditionAfterSupervision_settled : Settled conditionAfterSupervision := sorry
theorem writOnDefectiveFiling_settled : Settled writOnDefectiveFiling := sorry
theorem extensionTiming_settled : Settled extensionTiming := sorry

def noAnswerDeadline_statute : StatuteAnswer noAnswerDeadline where
  citation := "Tex. Code Crim. Proc. art. 11.072, § 6(a)"
  code := .CR
  sect := "11.072"
  words := "Not later than the 60th day after the day on which the state's answer is filed, the trial \
    court shall enter a written order"
  holding := "§ 6(a) counts only from the filing of the State's answer, which § 5(b) does not require. \
    When none is filed the event never occurs, and the text sets no date."
  changed := false

theorem lateAnswer_settled : Settled lateAnswer := sorry
theorem hearingNotice_settled : Settled hearingNotice := sorry
theorem finalDisposition_settled : Settled finalDisposition := sorry
theorem priorOnConditions_settled : Settled priorOnConditions := sorry
theorem barByGround_settled : Settled barByGround := sorry
theorem whichPreviousApplication_settled : Settled whichPreviousApplication := sorry

/-- `meetsException`. -/
def representedOnNewBasis11072 : OpenQuestion where
  sections := [(.CR, "11.072")]
  question := "Under art. 11.072, § 9(a), may a claim that was presented in an earlier application be \
    heard again because a factual or legal basis for it has since become available, as arts. 11.07 \
    and 11.071 allow?"
  assumed := "No: a claim that has been presented is not one that \"could not have been \
    presented\" (`meetsException`)."

theorem representedOnNewBasis11072_settled : Settled representedOnNewBasis11072 := sorry

end CaseLaw

end TxLaw.Rules.CR.CommunitySupervisionHabeas
