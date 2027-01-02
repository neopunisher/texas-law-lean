import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 11.07 and 11.071: habeas corpus after conviction

From the official text, current through 2025, with the older words read from the
enrolled bills and from opinions that quote them.

**What it computes.**

* Which article an applicant must use (`vehicle` under today's text,
  `vehicleOn` for a filing day), and which court may grant relief.
* What becomes of one ground in an application (`screen1107`, `screen11071`):
  wrong article, no final conviction, no confinement, barred as subsequent,
  waived as late (art. 11.071, when the appointment dates are given), not
  cognizable, or open to a decision on the merits. Run it once per ground:
  the Court of Criminal Appeals dismisses some grounds and decides others.
* The § 4 and § 5 bars on subsequent applications and their exceptions.
* The filing date in a death case, the one 90-day extension, lateness and
  waiver (§§ 4, 4A), and the dates for the State's answer, findings and hearing.
* Counsel, expenses and the state's reimbursement cap (§§ 2, 2A, 3).

**Case law followed.** *Ex parte McPherson*, 32 S.W.3d 860, and *Ex parte
Torres*, 943 S.W.2d 469 (which earlier applications count); *Ex parte Brooks*,
219 S.W.3d 396 (the innocence exception); *Ex parte Sledge*, 391 S.W.3d 104
(the bar reaches jurisdictional claims); *Ex parte Whiteside*, 12 S.W.3d 819 (the
bar reaches a later application about only the administration of the sentence);
*Ex parte Hood*, 211 S.W.3d 767 (a legal basis that could have been formulated
is available, and one exhausted by earlier presentation can become new again);
*Ex parte Kussmaul*, 548 S.W.3d 606 (a claim presented before may come back on
new facts or new law); *Hood* and *Kussmaul* (a dismissed application can be
"the previous application"); *Ex parte Reynoso*, 257 S.W.3d 715 (a death-case filing date on
a weekend); *Ex parte Townsend*, 137 S.W.3d 79,
*Ex parte Carter* (2017), *Ex parte Rich*, 194 S.W.3d 508 (what may be raised);
*Ex parte Renier*, 734 S.W.2d 349 (confinement before 1995).

**Dates.** Functions that take a filing day follow the text for that day.
A death sentence goes to art. 11.071 only from 1 September 1995; before that it
is an art. 11.07 case (`vehicleOn`). The § 4 and § 5 bars reach applications filed on or after 1 September 1995.
The State's time to answer under art. 11.07 is modelled from 1 September 1999,
and art. 11.071's filing date for counsel appointed from 1 September 1999; before
that they are `none` (the filing date unless a § 4A date is given). The other
art. 11.071 periods (answer, issues order, findings, hearing) are today's whatever
the day: §§ 7(a), 8 and 9 were amended in 1997 and 1999, and the older periods are
not modelled. The case law on cognizability is applied as it now stands, whatever
the date.

**Judgments the courts must make** are entered as facts about what was pleaded
or when something could first have been found: the day a factual basis was
ascertainable with reasonable diligence, the day a legal basis was recognized
or could be formulated, for a claim presented before the day a statute or
binding decision gave it a legal basis anew, whether a dismissed application was
considered, whether the application pleads specific facts of a constitutional
violation and of innocence.

**Art. 11.073** makes a claim on new science cognizable (`Ground.newScience`),
and its (c) says such a claim on evidence not then ascertainable could not have
been presented before: enter that day as `factAscertainable`.

