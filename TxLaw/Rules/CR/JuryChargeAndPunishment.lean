import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 36.14, 36.19, 37.09, 37.07: the jury charge and punishment

From the official text as downloaded (current through the 89th Legislature,
2025), with the case law courts apply to it where the words alone decide little.

**Modelled.**
* art. 36.14: when a written charge is required, what it may not contain, and
  what preserves a complaint about it (with art. 36.15's requested instructions);
* art. 36.14 as case law applies it: which omissions are error although nobody
  asked (`mustGiveUnasked`);
* art. 36.19: the degree of harm that reverses, and the situations in which
  courts answer without weighing the record (`reversal`);
* art. 37.09(1)–(4), and the two-step test for a lesser-included instruction;
* art. 37.07: bifurcation (§ 2(a)), who assesses punishment (§ 2(b)), a jury
  hung on punishment (§ 3(c)), extraneous offenses, notice and barred evidence
  (§ 3), and which parole instruction is owed (§ 4).

**Case law relied on** (a summary of holdings, not checked quotations):
*Almanza v. State*, 686 S.W.2d 157 (1985) (preserved error reverses on "some"
harm, unpreserved only on egregious harm); *Posey v. State*, 966 S.W.2d 57
(1998), *Tolbert v. State*, 306 S.W.3d 776 (2010), *Delgado v. State*, 235
S.W.3d 244 (2007) (no duty to volunteer defensive issues, lesser offenses or
guilt-stage limiting instructions); *Huizar v. State*, 12 S.W.3d 479 (2000) and
*Taylor v. State*, 332 S.W.3d 483 (2011) (duties that need no request);
*Bluitt v. State*, 137 S.W.3d 51 (2004) ("no objection" is a failure to object;
prior convictions need no new proof); *Prystash v. State*, 3 S.W.3d 522 (1999)
(invited error); *Saunders v. State* (1991) and *Casanova v. State* (2012)
(accomplice instruction); *Hall v. State*, 225 S.W.3d 524 (2007) (pleadings
approach); *Arevalo v. State*, 943 S.W.2d 887 (1997) and *Grey v. State*, 298
S.W.3d 644 (2009) (whether the State must meet the second step).

**Harm is a judgment.** The four *Almanza* factors (the whole charge, the
evidence, counsel's argument, the rest of the record) are weighed, not
computed. `s3619` takes the degree of harm the court found as an argument.
`reversal` answers only where the facts settle it and otherwise gives `none`.

**Dated rules.** Dictated objections before 1 September 1975 (`preservesOn`);
the fundamental-error doctrine before *Almanza* (by the year of the appeal);
a jury hung on punishment (verdicts before 1 September 2005, H.B. 3265);
unadjudicated bad acts (offenses before 1 September 1993, S.B. 1067 § 5.05);
organized crime in § 4(a) (offenses before 1 September 2013, S.B. 549); no
lawful parole instruction before 7 November 1989.

**Not modelled.** Art. 36.14's 1981 amendment and art. 36.15's earlier texts;
the earlier § 2(b) deadline for electing a jury ("at the time he enters his plea
in open court"), whose date of change was not confirmed; § 1 (general verdict,
one per count); capital punishment issues (arts. 37.071, 37.072); juvenile
adjudications before the current text beyond § 3(i). §§ 3(a)(1) (relevance),
3(d) (presentence report) and 3(f) are discretion or plain permission and state
no computable rule. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.JuryChargeAndPunishment

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "36.07"), (.CR, "36.14"), (.CR, "36.15"), (.CR, "36.19"), (.CR, "37.07"),
   (.CR, "37.071"), (.CR, "37.072"), (.CR, "37.08"), (.CR, "37.09"), (.CR, "38.14"),
   (.CR, "42A.054"), (.CR, "44.29"), (.PE, "6.02"), (.PE, "8.07"), (.PE, "12.42"),
   (.PE, "15.01"), (.PE, "21.02"), (.PE, "22.021"), (.PE, "71.02"), (.PE, "71.023")]

#guard citesExist cites

/-- Sections with a dated rule here. See "Dated rules" and "Not modelled". -/
def versioned : List (Code × String) := [(.CR, "36.14"), (.CR, "37.07")]

/-! ## 1. Art. 36.14: the charge -/

/-- The trial, as art. 36.14 asks about it. -/
structure Proceeding where
  felony : Bool
  /-- A misdemeanor "tried in a court of record". -/
  courtOfRecord : Bool := true
  pleaOfGuilty : Bool := false
  juryWaived : Bool := false
  deriving DecidableEq, Repr

