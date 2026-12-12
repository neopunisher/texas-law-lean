import TxLaw.Rules.Core

/-!
# Penal Code §§ 6.02, 6.03, 7.01, 7.02 and 15.01: culpability, parties, attempt

From the official text. Facts are what was done, wanted and known; where the
statute leaves an evaluation to the trier of fact (a "substantial and
unjustifiable" risk, a "gross deviation", a "reasonable effort", whether a
killing "should have been anticipated", whether an act not already decided by a
court went beyond preparation) the finding is a field, and a case file says who
found it.

**Computed.**
* § 6.02: which culpable mental state an offense requires (`requiredMens`),
  whether what was proved meets it (`s6_02a`, `s6_02e`), and whether an
  ordinance may dispense with one (`s6_02f`).
* § 6.03: whether a state of mind is intentional, knowing, reckless or
  criminally negligent as to the nature of conduct, a circumstance or a result
  (`meets`, `actsWith`), and whether a definition may be given to a jury for an
  offense with given conduct elements (`chargeDefinitionProper`).
* §§ 7.01–7.02: whether a person is a party, by each of the four routes.
* § 15.01: whether the acts are an attempt, of which offense, the grade and the
  minimum term.

**Followed from the courts** (each read in the opinion text in this project's
case sample, not independently cite-checked):
* A silent definition requires a mental state unless a contrary intent "is
  manifested by other features of the statute"; § 19.02(b)(3) plainly
  dispenses (*Lomax v. State*, 233 S.W.3d 302 (2007)). Driving while
  intoxicated needs none (*Ex parte Ross*, 522 S.W.2d 214 (1975), as stated in
  *Farmer v. State* (2013)).
* Instructing on a culpable mental state for a conduct element the offense does
  not have is error (*Cook v. State*, 884 S.W.2d 485 (1994), as quoted in
  *Price v. State* (2015)).
* Intent to promote or assist is a conscious objective or desire that the other
  commit the offense; awareness is not enough (*Metcalf v. State* (2020)).
* Under § 7.02(b) no agreement to rob by itself settles that a killing should
  have been anticipated (*George v. State* (2021)).
* Attempt needs the intent to bring about the result (*Flanagan v. State*,
  675 S.W.2d 734, 741, and *Chen v. State*, 42 S.W.3d 926, 929, as quoted in
  *Thornton v. State* (2014)); impossibility does not matter if completion was
  apparently possible to the actor (*Chen* at 930, same).
* Acts decided: hiring and paying a killer is beyond preparation, a promise to
  pay later is not (*Doty v. State*, 585 S.W.2d 726 (1979), following *Hobbs*);
  standing by a car with tools near, nothing touched, is not (*Bledsoe v.
  State*, 578 S.W.2d 123 (1979)); hunting a chosen target with a loaded gun at
  hand is (*Swenson v. State* (2024)).
* § 15.01 does not reach offenses defined outside the Penal Code (*Moore v.
  State*, 545 S.W.2d 140 (1976), as quoted in *Baker v. State* (1977)).
* A conviction for an attempt is not one "under" the section attempted
  (*Parfait v. State*, 120 S.W.3d 348 (2003)).

**Earlier texts.** `requiredMensOn`, `s7_02bOn`, `attemptGradeOn` and
`attemptMinimumOn` take the day of the offense.
* The Code: §§ 6.02, 6.03, 7.01, 7.02 and 15.01 are each "eff. Jan. 1, 1974"
  (`codeEffective`). For an earlier day `requiredMensOn` gives only what the
  definition's own words prescribe (`none` for a silent one, which the case
  checker reports as not covered, not as strict liability:
  `before_the_code_only_the_words`) and `s7_02bOn` makes nobody a party. The law
  in force before the Code was not read and is not modelled. The rules that take
  no day (§§ 6.03, 7.01, 7.02(a) among them) read today's text.
* § 6.02: the 1993 recodification (S.B. 1067, effective 1 September 1994)
  struck only the words "of this section"; H.B. 970 (2005) added (f).
  §§ 6.03 and 7.01 are unchanged by S.B. 1067.