**Not modelled.** Whether any ground is true, or relief granted; laches, which
is equitable discretion; deference to findings; art. 11.072, Chapter 64 and
art. 11.073(b)'s test for granting relief; the form of the application (Tex. R. App. P. 73); exhaustion of
time-credit claims (Gov't Code § 501.0081); §§ 6 and 7 of art. 11.07 (notice);
weekends and holidays at the end of a period, except the art. 11.071 filing date
(`lastFilingDay`, Gov't Code § 311.014(b)). This is a reading aid, not legal
advice.

**Case-law limits and exceptions not modelled**, on which the articles have no
words, so that `screen1107` and `screen11071` can differ from the court:
a new rule that does not apply retroactively to a final case (*Ex parte Lave*,
256 S.W.3d 235, dismissed although the legal basis was new); a double jeopardy
violation clearly apparent on the face of the record, which may be raised
though not appealed (*Gonzalez v. State*, 8 S.W.3d 640); a complaint of no
evidence, as distinct from insufficient evidence (*Ex parte Barfield*, 1985);
competency to be executed, which is decided under art. 46.05 and is not
cognizable on habeas (*Staley v. State*, 2013).
-/

namespace TxLaw.Rules.CR.HabeasCorpus

def cites : List (Code × String) :=
  [(.CR, "11.07"), (.CR, "11.071"), (.CR, "11.073"), (.GV, "311.002"), (.GV, "311.014")]

#guard citesExist cites

/-! ## 1. Which article, and which court -/

/-- What the trial court did. -/
inductive Disposition where
  /-- No conviction or deferral: pretrial, bail, extradition. -/
  | noJudgment
  | deferredAdjudication
  /-- A conviction with the sentence suspended and the defendant on community supervision. -/
  | communitySupervision
  /-- A sentence put into effect (prison, state jail, jail or fine), including
  after community supervision is revoked, or a death sentence commuted. -/
  | sentence
  | death
  deriving DecidableEq, Repr

structure Judgment where
  felony : Bool := true
  disposition : Disposition := .sentence
  /-- The time to appeal is still running, or an appeal is pending and mandate has not issued. -/
  appealOpen : Bool := false

inductive Vehicle where
  | art1107 | art11071 | art11072
  /-- Neither: no conviction, or a misdemeanor without community supervision. -/
  | other
  deriving DecidableEq, Repr

/-- Art. 11.07 § 1: "a felony judgment imposing a penalty other than death".
Art. 11.071 § 1: "a judgment imposing a penalty of death", "Notwithstanding any
other provision of this chapter". Community supervision and deferred
adjudication go to art. 11.072 (enacted 2003; before it, too, they were outside
art. 11.07, there being no final conviction: *Renier*). This is today's text;
`vehicleOn` follows the text for a filing day. -/
def vehicle (j : Judgment) : Vehicle :=
  match j.disposition with
  | .death => .art11071
  | .communitySupervision | .deferredAdjudication => .art11072
  | .sentence => if j.felony then .art1107 else .other
  | .noJudgment => .other

/-- `vehicle` for an application filed on `filed`. The words "imposing a penalty
other than death" (art. 11.07 § 1), and art. 11.071, date from Acts 1995, 74th
Leg., ch. 319, effective 1 September 1995. Before then art. 11.07 reached every
final felony conviction, a death sentence included: "After final conviction in
any felony case the writ must be made returnable to the Court of Criminal
Appeals of Texas" (Acts 1943, 48th Leg., p. 354, § 1, as quoted in *Renier*,
Teague, J., dissenting; carried into former § 2(a)). -/
def vehicleOn (filed : Day) (j : Judgment) : Vehicle :=
  if decide (filed < date 1995 9 1) && j.disposition == .death then
    if j.felony then .art1107 else .other
  else vehicle j

inductive Forum where
  | convictingCourt | courtOfAppeals | courtOfCriminalAppeals
  deriving DecidableEq, Repr

/-- § 3(a): "After final conviction in any felony case, the writ must be made
returnable to the Court of Criminal Appeals"; § 5: that procedure "shall be
exclusive and any other proceeding shall be void". Says `true` only of that
case; other writs are outside this block. -/
def onlyCCAMayGrant (j : Judgment) : Bool :=
  (vehicle j == .art1107 && !j.appealOpen) || vehicle j == .art11071

def mayGrantRelief (j : Judgment) (f : Forum) : Bool :=
  !onlyCCAMayGrant j || f == .courtOfCriminalAppeals

/-- A court of appeals may hear a mandamus about material for a future art. 11.07
application only when none is pending (*Padieu v. Court of Appeals*, Tex. Crim.
App., 9 January 2013). -/
def appealsCourtMayHearMandamus (applicationPending : Bool) : Bool := !applicationPending

/-! ## 2. Confinement, art. 11.07 § 3(c)

"Confinement means confinement for any offense or any collateral consequence
resulting from the conviction that is the basis of the instant habeas corpus."
The words date from 1995. Before them, art. 11.07 was "reserved for an
applicant in 'confinement'", which a discharged conviction's lingering effects
were not (*Ex parte Renier*). -/

def confined (filed : Day) (inCustody collateralConsequence : Bool) : Bool :=
  inCustody || (decide (date 1995 9 1 ≤ filed) && collateralConsequence)

/-! ## 3. Earlier applications -/

/-- What an application or ground attacks. -/
inductive Attacks where
  /-- "the validity of the prosecution or the judgment of guilt", or the sentence in the judgment. -/
  | judgment
  /-- Only a lost appeal or petition for discretionary review. -/
  | outOfTimeAppeal
  /-- How the sentence is being carried out: time credit, parole, discipline. -/
  | sentenceAdministration
  deriving DecidableEq, Repr

inductive Result where
  | pending
  /-- Every claim raised was decided on its merits (granted or denied). -/
  | merits
  /-- Dismissed, or claims left undecided: non-compliance, no jurisdiction, or
  an out-of-time appeal granted with the other claims dismissed. A writ returned
  for non-compliance, or otherwise never considered, must also be entered with
  `Prior.considered := false`; left at the default, it can fix the day of "the
  previous application". -/
  | dismissed
  deriving DecidableEq, Repr

structure Prior where
  filed : Day
  /-- The same cause number. -/
  sameConviction : Bool := true
  attacks : Attacks := .judgment
  result : Result := .merits
  /-- Read only for a dismissed one: the court considered it, as when it is
  dismissed as subsequent. `false` for one never considered, such as one
  returned for non-compliance. -/
  considered : Bool := true

/-- § 4(a): "final disposition of an initial application challenging the same
conviction". *McPherson*: the bar "is limited to instances in which the initial
application raises claims regarding the validity of the prosecution or the
judgment of guilt". *Torres*, as read in *Rawlinson*: final disposition is one
"relating to the merits of all the claims raised". -/
def Prior.closes1107 (p : Prior) : Bool :=
  p.sameConviction && p.attacks == .judgment && p.result == .merits

/-- Art. 11.071 § 5(a): "filed after filing an initial application". No final
disposition is needed. A dismissed filing does not make a later one subsequent (`dismissedPrior`),
though it may be the previous one (`previous11071`). -/
def Prior.closes11071 (p : Prior) : Bool :=
  p.sameConviction && p.attacks == .judgment && p.result != .dismissed

/-- Dismissed, and so not counted by `closes1107` or `closes11071`, but still
"the previous application" from whose filing day § 4(a)(1) and § 5(a)(1) measure
unavailability: a claim must have been unavailable for an application dismissed
under § 5 too (*Hood*, 211 S.W.3d at 774-75), and *Kussmaul* (548 S.W.3d at
631-32) measured from applications dismissed under § 4, passing over one
dismissed for non-compliance and re-filed. Whether the court considered it is a
fact to enter (`considered`); the default is that it did. -/
def Prior.dismissedButPrevious (p : Prior) : Bool :=
  p.sameConviction && p.attacks == .judgment && p.result == .dismissed && p.considered

/-- The applications that fix "the previous application" under art. 11.07. -/
def Prior.previous1107 (p : Prior) : Bool := p.closes1107 || p.dismissedButPrevious

/-- The same under art. 11.071. -/
def Prior.previous11071 (p : Prior) : Bool := p.closes11071 || p.dismissedButPrevious

/-! ## 4. One ground for relief -/

inductive Ground where
  /-- The court had no jurisdiction. -/
  | jurisdiction
  /-- A violation of a constitutional or fundamental right, including errors in
  time credit or parole that the court treats as denying due process. -/
  | constitutional
  /-- Scientific evidence not available at trial, or contradicting the State's
  (art. 11.073(a)–(b), applications filed from 1 September 2013). -/
  | newScience
  /-- Innocence shown by new evidence (*Ex parte Elizondo*). -/
  | actualInnocence
  /-- A sentence outside the range the law allows. -/
  | illegalSentence
  /-- A violation of a statute or procedural rule, and no more. -/
  | statutoryOnly
  /-- The evidence was legally insufficient (some evidence existed). -/
  | sufficiency
  deriving DecidableEq, Repr

/-- A new legal basis: the day of the first final decision of the courts named
in § 4(b) that recognized it, and of the first from which it "could ... have
been reasonably formulated". `none`: there was none before the new decision. -/
structure LegalBasis where
  recognized : Option Day := none
  formulable : Option Day := none

structure Claim where
  attacks : Attacks := .judgment
  ground : Ground := .constitutional
  /-- The trial record allowed it to be raised on direct appeal. -/
  couldHaveAppealed : Bool := false
  /-- Raised and rejected on direct appeal. -/
  rejectedOnAppeal : Bool := false
  /-- Rests on evidence that is not in the direct appeal record. -/
  newEvidence : Bool := false
  /-- Presented in an earlier application, even if it is now rested on new law
  or facts. It passes § 4(a)(1) or § 5(a)(1) only on new facts
  (`factAscertainable`) or new law (`renewedBasis`); `legalBasis` is not read
  for it (`revivedBasis`). -/
  presentedBefore : Bool := false
  /-- For a claim presented before: the day it was given a legal basis anew. A
  new statute does so, as art. 11.073 did (*Kussmaul*). So does, for a basis
  exhausted by the earlier presentation, a later binding decision relevant to
  the issue, of the Court of Criminal Appeals or the United States Supreme
  Court; an intermediate court's decision does not (*Hood*, at 776). -/
  renewedBasis : Option Day := none
  /-- The new law relied on, if the application relies on any. -/
  legalBasis : Option LegalBasis := none
  /-- If the application relies on new facts: the first day they could have been
  ascertained "through the exercise of reasonable diligence". -/
  factAscertainable : Option Day := none
  /-- Pleads specific facts of a violation of the United States Constitution. -/
  pleadsViolation : Bool := false
  /-- Pleads specific facts on which no rational juror could have found guilt. -/
  pleadsInnocence : Bool := false
  /-- Pleads such facts only as to a greater degree of the offense. -/
  pleadsInnocenceOfDegree : Bool := false
  /-- Art. 11.071 only: pleads clear and convincing facts that no rational juror
  would have answered a special issue for the State. -/
  pleadsSpecialIssue : Bool := false

structure Application where
  judgment : Judgment := {}
  filed : Day
  /-- In prison or jail, or on parole or mandatory supervision, under the judgment. -/
  inCustody : Bool := true
  collateralConsequence : Bool := false
  priors : List Prior := []
  claim : Claim := {}

/-! ### What may be raised

*Ex parte Carter*: habeas corpus "is available only for relief from
jurisdictional defects and violations of constitutional or fundamental rights".
*Townsend*: a claim that could have been raised on appeal is forfeited, though
not a lack of jurisdiction (*Ex parte Moss*) or an illegal sentence (*Rich*).
*Torres*: a claim raised and rejected on appeal is not heard again unless new
evidence supports it. Sufficiency of the evidence is not cognizable (*Ex parte
Perales*, 215 S.W.3d 418). -/

def cognizable (filed : Day) (c : Claim) : Bool :=
  match c.ground with
  | .newScience => decide (date 2013 9 1 ≤ filed)
  | .statutoryOnly | .sufficiency => false
  | .jurisdiction | .illegalSentence | .actualInnocence => true
  | .constitutional => (!c.couldHaveAppealed && !c.rejectedOnAppeal) || c.newEvidence

/-! ### The exceptions to the bar -/

/-- § 4(c), § 5(e): "a factual basis of a claim is unavailable on or before a
date ... if the factual basis was not ascertainable through the exercise of
reasonable diligence on or before that date". -/
def factUnavailable (c : Claim) (d : Day) : Bool :=
  c.factAscertainable.any fun a => decide (d < a)

/-- § 4(b): unavailable if "not recognized by and could not have been reasonably
formulated from" a final decision on or before the date. Art. 11.071 § 5(d)
says "or"; it is read the same way here (`legalBasisOr`). -/
def legalUnavailable (c : Claim) (d : Day) : Bool :=
  c.legalBasis.any fun l =>
    (l.recognized.all fun r => decide (d < r)) && (l.formulable.all fun f => decide (d < f))

/-- § 4(a)(1), § 5(a)(1): "the current claims and issues have not been and could
not have been presented previously ... because the factual or legal basis for
the claim was unavailable on the date the applicant filed the previous
application". This is the test for a claim not presented before;
`unavailabilityException` adds the claim that was. The art. 11.072 block uses
this one alone. -/
def newBasis (c : Claim) (previous : Day) : Bool :=
  !c.presentedBefore && (factUnavailable c previous || legalUnavailable c previous)

/-- A claim presented before, on a basis unavailable when the previous
application was filed: new facts (*Kussmaul*, 548 S.W.3d at 632-33, actual
innocence raised again on new DNA results) or new law since that day
(`Claim.renewedBasis`; *Kussmaul*, art. 11.073; *Hood*, an exhausted basis and
later binding precedent, restated in *Ex parte Moreno*, 245 S.W.3d 419).
A choice: *Kussmaul* is a § 4 case and *Hood* a § 5 case, and the two articles
are read alike (`representedOnNewBasis`). -/
def revivedBasis (c : Claim) (previous : Day) : Bool :=
  c.presentedBefore &&
    (factUnavailable c previous || c.renewedBasis.any fun d => decide (previous < d))

/-- The exception of art. 11.07 § 4(a)(1) and art. 11.071 § 5(a)(1), whether or
not the claim was presented before. -/
def unavailabilityException (c : Claim) (previous : Day) : Bool :=
  newBasis c previous || revivedBasis c previous

/-- § 4(a)(2), § 5(a)(2): "by a preponderance of the evidence, but for a
violation of the United States Constitution no rational juror could have found
the applicant guilty". *Brooks*: both the violation and innocence must be
pleaded. Innocence of the degree only is counted (`innocenceOfDegree`). -/
def innocenceException (c : Claim) : Bool :=
  c.pleadsViolation && (c.pleadsInnocence || c.pleadsInnocenceOfDegree)

/-- Art. 11.071 § 5(a)(3): the special issues. -/
def specialIssueException (c : Claim) : Bool := c.pleadsViolation && c.pleadsSpecialIssue

/-- The filing day of the latest earlier application that `counts` picks. -/
def lastFiled (counts : Prior → Bool) (ps : List Prior) : Day :=
  ps.foldl (fun d p => if counts p && decide (d < p.filed) then p.filed else d) ⟨0⟩

/-- Is this a "subsequent application" under art. 11.07 § 4? The section reaches
applications filed on or after 1 September 1995 (*Rawlinson*). Once an earlier
application challenging the conviction counts, every later one is subsequent,
including one about only the administration of the sentence (*Ex parte
Whiteside*, `CaseLaw.laterAdministrationClaim_ruling`). -/
def subsequent1107 (a : Application) : Bool :=
  decide (date 1995 9 1 ≤ a.filed) && a.priors.any Prior.closes1107

/-- § 4(a): "a court may not consider the merits of or grant relief" on it unless
(1) or (2). -/
def barred1107 (a : Application) : Bool :=
  subsequent1107 a &&
    !(unavailabilityException a.claim (lastFiled Prior.previous1107 a.priors)
      || innocenceException a.claim)

def subsequent11071 (a : Application) : Bool :=
  decide (date 1995 9 1 ≤ a.filed) && a.priors.any Prior.closes11071

/-- Art. 11.071 § 5(a)(1)–(3). If none is met the Court of Criminal Appeals
"shall issue an order dismissing the application as an abuse of the writ" (§ 5(c)). -/
def barred11071 (a : Application) : Bool :=
  subsequent11071 a &&
    !(unavailabilityException a.claim (lastFiled Prior.previous11071 a.priors)
      || innocenceException a.claim || specialIssueException a.claim)

/-! ### The result for one ground -/

inductive Screen where
  | wrongArticle | noFinalConviction | noConfinement
  /-- Dismissed as subsequent (abuse of the writ). -/
  | barred
  /-- Art. 11.071 only: filed late, and the ground was available in time (§ 4(e)). -/
  | waived
  | notCognizable
  /-- The court may consider the merits. -/
  | merits
  deriving DecidableEq, Repr

/-- The application is dismissed without the ground being decided. Art. 11.07
names no order for a ground that is not cognizable; `false` there follows
*Ex parte Carter* (2017), which denied. Courts have also dismissed such claims
(*Ex parte Truong*, 1989; *Staley*, 2013). -/
def Screen.dismisses : Screen → Bool
  | .wrongArticle | .noFinalConviction | .noConfinement | .barred | .waived => true
  | .notCognizable | .merits => false

def screen1107 (a : Application) : Screen :=
  if vehicleOn a.filed a.judgment != .art1107 then .wrongArticle
  else if a.judgment.appealOpen then .noFinalConviction
  else if !confined a.filed a.inCustody a.collateralConsequence then .noConfinement
  else if barred1107 a then .barred
  else if !cognizable a.filed a.claim then .notCognizable
  else .merits

/-! ## 5. Art. 11.07 § 3: answer and findings -/

/-- § 3(b): the State answers "not later than the 30th day after the date the
copy of the application is received"; 15th before 1 September 2021 (HB 3774
§ 8.01). -/
def stateAnswerDays (filed : Day) : Option Nat :=
  if date 2021 9 1 ≤ filed then some 30
  else if date 1999 9 1 ≤ filed then some 15
  else none