/-- art. 36.14: "in each felony case and in each misdemeanor case tried in a
court of record, the judge shall ... deliver to the jury, except in pleas of
guilty, where a jury has been waived, a written charge". -/
def s3614_chargeRequired (p : Proceeding) : Bool :=
  (p.felony || p.courtOfRecord) && !(p.pleaOfGuilty && p.juryWaived)

/-- What a paragraph of the charge does. -/
structure Paragraph where
  /-- Takes a disputed fact as true. -/
  assumesDisputedFact : Bool := false
  /-- Draws the jury's attention to a particular piece of evidence. -/
  singlesOutEvidence : Bool := false
  summarizesTestimony : Bool := false
  discussesFacts : Bool := false
  /-- "argument ... calculated to arouse the sympathy or excite the passions". -/
  appealsToSympathyOrPassion : Bool := false
  /-- Submits a theory, presumption or defense that no evidence raises. -/
  notRaisedByEvidence : Bool := false
  deriving DecidableEq, Repr

/-- art. 36.14: "not expressing any opinion as to the weight of the evidence,
not summing up the testimony, discussing the facts or using any argument ...
calculated to arouse the sympathy or excite the passions", and only "the law
applicable to the case" (a matter no evidence raises is not). -/
def s3614_forbidden (q : Paragraph) : Bool :=
  q.assumesDisputedFact || q.singlesOutEvidence || q.summarizesTestimony ||
  q.discussesFacts || q.appealsToSympathyOrPassion || q.notRaisedByEvidence

/-- How a complaint about the charge reached the judge. -/
inductive Means where
  | writing
  /-- "dictated to the court reporter in the presence of the court and the
  state's counsel". -/
  | dictated
  /-- Any other oral remark, or one not in the record. -/
  | otherOral
  deriving DecidableEq, Repr

/-- An objection (art. 36.14) or requested special instruction (art. 36.15) by
the defendant. Saying "no objection", or nothing, is no `Complaint` at all
(*Bluitt*). -/
structure Complaint where
  means : Means
  /-- A requested instruction under art. 36.15, not an objection. -/
  specialRequest : Bool := false
  beforeChargeRead : Bool := true
  /-- An objection "distinctly specifying each ground". -/
  specifiesGround : Bool := true
  /-- The court did not do what was asked. -/
  refused : Bool := true
  deriving DecidableEq, Repr

/-- arts. 36.14 and 36.15, current text: written or dictated, before the charge
is read; an objection must specify its ground, and a requested instruction
preserves what "the trial court refuses". -/
def preserves (c : Complaint) : Bool :=
  c.means != .otherOral && c.beforeChargeRead && c.refused &&
    (c.specialRequest || c.specifiesGround)

/-- The text in force at trial. Before Acts 1975, ch. 253 (1 September 1975)
art. 36.14 asked for written objections, and dictated ones presented nothing
(*Morales v. State*, 1971). -/
def preservesOn (trial : Day) (c : Complaint) : Bool :=
  preserves c && !(decide (trial < date 1975 9 1) && c.means == .dictated && !c.specialRequest)

def preserved (trial : Day) (c : Option Complaint) : Bool :=
  c.any (preservesOn trial)

/-! ### Which omissions are error -/

/-- What an instruction is about. -/
inductive Subject where
  /-- Elements of the offense, applying the law to the facts, the burden and
  standard of proof. -/
  | lawOfTheCase
  /-- Art. 38.14: corroboration of an accomplice. -/
  | accompliceWitness
  /-- Penal Code § 8.07(b): no conviction for acts before age 17. -/
  | ageLimit
  /-- Reasonable doubt for extraneous offenses at the punishment stage. -/
  | punishmentBurden
  /-- A defense the defendant may choose to raise, such as mistake of fact. -/
  | defensiveIssue
  | lesserIncluded
  /-- Limiting the use of extraneous offenses at the guilt stage. -/
  | guiltLimiting
  deriving DecidableEq, Repr

/-- Is the instruction "law applicable to the case" the judge must give unasked? -/
def mustGiveUnasked : Subject → Bool
  | .lawOfTheCase | .accompliceWitness | .ageLimit | .punishmentBurden => true
  | .defensiveIssue | .lesserIncluded | .guiltLimiting => false

/-- A complaint that an instruction was left out or given wrongly. -/
structure Instruction where
  subject : Subject
  /-- The defendant asked for it (for a guilt-stage limiting instruction, when
  the evidence came in). -/
  requested : Bool := false
  /-- Some evidence in the record raises the matter. -/
  raisedByEvidence : Bool := true
  /-- The judge did charge on it, but stated the law wrongly: once the judge
  takes up even an unrequested defense, it must be right. -/
  givenWrongly : Bool := false
  deriving DecidableEq, Repr