* § 7.02: S.B. 1067 changed nothing; H.B. 2961 (2023) added to (b) only the
  definition of "conspiracy", which the earlier words ("a conspiracy to commit
  one felony") are read here to have meant (`conspiracy_definition_changes_nothing`).
* § 15.01(d) before 1 September 1994 read "if the offense attempted is a felony
  of the third degree, the offense is a Class A misdemeanor" (struck words of
  S.B. 1067; there were no state jail felonies). (e) is from H.B. 1871 (2025).
  Acts 1975, ch. 203, added subsection (b) (*Boston v. State* (1982)); the text
  before it was not read, so no attempt is graded before 1 September 1975.

**Not modelled.** § 6.01 (voluntary act), § 6.04 (causation and transferred
intent), §§ 7.03 and 7.21–7.24, §§ 15.02–15.04 (conspiracy, solicitation,
renunciation), chapter 8 defenses; what an indictment must allege and how a
jury charge must apply the law of parties (Code of Criminal Procedure); whether
evidence was legally sufficient to find a fact entered here; which conduct
elements a particular offense has (the case says); how "intent to promote or
assist" applies to an offense of recklessness or negligence. A court-made limit
on § 7.02: *Fogo v. State* (Tex. Crim. App. 1992), held that the
law of parties did not reach a contributor for the candidate's offense of
accepting an unlawful cash contribution, because the Legislature, having
penalized the recipient, apparently intended not to criminalize the giver. The
section's words have no such exception, so `s7_02a` and `s7_01a` make a party of
a necessary participant whom the offense's own statute leaves unpunished.
Strict liability holdings
other than the two above, and for particular elements such as a child's age,
are not listed. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.CulpabilityAndParties

/-! ## 1. Types -/

/-- The culpable mental states of § 6.02(d). -/
inductive Mens where
  | criminalNegligence | reckless | knowing | intentional
  deriving DecidableEq, Repr

/-- The three kinds of conduct element § 6.03 speaks of. -/
inductive Element where
  /-- "the nature of his conduct" -/
  | nature
  /-- "circumstances surrounding his conduct" -/
  | circumstances
  /-- "a result of his conduct" -/
  | result
  deriving DecidableEq, Repr

/-- What was in the actor's mind about one conduct element. -/
structure Mind where
  /-- It was "his conscious objective or desire to engage in the conduct or cause
  the result". § 6.03(a) -/
  consciousObjective : Bool := false
  /-- He was "aware of the nature of his conduct or that the circumstances exist". § 6.03(b) -/
  aware : Bool := false
  /-- He was "aware that his conduct is reasonably certain to cause the result". § 6.03(b) -/
  awareReasonablyCertain : Bool := false
  /-- He was aware of the risk. § 6.03(c) -/
  awareOfRisk : Bool := false
  /-- He "consciously disregards" it. § 6.03(c) -/
  disregardedRisk : Bool := false
  /-- He "ought to be aware" of the risk. § 6.03(d) -/
  oughtToBeAware : Bool := false
  /-- Finding: the risk was "substantial and unjustifiable". §§ 6.03(c)–(d) -/
  riskSubstantialUnjustifiable : Bool := false
  /-- Finding: disregarding it, or failing to perceive it, was "a gross
  deviation from the standard of care that an ordinary person would exercise".
  §§ 6.03(c)–(d). Ordinary carelessness is not (*Williams v. State*, 235 S.W.3d
  742 (2007)). -/
  grossDeviation : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. § 6.03: the culpable mental states -/

/-- § 6.03(a): intent, "with respect to the nature of his conduct or to a result". -/
def s6_03a (e : Element) (m : Mind) : Bool :=
  (e == .nature || e == .result) && m.consciousObjective

/-- § 6.03(b): knowledge of the nature of conduct or of circumstances is
awareness; of a result, awareness that it is reasonably certain. -/
def s6_03b (e : Element) (m : Mind) : Bool :=
  match e with
  | .nature | .circumstances => m.aware
  | .result => m.awareReasonablyCertain

/-- § 6.03(c): recklessness, "with respect to circumstances surrounding his
conduct or the result of his conduct". -/
def s6_03c (e : Element) (m : Mind) : Bool :=
  e != .nature && m.awareOfRisk && m.disregardedRisk && m.riskSubstantialUnjustifiable
    && m.grossDeviation

