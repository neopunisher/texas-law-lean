import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 36.14, 36.19, 37.09, 37.07: the jury charge and punishment

From the official text as downloaded (current through the 89th Legislature,
2025), with the case law courts apply to it where the words alone decide little.

**Modelled.**
* art. 36.14: when a written charge is required, what it may not contain, and
  what preserves a complaint about it (with art. 36.15's requested instructions);
* art. 26.14: who assesses punishment on a felony plea of guilty;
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
S.W.3d 644 (2009) (whether the State must meet the second step); *Evans v.
State*, 606 S.W.2d 880 (1980) and *Woods v. State*, 653 S.W.2d 1 (rehearing
1983) (an omitted element); *Giesberg v. State*, 984 S.W.2d 245 (1998) (no
instruction on a theory that only negates an element); *Jackson v. State*, 992
S.W.2d 469 (1999) (an offense between the lesser and the charged one).

**Harm is a judgment.** The four *Almanza* factors (the whole charge, the
evidence, counsel's argument, the rest of the record) are weighed, not
computed. `s3619` takes the degree of harm the court found as an argument.
`reversal` answers only where the facts settle it and otherwise gives `none`.

**Dated rules.** Dictated objections before 1 September 1975 (`preservesOn`);
the fundamental-error doctrine before *Almanza* (by the year of the appeal);
a jury hung on punishment (verdicts before 1 September 2005, H.B. 3265);
unadjudicated bad acts (offenses before 1 September 1993, S.B. 1067 § 5.05);
the § 4(a) fraction (a quarter or 15 years for offenses before 1 September 1993,
S.B. 1067 § 5.02); organized crime in § 4(a) (offenses before 1 September 2013, S.B. 549); no
lawful parole instruction before 7 November 1989.

**Not modelled.** Art. 36.14's 1981 amendment and art. 36.15's earlier texts;
the earlier § 2(b) deadline for electing a jury ("at the time he enters his plea
in open court"), whose date of change was not confirmed; § 1 (general verdict,
one per count); capital punishment issues (arts. 37.071, 37.072), except that
art. 37.07 § 3's limits on evidence and its burden charge do not govern a capital
sentencing proceeding; the text of art. 37.09 before 1 January 1974; juvenile
adjudications before the current text beyond § 3(i). §§ 3(a)(1) (relevance),
3(d) (presentence report) and 3(f) are discretion or plain permission and state
no computable rule. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.JuryChargeAndPunishment

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "26.14"), (.CR, "36.07"), (.CR, "36.14"), (.CR, "36.15"), (.CR, "36.19"),
   (.CR, "37.07"), (.CR, "38.23"),
   (.CR, "37.071"), (.CR, "37.072"), (.CR, "37.08"), (.CR, "37.09"), (.CR, "38.14"),
   (.CR, "42A.054"), (.CR, "44.29"), (.PE, "6.02"), (.PE, "8.07"), (.PE, "12.35"), (.PE, "12.42"),
   (.PE, "12.425"),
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
guilty, where a jury has been waived, a written charge". The charge is delivered
"to the jury", so none is required once a jury is waived, on either plea; a plea
of guilty before a jury still calls for one. -/
def s3614_chargeRequired (p : Proceeding) : Bool :=
  (p.felony || p.courtOfRecord) && !p.juryWaived

-- A bench trial on a plea of not guilty has no jury to charge.
#guard s3614_chargeRequired { felony := true, juryWaived := true } == false
#guard s3614_chargeRequired { felony := true, pleaOfGuilty := true }

/-- What a paragraph of the charge does. -/
structure Paragraph where
  /-- Takes a disputed fact as true. -/
  assumesDisputedFact : Bool := false
  /-- Draws the jury's attention to a particular piece of evidence. -/
  singlesOutEvidence : Bool := false
  /-- The law itself calls for a paragraph about that evidence: it gives the
  evidence a certain weight or a limited purpose (art. 38.14), makes it a
  predicate fact, or leaves its admissibility to the jury (art. 38.23(a): "the
  jury shall be instructed"). *Bartlett v. State*, 270 S.W.3d 147 (2008). -/
  lawSinglesItOut : Bool := false
  /-- Expresses an opinion on the weight of the evidence in any other way, as by
  a non-statutory definition that steers the jury to one kind of evidence
  (*Kirsch v. State*, 2012). -/
  commentsOnWeight : Bool := false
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
applicable to the case" (a matter no evidence raises is not). Singling out
evidence is a comment on its weight unless the law itself calls for the
paragraph. -/
def s3614_forbidden (q : Paragraph) : Bool :=
  q.assumesDisputedFact || (q.singlesOutEvidence && !q.lawSinglesItOut) ||
  q.commentsOnWeight || q.summarizesTestimony || q.discussesFacts ||
  q.appealsToSympathyOrPassion || q.notRaisedByEvidence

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
  /-- A theory that only negates an element and that no statute makes a
  defense, such as alibi: there is no "law applicable to the case" to charge,
  and charging on it would comment on the weight of the evidence (art. 36.14;
  *Giesberg*). -/
  | negatingTheory
  deriving DecidableEq, Repr

/-- Is the instruction "law applicable to the case" the judge must give unasked? -/
def mustGiveUnasked : Subject → Bool
  | .lawOfTheCase | .accompliceWitness | .ageLimit | .punishmentBurden => true
  | .defensiveIssue | .lesserIncluded | .guiltLimiting | .negatingTheory => false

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

/-- The first step under art. 36.19: was art. 36.14 "disregarded"? Leaving out a
negating theory is not error even on request. -/
def isError (i : Instruction) : Bool :=
  i.givenWrongly || (i.raisedByEvidence && i.subject != .negatingTheory &&
    (mustGiveUnasked i.subject || i.requested))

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
  /-- The defendant asked the court to do the very thing now complained of, or
  helped put it in the charge and defended it there (*Woodard v. State*,
  322 S.W.3d 648 (2010), "somewhere between" waiver and express request). -/
  defendantAskedForIt : Bool := false
  /-- The error could only help the defendant, as by adding to the State's burden. -/
  favorsDefendant : Bool := false
  /-- The part applying the law to the facts lets the jury convict on a theory
  the indictment does not allege. -/
  convictsOnUnallegedTheory : Bool := false
  /-- No paragraph of the charge applies the law to the facts at all. An
  application paragraph that leaves out a theory, such as the law of parties
  defined only in the abstract, is not this (*Romo v. State*, 1978). -/
  lawNeverApplied : Bool := false
  /-- The application paragraph lets the jury convict without finding an element
  of the offense (*Evans*; *Doyle v. State*, 1982, a culpable mental state).
  After *Woods* (rehearing, 6 July 1983) a robbery charge that requires finding
  the owner was placed in fear omits nothing by not asking about consent. -/
  elementOmitted : Bool := false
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

/-- Before *Almanza*: "fundamental error", reversed without objection: an
unalleged theory or a law never applied (*Williams v. State* (1977); *Cleland v.
State* (1978)), or an element left out of the application paragraph (*Evans*). -/
def fundamental (r : Review) : Bool :=
  preAlmanza r.appealDecided &&
    (r.convictsOnUnallegedTheory || r.lawNeverApplied || r.elementOmitted)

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
evidence and no rational reason to disbelieve it, the harm is only theoretical.
Otherwise the court weighs the record (`none`), even when nothing corroborates
the accomplice: art. 36.19 asks what "appear[s] from the record", and
*Saunders v. State*, 817 S.W.2d 688 (1991), refused to hold that any such case
"must invariably be reversed" (*Casanova*). -/
def accompliceHarm (otherEvidence reasonToDisbelieveIt : Bool) : Option Degree :=
  if otherEvidence && !reasonToDisbelieveIt then some .theoretical else none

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
  /-- The least culpable mental state that suffices. For an attempt, that of the
  offense attempted, not the intent § 15.01(a) adds (`needed`). -/
  mental : Mental
  /-- The definition reaches no intentional or knowing commission, as with
  manslaughter (§ 19.04, "recklessly causes the death"). `mental` cannot show
  this: assault "intentionally, knowingly, or recklessly" is `reckless` too. -/
  unintendedOnly : Bool := false
  /-- Injury or risk required: 0 none, 1 bodily injury, 2 serious bodily
  injury, 3 death. -/
  injury : Nat := 0
  /-- The "person, property, or public interest" injured. -/
  victim : String := ""
  /-- Every other fact required. -/
  elements : List String := []
  /-- An attempt to commit the offense the other fields describe. -/
  attempt : Bool := false
  /-- For an attempt only: the facts its averments say were actually done, such
  as the use of a weapon. An attempt "tends but fails to effect the commission
  of the offense intended" (Penal Code § 15.01(a)), so proving it does not prove
  the completed offense's `elements`. -/
  averred : List String := []
  /-- For an attempt only: the injury its averments say was actually done, on
  the scale of `injury` (0 for a miss, 1 for "by shooting him"). -/
  injuryAverred : Nat := 0
  /-- For an attempt only: those of `elements` that only finishing the offense
  would supply, such as the entry in attempted burglary. An attempt is proved
  without them. Every element not listed goes to the intent (§ 15.01(a)) or
  accompanies the attempt (§ 15.01(b)), so denying it still answers the
  attempt. -/
  completing : List String := []
  deriving DecidableEq, Repr

def within (a b : List String) : Bool := a.all b.contains

/-- The facts that must be proved to convict of `o`. For an attempt: what was
averred done, and the elements that do not wait on completion. -/
def required (o : Offense) : List String :=
  if o.attempt then o.elements.filter (fun e => !o.completing.contains e) ++ o.averred
  else o.elements

/-- The mental state a conviction of `o` takes. An attempt takes "specific
intent to commit an offense" (Penal Code § 15.01(a)), however little the
completed offense would need. -/
def needed (o : Offense) : Mental := if o.attempt then .intentional else o.mental

/-- art. 37.09(1): "established by proof of the same or less than all the facts
required to establish the commission of the offense charged". Proof of a higher
mental state is proof of a lower one (Penal Code § 6.02(e)), and proof of a
serious injury is proof of an injury. For a completed offense under a charged
attempt, the facts required are those of the attempt (`required`): what it
avers was done and the elements that do not wait on completion. An attempt
"fails to effect the commission of the offense intended" (Penal Code
§ 15.01(a)), so where neither `completing` nor an injury beyond the averred one
says what was not effected, the elements have not been sorted and only the
averments are counted; that is a rule of this encoding, not of law, and keeps
completed burglary out of attempted burglary (*Pickett*). -/
def s3709_1 (l c : Offense) : Bool :=
  let across := c.attempt && !l.attempt
  let sorted := !c.completing.isEmpty || decide (c.injuryAverred < c.injury)
  within l.elements
      (if across then (if sorted then required c else c.averred) else c.elements) &&
    l.mental.rank ≤ c.mental.rank &&
    l.injury ≤ (if across then c.injuryAverred else c.injury) &&
    (l.injury == 0 || l.victim == c.victim)

/-- art. 37.09(2): differs "only in the respect that a less serious injury or
risk of injury to the same person, property, or public interest suffices". -/
def s3709_2 (l c : Offense) : Bool :=
  l.attempt == c.attempt && within l.elements c.elements && within c.elements l.elements &&
    l.mental == c.mental && l.injury < c.injury && l.victim == c.victim

/-- art. 37.09(3): differs "only in the respect that a less culpable mental
state suffices to establish its commission". The states compared are those of
§ 6.02. *Moore v. State*, 969 S.W.2d 4 (1998), also counted the "sudden
passion" of former Penal Code § 19.04; the words make that a further fact, so
this does not. -/
def s3709_3 (l c : Offense) : Bool :=
  l.attempt == c.attempt && within l.elements c.elements && within c.elements l.elements &&
    l.injury == c.injury && l.victim == c.victim && l.mental.rank < c.mental.rank

/-- Penal Code § 15.01(a): "with specific intent to commit an offense". **A
choice:** nobody can intend to cause a result recklessly, by criminal negligence
or by accident, so there is no attempt at an offense that requires injury or
risk (`injury` above 0) and cannot be committed intentionally or knowingly
(`unintendedOnly`, or no mental state at all). One that may also be committed
that way, such as assault, can be attempted, and so can one that requires no
injury. -/
def canBeAttempted (o : Offense) : Bool :=
  o.injury == 0 || (o.mental != .strict && !o.unintendedOnly)

/-- art. 37.09(4): "an attempt to commit the offense charged or an otherwise
included offense". -/
def s3709_4 (l c : Offense) : Bool :=
  l.attempt && !c.attempt && canBeAttempted l &&
    (let done := { l with attempt := false, averred := [], injuryAverred := 0, completing := [] }
     done == c || s3709_1 done c || s3709_2 done c || s3709_3 done c)

/-- The first step: is `l` a lesser included offense of `c`? A matter of the
pleadings and statutes only, never the evidence (*Hall v. State*). An attempt
under a completed charge is included only by (4); a completed offense under a
charged attempt may be included by (1), which has no exception for it. No
attempt that the law does not know (`canBeAttempted`) is included. -/
def lesserIncluded (l c : Offense) : Bool :=
  if l.attempt && !c.attempt then s3709_4 l c
  else (!l.attempt || canBeAttempted l) && (s3709_1 l c || s3709_2 l c || s3709_3 l c)

/-- One version of events that some affirmative evidence supports. That the
jury might disbelieve the State is not a version of events. -/
structure Account where
  /-- Required facts this version disputes. -/
  denies : List String := []
  /-- The most culpable mental state this version allows, if it disputes it. -/
  mentalShown : Option Mental := none
  /-- The worst injury this version allows, if it disputes it. -/
  injuryShown : Option Nat := none
  /-- On this version the offense charged was not completed. What a completed
  lesser offense then lacks is said in `denies` and `injuryShown` (`leaves`). -/
  deniesCompletion : Bool := false
  deriving DecidableEq, Repr

/-- On this version the defendant is still guilty of `l`, where `c` is the
offense charged. That `c` was not completed does not by itself answer a
completed `l`, which may need less (art. 37.09(1): "the same or less than all
the facts"): an offense done on the way to a charged attempt, or short of the
charge's injury or one of its elements. It does answer one that needs every
element and the whole injury of a completed `c`, differing only in the mental
state. -/
def leaves (l : Offense) (a : Account) (c : Offense := l) : Bool :=
  (required l).all (fun e => !a.denies.contains e) &&
    a.mentalShown.all (fun m => (needed l).rank ≤ m.rank) &&
    a.injuryShown.all (fun n => (if l.attempt then l.injuryAverred else l.injury) ≤ n) &&
    (!a.deniesCompletion || l.attempt || c.attempt ||
      !(within c.elements l.elements && c.injury ≤ l.injury))

/-- On this version the defendant is not guilty of `c`. -/
def defeats (c : Offense) (a : Account) : Bool :=
  (required c).any a.denies.contains ||
    a.mentalShown.any (fun m => m.rank < (needed c).rank) ||
    a.injuryShown.any (fun n => n < (if c.attempt then c.injuryAverred else c.injury)) ||
    (a.deniesCompletion && !c.attempt)

/-- The second step: "some evidence in the record that would permit a jury to
rationally find that, if the defendant is guilty, he is guilty only of the
lesser-included offense" (*Safian v. State* (Tex. Crim. App. 2018)). A version
that denies any offense at all does not count, nor one on which he is still
guilty of an offense `between` the two: list any that include `l` and are
included in `c`. On a version that leaves a homicide he is not guilty only of
an assault (*Jackson*). -/
def secondStep (l c : Offense) (accounts : List Account)
    (between : List Offense := []) : Bool :=
  accounts.any fun a => defeats c a && leaves l a c &&
    !between.any (fun m => m != l && lesserIncluded l m && lesserIncluded m c && leaves m a c)

/-- Must the court give the defendant the instruction? Only on request. -/
def defenseEntitled (requested : Bool) (l c : Offense) (accounts : List Account)
    (between : List Offense := []) : Bool :=
  requested && lesserIncluded l c && secondStep l c accounts between

/-- Must the State also meet the second step, when the appeal is decided on
`decided`? Yes under *Arevalo* (19 March 1997), no under *Grey* (2009).
`none` before *Arevalo*, when the courts of appeals split, and during 2009. -/
def stateNeedsSecondStep (decided : Day) : Option Bool :=
  if decided < date 1997 3 19 then none
  else if decided < date 2009 1 1 then some true
  else if decided < date 2010 1 1 then none
  else some false

/-- May the court submit the lesser offense at the State's request? -/
def stateMaySubmit (decided : Day) (l c : Offense) (accounts : List Account)
    (between : List Offense := []) : Option Bool :=
  if !lesserIncluded l c then some false
  else if secondStep l c accounts between then some true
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
  /-- A misdemeanor "of which the justice court or municipal court has
  jurisdiction". -/
  justiceOrMunicipalMisdemeanor : Bool := false
  deriving DecidableEq, Repr

/-- § 2(b): does the jury (`true`) or the judge (`false`) assess punishment?
Not for capital cases under art. 37.071 or 37.072, nor for a plea of guilty
(`s2614`). In a justice or municipal court misdemeanor tried to a jury, the jury
assesses without any election: § 1(b), "they shall assess the punishment in all
cases where the same is not absolutely fixed by law", "except as provided in
Section 2". **A choice:** § 2(b) is read with § 2(a), which leaves those cases
out. -/
def juryAssesses (e : Election) : Bool :=
  e.justiceOrMunicipalMisdemeanor ||
    (((e.juryMayRecommendSupervision && e.swornMotionBeforeTrial) || e.writtenElectionBeforeVoirDire)
      != e.changedWithStateConsent)

#guard juryAssesses { justiceOrMunicipalMisdemeanor := true }
#guard juryAssesses {} == false

/-- art. 26.14: where a felony defendant persists in a plea of guilty or nolo
contendere, "if the punishment is not absolutely fixed by law, a jury shall be
impaneled to assess the punishment ... unless the defendant ... shall have
waived his right to trial by jury". `some true`: the jury assesses. `none`: not
a felony plea of guilty, so art. 26.14 does not speak. -/
def s2614 (p : Proceeding) (punishmentFixed : Bool := false) : Option Bool :=
  if p.felony && p.pleaOfGuilty then some (!punishmentFixed && !p.juryWaived) else none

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
probated or suspended sentence is "prior criminal record" (the definition the
section carried until S.B. 1067 § 5.05 deleted it). Another act comes in if a
jury could find it "beyond a reasonable doubt", for offenses committed on or
after 1 September 1993 (§§ 5.05, 5.09); before, unadjudicated acts did not
(*Grunsfeld v. State*, 1992). `deathSought`: in a capital sentencing proceeding
art. 37.071 § 2(a)(1) governs instead, and admits "any matter that the court
deems relevant to sentence" (*Jackson*). -/
def extraneousAdmissible (offense : Day) (convictedOrProbated couldBeFoundBRD : Bool)
    (deathSought : Bool := false) : Bool :=
  deathSought || convictedOrProbated ||
    (decide (date 1993 9 1 ≤ offense) && couldBeFoundBRD)

/-- Is a reasonable-doubt instruction owed for it? Not to re-prove a conviction
or a probated or suspended sentence (*Bluitt*). It is owed without request
(*Huizar*). A deferred adjudication is neither: *Bluitt* excused it too, but
§ 3(a)(1) asks for proof "regardless of whether he has previously been charged
with or finally convicted of the crime or act". Not owed in a capital sentencing
proceeding under art. 37.071 (*Prystash*). -/
def needsReasonableDoubtCharge (offered convictedOrProbated : Bool)
    (deathSought : Bool := false) : Bool :=
  offered && !convictedOrProbated && !deathSought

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
  /-- The act "resulted in a final conviction in a court of record or a
  probated or suspended sentence". A final conviction in a court that is not of
  record, with neither, is `false` here. -/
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

/-- What is shown to raise the punishment: the prior convictions alleged, or the
deadly weapon of Penal Code § 12.35(c)(1). -/
inductive Enhancement where
  | none
  /-- Penal Code § 12.42(a). -/
  | s1242a
  /-- § 12.42(b), (c)(1) or (2), or (d). -/
  | s1242bcd
  /-- A state jail felony punished as a third or second degree felony under
  § 12.35(c) or § 12.425. The deadly weapon of § 12.35(c)(1) is also a finding
  under art. 42A.054(c), so set `listed42A054` when the judgment enters it. -/
  | stateJailRaised
  deriving DecidableEq, Repr

structure Convicted where
  /-- The offense's own grade, before any enhancement alleged below. -/
  grade : Punishable
  enhancement : Enhancement := .none
  /-- Under Penal Code § 71.02 (other than as a state jail felony) or § 71.023. -/
  organizedCrime : Bool := false
  /-- Listed in art. 42A.054(a), or a finding under art. 42A.054(c) or (d). -/
  listed42A054 : Bool := false
  /-- The offense found is under Penal Code § 21.02, so it is also "punishable
  under Section 21.02(h)". -/
  under2102 : Bool := false
  /-- Punishable under Penal Code § 22.021(f), and so under § 22.021, which art.
  42A.054(a) lists. -/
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
  c.grade != .misdemeanor && c.grade != .capital && !c.under2102 && !c.under2102h &&
    !c.listed42A054 && !c.under22021f &&
    (c.grade == .first || c.enhancement == .s1242bcd ||
      (match c.grade with | .undesignated y => decide (60 < y) | _ => false))

/-- § 4(c): second or third degree, enhancement under § 12.42(a), or an
undesignated felony of 60 years or less, unless art. 42A.054. A state jail
felony punished as one is left out: see `stateJailGetsNoParoleCharge`. **A
choice:** one raised by § 12.35(c) or § 12.425 is "punishable as a felony of the
second or third degree", though § 4 names neither section. -/
def s3707_4c (c : Convicted) : Bool :=
  c.grade != .misdemeanor && c.grade != .capital && !c.listed42A054 && !c.under22021f &&
    (c.grade == .second || c.grade == .third || c.enhancement == .s1242a ||
      c.enhancement == .stateJailRaised ||
      (match c.grade with | .undesignated y => decide (y ≤ 60) | _ => false))

inductive ParoleCharge where
  | notOwed
  /-- § 4(a): half the sentence or 30 years, at least two years. -/
  | halfOrThirty
  /-- § 4(a) for offenses before 1 September 1993: "one-fourth of the sentence
  imposed or 15 years, whichever is less, without consideration of any good
  conduct time", at least two years. -/
  | quarterOrFifteenNoCredit
  /-- § 4(b): a quarter or 15 years, with good conduct time. -/
  | quarterOrFifteen
  /-- § 4(c): a quarter, with good conduct time. -/
  | quarter
  deriving DecidableEq, Repr

/-- The instruction the statute's words select, with the § 4(a) fraction in
force for the offense date (S.B. 1067 §§ 5.02, 5.09). **A choice:** (a), the more
particular, before (b); (b) before (c) when an enhancement raises the range. -/
def paroleText (offense : Day) (c : Convicted) : ParoleCharge :=
  if !c.juryAssesses then .notOwed
  else if s3707_4a offense c then
    if offense < date 1993 9 1 then .quarterOrFifteenNoCredit else .halfOrThirty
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
theorem no_account_no_second_step (l c : Offense) (between : List Offense) :
    secondStep l c [] between = false := rfl

/-- An offense is never "only" itself: no version both defeats the charge and
leaves the same offense. -/
theorem charged_is_not_its_own_lesser (c : Offense) (accounts : List Account)
    (between : List Offense) : secondStep c c accounts between = false := by
  have self : within c.elements c.elements = true := by simp [within]
  simp only [secondStep, List.any_eq_false]
  intro a _ h
  rw [Bool.and_eq_true, Bool.and_eq_true] at h
  obtain ⟨⟨hd, hl⟩, _⟩ := h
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
  simp only [s3709_2, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨ha, h1⟩, _⟩, hm⟩, hi⟩, hv⟩ := h
  have across : (c.attempt && !l.attempt) = false := by
    rw [ha]; cases c.attempt <;> rfl
  simp only [s3709_1, across, Bool.false_eq_true, ite_false, Bool.and_eq_true,
    Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq]
  exact ⟨⟨⟨h1, by rw [hm]; exact Nat.le_refl _⟩, Nat.le_of_lt hi⟩, Or.inr hv⟩

/-- Likewise (3), by Penal Code § 6.02(e). -/
theorem s3709_3_within_1 (l c : Offense) (h : s3709_3 l c = true) : s3709_1 l c = true := by
  simp only [s3709_3, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨ha, h1⟩, _⟩, hi⟩, hv⟩, hm⟩ := h
  have across : (c.attempt && !l.attempt) = false := by
    rw [ha]; cases c.attempt <;> rfl
  simp only [s3709_1, across, Bool.false_eq_true, ite_false, Bool.and_eq_true,
    Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq]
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

-- An element left out, unobjected: reversed before *Almanza* (*Evans*),
-- weighed after. Nothing corroborating an accomplice still leaves harm to the
-- record (*Saunders*, 1991).
example : reversal { trial := date 1977 6 1, appealDecided := date 1980 9 17,
                     elementOmitted := true } = some true ∧
    reversal { trial := date 1990 1 1, appealDecided := date 1992 1 1,
               elementOmitted := true } = none ∧
    accompliceHarm false false = none := by decide
-- An instruction art. 38.23 requires is not a comment; singling out a breath
-- test refusal is (*Bartlett*); an alibi instruction is not owed (*Giesberg*).
example : s3614_forbidden { singlesOutEvidence := true, lawSinglesItOut := true } = false ∧
    s3614_forbidden { singlesOutEvidence := true } = true ∧
    s3614_forbidden { commentsOnWeight := true } = true ∧
    isError { subject := .negatingTheory, requested := true } = false := by decide

/-- Attempted murder "by shooting at him and narrowly missing". -/
def attemptByMiss : Offense :=
  { mental := .intentional, injury := 3, victim := "v", attempt := true,
    averred := ["gun"] }

-- *Luera v. State* (1981): assault by threat with the gun is included, assault
-- causing bodily injury is not; it is when the averment is that he shot him
-- (*Rocha*). A completed burglary is not included in an attempted one
-- (*Pickett*).
example :
    let threat : Offense := { mental := .knowing, elements := ["gun"] }
    let hurt : Offense := { mental := .reckless, injury := 1, victim := "v", elements := ["gun"] }
    let burglary : Offense := { mental := .knowing, elements := ["entry", "intent"] }
    lesserIncluded threat attemptByMiss = true ∧
    lesserIncluded hurt attemptByMiss = false ∧
    lesserIncluded hurt { attemptByMiss with injuryAverred := 1 } = true ∧
    lesserIncluded burglary { burglary with attempt := true } = false := by decide
-- *Jackson*: a version that leaves reckless homicide does not raise assault.
example :
    let murder : Offense := { mental := .intentional, injury := 3, victim := "v" }
    let manslaughter : Offense := { murder with mental := .reckless }
    let assault : Offense := { manslaughter with injury := 2 }
    let onlyScare : List Account := [{ mentalShown := some .reckless }]
    defenseEntitled true assault murder onlyScare [manslaughter] = false ∧
    defenseEntitled true manslaughter murder onlyScare [manslaughter] = true := by decide
-- A capital sentencing, a felony plea of guilty before a jury, and the § 4(a)
-- fraction for a 1990 offense.
example : needsReasonableDoubtCharge true false true = false ∧
    extraneousAdmissible (date 1993 8 31) false true true = true ∧
    s2614 { felony := true, pleaOfGuilty := true } = some true ∧
    paroleText (date 1990 1 1) { grade := .first, listed42A054 := true }
      = .quarterOrFifteenNoCredit := by decide

-- Attempted burglary under a burglary charge: that he never got in is what
-- raises the attempt, not what defeats it. Denying the intent still does.
example :
    let burglary : Offense := { mental := .intentional, elements := ["entry", "intent"] }
    let tried : Offense := { burglary with attempt := true, completing := ["entry"] }
    lesserIncluded tried burglary = true ∧
    secondStep tried burglary [{ denies := ["entry"] }] = true ∧
    secondStep tried burglary [{ denies := ["entry"], deniesCompletion := true }] = true ∧
    secondStep tried burglary [{ denies := ["entry", "intent"] }] = false := by decide
-- Under an attempted burglary charge, never getting in is no defense to it;
-- prying the door with no intent to steal, and not getting in, leaves only the
-- completed lesser offense.
example :
    let tried : Offense :=
      { mental := .intentional, elements := ["entry", "intent"], attempt := true,
        averred := ["pried door"], completing := ["entry"] }
    let pried : Offense := { mental := .knowing, elements := ["pried door"] }
    lesserIncluded pried tried = true ∧
    secondStep pried tried [{ denies := ["entry"] }] = false ∧
    defeats tried { denies := ["pried door"] } = true ∧
    secondStep pried tried [{ mentalShown := some .knowing, deniesCompletion := true }]
      = true := by decide
-- A completed lesser offense needing less than a completed charge survives the
-- charge's not being completed; one differing only in mental state does not.
example :
    let murder : Offense := { mental := .intentional, injury := 3, victim := "v" }
    let wounding : Offense := { murder with mental := .reckless, injury := 2 }
    secondStep wounding murder [{ deniesCompletion := true }] = true ∧
    secondStep { murder with mental := .reckless } murder [{ deniesCompletion := true }]
      = false := by decide
-- No attempted manslaughter; attempted murder stands.
example :
    let murder : Offense := { mental := .intentional, injury := 3, victim := "v" }
    let manslaughter : Offense := { murder with mental := .reckless, unintendedOnly := true }
    lesserIncluded { manslaughter with attempt := true } manslaughter = false ∧
    lesserIncluded { manslaughter with attempt := true } { murder with attempt := true }
      = false ∧
    lesserIncluded { murder with attempt := true } murder = true := by decide
-- Aggravated assault may be reckless but also intentional, so attempting it is
-- included. A version that shows only recklessness leaves no attempt.
example :
    let aggravated : Offense := { mental := .reckless, injury := 2, victim := "v" }
    let tried : Offense := { aggravated with attempt := true }
    lesserIncluded tried aggravated = true ∧
    secondStep tried aggravated [{ deniesCompletion := true }] = true ∧
    secondStep tried aggravated
      [{ mentalShown := some .reckless, deniesCompletion := true }] = false := by decide
-- Under a charged attempt, (1) counts what the attempt itself must prove: the
-- intent in attempted burglary but not the entry, and the kidnapping in an
-- attempted capital murder. With `completing` left empty and no injury short,
-- only the averments count.
example :
    let burglary : Offense := { mental := .knowing, elements := ["entry", "intent"] }
    let tried : Offense := { burglary with attempt := true, completing := ["entry"] }
    let intentOnly : Offense := { mental := .knowing, elements := ["intent"] }
    let entryOnly : Offense := { mental := .knowing, elements := ["entry"] }
    let capital : Offense :=
      { mental := .intentional, injury := 3, victim := "v", elements := ["kidnapping"],
        attempt := true }
    lesserIncluded burglary tried = false ∧
    lesserIncluded entryOnly tried = false ∧
    lesserIncluded intentOnly tried = true ∧
    lesserIncluded entryOnly { burglary with attempt := true } = false ∧
    lesserIncluded { mental := .knowing, elements := ["kidnapping"] } capital = true := by decide
-- § 4: a § 21.02 or § 22.021(f) conviction gets no instruction on either flag
-- alone; a state jail felony raised to a higher degree gets § 4(c)'s.
example : paroleText (date 2020 1 1) { grade := .first, under2102 := true } = .notOwed ∧
    paroleText (date 2020 1 1) { grade := .first, under22021f := true } = .notOwed ∧
    paroleText (date 2020 1 1) { grade := .stateJail, enhancement := .stateJailRaised }
      = .quarter := by decide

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

def enhancedStateJailInstruction : OpenQuestion where
  sections := [(.CR, "37.07"), (.PE, "12.35"), (.PE, "12.425")]
  question := "Is a state jail felony punished as a third or second degree felony under \
    § 12.35(c) or § 12.425 \"punishable as\" one under art. 37.07, § 4(c), which names \
    neither section?"
  assumed := "Yes: the jury is setting a prison term on which parole operates, and § 4(c) \
    applies."

def attemptOfRecklessResult : OpenQuestion where
  sections := [(.CR, "37.09"), (.PE, "15.01")]
  question := "Can there be an attempt, and so a lesser included offense under art. 37.09(4), \
    of an offense that causes injury or risk only recklessly, by criminal negligence or without \
    a mental state?"
  assumed := "No: § 15.01(a) requires specific intent to commit the offense. One that may also \
    be committed intentionally or knowingly can be attempted."

def justiceCourtPunishment : OpenQuestion where
  sections := [(.CR, "37.07")]
  question := "Does art. 37.07, § 2(b), which gives punishment to the judge absent an \
    election, reach the justice and municipal court misdemeanors that § 2(a) leaves out?"
  assumed := "No: there the jury assesses punishment under § 1(b)."

def organizedCrimeInstruction : OpenQuestion where
  sections := [(.CR, "37.07"), (.PE, "71.02")]
  question := "A first degree offense under § 71.02 meets both § 4(a) and § 4(b): which \
    instruction is given?"
  assumed := "§ 4(a), the one that names § 71.02."

namespace CaseLaw

theorem stateJailGetsNoParoleCharge_settled : Settled stateJailGetsNoParoleCharge := sorry

def organizedCrimeInstruction_statute : StatuteAnswer organizedCrimeInstruction where
  citation := "Tex. Code Crim. Proc. art. 37.07, § 4(a)"
  code := .CR
  sect := "37.07"
  words := "if the offense of which the jury has found the defendant guilty is an offense under \
    Section 71.02, Penal Code, other than an offense punishable as a state jail felony under \
    that section"
  holding := "Section 4(a). It names offenses under Penal Code § 71.02 above state jail grade (subject \
    to its own exceptions), while § 4(b) speaks of first degree felonies generally, so § 4(a) \
    controls as the special provision (Gov't Code § 311.026). Its half-sentence-or-30-years \
    rule is also the parole rule that applies to those offenses (Gov't Code § 508.145(d))."
  changed := false

theorem enhancedStateJailInstruction_settled : Settled enhancedStateJailInstruction := sorry

theorem attemptOfRecklessResult_settled : Settled attemptOfRecklessResult := sorry

theorem justiceCourtPunishment_settled : Settled justiceCourtPunishment := sorry

end CaseLaw

end TxLaw.Rules.CR.JuryChargeAndPunishment