/-- The first step under art. 36.19: was art. 36.14 "disregarded"? -/
def isError (i : Instruction) : Bool :=
  i.givenWrongly || (i.raisedByEvidence && (mustGiveUnasked i.subject || i.requested))

/-! ## 2. Art. 36.19: harm -/

/-- The degree of harm the reviewing court found. -/
inductive Degree where
  /-- No harm, or harm only in theory. -/
  | theoretical
  /-- Actual harm, of any degree. -/
  | some
  /-- "has not had a fair and impartial trial". -/
  | egregious
  deriving DecidableEq, Repr

def Degree.rank : Degree → Nat
  | .theoretical => 0 | .some => 1 | .egregious => 2

/-- art. 36.19 as *Almanza* reads it: preserved error reverses if "calculated
to injure the rights of defendant" (some harm); otherwise only if "the
defendant has not had a fair and impartial trial" (egregious harm). -/
def s3619 (isPreserved : Bool) (found : Degree) : Bool :=
  (if isPreserved then 1 else 2) ≤ found.rank

/-- What can be read off the record without weighing it. The charge is assumed
erroneous (`isError`, `s3614_forbidden`). -/
structure Review where
  trial : Day
  /-- When the appellate court decided. -/
  appealDecided : Day
  complaint : Option Complaint := none
  /-- The defendant asked the court to do the very thing now complained of. -/
  defendantAskedForIt : Bool := false
  /-- The error could only help the defendant, as by adding to the State's burden. -/
  favorsDefendant : Bool := false
  /-- The part applying the law to the facts lets the jury convict on a theory
  the indictment does not allege. -/
  convictsOnUnallegedTheory : Bool := false
  /-- The charge never applies the law to the facts. -/
  lawNeverApplied : Bool := false
  /-- The error is in the abstract definitions only; the application paragraph
  is correct. -/
  abstractOnly : Bool := false
  /-- The matter the error touches was disputed at trial. -/
  contested : Bool := true
  /-- Another finding in the verdict shows the jury found the omitted matter. -/
  juryFoundItAnyway : Bool := false
  punishmentPhase : Bool := false
  /-- The punishment assessed was the least the law allows. -/
  minimumPunishment : Bool := false
  deriving DecidableEq, Repr

/-- Decided before *Almanza*'s year. -/
def preAlmanza (decided : Day) : Bool := decided < date 1985 1 1

/-- Before *Almanza*: "fundamental error", reversed without objection
(*Williams v. State* (1977); *Cleland v. State* (1978)). -/
def fundamental (r : Review) : Bool :=
  preAlmanza r.appealDecided && (r.convictsOnUnallegedTheory || r.lawNeverApplied)

/-- `some true`: reversed. `some false`: affirmed. `none`: the court weighs the
record (use `s3619` with what it found). Before *Almanza* an unobjected error
that was not fundamental presented nothing: "All objections to the charge ...
shall be made at the time of the trial" (art. 36.19). -/
def reversal (r : Review) : Option Bool :=
  let p := preserved r.trial r.complaint
  if r.defendantAskedForIt then some false
  else if r.favorsDefendant then some false
  else if fundamental r then some true
  else if preAlmanza r.appealDecided && !p then some false
  else if r.juryFoundItAnyway then some false
  else if r.punishmentPhase && r.minimumPunishment then some false
  else if !p && !r.contested then some false
  else if !p && r.abstractOnly then some false
  else none

/-- An accomplice instruction left out (art. 38.14). With substantial other
evidence and no rational reason to disbelieve it, the harm is only theoretical;
with no other evidence tying the defendant to the offense, the omission goes to
the whole case. Between the two the court weighs how convincing the
corroboration is (*Saunders*, *Casanova*). -/
def accompliceHarm (otherEvidence reasonToDisbelieveIt : Bool) : Option Degree :=
  if !otherEvidence then some .egregious
  else if !reasonToDisbelieveIt then some .theoretical
  else none

/-- A raised lesser offense refused over objection. If the jury was left to
convict of the charged offense or acquit, there is some harm. If it had another
lesser offense before it, the court weighs what rejecting that one shows
(*Saunders v. State*, 913 S.W.2d 564 (1995)). -/
def refusedLesserReverses (isPreserved otherLesserSubmitted : Bool) : Option Bool :=
  if isPreserved && !otherLesserSubmitted then some true else none

/-! ## 3. Art. 37.09: lesser included offenses -/

/-- Culpable mental states (Penal Code § 6.02(d)), and none. -/
inductive Mental where
  | strict | criminalNegligence | reckless | knowing | intentional
  deriving DecidableEq, Repr

def Mental.rank : Mental → Nat
  | .strict => 0 | .criminalNegligence => 1 | .reckless => 2
  | .knowing => 3 | .intentional => 4