/-- § 6.03(d): criminal negligence, as to circumstances or result: "he ought to
be aware of a substantial and unjustifiable risk". -/
def s6_03d (e : Element) (m : Mind) : Bool :=
  e != .nature && m.oughtToBeAware && m.riskSubstantialUnjustifiable && m.grossDeviation

/-- Is the definition of `c` met for element `e`? -/
def meets (c : Mens) (e : Element) (m : Mind) : Bool :=
  match c with
  | .intentional => s6_03a e m
  | .knowing => s6_03b e m
  | .reckless => s6_03c e m
  | .criminalNegligence => s6_03d e m

/-- Does § 6.03 define `c` for element `e` at all? -/
def defines (c : Mens) (e : Element) : Bool :=
  match c, e with
  | .intentional, .circumstances => false
  | .reckless, .nature => false
  | .criminalNegligence, .nature => false
  | _, _ => true

/-- A jury definition of `c` as to element `e` belongs in the charge only if
§ 6.03 has one and the offense has that element (*Cook v. State*). -/
def chargeDefinitionProper (offenseElements : List Element) (c : Mens) (e : Element) : Bool :=
  defines c e && offenseElements.contains e

/-! ## 3. § 6.02: the requirement of culpability -/

/-- § 6.02(d), highest first. -/
def Mens.rank : Mens → Nat
  | .criminalNegligence => 0 | .reckless => 1 | .knowing => 2 | .intentional => 3

/-- § 6.02(e): "Proof of a higher degree of culpability than that charged
constitutes proof of the culpability charged." -/
def s6_02e (proved charged : Mens) : Bool := charged.rank ≤ proved.rank

/-- Did the actor act with `charged`, or something higher, as to element `e`? -/
def actsWith (charged : Mens) (e : Element) (m : Mind) : Bool :=
  [Mens.intentional, .knowing, .reckless, .criminalNegligence].any fun p =>
    s6_02e p charged && meets p e m

/-- Definitions courts have held to need no culpable mental state, by section
and subdivision. -/
inductive Silent where
  /-- § 19.02(b)(3), felony murder (*Lomax*). -/
  | felonyMurder
  /-- Driving while intoxicated (*Ex parte Ross*; from 1995 also § 49.11). -/
  | drivingWhileIntoxicated
  /-- An offense under chapter 49 other than § 49.031: § 49.11(a)–(b),
  "proof of a culpable mental state is not required", from 1 September 1995. -/
  | chapter49
  /-- Any other definition. -/
  | other
  deriving DecidableEq, Repr

/-- What § 6.02 asks about the definition of an offense. -/
structure Definition where
  /-- The lowest culpable mental state the definition's words prescribe
  ("intentionally or knowingly" is `some .knowing`); `none` if it names none. -/
  prescribes : Option Mens := none
  /-- The words expressly say no culpable mental state is required. -/
  saysNoneRequired : Bool := false
  /-- Which silent definition this is. -/
  offense : Silent := .other
  /-- For an offense "defined by municipal ordinance or by order of a county
  commissioners court", the largest fine it carries, in dollars; `none` for a
  state statute. § 6.02(f) -/
  localFine : Option Nat := none
  deriving DecidableEq, Repr

/-- § 6.02(f), from 1 September 2005: a local law whose fine exceeds the amount
of § 12.23 "may not dispense with the requirement of a culpable mental state". -/
def s6_02f (d : Day) (f : Definition) : Bool :=
  date 2005 9 1 ≤ d && f.localFine.any fun n => maxFine .classC < n

/-- "unless the definition plainly dispenses with any mental element": by its
words, by § 49.11, or as a court has held; never for a local law caught by (f). -/
def dispenses (d : Day) (f : Definition) : Bool :=
  !s6_02f d f &&
    (f.saysNoneRequired || f.offense == .felonyMurder || f.offense == .drivingWhileIntoxicated
      || (f.offense == .chapter49 && date 1995 9 1 ≤ d))

/-- The day the Penal Code took effect: §§ 6.02, 6.03, 7.01, 7.02 and 15.01 are
each "eff. Jan. 1, 1974". -/
def codeEffective : Day := date 1974 1 1