def stateAnswerDue (filed received : Day) : Option Day :=
  (stateAnswerDays filed).map received.plus

/-- § 3(c): within 20 days after the answer period the convicting court decides
whether there are unresolved facts; "Failure of the court to act within the
allowed 20 days shall constitute such a finding" (that there are none). -/
def deemedNoFactIssues (answerDue today : Day) (courtActed : Bool) : Bool :=
  !courtActed && decide (answerDue.plus 20 < today)

/-- § 3(d), since 1 September 2007: the State pays for additional forensic
testing, "except that the applicant shall pay ... if the applicant retains
counsel". § 3(e), added with it: that testing "does not include forensic DNA
testing as provided for in Chapter 64" (`chapter64Dna`). So `false` for such
testing means only that § 3(d) does not charge the applicant, not that the
applicant pays nothing: Chapter 64 has its own cost rules (art. 64.03), which
this block does not compute. -/
def applicantPaysTesting (filed : Day) (retainedCounsel : Bool) (chapter64Dna : Bool := false) : Bool :=
  retainedCounsel && !chapter64Dna && decide (date 2007 9 1 ≤ filed)

example : applicantPaysTesting (date 2010 1 1) true = true ∧
    applicantPaysTesting (date 2010 1 1) true true = false := by decide

/-! ## 6. Art. 11.071: counsel and expenses -/