/-- An offense as the comparison sees it. For the offense charged: the
statutory elements as the indictment alleges them, with the facts that can be
deduced from its averments (*Salazar v. State*, 2009). For the other: its
statutory elements. Facts are matched as written, so use the same words for the
same fact, and different words for different ones (entry of any part of the
body and entry of the whole body are different facts). -/
structure Offense where
  mental : Mental
  /-- Injury or risk required: 0 none, 1 bodily injury, 2 serious bodily
  injury, 3 death. -/
  injury : Nat := 0
  /-- The "person, property, or public interest" injured. -/
  victim : String := ""
  /-- Every other fact required. -/
  elements : List String := []
  /-- An attempt to commit the offense the other fields describe. -/
  attempt : Bool := false
  deriving DecidableEq, Repr

def within (a b : List String) : Bool := a.all b.contains

/-- art. 37.09(1): "established by proof of the same or less than all the facts
required to establish the commission of the offense charged". Proof of a higher
mental state is proof of a lower one (Penal Code § 6.02(e)), and proof of a
serious injury is proof of an injury. -/
def s3709_1 (l c : Offense) : Bool :=
  within l.elements c.elements && l.mental.rank ≤ c.mental.rank &&
    l.injury ≤ c.injury && (l.injury == 0 || l.victim == c.victim)

/-- art. 37.09(2): differs "only in the respect that a less serious injury or
risk of injury to the same person, property, or public interest suffices". -/
def s3709_2 (l c : Offense) : Bool :=
  within l.elements c.elements && within c.elements l.elements &&
    l.mental == c.mental && l.injury < c.injury && l.victim == c.victim

/-- art. 37.09(3): differs "only in the respect that a less culpable mental
state suffices to establish its commission". -/
def s3709_3 (l c : Offense) : Bool :=
  within l.elements c.elements && within c.elements l.elements &&
    l.injury == c.injury && l.victim == c.victim && l.mental.rank < c.mental.rank

/-- art. 37.09(4): "an attempt to commit the offense charged or an otherwise
included offense". -/
def s3709_4 (l c : Offense) : Bool :=
  l.attempt && !c.attempt &&
    (let done := { l with attempt := false }
     done == c || s3709_1 done c || s3709_2 done c || s3709_3 done c)

/-- The first step: is `l` a lesser included offense of `c`? A matter of the
pleadings and statutes only, never the evidence (*Hall v. State*). -/
def lesserIncluded (l c : Offense) : Bool :=
  if l.attempt == c.attempt then s3709_1 l c || s3709_2 l c || s3709_3 l c
  else s3709_4 l c

/-- One version of events that some affirmative evidence supports. That the
jury might disbelieve the State is not a version of events. -/
structure Account where
  /-- Required facts this version disputes. -/
  denies : List String := []
  /-- The most culpable mental state this version allows, if it disputes it. -/
  mentalShown : Option Mental := none
  /-- The worst injury this version allows, if it disputes it. -/
  injuryShown : Option Nat := none
  /-- On this version the offense was not completed. -/
  deniesCompletion : Bool := false
  deriving DecidableEq, Repr

/-- On this version the defendant is still guilty of `l`. -/
def leaves (l : Offense) (a : Account) : Bool :=
  l.elements.all (fun e => !a.denies.contains e) &&
    a.mentalShown.all (fun m => l.mental.rank ≤ m.rank) &&
    a.injuryShown.all (fun n => l.injury ≤ n) &&
    (!a.deniesCompletion || l.attempt)

/-- On this version the defendant is not guilty of `c`. -/
def defeats (c : Offense) (a : Account) : Bool :=
  c.elements.any a.denies.contains ||
    a.mentalShown.any (fun m => m.rank < c.mental.rank) ||
    a.injuryShown.any (fun n => n < c.injury) ||
    (a.deniesCompletion && !c.attempt)

/-- The second step: "some evidence in the record that would permit a jury to
rationally find that, if the defendant is guilty, he is guilty only of the
lesser offense". A version that denies any offense at all does not count. -/
def secondStep (l c : Offense) (accounts : List Account) : Bool :=
  accounts.any fun a => defeats c a && leaves l a

/-- Must the court give the defendant the instruction? Only on request. -/
def defenseEntitled (requested : Bool) (l c : Offense) (accounts : List Account) : Bool :=
  requested && lesserIncluded l c && secondStep l c accounts

/-- Must the State also meet the second step, when the appeal is decided on
`decided`? Yes under *Arevalo* (19 March 1997), no under *Grey* (2009).
`none` before *Arevalo*, when the courts of appeals split, and during 2009. -/
def stateNeedsSecondStep (decided : Day) : Option Bool :=
  if decided < date 1997 3 19 then none
  else if decided < date 2009 1 1 then some true
  else if decided < date 2010 1 1 then none
  else some false