/-- § 6.02(b): the definition prescribes none and one "is nevertheless required".
Nothing is required by it before `codeEffective`. -/
def s6_02b (d : Day) (f : Definition) : Bool :=
  codeEffective ≤ d && f.prescribes.isNone && !dispenses d f

/-- § 6.02(c): where (b) requires one, "intent, knowledge, or recklessness
suffices", so the least that will do is recklessness. -/
def s6_02c (d : Day) (f : Definition) : Option Mens :=
  if s6_02b d f then some .reckless else none

/-- The least culpable mental state the offense requires on day `d`; `none` if
it requires none. Before `codeEffective` there was no § 6.02, so `none` for a
silent definition then means this block has no answer, not that none was
required. -/
def requiredMensOn (d : Day) (f : Definition) : Option Mens :=
  match f.prescribes with
  | some m => some m
  | none => s6_02c d f

/-- `requiredMensOn` under the current text. -/
def requiredMens (f : Definition) : Option Mens := requiredMensOn (date 2025 9 1) f

/-- § 6.02(a): culpability is enough if nothing is required, or the highest
state proved is at least what is required. -/
def s6_02a (required proved : Option Mens) : Bool :=
  match required with
  | none => true
  | some r => proved.any fun p => s6_02e p r

/-! ## 4. § 7.02: responsibility for the conduct of another -/

/-- The verbs of § 7.02(a)(2), done toward the commission of the offense. -/
inductive Aid where
  | solicited | encouraged | directed | aided | attemptedToAid
  deriving DecidableEq, Repr

/-- Where a "legal duty to prevent commission of the offense" comes from. -/
inductive Duty where
  /-- A parent, for an offense against the parent's child (Family Code § 151.001(a)(2)). -/
  | parentOfVictim
  /-- A duty some other law imposes. -/
  | otherLaw
  deriving DecidableEq, Repr

/-- One person and an offense committed by another's conduct. -/
structure Complicity where
  /-- The offense (for (a)(1), the prohibited conduct) was in fact committed by
  the other person. -/
  offenseCommitted : Bool := true
  /-- The culpability the offense requires (`requiredMens`). -/
  required : Option Mens := some .knowing
  /-- The conduct element that culpability goes to. -/
  element : Element := .result
  /-- The actor's own state of mind about that element. -/
  mind : Mind := {}
  /-- He caused or aided "an innocent or nonresponsible person". § 7.02(a)(1) -/
  causedOrAidedInnocent : Bool := false
  /-- What he did, before or while the offense was committed. § 7.02(a)(2) -/
  acts : List Aid := []
  /-- It was his conscious objective or desire that the other commit the
  offense. §§ 7.02(a)(2)–(3) -/
  wantedOffense : Bool := false
  /-- He knew the other was committing or would commit it. Decides nothing by itself. -/
  knewOfOffense : Bool := false
  /-- He was present. Decides nothing by itself. -/
  present : Bool := false
  /-- A legal duty to prevent the offense. § 7.02(a)(3) -/
  duty : Option Duty := none
  /-- Finding: he made "a reasonable effort to prevent commission of the offense". -/
  reasonableEffort : Bool := false
  deriving DecidableEq, Repr

/-- § 7.02(a)(1): "acting with the kind of culpability required for the
offense, he causes or aids an innocent or nonresponsible person". -/
def s7_02a1 (c : Complicity) : Bool :=
  c.offenseCommitted && c.causedOrAidedInnocent &&
    (match c.required with
     | none => true
     | some r => actsWith r c.element c.mind)

/-- § 7.02(a)(2): "acting with intent to promote or assist the commission of the
offense, he solicits, encourages, directs, aids, or attempts to aid". -/
def s7_02a2 (c : Complicity) : Bool := c.offenseCommitted && c.wantedOffense && !c.acts.isEmpty

/-- § 7.02(a)(3): a legal duty to prevent, the same intent, and no reasonable effort. -/
def s7_02a3 (c : Complicity) : Bool :=
  c.offenseCommitted && c.duty.isSome && c.wantedOffense && !c.reasonableEffort

/-- § 7.02(a). -/
def s7_02a (c : Complicity) : Bool := s7_02a1 c || s7_02a2 c || s7_02a3 c