/-- § 2(a): competent counsel unless the applicant elected to proceed pro se and
the court found, after a hearing, the election intelligent and voluntary. -/
def representationProper (competentCounsel electedProSe electionFoundVoluntary : Bool) : Bool :=
  competentCounsel || (electedProSe && electionFoundVoluntary)

/-- § 2(c): appointment "in no event later than 30 days" after the findings. -/
def appointmentTimely (findings appointed : Day) : Bool := decide (appointed ≤ findings.plus 30)

/-- § 2(e): after relief is denied, counsel moves for federal habeas counsel
"not later than the 15th day after the date the court of criminal appeals denies
relief or, if the case is filed and set for submission, the 15th day after the
date the court of criminal appeals issues a mandate". `mandate`: `none` while no
mandate has issued, when a filed and set case's 15 days have not begun. -/
def federalMotionTimely (denied moved : Day) (filedAndSet : Bool := false)
    (mandate : Option Day := none) : Bool :=
  if filedAndSet then mandate.all fun m => decide (moved ≤ m.plus 15)
  else decide (moved ≤ denied.plus 15)

/-- Denied 1 March, mandate 26 March: 5 April is in time only if the case was
filed and set. -/
example : federalMotionTimely (date 2024 3 1) (date 2024 4 5) true (some (date 2024 3 26)) = true ∧
    federalMotionTimely (date 2024 3 1) (date 2024 4 11) true (some (date 2024 3 26)) = false ∧
    federalMotionTimely (date 2024 3 1) (date 2024 4 5) = false := by decide

/-- § 2A(a): the state reimburses the county no more than $25,000; the rest is
"the obligation of the county". -/
def stateReimbursement (cost : Cents) : Cents := min cost 25_000_00
def countyShare (cost : Cents) : Cents := cost - stateReimbursement cost

/-- § 3(b): a request for prepayment is made "Not later than the 30th day before
the date the application ... is filed". -/
def expenseRequestTimely (requested filed : Day) : Bool := decide (requested.plus 30 ≤ filed)

/-- § 3(c): "shall grant a request for expenses in whole or in part if the
request for expenses is timely and reasonable". -/
def mustGrantExpenses (timely reasonable : Bool) : Bool := timely && reasonable

/-- What counsel may ask the convicting court for without notice to the State. -/
inductive ExParteRequest where
  | prepayment | reimbursement
  /-- An order to a non-party: records, access, removal of restraints. -/
  | orderToNonparty
  deriving DecidableEq, Repr

/-- "The only ex parte communications expressly authorized by Article 11.071
relate to the prepayment or reimbursement of expenses" (*In re TDCJ* (2026),
following *In re UTMB*, 677 S.W.3d 697). -/
def exParteAuthorized : ExParteRequest → Bool
  | .prepayment | .reimbursement => true
  | .orderToNonparty => false

/-! ## 7. Art. 11.071 §§ 4 and 4A: the filing date -/

structure CapitalFiling where
  /-- The convicting court appoints counsel under § 2. -/
  appointed : Day
  /-- The State's original brief on direct appeal is filed. -/
  stateBrief : Option Day := none
  /-- Day the convicting court ordered the 90-day extension, if it did. -/
  extensionOrdered : Option Day := none
  /-- A new filing date set by the Court of Criminal Appeals under § 4A. -/
  newDate : Option Day := none