/-- May the court submit the lesser offense at the State's request? -/
def stateMaySubmit (decided : Day) (l c : Offense) (accounts : List Account) : Option Bool :=
  if !lesserIncluded l c then some false
  else if secondStep l c accounts then some true
  else (stateNeedsSecondStep decided).map (!·)

/-! ## 4. Art. 37.07: verdict and punishment -/

/-! ### § 2: two stages, and who assesses -/

/-- § 2(a): "In all criminal cases, other than misdemeanor cases of which the
justice court or municipal court has jurisdiction, which are tried before a
jury on a plea of not guilty", guilt is submitted first, without punishment. -/
def bifurcated (justiceOrMunicipalMisdemeanor juryTrial pleaNotGuilty : Bool) : Bool :=
  !justiceOrMunicipalMisdemeanor && juryTrial && pleaNotGuilty

structure Election where
  /-- "the jury may recommend community supervision" (art. 42A). -/
  juryMayRecommendSupervision : Bool := false
  /-- A sworn motion for community supervision filed "before the trial began". -/
  swornMotionBeforeTrial : Bool := false
  /-- Elected the jury in writing "before the commencement of the voir dire". -/
  writtenElectionBeforeVoirDire : Bool := false
  /-- After the guilty finding, changed the election with the State's consent. -/
  changedWithStateConsent : Bool := false
  deriving DecidableEq, Repr

/-- § 2(b): does the jury (`true`) or the judge (`false`) assess punishment?
Not for capital cases under art. 37.071 or 37.072. -/
def juryAssesses (e : Election) : Bool :=
  ((e.juryMayRecommendSupervision && e.swornMotionBeforeTrial) || e.writtenElectionBeforeVoirDire)
    != e.changedWithStateConsent

/-! ### § 3(c): a jury that cannot agree on punishment -/

inductive Mistrial where
  /-- Guilt stands; another jury assesses punishment. -/
  | punishmentOnly
  | wholeCase
  deriving DecidableEq, Repr

/-- H.B. 3265 (2005) applies to trials in which the guilty verdict is rendered
on or after 1 September 2005. Before, "a mistrial shall be declared, the jury
shall be discharged". -/
def hungOnPunishment (guiltyVerdict : Day) : Mistrial :=
  if date 2005 9 1 ≤ guiltyVerdict then .punishmentOnly else .wholeCase

/-! ### § 3(a): what may be offered at punishment -/

/-- § 3(a)(1), for an extraneous crime or bad act. A final conviction or a
probated or suspended sentence is "prior criminal record". Another act comes in
if a jury could find it "beyond a reasonable doubt", for offenses committed on
or after 1 September 1993 (S.B. 1067 §§ 5.05, 5.09); before, unadjudicated
acts did not (*Grunsfeld v. State*, 1992). -/
def extraneousAdmissible (offense : Day) (convictedOrProbated couldBeFoundBRD : Bool) : Bool :=
  convictedOrProbated || (decide (date 1993 9 1 ≤ offense) && couldBeFoundBRD)

/-- Is a reasonable-doubt instruction owed for it? Not to re-prove a conviction
(*Bluitt*). It is owed without request (*Huizar*). -/
def needsReasonableDoubtCharge (offered convictedOrProbated : Bool) : Bool :=
  offered && !convictedOrProbated

inductive Offer where
  /-- § 3(a)(2): the State, that race or ethnicity makes future crime likely. -/
  | raceAsFutureDanger
  /-- § 3(h): that the defendant plans to undergo an orchiectomy. -/
  | orchiectomyPlan
  /-- § 4(d): how parole and good conduct time operate. -/
  | paroleOperation
  /-- § 3(i): a juvenile adjudication for a jailable misdemeanor. -/
  | juvenileMisdemeanor (conduct : Day)
  deriving DecidableEq, Repr

/-- Barred whatever its relevance. -/
def barredAtPunishment : Offer → Bool
  | .raceAsFutureDanger | .orchiectomyPlan | .paroleOperation => true
  | .juvenileMisdemeanor conduct => conduct < date 1996 1 1

structure Notice where
  /-- "On timely request of the defendant", made to the State's attorney. -/
  timelyRequest : Bool := true
  given : Bool := true
  /-- The act ended in a final conviction, probation or a suspended sentence. -/
  convictedOrProbated : Bool := false
  statesDate : Bool := true
  statesCounty : Bool := true
  statesVictim : Bool := true
  deriving DecidableEq, Repr