/-- What § 7.02(b) asks about one alleged conspirator. -/
structure Conspiracy where
  /-- The actor agreed with at least one other person. -/
  agreed : Bool := true
  /-- What they agreed to commit is a felony. -/
  agreedFelony : Bool := true
  /-- What was actually committed is (another) felony. -/
  committedFelony : Bool := true
  /-- "committed by one of the conspirators" -/
  byConspirator : Bool := true
  /-- "in the attempt to carry out" the conspiracy -/
  inAttemptToCarryOut : Bool := true
  /-- "committed in furtherance of the unlawful purpose" -/
  inFurtherance : Bool
  /-- Finding: it "should have been anticipated as a result of the carrying out
  of the conspiracy". -/
  shouldHaveBeenAnticipated : Bool
  /-- The actor intended the second felony. "though having no intent to commit it" -/
  intendedIt : Bool := false
  deriving DecidableEq, Repr

/-- § 7.02(b): "all conspirators are guilty of the felony actually committed". -/
def s7_02b (c : Conspiracy) : Bool :=
  c.agreed && c.agreedFelony && c.committedFelony && c.byConspirator
    && c.inAttemptToCarryOut && c.inFurtherance && c.shouldHaveBeenAnticipated

/-- § 7.02(b) on the day of the offense. Before `codeEffective` the section made
nobody a party (the older law of accomplices and principals is not modelled).
From then until 1 September 2023 the word "conspiracy" was not defined; read as
the definition later added. -/
def s7_02bOn (committed : Day) (c : Conspiracy) : Bool := codeEffective ≤ committed && s7_02b c

/-! ## 5. § 7.01: parties -/

/-- How a person is connected to one offense. -/
structure Party where
  /-- "the offense is committed by his own conduct" -/
  ownConduct : Bool := false
  /-- Another's conduct, § 7.02(a). -/
  complicity : Option Complicity := none
  /-- Another's conduct, § 7.02(b). -/
  conspiracy : Option Conspiracy := none
  deriving DecidableEq, Repr

/-- "the conduct of another for which he is criminally responsible" -/
def responsibleForAnother (p : Party) : Bool :=
  p.complicity.any s7_02a || p.conspiracy.any s7_02b

/-- § 7.01(a): a party "by his own conduct, by the conduct of another for which
he is criminally responsible, or by both". -/
def s7_01a (p : Party) : Bool := p.ownConduct || responsibleForAnother p

/-- What the charging instrument called him. -/
inductive Alleged where
  | principal | accomplice | unstated
  deriving DecidableEq, Repr

/-- § 7.01(b)–(c): every party "may be charged and convicted without alleging
that he acted as a principal or accomplice", so the allegation changes nothing. -/
def s7_01c (_alleged : Alleged) (p : Party) : Bool := s7_01a p

/-! ## 6. § 15.01: criminal attempt -/

/-- What was done. The first four are patterns courts have decided. -/
inductive Step where
  /-- Agreed with a hired killer and paid. *Doty* -/
  | hiredAndPaidKiller
  /-- Only promised to pay for a killing in the future. *Hobbs*, *Doty* -/
  | promisedFuturePaymentOnly
  /-- Drove out hunting a chosen target with a loaded gun at hand. *Swenson* -/
  | huntedTargetWithLoadedGun
  /-- Stood by the car with tools near; not seen touching it, no marks. *Bledsoe* -/
  | byCarWithToolsNothingTouched
  /-- Anything else, with the trier of fact's finding whether it was "an act
  amounting to more than mere preparation that tends ... to effect" the offense. -/
  | other (foundBeyondPreparation : Bool)
  deriving DecidableEq, Repr

def moreThanPreparation : Step → Bool
  | .hiredAndPaidKiller | .huntedTargetWithLoadedGun => true
  | .promisedFuturePaymentOnly | .byCarWithToolsNothingTouched => false
  | .other found => found