/-- § 4(a): "not later than the 180th day after ... appoints counsel ... or not
later than the 45th day after the date the state's original brief is filed ...
whichever date is later". This text took effect 1 September 1999. -/
def originalDate (f : CapitalFiling) : Option Day :=
  if date 1999 9 1 ≤ f.appointed then
    let a := f.appointed.plus 180
    let b := (f.stateBrief.map (·.plus 45)).getD a
    some (if a < b then b else a)
  else none

/-- § 4(b): the court may, "before the filing date", "grant one 90-day extension
that begins on the filing date". A § 4A date replaces both. -/
def filingDate (f : CapitalFiling) : Option Day :=
  match f.newDate with
  | some d => some d
  | none =>
    (originalDate f).map fun d =>
      if f.extensionOrdered.any (fun o => decide (o < d)) then d.plus 90 else d

/-- The last day to file. Gov't Code § 311.014(b): a period whose last day "is a
Saturday, Sunday, or legal holiday" runs to the next day that is none of those
(§ 311.002(2): the chapter reaches later amendments of a code). A choice: the
90-day extension is counted from the day § 4(a) names, only its end being
carried, so the extension must still be ordered before that day (`filingDate`);
a § 4A date is carried the same way (`CaseLaw.filingDateOnAWeekend`). `holiday` says which days are legal holidays;
with none given, only weekends are carried. -/
def lastFilingDay (f : CapitalFiling) (holiday : Holidays := noHolidays) : Option Day :=
  (filingDate f).map fun d => d.rollPast fun x => isWeekend x || holiday x

/-- § 4(c): "An application filed after the filing date ... is untimely." -/
def untimely (f : CapitalFiling) (filed : Day) (holiday : Holidays := noHolidays) : Option Bool :=
  (lastFilingDay f holiday).map fun d => decide (d < filed)

/-- § 4(e): failure to file in time waives "all grounds for relief that were
available to the applicant before the last date on which an application could be
timely filed, except as provided by Section 4A". -/
def waived (f : CapitalFiling) (filed available : Day) (holiday : Holidays := noHolidays) :
    Option Bool :=
  (lastFilingDay f holiday).map fun d => decide (d < filed) && decide (available < d)

/-- What the Court of Criminal Appeals may do with late counsel, § 4A(b) and (f). -/
inductive LateRemedy where
  /-- (b)(2): the same counsel continues. -/
  | continueCounsel
  /-- (b)(3): new counsel is appointed. -/
  | newCounsel
  deriving DecidableEq, Repr

/-- The latest new filing date: "not more than 180 days from the date the court
permits the counsel to continue", or "270 days after the date the court appoints
new counsel". -/
def latestNewDate : LateRemedy → Day → Day
  | .continueCounsel, permitted => permitted.plus 180
  | .newCounsel, appointed => appointed.plus 270

/-- § 5(f): an amended or supplemental application not filed in time is treated
as a subsequent application. -/
def amendmentIsSubsequent (f : CapitalFiling) (filed : Day) (holiday : Holidays := noHolidays) :
    Option Bool := untimely f filed holiday

/-- § 4(e) for one claim: was its ground available before the day `last`? A
choice: it was unless its factual or legal basis was still unavailable, as
§ 5(d)–(e) measure that, on the day before (`CaseLaw.availableUnder4e`). -/
def availableBefore (c : Claim) (last : Day) : Bool :=
  !(factUnavailable c (last.minus 1) || legalUnavailable c (last.minus 1))

/-- One ground in a death case. Art. 11.071 needs no final conviction: the
application may be due while the direct appeal is pending. `filing`: the dates
§§ 4 and 4A run from. Without them, or where `filingDate` gives no date
(counsel appointed before 1 September 1999 and no § 4A date), lateness is not
checked. A subsequent application is judged by § 5.

A choice: a late first application is still open to a decision on a ground that
was not yet available (`availableBefore`), for § 4(e) waives only the grounds
that were. But § 4(c) calls the whole application untimely, § 4A(b)(1) lets the
court dismiss it if good cause is not shown, and § 6(a) issues the writ on "a
timely application" (`CaseLaw.lateUnavailableGround`). No § 4A dismissal is
applied. -/
def screen11071 (a : Application) (filing : Option CapitalFiling := none)
    (holiday : Holidays := noHolidays) : Screen :=
  if vehicleOn a.filed a.judgment != .art11071 then .wrongArticle
  else if barred11071 a then .barred
  else if !subsequent11071 a && filing.any (fun f =>
      (lastFilingDay f holiday).any fun d => decide (d < a.filed) && availableBefore a.claim d) then
    .waived
  else if !cognizable a.filed a.claim then .notCognizable
  else .merits

/-! ## 8. Art. 11.071 §§ 7–9: answer, findings, hearing -/

/-- § 7(a): 120 days from notice that the writ issued, extended to no later than
the 180th. -/
def capitalAnswerTimely (notice answered : Day) (extended : Bool) : Bool :=
  decide (answered ≤ notice.plus (if extended then 180 else 120))

/-- §§ 8(a), 9(a): the order saying whether fact issues exist is due "not later
than the 20th day after the last date the state answers". -/
def issuesOrderDue (answered : Day) : Day := answered.plus 20

/-- § 8(c): findings are due 15 days after proposed findings or 45 days after
the determination, "whichever occurs first". -/
def findingsDue (determined proposed : Day) : Day :=
  if proposed.plus 15 < determined.plus 45 then proposed.plus 15 else determined.plus 45

/-- § 9(b): the hearing within 30 days of the order, postponed "not more than 30 days". -/
def hearingDeadline (order : Day) (postponed : Bool) : Day :=
  order.plus (if postponed then 60 else 30)

/-- The dated rules above account for the amendments to these sections. -/
def versioned : List (Code × String) := cites

/-! ## 9. Statements -/

/-- Under today's text a death sentence is never an art. 11.07 case. -/
theorem death_is_never_1107 (j : Judgment) (h : j.disposition = .death) :
    vehicle j = .art11071 := by
  simp [vehicle, h]

/-- The same for any application filed from 1 September 1995. -/
theorem death_filed_since_1995_not_1107 (a : Application)
    (h : a.judgment.disposition = .death) (hf : ¬ a.filed < date 1995 9 1) :
    screen1107 a = .wrongArticle := by
  simp [screen1107, vehicleOn, vehicle, h, hf]