/-- § 3(g): notice is owed only on request, and for an act without a conviction
or probation is reasonable "only if" it gives date, county and victim. -/
def noticeSatisfied (n : Notice) : Bool :=
  !n.timelyRequest ||
    (n.given && (n.convictedOrProbated || (n.statesDate && n.statesCounty && n.statesVictim)))

/-! ### § 4: the parole instruction -/

/-- What the offense is punishable as. -/
inductive Punishable where
  | misdemeanor | stateJail | third | second | first | capital
  /-- A felony with no degree, with its maximum term in years. -/
  | undesignated (maxYears : Nat)
  deriving DecidableEq, Repr

/-- The prior convictions alleged to enhance punishment. -/
inductive Enhancement where
  | none
  /-- Penal Code § 12.42(a). -/
  | s1242a
  /-- § 12.42(b), (c)(1) or (2), or (d). -/
  | s1242bcd
  deriving DecidableEq, Repr

structure Convicted where
  /-- The offense's own grade, before any enhancement alleged below. -/
  grade : Punishable
  enhancement : Enhancement := .none
  /-- Under Penal Code § 71.02 (other than as a state jail felony) or § 71.023. -/
  organizedCrime : Bool := false
  /-- Listed in art. 42A.054(a), or a finding under art. 42A.054(c) or (d). -/
  listed42A054 : Bool := false
  /-- Convicted under Penal Code § 21.02. -/
  under2102 : Bool := false
  /-- Punishable under Penal Code § 22.021(f). -/
  under22021f : Bool := false
  /-- Punishable under Penal Code § 21.02(h). -/
  under2102h : Bool := false
  juryAssesses : Bool := true
  deriving DecidableEq, Repr

/-- § 4(a): organized crime (from S.B. 549, 1 September 2013) and art.
42A.054 offenses, "unless the defendant has been convicted of an offense under
Section 21.02 ..., 22.021 ... (f) ..., or a capital felony". -/
def s3707_4a (offense : Day) (c : Convicted) : Bool :=
  c.grade != .misdemeanor && c.grade != .capital && !c.under2102 && !c.under22021f &&
    (c.listed42A054 || (c.organizedCrime && decide (date 2013 9 1 ≤ offense)))

/-- § 4(b): first degree, enhancement under § 12.42(b)–(d), or an undesignated
felony of more than 60 years, unless § 21.02(h) or art. 42A.054. -/
def s3707_4b (c : Convicted) : Bool :=
  c.grade != .misdemeanor && c.grade != .capital && !c.under2102h && !c.listed42A054 &&
    (c.grade == .first || c.enhancement == .s1242bcd ||
      (match c.grade with | .undesignated y => decide (60 < y) | _ => false))

/-- § 4(c): second or third degree, enhancement under § 12.42(a), or an
undesignated felony of 60 years or less, unless art. 42A.054. A state jail
felony is left out: see `stateJailGetsNoParoleCharge`. -/
def s3707_4c (c : Convicted) : Bool :=
  c.grade != .misdemeanor && c.grade != .capital && !c.listed42A054 &&
    (c.grade == .second || c.grade == .third || c.enhancement == .s1242a ||
      (match c.grade with | .undesignated y => decide (y ≤ 60) | _ => false))

inductive ParoleCharge where
  | notOwed
  /-- § 4(a): half the sentence or 30 years, at least two years. -/
  | halfOrThirty
  /-- § 4(b): a quarter or 15 years, with good conduct time. -/
  | quarterOrFifteen
  /-- § 4(c): a quarter, with good conduct time. -/
  | quarter
  deriving DecidableEq, Repr

/-- The instruction the statute's words select. **A choice:** (a), the more
particular, before (b); (b) before (c) when an enhancement raises the range. -/
def paroleText (offense : Day) (c : Convicted) : ParoleCharge :=
  if !c.juryAssesses then .notOwed
  else if s3707_4a offense c then .halfOrThirty
  else if s3707_4b c then .quarterOrFifteen
  else if s3707_4c c then .quarter
  else .notOwed

/-- The instruction lawfully owed at a trial held on `trial`. § 4 as first
enacted (1985) violated the Texas Constitution (*Rose v. State*, 752 S.W.2d
529); after art. IV, § 11(a) was amended it was reenacted effective 7 November
1989. Error under the struck statute was reviewed for harm beyond a reasonable
doubt, not under art. 36.19. -/
def paroleCharge (offense trial : Day) (c : Convicted) : ParoleCharge :=
  if trial < date 1989 11 7 then .notOwed else paroleText offense c

/-! ## 5. Statements and proofs -/

/-- Objecting never leaves the defendant worse off on appeal. -/
theorem preserved_never_worse (d : Degree) (h : s3619 false d = true) : s3619 true d = true := by
  cases d <;> simp_all [s3619, Degree.rank]