/-- One alleged attempt. -/
structure Attempt where
  /-- The grade of the offense intended. -/
  intended : Grade
  /-- The actor's mind about what the offense intended forbids or requires him to bring about. -/
  mind : Mind
  step : Step
  /-- Completion "was apparently possible to the defendant". -/
  apparentlyPossible : Bool := true
  /-- The offense was actually committed. § 15.01(c) -/
  completed : Bool := false
  /-- If "an element that aggravates the offense accompanies the attempt", the
  grade of the aggravated offense. § 15.01(b) -/
  aggravated : Option Grade := none
  /-- The offense intended is defined outside the Penal Code. § 1.03(b) -/
  outsidePenalCode : Bool := false
  /-- The offense intended is attempt, conspiracy or solicitation under chapter 15. § 15.05 -/
  preparatory : Bool := false
  /-- The offense intended is "capital murder of a peace officer under Section 19.03(a)(1)". -/
  capitalOfPeaceOfficer : Bool := false
  deriving DecidableEq, Repr

/-- § 15.01(a): "specific intent to commit an offense" and "an act amounting to
more than mere preparation that tends but fails to effect the commission".
Specific intent is the conscious objective of § 6.03(a); knowledge is not enough. -/
def s15_01a (a : Attempt) : Bool :=
  a.mind.consciousObjective && moreThanPreparation a.step && a.apparentlyPossible

/-- An offense under § 15.01: (a), less the offenses the section does not reach
(§§ 1.03(b), 15.05). -/
def isAttempt (a : Attempt) : Bool := s15_01a a && !a.outsidePenalCode && !a.preparatory

/-- § 15.01(b): the grade of the offense attempted, aggravated if the
aggravating element accompanied the attempt. -/
def s15_01b (a : Attempt) : Grade := a.aggravated.getD a.intended

/-- § 15.01(d), "one category lower than the offense attempted", on day `d`.
The text names no category below Class C. -/
def s15_01d (d : Day) : Grade → Option Grade
  | .capital => some .first
  | .first => some .second
  | .second => some .third
  | .third => if date 1994 9 1 ≤ d then some .stateJail else some .classA
  | .stateJail => if date 1994 9 1 ≤ d then some .classA else none
  | .classA => some .classB
  | .classB => some .classC
  | .classC => none

/-- § 15.01(e), from 1 September 2025. -/
def s15_01e (d : Day) (a : Attempt) : Bool :=
  date 2025 9 1 ≤ d && a.capitalOfPeaceOfficer && s15_01b a == .capital

/-- The grade of the attempt on day `d`: `none` if there is no attempt, or
before 1 September 1975 (not modelled). -/
def attemptGradeOn (d : Day) (a : Attempt) : Option Grade :=
  if !isAttempt a || d < date 1975 9 1 then none
  else if s15_01e d a then some .first
  else s15_01d d (s15_01b a)

/-- `attemptGradeOn` under the current text. -/
def attemptGrade (a : Attempt) : Option Grade := attemptGradeOn (date 2025 9 1) a

/-- The minimum confinement: 25 years under (e), otherwise that of the grade. -/
def attemptMinimumOn (d : Day) (a : Attempt) : Option Term :=
  (attemptGradeOn d a).map fun g => if s15_01e d a then .years 25 else minConfinement g

/-- *Parfait*: one convicted of an attempt is convicted under § 15.01, not also
under the section attempted. So does a list of Penal Code sections, such as the
one in § 3.03(b)(2)(A), reach a conviction for an attempt? Only if it lists 15.01. -/
def attemptIsUnderListed (listed : List String) : Bool := listed.contains "15.01"

/-! ## 7. Statements and proofs -/

def cites : List (Code × String) :=
  [(.PE, "6.02"), (.PE, "6.03"), (.PE, "7.01"), (.PE, "7.02"), (.PE, "15.01"), (.PE, "15.05"),
   (.PE, "1.03"), (.PE, "12.23"), (.PE, "49.11"), (.PE, "49.031"), (.PE, "19.02"),
   (.PE, "19.03"), (.FA, "151.001")]

#guard citesExist cites

/-- The amendments the dated rules account for (module doc, "Earlier texts"). -/
def versioned : List (Code × String) :=
  [(.PE, "6.02"), (.PE, "7.02"), (.PE, "15.01"), (.PE, "49.11")]