/-- A first application is not barred, whatever it pleads. -/
theorem first_application_not_barred (a : Application) (h : a.priors = []) :
    barred1107 a = false ∧ barred11071 a = false := by
  simp [barred1107, barred11071, subsequent1107, subsequent11071, h]

/-- Before the 1995 amendment there was no statutory bar. -/
theorem no_bar_before_1995 (a : Application) (h : ¬ date 1995 9 1 ≤ a.filed) :
    barred1107 a = false := by
  simp [barred1107, subsequent1107, h]

/-- *Sledge*: with no new basis and no innocence, a subsequent application is
barred whatever the ground, lack of jurisdiction included. -/
theorem bar_ignores_the_ground (a : Application) (g : Ground) :
    barred1107 { a with claim := { a.claim with ground := g } } = barred1107 a := by
  rfl

/-- The bar is met only by the exceptions: a subsequent ground that may be
decided pleads an unavailable basis or innocence. -/
theorem merits_needs_an_exception (a : Application) (h : screen1107 a = .merits)
    (s : subsequent1107 a = true) :
    unavailabilityException a.claim (lastFiled Prior.previous1107 a.priors) = true
      ∨ innocenceException a.claim = true := by
  have hb : barred1107 a = false := by
    cases hb : barred1107 a with
    | false => rfl
    | true =>
      unfold screen1107 at h
      rw [hb] at h
      repeat' split at h
      all_goals simp_all
  simp [barred1107, s] at hb
  cases hn : unavailabilityException a.claim (lastFiled Prior.previous1107 a.priors)
  · exact Or.inr (hb hn)
  · exact Or.inl rfl

/-- What was presented before comes back only on new facts or on law new since
the previous filing. -/
theorem presented_before_needs_new_facts_or_law (c : Claim) (d : Day)
    (h : c.presentedBefore = true) (e : unavailabilityException c d = true) :
    factUnavailable c d = true ∨ c.renewedBasis.any (fun r => decide (d < r)) = true := by
  simpa [unavailabilityException, newBasis, revivedBasis, h] using e

/-- The state never reimburses more than the cap, and nothing is lost. -/
theorem reimbursement_split (cost : Nat) :
    stateReimbursement cost ≤ 25_000_00 ∧ stateReimbursement cost + countyShare cost = cost := by
  exact ⟨Nat.min_le_right _ _, Nat.add_sub_cancel' (Nat.min_le_left _ _)⟩

/-! ### Worked cases -/

private def denied2007 : Prior := { filed := date 2007 1 10 }

-- A first application alleging ineffective assistance is heard.
example : screen1107 { filed := date 2010 2 1 } = .merits := by decide
-- The same after a merits denial, with nothing new: dismissed.
example : screen1107 { filed := date 2010 2 1, priors := [denied2007] } = .barred := by decide
-- *Akin*, *Marin*: the earlier writ sought only an out-of-time petition.
example : screen1107
    { filed := date 2010 6 16,
      priors := [{ denied2007 with attacks := .outOfTimeAppeal }] } = .merits := by decide
-- *Torres*: an earlier application that was dismissed does not make this one
-- subsequent.
example : screen1107
    { filed := date 2010 2 1,
      priors := [{ denied2007 with result := .dismissed }] } = .merits := by decide
-- *Arreaga*: twenty years for a third-degree felony passes through § 4(a)(2).
example : screen1107
    { filed := date 2008 6 1, priors := [denied2007],
      claim :=
        { ground := .illegalSentence, pleadsViolation := true, pleadsInnocenceOfDegree := true } } = .merits := by decide
-- *Sledge*: a jurisdictional complaint alone does not.
example : screen1107
    { filed := date 2012 7 1, priors := [denied2007],
      claim := { ground := .jurisdiction } } = .barred := by decide
-- *Gossett*: the sentence has discharged and no collateral consequence is raised.
example : screen1107 { filed := date 2014 1 1, inCustody := false } = .noConfinement := by decide
-- With a collateral consequence it is heard since 1995, not before.
example : screen1107
    { filed := date 2014 1 1, inCustody := false,
      collateralConsequence := true } = .merits := by decide
example : screen1107
    { filed := date 1990 1 1, inCustody := false,
      collateralConsequence := true } = .noConfinement := by decide
-- Probation and deferred adjudication are art. 11.072 matters.
example : screen1107
    { filed := date 2014 1 1,
      judgment := { disposition := .communitySupervision } } = .wrongArticle := by decide
-- No mandate yet: no final conviction.
example : screen1107 { filed := date 2014 1 1, judgment := { appealOpen := true } }
    = .noFinalConviction := by decide
-- *Carter*: an improper cumulation order, a statutory violation, is not cognizable.
example : screen1107 { filed := date 2015 1 1, claim := { ground := .statutoryOnly } }
    = .notCognizable := by decide
-- *Kussmaul*: actual innocence, presented before, raised again on DNA results
-- first obtainable after the earlier writ; with nothing new it is barred.
example : screen1107
    { filed := date 2015 1 1, priors := [denied2007],
      claim :=
        { ground := .actualInnocence, presentedBefore := true,
          factAscertainable := some (date 2012 6 1) } } = .merits := by decide
example : screen1107
    { filed := date 2015 1 1, priors := [denied2007],
      claim := { ground := .actualInnocence, presentedBefore := true } } = .barred := by decide
-- *Moreno*, on *Hood*: a *Penry* claim rejected on the first writ could come back
-- on *Abdul-Kabir* and *Brewer* (25 April 2007), decided after the 2003 writ
-- that was dismissed. A decision older than that dismissed writ does not bring
-- it back.
example : screen11071
    { judgment := { disposition := .death }, filed := date 2007 5 1,
      priors := [{ filed := date 1996 1 12 }, { filed := date 2003 6 1, result := .dismissed }],
      claim := { presentedBefore := true, renewedBasis := some (date 2007 4 25) } }
    = .merits := by decide
example : screen11071
    { judgment := { disposition := .death }, filed := date 2007 5 1,
      priors := [{ filed := date 1996 1 12 }, { filed := date 2003 6 1, result := .dismissed }],
      claim := { presentedBefore := true, renewedBasis := some (date 2001 6 4) } }
    = .barred := by decide
-- *Hood*: *Penry II* (4 June 2001) was new for the 1997 writ, not for the 2004
-- one dismissed under § 5.
example : screen11071
    { judgment := { disposition := .death }, filed := date 2005 6 22,
      priors := [{ filed := date 1997 12 22 }, { filed := date 2004 5 24, result := .dismissed }],
      claim := { legalBasis := some ⟨some (date 2001 6 4), some (date 2001 6 4)⟩ } }
    = .barred := by decide