/-- Theoretical harm reverses nothing. -/
theorem theoretical_never_reverses (p : Bool) : s3619 p .theoretical = false := by
  cases p <;> decide

/-- Invited error is never reversed. -/
theorem invited_never_reverses (r : Review) (h : r.defendantAskedForIt = true) :
    reversal r = some false := by
  simp [reversal, h]

/-- With no version of events in evidence there is nothing to instruct on. -/
theorem no_account_no_second_step (l c : Offense) : secondStep l c [] = false := rfl

/-- An offense is never "only" itself: no version both defeats the charge and
leaves the same offense. -/
theorem charged_is_not_its_own_lesser (c : Offense) (accounts : List Account) :
    secondStep c c accounts = false := by
  simp only [secondStep, List.any_eq_false]
  intro a _ h
  rw [Bool.and_eq_true] at h
  obtain ⟨hd, hl⟩ := h
  simp only [leaves, Bool.and_eq_true] at hl
  obtain ⟨⟨⟨he, hm⟩, hi⟩, hc⟩ := hl
  simp only [defeats, Bool.or_eq_true] at hd
  rcases hd with ((hd | hd) | hd) | hd
  · rw [List.any_eq_true] at hd
    obtain ⟨x, hx, hx'⟩ := hd
    rw [List.all_eq_true] at he
    have := he x hx
    rw [hx'] at this
    exact Bool.noConfusion this
  · cases h : a.mentalShown with
    | none => simp [h] at hd
    | some m =>
      simp only [h, Option.any_some, Option.all_some, decide_eq_true_eq] at hd hm
      omega
  · cases h : a.injuryShown with
    | none => simp [h] at hd
    | some n =>
      simp only [h, Option.any_some, Option.all_some, decide_eq_true_eq] at hd hi
      omega
  · simp only [Bool.and_eq_true] at hd
    obtain ⟨h1, h2⟩ := hd
    simp_all

/-- What (2) reaches, (1) already reaches once proof of the greater injury
counts as proof of the lesser. -/
theorem s3709_2_within_1 (l c : Offense) (h : s3709_2 l c = true) : s3709_1 l c = true := by
  simp only [s3709_2, s3709_1, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq,
    decide_eq_true_eq] at *
  obtain ⟨⟨⟨⟨h1, _⟩, hm⟩, hi⟩, hv⟩ := h
  exact ⟨⟨⟨h1, by rw [hm]; exact Nat.le_refl _⟩, Nat.le_of_lt hi⟩, Or.inr hv⟩

/-- Likewise (3), by Penal Code § 6.02(e). -/
theorem s3709_3_within_1 (l c : Offense) (h : s3709_3 l c = true) : s3709_1 l c = true := by
  simp only [s3709_3, s3709_1, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq,
    decide_eq_true_eq] at *
  obtain ⟨⟨⟨⟨h1, _⟩, hi⟩, hv⟩, hm⟩ := h
  exact ⟨⟨⟨h1, Nat.le_of_lt hm⟩, by rw [hi]; exact Nat.le_refl _⟩, Or.inr hv⟩

/-- Before 7 November 1989 no parole instruction was lawful. -/
theorem no_parole_charge_before_1989 (offense trial : Day) (c : Convicted)
    (h : trial < date 1989 11 7) : paroleCharge offense trial c = .notOwed := by
  simp [paroleCharge, h]

/-- A second degree felony enhanced under § 12.42(b) meets both (b) and (c);
`paroleText` gives (b). -/
theorem enhanced_second_meets_b_and_c :
    let c : Convicted := { grade := .second, enhancement := .s1242bcd }
    s3707_4b c = true ∧ s3707_4c c = true ∧
      paroleText (date 2020 1 1) c = .quarterOrFifteen := by
  decide

/-- A first degree organized crime offense meets both (a) and (b): (b) excepts
art. 42A.054 offenses and § 21.02(h), not § 71.02. -/
theorem organized_first_meets_a_and_b :
    let c : Convicted := { grade := .first, organizedCrime := true }
    s3707_4a (date 2020 1 1) c = true ∧ s3707_4b c = true := by
  decide

/-! ### Worked cases -/

-- A dictated objection: preserved now, nothing before September 1975
-- (*Morales v. State*, tried before the amendment).
example : preservesOn (date 1970 5 1) { means := .dictated } = false ∧
    preservesOn (date 1980 5 1) { means := .dictated } = true := by decide
-- An unrequested defense of mistake of fact is not error (*Posey*); the age
-- limit of § 8.07(b) is (*Taylor*, 2011).
example : isError { subject := .defensiveIssue } = false ∧
    isError { subject := .ageLimit } = true := by decide
-- The same charge applying the law to nothing, unobjected: reversed before
-- *Almanza*, weighed after.
example : reversal { trial := date 1975 10 1, appealDecided := date 1977 2 16,
                     lawNeverApplied := true } = some true ∧
    reversal { trial := date 1990 10 1, appealDecided := date 1992 2 16,
               lawNeverApplied := true } = none := by decide

/-- Knowingly causing serious bodily injury to a child. -/
def injuryToChildKnowing : Offense :=
  { mental := .knowing, injury := 2, victim := "child", elements := ["by act", "child 14 or younger"] }

-- *Wortham v. State* (2013): reckless injury to a child is included, and a
-- version in which the defendant shook the child trying to revive her raises it.
example : lesserIncluded { injuryToChildKnowing with mental := .reckless } injuryToChildKnowing
      = true ∧
    defenseEntitled true { injuryToChildKnowing with mental := .reckless } injuryToChildKnowing
      [{ mentalShown := some .reckless }] = true := by decide
-- *Ortiz v. State* (2021): for occlusion assault the required injury is the
-- impeding itself, so assault by some other bodily injury is not included. If
-- the relationship is what is disputed, assault by impeding is.
example :
    let occlusion : Offense :=
      { mental := .reckless, elements := ["impedes breathing", "family or dating relationship"] }
    lesserIncluded { mental := .reckless, elements := ["other bodily injury"] } occlusion = false ∧
    defenseEntitled true { mental := .reckless, elements := ["impedes breathing"] } occlusion
      [{ denies := ["family or dating relationship"] }] = true := by decide
-- *Wade v. State* (2022): assault is included in aggravated assault, and
-- doubt that the injury was serious raises it.
example : defenseEntitled true
    { mental := .reckless, injury := 1, victim := "person" }
    { mental := .reckless, injury := 2, victim := "person" }
    [{ injuryShown := some 1 }] = true := by decide
-- A flat denial of everything raises nothing.
example : secondStep { mental := .knowing, elements := ["entry", "no consent"] }
    { mental := .knowing, elements := ["entry", "no consent", "intent to steal"] }
    [{ denies := ["entry", "intent to steal"] }] = false := by decide
-- The State's request with no evidence for "only the lesser": refused under
-- *Arevalo*, allowed under *Grey*.
example : stateMaySubmit (date 2000 1 1) { mental := .reckless } { mental := .knowing } []
      = some false ∧
    stateMaySubmit (date 2015 1 1) { mental := .reckless } { mental := .knowing } []
      = some true := by decide
-- A jury hung on punishment, before and after H.B. 3265.
example : hungOnPunishment (date 2004 1 1) = .wholeCase ∧
    hungOnPunishment (date 2006 1 1) = .punishmentOnly := by decide
-- An unadjudicated assault: not for a 1992 offense, yes for a 1994 one.
example : extraneousAdmissible (date 1992 6 1) false true = false ∧
    extraneousAdmissible (date 1994 6 1) false true = true := by decide
-- Third degree enhanced under § 12.42(a): the (c) instruction. A state jail
-- felony, or punishment by the judge: none.
example : paroleText (date 2020 1 1) { grade := .third, enhancement := .s1242a } = .quarter ∧
    paroleText (date 2020 1 1) { grade := .stateJail } = .notOwed ∧
    paroleText (date 2020 1 1) { grade := .first, juryAssesses := false } = .notOwed := by decide

/-! ## 6. What the words do not settle -/

/-- § 4(c) reaches "a felony not designated as a capital felony or a felony of
the first, second, or third degree" of 60 years or less, words a state jail
felony could meet. -/
def stateJailGetsNoParoleCharge : OpenQuestion where
  sections := [(.CR, "37.07")]
  question := "Is a state jail felony, punished as one, within art. 37.07, § 4(c)'s \
    undesignated felonies, so that the jury is told about parole?"
  assumed := "No: state jail confinement is not imprisonment with parole or good conduct time, \
    and no § 4 instruction is owed."

def organizedCrimeInstruction : OpenQuestion where
  sections := [(.CR, "37.07"), (.PE, "71.02")]
  question := "A first degree offense under § 71.02 meets both § 4(a) and § 4(b): which \
    instruction is given?"
  assumed := "§ 4(a), the one that names § 71.02."

namespace CaseLaw

theorem stateJailGetsNoParoleCharge_settled : Settled stateJailGetsNoParoleCharge := sorry

theorem organizedCrimeInstruction_settled : Settled organizedCrimeInstruction := sorry

end CaseLaw

end TxLaw.Rules.CR.JuryChargeAndPunishment