/-- "Proof of a higher degree of culpability": whatever is enough for a higher
charge is enough for a lower one. -/
theorem higher_proves_lower (lo hi : Mens) (h : lo.rank ≤ hi.rank) (e : Element) (m : Mind)
    (hm : actsWith hi e m = true) : actsWith lo e m = true := by
  simp only [actsWith, List.any_eq_true, Bool.and_eq_true] at hm ⊢
  obtain ⟨p, hp, hr, hmeet⟩ := hm
  refine ⟨p, hp, ?_, hmeet⟩
  simp only [s6_02e, decide_eq_true_eq] at hr ⊢
  omega

/-- § 6.03 has no recklessness or criminal negligence about the nature of
conduct, and no "intentionally" about circumstances. -/
theorem undefined_is_never_met (c : Mens) (e : Element) (m : Mind) (h : defines c e = false) :
    meets c e m = false := by
  cases c <;> cases e <;> simp_all [defines, meets, s6_03a, s6_03c, s6_03d]

/-- Not being aware of the risk, he was not reckless, whatever he ought to have
seen (*Williams v. State*). -/
theorem unaware_is_not_reckless (e : Element) (m : Mind) (h : m.awareOfRisk = false) :
    s6_03c e m = false := by
  simp [s6_03c, h]

/-- § 6.02(c): a silent definition that requires a mental state is not satisfied
by criminal negligence. -/
theorem negligence_is_not_enough_when_silent :
    s6_02a (requiredMens {}) (some .criminalNegligence) = false ∧
    s6_02a (requiredMens {}) (some .reckless) = true := by decide

/-- *Lomax*: felony murder requires none; an unlisted silent definition does. -/
theorem lomax :
    requiredMens { offense := .felonyMurder } = none ∧ requiredMens {} = some .reckless := by
  decide

/-- § 6.02(f): from 1 September 2005 a $2,000 ordinance cannot dispense; before
that day, and at $500, it can. -/
theorem ordinance_dispensing :
    let f : Definition := { saysNoneRequired := true, localFine := some 2000 }
    requiredMensOn (date 2005 8 31) f = none ∧ requiredMensOn (date 2005 9 1) f = some .reckless ∧
    requiredMens { f with localFine := some 500 } = none := by decide

/-- Presence and knowledge do not make a party: without the wish that the
offense be committed, and with no innocent agent, § 7.02(a) is not met. -/
theorem presence_and_knowledge_are_not_enough (c : Complicity)
    (hw : c.wantedOffense = false) (hi : c.causedOrAidedInnocent = false) : s7_02a c = false := by
  simp [s7_02a, s7_02a1, s7_02a2, s7_02a3, hw, hi]

/-- § 7.02(b) does not ask whether the conspirator intended the second felony. -/
theorem intent_to_commit_it_is_irrelevant (c : Conspiracy) (b : Bool) :
    s7_02b { c with intendedIt := b } = s7_02b c := rfl

/-- Agreeing to a felony is not enough: the second felony must have been one to
anticipate (*George* leaves that to the facts). -/
theorem unanticipated_is_outside (c : Conspiracy) (h : c.shouldHaveBeenAnticipated = false) :
    s7_02b c = false := by
  simp [s7_02b, h]

theorem conspiracy_definition_changes_nothing (d e : Day) (hd : codeEffective ≤ d)
    (he : codeEffective ≤ e) (c : Conspiracy) : s7_02bOn d c = s7_02bOn e c := by
  simp [s7_02bOn, hd, he]

/-- Before the Code took effect § 6.02(b)–(c) supplies nothing: only the
definition's own words are left. -/
theorem before_the_code_only_the_words (d : Day) (h : d < codeEffective) (f : Definition) :
    requiredMensOn d f = f.prescribes := by
  have hd : ¬ codeEffective ≤ d := Nat.not_le.mpr h
  cases hp : f.prescribes <;> simp [requiredMensOn, s6_02c, s6_02b, hp, hd]

/-- § 7.01(c). -/
theorem allegation_does_not_matter (a b : Alleged) (p : Party) : s7_01c a p = s7_01c b p := rfl

/-- § 15.01(c): "It is no defense ... that the offense attempted was actually committed." -/
theorem completion_is_no_defense (a : Attempt) (b : Bool) :
    isAttempt { a with completed := b } = isAttempt a := rfl

/-- Without the objective, no attempt, however far the acts went. -/
theorem knowledge_is_not_specific_intent (a : Attempt) (h : a.mind.consciousObjective = false) :
    isAttempt a = false := by
  simp [isAttempt, s15_01a, h]