-- *Kussmaul*: a writ returned for non-compliance does not move the day, so DNA
-- results obtained before it are still new; one dismissed under § 4 does.
example : screen1107
    { filed := date 2016 6 1,
      priors := [denied2007,
        { filed := date 2016 1 22, result := .dismissed, considered := false }],
      claim :=
        { ground := .actualInnocence, presentedBefore := true,
          factAscertainable := some (date 2012 6 1) } } = .merits := by decide
example : screen1107
    { filed := date 2016 6 1,
      priors := [denied2007, { filed := date 2016 1 22, result := .dismissed }],
      claim :=
        { ground := .actualInnocence, presentedBefore := true,
          factAscertainable := some (date 2012 6 1) } } = .barred := by decide
-- Death cases: art. 11.07 before 1 September 1995, art. 11.071 from then.
example : screen1107 { judgment := { disposition := .death }, filed := date 1988 1 1 }
    = .merits := by decide
example : screen11071 { judgment := { disposition := .death }, filed := date 1988 1 1 }
    = .wrongArticle := by decide
example : screen1107 { judgment := { disposition := .death }, filed := date 1995 9 1 }
    = .wrongArticle := by decide
-- A second capital writ relying on no new law or fact is an abuse. *Lave*'s
-- writ did rely on new law (*Crawford*); it was dismissed because that rule is
-- not retroactive (*Ex parte Keith*), which is not modelled.
example : screen11071
    { judgment := { disposition := .death }, filed := date 2007 3 1,
      priors := [{ filed := date 1998 1 26 }] } = .barred := by decide
-- A new Supreme Court rule, decided after the first writ, opens the door.
example : screen11071
    { judgment := { disposition := .death }, filed := date 2003 3 1,
      priors := [{ filed := date 1998 1 26 }],
      claim :=
        { legalBasis := some ⟨some (date 2002 6 20), some (date 2002 6 20)⟩ } }
    = .merits := by decide

-- Counsel appointed 1 March 2010, no State's brief yet: 180 days is 28 August.
example : filingDate { appointed := date 2010 3 1 } = some (date 2010 8 28) := by decide
-- A brief filed 1 August moves it to 15 September; an extension adds 90 days.
example : filingDate { appointed := date 2010 3 1, stateBrief := some (date 2010 8 1) }
    = some (date 2010 9 15) := by decide
example : filingDate { appointed := date 2010 3 1, extensionOrdered := some (date 2010 8 1) }
    = some (date 2010 11 26) := by decide
-- An extension ordered after the date has passed does nothing.
example : untimely { appointed := date 2010 3 1, extensionOrdered := some (date 2010 9 1) }
    (date 2010 10 1) = some true := by decide
-- 28 August 2010 is a Saturday, so Monday the 30th is in time; with the 30th a
-- holiday (supposed), the 31st is.
example : untimely { appointed := date 2010 3 1 } (date 2010 8 30) = some false ∧
    waived { appointed := date 2010 3 1 } (date 2010 8 30) (date 2009 1 1) = some false ∧
    untimely { appointed := date 2010 3 1 } (date 2010 8 31) = some true ∧
    untimely { appointed := date 2010 3 1 } (date 2010 8 31) (· == date 2010 8 30) = some false := by
  decide
-- A first capital application filed in 2012 for counsel appointed in March 2010:
-- a ground available at trial is waived; one whose facts could first have been
-- found in June 2011 is not. On time, neither is.
example : screen11071 { judgment := { disposition := .death }, filed := date 2012 3 1 }
    (some { appointed := date 2010 3 1 }) = .waived := by decide
example : screen11071
    { judgment := { disposition := .death }, filed := date 2012 3 1,
      claim := { factAscertainable := some (date 2011 6 1) } }
    (some { appointed := date 2010 3 1 }) = .merits := by decide
example : screen11071 { judgment := { disposition := .death }, filed := date 2010 8 30 }
    (some { appointed := date 2010 3 1 }) = .merits := by decide
-- A State's answer: 15 days for a 2020 filing, 30 for a 2022 filing.
example : stateAnswerDue (date 2020 1 1) (date 2020 1 1) = some (date 2020 1 16) ∧
    stateAnswerDue (date 2022 1 1) (date 2022 1 1) = some (date 2022 1 31) := by decide

/-! ## 10. Questions only case law can settle -/

/-- Art. 11.071 § 5(d) says a legal basis is unavailable if "not recognized by
**or** could not have been reasonably formulated from"; art. 11.07 § 4(b) says
"**and**". -/
def legalBasisOr : OpenQuestion where
  sections := [(.CR, "11.071"), (.CR, "11.07")]
  question := "Under art. 11.071 § 5(d), is a legal basis that could have been formulated, but had not been recognized, unavailable?"
  assumed := "No: it is read as art. 11.07 § 4(b), unavailable only if neither recognized nor reasonably formulable."

def dismissedPrior : OpenQuestion where
  sections := [(.CR, "11.071")]
  question := "Is a capital application subsequent when the only earlier one was dismissed without any claim being decided?"
  assumed := "No."

def laterAdministrationClaim : OpenQuestion where
  sections := [(.CR, "11.07")]
  question := "Does § 4 bar a later application that attacks only the administration of the sentence, after the conviction was attacked on the merits?"
  assumed := "Yes (`subsequent1107`), following Ex parte Whiteside; first written as no bar."

/-- *Ex parte Arreaga* (Tex. Crim. App. 2009), not designated for publication,
said yes; *Brooks* speaks of actual innocence. -/
def innocenceOfDegree : OpenQuestion where
  sections := [(.CR, "11.07"), (.CR, "11.071")]
  question := "Does pleading innocence of the degree of offense punished, but not of a lesser one, meet § 4(a)(2)?"
  assumed := "Yes."