/-- An attempt is never graded above a first degree felony. -/
theorem attempt_at_most_first (d : Day) (g h : Grade) (e : s15_01d d g = some h) :
    h.rank ≤ Grade.first.rank := by
  cases g <;> simp only [s15_01d] at e
  all_goals first
    | (split at e <;> cases e <;> decide)
    | (cases e <;> decide)

/-- § 15.01(e) changes the minimum, not the grade: attempted capital murder of a
peace officer was already a first degree felony. -/
theorem hb1871_raises_the_minimum :
    let a : Attempt := { intended := .capital, mind := { consciousObjective := true },
                         step := .huntedTargetWithLoadedGun, capitalOfPeaceOfficer := true }
    attemptGradeOn (date 2025 8 31) a = some .first ∧ attemptGradeOn (date 2025 9 1) a = some .first ∧
    attemptMinimumOn (date 2025 8 31) a = some (.years 5) ∧
    attemptMinimumOn (date 2025 9 1) a = some (.years 25) := by decide

/-- The 1994 change: an attempted third degree felony was a Class A misdemeanor
and is now a state jail felony. -/
theorem sb1067_third_degree :
    let a : Attempt := { intended := .third, mind := { consciousObjective := true },
                         step := .other true }
    attemptGradeOn (date 1994 8 31) a = some .classA ∧
    attemptGradeOn (date 1994 9 1) a = some .stateJail := by decide

/-! ### Worked cases -/

-- *Metcalf*: a parent with a duty who did not want the assault is not a party, aware or not.
example : s7_02a { duty := some .parentOfVictim, knewOfOffense := true, present := true } = false := by
  decide
-- A getaway driver who wanted the robbery done and helped is one.
example : s7_01a { complicity := some { acts := [.aided], wantedOffense := true } } = true := by decide
-- Attempted murder knowing death was likely, but not wanting it: no attempt.
example : isAttempt
    { intended := .first, mind := { awareReasonablyCertain := true }, step := .other true }
    = false := by decide
-- *Bledsoe*: attempted burglary of a vehicle fails on the act.
example : attemptGrade
    { intended := .classA, mind := { consciousObjective := true },
      step := .byCarWithToolsNothingTouched } = none := by decide
-- *Parfait*: an attempted aggravated sexual assault is not "an offense under" § 22.021.
#guard !attemptIsUnderListed ["21.11", "22.011", "22.021", "25.02", "43.25"]
-- *Moore*, *Baker*: no § 15.01 attempt of an offense outside the Penal Code.
example : attemptGrade
    { intended := .third, mind := { consciousObjective := true }, step := .other true,
      outsidePenalCode := true } = none := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- Beyond express words, § 49.11 and the holdings listed in `Silent`, which
silent definitions "plainly dispense"? -/
def otherFeaturesDispense : OpenQuestion where
  sections := [(.PE, "6.02")]
  question := "When do features of a statute other than express words plainly dispense with a \
    culpable mental state?"
  assumed := "Only where a holding is listed in `Silent`; any other silent definition requires \
    at least recklessness (`requiredMens`)."

/-- § 15.01(d) names no category below a Class C misdemeanor. -/
def attemptOfClassC : OpenQuestion where
  sections := [(.PE, "15.01")]
  question := "What is the grade of an attempt to commit a Class C misdemeanor?"
  assumed := "None: there is no category one lower (`s15_01d`)."

/-- Whether § 7.02(b)'s "conspiracy" meant the same before H.B. 2961 (2023). -/
def conspiracyBefore2023 : OpenQuestion where
  sections := [(.PE, "7.02")]
  question := "Did 'conspiracy' in § 7.02(b) before 1 September 2023 ask for anything the \
    definition added then does not, such as the overt act of § 15.02?"
  assumed := "No (`s7_02bOn`)."

theorem otherFeaturesDispense_settled : Settled otherFeaturesDispense := sorry
theorem attemptOfClassC_settled : Settled attemptOfClassC := sorry
theorem conspiracyBefore2023_settled : Settled conspiracyBefore2023 := sorry

end CaseLaw

end TxLaw.Rules.PE.CulpabilityAndParties