/-- The words are "have not been and could not have been presented previously
... because the factual or legal basis for the claim was unavailable". *Ex parte
Kussmaul* let claims raised before proceed, and *Ex parte Hood* states that a
basis exhausted by earlier presentation can become available again (though it
dismissed Hood's application); the definitions follow them (`revivedBasis`). -/
def representedOnNewBasis : OpenQuestion where
  sections := [(.CR, "11.071"), (.CR, "11.07")]
  question := "May a claim that was presented before, raised again on a factual or legal basis then unavailable, pass § 5(a)(1) of art. 11.071 or § 4(a)(1) of art. 11.07?"
  assumed := "Yes, where its factual basis was unavailable when the previous application was filed or it \
    has since been given a new legal basis (`revivedBasis`); first written as no."

/-- *Ex parte Reynoso*; see `CaseLaw.filingDateOnAWeekend_ruling`. -/
def filingDateOnAWeekend : OpenQuestion where
  sections := [(.CR, "11.071"), (.GV, "311.014")]
  question := "When the day art. 11.071 § 4 names is a Saturday, Sunday or legal holiday, is an application filed on the next business day timely, and from which day does the 90-day extension run?"
  assumed := "Timely, by Gov't Code § 311.014(b). The extension is ordered before, and counted from, the day § 4(a) names and only its end is carried; a § 4A date is carried the same way."

/-- The case law has not been searched for this. -/
def availableUnder4e : OpenQuestion where
  sections := [(.CR, "11.071")]
  question := "When is a ground \"available to the applicant\" within art. 11.071 § 4(e), so that a late application waives it?"
  assumed := "Unless its factual or legal basis was still unavailable, as § 5(d)–(e) measure that, on the day before the last filing day."

/-- The case law has not been searched for this. -/
def lateUnavailableGround : OpenQuestion where
  sections := [(.CR, "11.071")]
  question := "May a ground that art. 11.071 § 4(e) does not waive, because it was not yet available, be decided on a late first application, which §§ 4(c), 4A and 6(a) treat as untimely?"
  assumed := "Yes: only the grounds § 4(e) waives are lost, and no § 4A dismissal is applied (`screen11071`)."

namespace CaseLaw

def legalBasisOr_ruling : Ruling legalBasisOr where
  citation := "Ex parte Hood, 211 S.W.3d 767, 775 (Tex. Crim. App. 2007), disposition changed on reh'g, 304 \
    S.W.3d 397 (Tex. Crim. App. 2010)"
  opinion := 1790672
  court := .highest
  words := "Another point that deserves emphasis is that lack of recognition is not enough to render a \
    legal basis unavailable. If the legal basis could have been reasonably formulated from a \
    decision issued by a requisite court, then the exception is not met."
  holding := "No. A legal basis that could have been reasonably formulated from a decision of a listed \
    court is available, although no court had yet recognized it. The same opinion adds that a \
    basis the Court had specifically rejected in the applicant's own direct appeal could not \
    have been reasonably formulated until the law changed."
  changed := false
  currency := "§ 5(d) of art. 11.071 reads as the opinion quotes it. On rehearing in 2010 the Court \
    reconsidered in light of later Supreme Court decisions and of its own later cases treating \
    them as new law, and granted relief; it did not disavow this reading of § 5(d), which the \
    dissent repeats."
theorem dismissedPrior_settled : Settled dismissedPrior := sorry
def laterAdministrationClaim_ruling : Ruling laterAdministrationClaim where
  citation := "Ex parte Whiteside, 12 S.W.3d 819, 821-22 (Tex. Crim. App. 2000) (en banc) (on reh'g)"
  opinion := 1586879
  court := .highest
  words := "The question we confront is whether applicant may nevertheless avoid the § 4 bar because of \
    the nature of his subsequent application, i.e., because it does not \"challenge the \
    conviction.\" We hold that he cannot. ... Under the plain language of the statute, once an \
    applicant files an application challenging the conviction, all subsequent applications \
    regarding the same conviction must meet one of the two conditions set forth in § 4(a)(1) & \
    (2)."
  holding := "Yes. Once an application challenging the conviction has been finally disposed of, every \
    later application about the same conviction is subject to § 4, including one that attacks \
    only the administration of the sentence, such as a time-credit claim. (The reverse order \
    does not trigger the bar: an earlier application that did not challenge the conviction, Ex \
    parte Evans, 964 S.W.2d 643.)"
  changed := true
  currency := "§ 4(a) of art. 11.07 reads today as the opinion quotes it; the amendments to art. 11.07 \
    since 2000 did not change it. The Court of Criminal Appeals quotes the rule again in Ex \
    parte Valdez (2016)."
theorem innocenceOfDegree_settled : Settled innocenceOfDegree := sorry

def representedOnNewBasis_ruling : Ruling representedOnNewBasis where
  citation := "Ex parte Kussmaul, 548 S.W.3d 606, 632-33 (Tex. Crim. App. 2018)"
  opinion := 6108820
  court := .highest
  words := "Regarding Kussmaul and Pitts, the State asserts, \"any newly contrived claim based on \
    previously determined claims is barred under Article 11.07, § 4.\" ... We disagree ... \
    They rely on a legal basis, Article 11.073, that was unavailable on the date Applicants filed \
    their previous applications ... These three Applicants have met the requirements for \
    submission of a subsequent application on both factual and legal grounds"
  holding := "Yes. A claim presented before passes art. 11.07, § 4(a)(1) or art. 11.071, § 5(a)(1) if \
    its factual basis was unavailable when the previous application was filed, or if it has \
    been given a legal basis anew since then, as by art. 11.073 in Ex parte Kussmaul. Under Ex \
    parte Hood, in a passage not quoted here, a basis exhausted by earlier presentation can \
    become available again through later binding precedent of the Court of Criminal Appeals or \
    United States Supreme Court. Applying Kussmaul, an art. 11.07 case, to art. 11.071 reads the two articles alike. That the previous application can be a dismissed one rests on \
    Hood and on parts of Kussmaul not quoted here."
  changed := true
  currency := "Art. 11.07, § 4(a)-(c) and art. 11.071, § 5(a) still read as quoted in Kussmaul and Hood; \
    later amendments to the two articles do not change the 'have not been and could not have \
    been presented previously' clause."

def filingDateOnAWeekend_ruling : Ruling filingDateOnAWeekend where
  citation := "Ex parte Reynoso, 257 S.W.3d 715, 721-22 (Tex. Crim. App. 2008)"
  opinion := 1587799
  court := .highest
  words := "If applicant had been prepared to file his application on or before the original due date of \
    Saturday, April 9, 2005, then both of the above provisions mandate that an application filed \
    on Monday, April 11, would be considered timely ... we hold that Section 311.014 and Rule \
    4.1 do not apply to the calculation of an original due date under Article 11.071 § 4(b) when \
    an extension has been granted under that provision."
  holding := "An application filed on the next business day after a due date that falls on a Saturday, \
    Sunday or legal holiday is timely. An extension under § 4(b), however, is counted from the \
    day § 4(a) names, not from the day the weekend rule would carry it to. The opinion does not \
    address a § 4A date."
  changed := false
  currency := "§ 4(a) and (b) of art. 11.071 read today as the opinion quotes them. Gov't Code § 311.014 \
    has not been amended."
theorem availableUnder4e_settled : Settled availableUnder4e := sorry
theorem lateUnavailableGround_settled : Settled lateUnavailableGround := sorry

end CaseLaw

end TxLaw.Rules.CR.HabeasCorpus
