import TxLaw.Rules.Core

/-!
# Water Code §§ 5.351–5.357 and 11.086: review of commission acts, and overflow from diverted water

From the official text as downloaded (current through 2025).

**Modelled.**
* Subchapter H of ch. 5, all seven sections: who may petition (§§ 5.351(a),
  5.356), the 30-day periods (§ 5.351(b)–(c)), the petition to compel action
  (§ 5.352), diligent prosecution and abandonment (§ 5.353), venue (§ 5.354),
  appeal of the district court's judgment (§ 5.355), and the name of the suit and
  service of citation (§ 5.357). § 5.122(b) is read for the one thing § 5.351(c)(2) takes from it: which executive director actions may be
  appealed to the commission.
* § 11.086(a)–(d): the prohibition, the remedy, the exemption for flood works and
  canals with its proviso, and filling the mouth of a gully or slough. From
  § 11.0841, the saving of common-law remedies (a) and the award of litigation
  costs (b).

**Dates.** § 5.351(c) was added by H.B. 3177 (85th Leg., 2017), which applies
only to a final decision the executive director makes on or after September 1,
2017; an earlier one "is governed by the law in effect at the time the final
decision was made" (§ 3 of the Act). S.B. 211 (87th Leg., 2021), effective
September 1, 2021 with no transition clause, added "or another provision of law
to the contrary" to (c). Periods end under Gov't Code § 311.014(a)–(b), which
Water Code § 1.002(a) makes applicable: a last day on a weekend or legal holiday
is extended.

**Not modelled.**
* Who is "affected" (§ 5.115(a) defines it only "For the purpose of an
  administrative hearing"), what "surface waters" are, what is "a reasonable
  time", whether a plaintiff did "prosecute his suit", and whether administrative
  remedies are exhausted: findings.
* Motions for rehearing and the rest of Gov't Code ch. 2001; the Health and Safety
  Code petitions that borrow § 5.351's time (§§ 361.321, 361.322, 382.032) and
  other statutes' own periods; § 5.122(a), (c), (d) (when a matter may be
  delegated, federal operating permits, other delegation).
* § 11.0841(c) (rights of the Parks and Wildlife Department in the Water Trust and
  set-asides), and the enforcement provisions that reach every violation of ch. 11
  (§§ 11.0842–11.0843).
* Limitations, the measure of damages, governmental immunity from a § 11.086 suit,
  and levee approval under § 16.236.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.WA.OverflowAndCommissionReview

/-! ## § 5.351(a) and § 5.356: who may petition -/

/-- Who wants to challenge the commission's act. -/
inductive Petitioner where
  /-- The commission's executive director. -/
  | executiveDirector
  /-- Anyone else; `affected` is "A person affected by" the act. -/
  | person (affected : Bool)
  deriving DecidableEq, Repr

/-- § 5.351(a): "A person affected by a ruling, order, decision, or other act of
the commission may file a petition to review, set aside, modify, or suspend the
act of the commission." § 5.356: such an act "may not be appealed by the
executive director." -/
def mayPetition : Petitioner → Bool
  | .executiveDirector => false
  | .person affected => affected

#guard mayPetition (.person true) && !mayPetition (.person false) && !mayPetition .executiveDirector

/-! ## § 5.351(b): 30 days -/

/-- The act challenged, with the day its period is counted from. -/
inductive CommissionAct where
  | ruling (effective : Day)
  | order (effective : Day)
  | decision (effective : Day)
  /-- "an act other than a ruling, order, or decision". -/
  | otherAct (performed : Day)
  deriving DecidableEq, Repr

/-- (b): "the effective date of the ruling, order, or decision", or for any other
act "the date the commission performed the act". -/
def CommissionAct.countedFrom : CommissionAct → Day
  | .ruling d | .order d | .decision d | .otherAct d => d

/-- Gov't Code § 311.014(b): "If the last day of any period is a Saturday,
Sunday, or legal holiday, the period is extended". -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- The last day of "within 30 days after" (b) and of "not later than the 30th
day after" (c): the first day is excluded (§ 311.014(a)) and a closed last day is
extended (§ 311.014(b)). -/
def thirtiethDay (holiday : Holidays) (trigger : Day) : Day :=
  (trigger.plus 30).rollPast (closed holiday)

/-- Monday 2 June 2025 runs to Wednesday 2 July. Thirty days after Thursday 5
June is a Saturday, so the period runs to Monday 7 July. -/
example : thirtiethDay noHolidays (date 2025 6 2) = date 2025 7 2 ∧
    thirtiethDay noHolidays (date 2025 6 5) = date 2025 7 7 := by decide

/-- § 5.351(b): the last day to file. "A person affected by a ruling, order, or
decision of the commission must file a petition within 30 days after the
effective date ... A person affected by an act other than a ruling, order, or
decision must file a petition within 30 days after the date the commission
performed the act."

A choice: "within 30 days after" is read as fixing the last day only; a petition
filed before the effective date is not out of time for that reason
(`CaseLaw.petitionBeforeEffectiveDate`). -/
def lastDayB (holiday : Holidays) (a : CommissionAct) : Day := thirtiethDay holiday a.countedFrom

example : lastDayB noHolidays (.order (date 2025 6 2)) = date 2025 7 2 ∧
    lastDayB noHolidays (.otherAct (date 2025 6 5)) = date 2025 7 7 := by decide

/-! ## § 5.351(c): matters delegated to the executive director -/

/-- An appeal of the executive director's ruling to the commission. -/
structure Appeal where
  /-- § 5.122(b) gives the appeal to "A person affected by an action". -/
  appellantAffected : Bool := true
  /-- (c)(2)(A): "the date the commission denies the appeal", if it has. -/
  denied : Option Day := none
  /-- (c)(2)(B): "the date the appeal is overruled by operation of law in
  accordance with commission rules", if it has been. -/
  overruledByLaw : Option Day := none
  deriving DecidableEq, Repr

/-- A "ruling, order, or decision on a matter delegated to the executive director
under Section 5.122 or other law". -/
structure Delegated where
  /-- The day the executive director made the final decision: what the 2017
  transition clause asks about. -/
  decided : Day
  /-- "the effective date of the ruling, order, or decision" -/
  effective : Day
  /-- The matter was delegated under § 5.122; `false` for one delegated under
  "other law", to which § 5.122(b) does not speak. -/
  under5122 : Bool := true
  /-- § 5.122(b)(1): "a decision ... regarding a federal operating permit". -/
  federalOperatingPermit : Bool := false
  /-- § 5.122(b)(2): "specified as final and appealable by the commission rule
  that delegates the decision". -/
  ruleSaysFinalAndAppealable : Bool := false
  /-- An appeal to the commission authorized by "other law". -/
  otherLawAllowsAppeal : Bool := false
  /-- The appeal taken, by anyone, if one was. -/
  appeal : Option Appeal := none
  /-- (c): "after exhausting any administrative remedies". A finding
  (`CaseLaw.exhaustionByAppeal`). -/
  exhausted : Bool := true
  deriving DecidableEq, Repr

/-- § 5.122(b): "A person affected by an action the executive director takes on a
matter delegated under this section may appeal the executive director's action to
the commission unless the action is a decision: (1) regarding a federal operating
permit ...; or (2) specified as final and appealable by the commission rule". -/
def mayAppeal122b (appellantAffected : Bool) (m : Delegated) : Bool :=
  m.under5122 && appellantAffected && !m.federalOperatingPermit && !m.ruleSaysFinalAndAppealable

/-- (c)(2): appealed "as authorized by Section 5.122(b) or other law". -/
def appealAuthorized (m : Delegated) (a : Appeal) : Bool :=
  mayAppeal122b a.appellantAffected m || m.otherLawAllowsAppeal

/-- (c)(2): "the earlier of" the denial and the overruling by operation of law.
`none` while neither has happened. -/
def appealEnded (a : Appeal) : Option Day :=
  match a.denied, a.overruledByLaw with
  | some x, some y => some (x.earlier y)
  | some x, none => some x
  | none, y => y

/-- § 5.351(c)(1)–(2): the day the 30 days are counted from. "(1) the effective
date of the ruling, order, or decision; or (2) if the executive director's
ruling, order, or decision is appealed to the commission as authorized ..., the
earlier of" the two dates. With an authorized appeal, (2) applies in place of
(1). An appeal the law does not authorize leaves (1). -/
def triggerC (m : Delegated) : Option Day :=
  match m.appeal with
  | some a => if appealAuthorized m a then appealEnded a else some m.effective
  | none => some m.effective

/-- H.B. 3177 (2017) § 3: (c) applies "only to a final decision made by the
executive director ... on or after the effective date of this Act", September 1,
2017.

A choice: the same day is used for a delegation under "other law", which § 3,
naming only § 5.122, does not mention (`CaseLaw.otherLawDelegationTransition`). -/
def subsectionCApplies (decided : Day) : Bool := date 2017 9 1 ≤ decided

#guard subsectionCApplies (date 2017 9 1) && !subsectionCApplies (date 2017 8 31)

/-- The last day to file on a delegated matter. From September 1, 2017,
§ 5.351(c), "Notwithstanding Subsection (b)"; `none` while an authorized appeal
has been neither denied nor overruled, when no day is yet fixed. For an earlier
decision, the former law, which had no (c): (b)'s 30 days from the effective
date.

A choice: under the former law the 30 days run from the effective date of the
executive director's ruling even when it was appealed to the commission. (b)
speaks of a ruling, order or decision "of the commission" and does not say which
date that is after such an appeal (`CaseLaw.formerLawAppealedDecision`). On this
reading an appeal decided after the 30th day leaves no time to challenge the
executive director's ruling; `lastDayFormerFromAppealEnd` is the other reading.
The commission's own denial, challenged as its act, is a `.commission` challenge
with its own 30 days. -/
def lastDayDelegated (holiday : Holidays) (m : Delegated) : Option Day :=
  if subsectionCApplies m.decided then (triggerC m).map (thirtiethDay holiday)
  else some (thirtiethDay holiday m.effective)

/-- The other reading of the former law: after an authorized appeal, the
commission's denial (or the overruling) is the decision "of the commission" and
the 30 days run from it. Not used by `lastDay`. -/
def lastDayFormerFromAppealEnd (holiday : Holidays) (m : Delegated) : Option Day :=
  (triggerC m).map (thirtiethDay holiday)

/-- Effective 3 March 2025, no appeal: 2 April. Appealed, denied 15 May and
overruled by rule 20 May: 30 days from the earlier is Saturday 14 June, so
Monday 16 June. -/
example :
    let m : Delegated := { decided := date 2025 3 3, effective := date 2025 3 3 }
    lastDayDelegated noHolidays m = some (date 2025 4 2) ∧
    lastDayDelegated noHolidays
        { m with appeal := some { denied := some (date 2025 5 15), overruledByLaw := some (date 2025 5 20) } }
      = some (date 2025 6 16) ∧
    lastDayDelegated noHolidays { m with appeal := some {} } = none ∧
    lastDayDelegated noHolidays
        { m with ruleSaysFinalAndAppealable := true, appeal := some {} } = some (date 2025 4 2) := by
  decide

/-! ## § 5.351: one petition -/

/-- What is challenged. -/
inductive Challenge where
  /-- A ruling, order, decision or other act of the commission, not on a
  delegated matter. -/
  | commission (a : CommissionAct)
  /-- A ruling, order or decision on a delegated matter. -/
  | delegated (m : Delegated)
  deriving DecidableEq, Repr

/-- The last day to file, by (b) or, "Notwithstanding Subsection (b)", by (c). -/
def lastDay (holiday : Holidays) : Challenge → Option Day
  | .commission a => some (lastDayB holiday a)
  | .delegated m => lastDayDelegated holiday m

/-- (c) asks that any administrative remedies be exhausted first; (b) says
nothing about it. -/
def exhaustionMet : Challenge → Bool
  | .commission _ => true
  | .delegated m => !subsectionCApplies m.decided || m.exhausted

/-- § 5.351 and § 5.356: may this petition, filed on `filed`, be brought? It
must be by one who may petition, after exhaustion where (c) asks it, and "not
later than" the last day. Where no last day is yet fixed (`lastDay` is `none`),
the petition is not late.

A choice: as under (b), the words of (c) fix only a last day, so a petition filed
while an authorized appeal is pending is not out of time for that reason
(`CaseLaw.petitionWhileAppealPending`). Whether the pending appeal is a remedy
still to be exhausted is the separate finding `exhausted`. The text also gives no
date for an appeal the commission grants, and `Appeal` does not record one. -/
def petitionOpen (holiday : Holidays) (who : Petitioner) (c : Challenge) (filed : Day) : Bool :=
  mayPetition who && exhaustionMet c && (lastDay holiday c).all (fun d => decide (filed ≤ d))

#guard petitionOpen noHolidays (.person true) (.commission (.order (date 2025 6 2))) (date 2025 7 2)
#guard !petitionOpen noHolidays (.person true) (.commission (.order (date 2025 6 2))) (date 2025 7 3)
#guard !petitionOpen noHolidays .executiveDirector (.commission (.order (date 2025 6 2))) (date 2025 6 3)
#guard !petitionOpen noHolidays (.person true)
  (.delegated { decided := date 2025 3 3, effective := date 2025 3 3, exhausted := false }) (date 2025 3 4)
/- With the appeal pending, no last day is fixed and the petition is not late;
unexhausted remedies still close it. -/
#guard petitionOpen noHolidays (.person true)
  (.delegated { decided := date 2025 3 3, effective := date 2025 3 3, appeal := some {} })
  (date 2025 3 10)
#guard !petitionOpen noHolidays (.person true)
  (.delegated { decided := date 2025 3 3, effective := date 2025 3 3, appeal := some {},
                exhausted := false }) (date 2025 3 10)
/- A decision of 31 August 2017 is under the former law, with an appeal denied in
November: 2 October on the reading used, Friday 1 December on the other. -/
example :
    let m : Delegated := { decided := date 2017 8 31, effective := date 2017 8 31,
                           appeal := some { denied := some (date 2017 11 1) } }
    lastDay noHolidays (.delegated m) = some (date 2017 10 2) ∧
    lastDayFormerFromAppealEnd noHolidays m = some (date 2017 12 1) := by decide

/-! ### The standard of review

§ 5.351(a) says what the court may be asked to do ("review, set aside, modify,
or suspend") and no standard for doing it. -/

/-- The standard a court has applied under § 5.351. -/
inductive Standard where
  | abuseOfDiscretion
  deriving DecidableEq, Repr

/-- The standard on a § 5.351 petition. Following *Brazos Electric*
(`CaseLaw.reviewStandard_ruling`): where the decision did not come out of a
contested case and no statute names a standard, abuse of discretion. `none`
otherwise: a contested case or another statute's standard is outside this
file. -/
def standardOfReview (contestedCase statuteNamesStandard : Bool) : Option Standard :=
  if !contestedCase && !statuteNamesStandard then some .abuseOfDiscretion else none

#guard standardOfReview false false == some .abuseOfDiscretion && standardOfReview true false == none

/-! ## § 5.352: inaction -/

/-- Who failed to act. -/
inductive Official where
  | commission
  | executiveDirector
  | another
  deriving DecidableEq, Repr

structure Inaction where
  official : Official
  /-- The failure "to act in a reasonable time on an application to appropriate
  water or to perform any other duty with reasonable promptness". -/
  unreasonablyDelayed : Bool
  deriving DecidableEq, Repr

/-- § 5.352: "A person affected by the failure of the commission or the
executive director to act in a reasonable time ... may file a petition to compel
the commission or the executive director to show cause why it should not be
directed by the court to take immediate action." The section sets no period. -/
def mayPetitionToCompel (personAffected : Bool) (i : Inaction) : Bool :=
  personAffected && i.official != .another && i.unreasonablyDelayed

#guard mayPetitionToCompel true ⟨.executiveDirector, true⟩ && !mayPetitionToCompel true ⟨.commission, false⟩
  && !mayPetitionToCompel true ⟨.another, true⟩ && !mayPetitionToCompel false ⟨.commission, true⟩

/-! ## § 5.353: diligent prosecution

"The plaintiff shall prosecute with reasonable diligence any suit brought under
Section 5.351 or 5.352." -/

structure Prosecution where
  filed : Day
  /-- The day the plaintiff secured "proper service of process", if at all. -/
  served : Option Day := none
  /-- The plaintiff did "prosecute his suit within one year". A finding. -/
  prosecutedWithinYear : Bool := true
  deriving DecidableEq, Repr

/-- The last day "within one year after it is filed". -/
def oneYearLastDay (holiday : Holidays) (filed : Day) : Day :=
  (plusYears filed 1).rollPast (closed holiday)

example : oneYearLastDay noHolidays (date 2025 3 3) = date 2026 3 3 ∧
    oneYearLastDay noHolidays (date 2025 2 7) = date 2026 2 9 := by decide

/-- Proper service was secured within the year. -/
def servedWithinYear (holiday : Holidays) (p : Prosecution) : Bool :=
  p.served.any (fun d => decide (d ≤ oneYearLastDay holiday p.filed))

/-- "If the plaintiff does not secure proper service of process or does not
prosecute his suit within one year after it is filed, the court shall presume
that the suit has been abandoned." Asked on the day `asOf`; nothing is presumed
until the year has run.

A choice: "within one year" governs both failures (`CaseLaw.serviceWithinYear`). -/
def presumedAbandoned (holiday : Holidays) (p : Prosecution) (asOf : Day) : Bool :=
  decide (oneYearLastDay holiday p.filed < asOf) &&
    (!servedWithinYear holiday p || !p.prosecutedWithinYear)

/-- Who moved to dismiss. -/
inductive Movant where
  | attorneyGeneral
  | otherParty
  deriving DecidableEq, Repr

structure DismissalMotion where
  movant : Movant
  /-- The plaintiff received "due notice". -/
  dueNotice : Bool
  /-- The plaintiff showed "good and sufficient cause for the delay". -/
  goodCause : Bool
  deriving DecidableEq, Repr

/-- "The court shall dismiss the suit on a motion for dismissal made by the
attorney general unless the plaintiff after receiving due notice can show good
and sufficient cause for the delay." Due notice comes first: without it the
plaintiff has had no chance to show cause. `false` means this sentence does not
require dismissal on the reading used, not that dismissal is barred.

A choice: "the delay" is the one that raises the presumption of the sentence
before, so dismissal is not mandatory until the year has run. The third sentence
does not say so, and the first asks "reasonable diligence" of any suit
(`CaseLaw.dismissalBeforeYear`). -/
def mustDismiss (holiday : Holidays) (p : Prosecution) (m : DismissalMotion) (asOf : Day) : Bool :=
  presumedAbandoned holiday p asOf && m.movant == .attorneyGeneral && m.dueNotice && !m.goodCause

#guard mustDismiss noHolidays { filed := date 2025 3 3 } ⟨.attorneyGeneral, true, false⟩ (date 2026 3 4)
#guard !mustDismiss noHolidays { filed := date 2025 3 3 } ⟨.attorneyGeneral, true, false⟩ (date 2026 3 3)
#guard !mustDismiss noHolidays { filed := date 2025 3 3 } ⟨.attorneyGeneral, true, true⟩ (date 2026 3 4)
#guard !mustDismiss noHolidays { filed := date 2025 3 3 } ⟨.otherParty, true, false⟩ (date 2026 3 4)
#guard !mustDismiss noHolidays { filed := date 2025 3 3, served := some (date 2026 3 3) }
  ⟨.attorneyGeneral, true, false⟩ (date 2026 6 1)
#guard mustDismiss noHolidays
  { filed := date 2025 3 3, served := some (date 2025 4 1), prosecutedWithinYear := false }
  ⟨.attorneyGeneral, true, false⟩ (date 2026 6 1)
-- Served in two days, moved against within the year: not mandatory on the reading used.
#guard !mustDismiss noHolidays { filed := date 2025 3 3, served := some (date 2025 3 5) }
  ⟨.attorneyGeneral, true, false⟩ (date 2025 12 1)

/-! ## §§ 5.354–5.355: venue and appeal -/

inductive TrialCourt where
  | district
  | otherCourt
  deriving DecidableEq, Repr

/-- § 5.354: "A suit instituted under Section 5.351 or 5.352 of this code must
be brought in a district court in Travis County." -/
def properCourt (court : TrialCourt) (county : String) : Bool :=
  court == .district && county == "Travis"

#guard properCourt .district "Travis" && !properCourt .district "Harris" && !properCourt .otherCourt "Travis"

/-- § 5.355: "A judgment or order of a district court in a suit brought for or
against the commission is appealable as are other civil cases in which the
district court has original jurisdiction." `ordinarily` is whether that judgment
or order would be appealable in such a case; `none` for a suit the section does
not speak to. -/
def appealable (forOrAgainstCommission ordinarily : Bool) : Option Bool :=
  if forOrAgainstCommission then some ordinarily else none

#guard appealable true true == some true && appealable true false == some false && appealable false true == none

/-! ## § 5.357: the name of the suit, and citation -/

/-- "Law suits filed by and against the commission or executive director shall be
in the name of the commission." `party` is whose suit it is, `inNameOf` the name
used; the sentence does not speak to another's suit. -/
def suitNameProper (party inNameOf : Official) : Bool :=
  party == .another || inNameOf == .commission

/-- "In suits against the commission or executive director, citation may be
served on the executive director." A permission: the sentence does not make this
the only way. `false` means it does not grant it. -/
def citationMayBeServedOnDirector (against : Official) : Bool := against != .another

#guard suitNameProper .executiveDirector .commission && !suitNameProper .executiveDirector .executiveDirector
#guard citationMayBeServedOnDirector .commission && !citationMayBeServedOnDirector .another

/-! ## § 11.086(a): the prohibition -/

/-- What the person does. -/
inductive Conduct where
  /-- "divert or impound". -/
  | divertsOrImpounds
  /-- "permit a diversion or impounding by him to continue". -/
  | permitsOwnToContinue
  /-- Lets a diversion or impounding someone else made go on, without himself
  diverting or impounding. -/
  | permitsAnothersToContinue
  | neither
  deriving DecidableEq, Repr

/-- (a) reaches one who diverts or impounds, or permits "a diversion or
impounding by him to continue".

A choice: "by him" leaves out merely letting another's work go on
(`CaseLaw.predecessorsWork`). -/
def conductReached : Conduct → Bool
  | .divertsOrImpounds | .permitsOwnToContinue => true
  | .permitsAnothersToContinue | .neither => false

structure Overflow where
  conduct : Conduct
  /-- What is diverted or impounded is "the natural flow of surface waters in
  this state". A finding: the term is not defined. -/
  naturalSurfaceFlow : Bool
  /-- Property is damaged. -/
  damage : Bool
  /-- It is "the property of another". -/
  ofAnother : Bool
  /-- The damage is "by the overflow of the water diverted or impounded". -/
  byOverflow : Bool
  deriving DecidableEq, Repr

/-- § 11.086(a): "No person may divert or impound the natural flow of surface
waters in this state, or permit a diversion or impounding by him to continue, in
a manner that damages the property of another by the overflow of the water
diverted or impounded." No intent or negligence is asked for. This is (a) before
the exemption of (c). -/
def withinA (o : Overflow) : Bool :=
  conductReached o.conduct && o.naturalSurfaceFlow && o.damage && o.ofAnother && o.byOverflow

/-- A dam that floods the neighbor. -/
def damFloodsNeighbor : Overflow :=
  { conduct := .divertsOrImpounds, naturalSurfaceFlow := true, damage := true, ofAnother := true,
    byOverflow := true }

#guard withinA damFloodsNeighbor
#guard withinA { damFloodsNeighbor with conduct := .permitsOwnToContinue }
#guard !withinA { damFloodsNeighbor with conduct := .permitsAnothersToContinue }
#guard !withinA { damFloodsNeighbor with ofAnother := false }
#guard !withinA { damFloodsNeighbor with byOverflow := false }

/-! ## § 11.086(c): flood works and canals -/

/-- Where the floods, overflows and freshets that a work controls are. -/
inductive FloodsIn where
  | river | creek | stream
  | elsewhere
  deriving DecidableEq, Repr

inductive Stage where
  | construction | maintenance
  deriving DecidableEq, Repr

/-- The proviso's "canal, lateral canal, or ditch". -/
inductive Channel where
  | canal | lateralCanal | ditch
  deriving DecidableEq, Repr

/-- What water is conveyed for. -/
inductive Purpose where
  | irrigation
  /-- "other purposes authorized by this code" -/
  | otherAuthorized
  | notAuthorized
  deriving DecidableEq, Repr

/-- "a river, creek, bayou, gully, slough, ditch, or other well-defined natural
drainage" -/
inductive Drainage where
  | river | creek | bayou | gully | slough | ditch | otherWellDefinedNatural
  deriving DecidableEq, Repr

/-- The work by which the water is diverted or impounded. -/
inductive Work where
  /-- A "levee" or "other improvement" to control floods. -/
  | floodControl (floodsIn : FloodsIn) (stage : Stage)
  /-- A channel for conveying water; `obstructs` is the drainage it obstructs. -/
  | channel (kind : Channel) (stage : Stage) (purpose : Purpose) (obstructs : Option Drainage)
  | otherWork
  deriving DecidableEq, Repr

/-- § 11.086(c): (a) "does not in any way affect the construction and
maintenance of levees and other improvements to control floods, overflows, and
freshets in rivers, creeks, and streams or the construction of canals for
conveying water for irrigation or other purposes authorized by this code.
However, this subsection does not authorize any person to construct a canal,
lateral canal, or ditch that obstructs a river, creek, bayou, gully, slough,
ditch, or other well-defined natural drainage."

Flood works are covered while built and maintained; canals, by the words, only
as to "construction" (`CaseLaw.canalMaintenance`). A choice: a ditch is not one
of the "canals" of the first sentence (`CaseLaw.ditchAsCanal`). The proviso
names channels only, not levees. -/
def exemptUnderC : Work → Bool
  | .floodControl floodsIn _ => floodsIn != .elsewhere
  | .channel kind stage purpose obstructs =>
    kind != .ditch && stage == .construction && purpose != .notAuthorized && obstructs.isNone
  | .otherWork => false

#guard exemptUnderC (.floodControl .river .construction) && exemptUnderC (.floodControl .creek .maintenance)
#guard !exemptUnderC (.floodControl .elsewhere .construction)
#guard exemptUnderC (.channel .lateralCanal .construction .irrigation none)
#guard !exemptUnderC (.channel .canal .construction .irrigation (some .slough))
#guard !exemptUnderC (.channel .canal .maintenance .irrigation none)
#guard !exemptUnderC (.channel .ditch .construction .irrigation none)

/-! ## § 11.086(d): filling the mouth of a gully or slough -/

/-- What cut the bank. -/
inductive Cutter where
  | gully | slough
  | otherChannel
  deriving DecidableEq, Repr

/-- Whose bank was cut. (d) names "a river or creek", not a stream. -/
inductive Bank where
  | river | creek
  | otherWater
  deriving DecidableEq, Repr

structure Fill where
  cutter : Cutter
  bank : Bank
  /-- The channel has "cut away or intersected the banks" so as to allow
  floodwaters "to overflow the land nearby". -/
  letsFloodwatersOverflow : Bool
  /-- The one filling is "the owner of the flooded land". -/
  byOwnerOfFloodedLand : Bool
  /-- What is filled is "the mouth of the gullies or sloughs". -/
  atMouth : Bool
  /-- Height of the fill, and of "the adjoining banks of the river or creek",
  from the same level, in inches. -/
  fillHeight : Nat
  bankHeight : Nat
  deriving DecidableEq, Repr

/-- § 11.086(d): "the owner of the flooded land may fill the mouth of the
gullies or sloughs up to the height of the adjoining banks of the river or creek
without liability to other property owners."

A choice: a fill higher than the banks is outside (d) altogether, not only as to
the excess (`CaseLaw.fillAboveBanks`). -/
def shieldedByD (f : Fill) : Bool :=
  (f.cutter == .gully || f.cutter == .slough) && (f.bank == .river || f.bank == .creek) &&
    f.letsFloodwatersOverflow && f.byOwnerOfFloodedLand && f.atMouth && f.fillHeight ≤ f.bankHeight

/-- A slough through a river bank, filled by the flooded owner level with the bank. -/
def sloughFill : Fill :=
  { cutter := .slough, bank := .river, letsFloodwatersOverflow := true, byOwnerOfFloodedLand := true,
    atMouth := true, fillHeight := 72, bankHeight := 72 }

#guard shieldedByD sloughFill && !shieldedByD { sloughFill with fillHeight := 73 }
#guard !shieldedByD { sloughFill with byOwnerOfFloodedLand := false }
#guard !shieldedByD { sloughFill with bank := .otherWater }

/-! ## § 11.086(a)–(d) together, and the remedy of (b) -/

structure Case where
  overflow : Overflow
  work : Work := .otherWork
  /-- The work is the filling of a gully's or slough's mouth, (d). -/
  fill : Option Fill := none
  deriving DecidableEq, Repr

/-- An "unlawful diversion or impounding": within (a), not saved by (c), and not
the fill that (d) allows.

A choice: "unlawful" in (b) means unlawful under this section, not under some
other law (`CaseLaw.unlawfulMeaning`). -/
def unlawful (c : Case) : Bool :=
  withinA c.overflow && !exemptUnderC c.work && !c.fill.any shieldedByD

inductive Remedy where
  | atLaw | inEquity | damages
  deriving DecidableEq, Repr

/-- § 11.086(b): "A person whose property is injured by an overflow of water
caused by an unlawful diversion or impounding has remedies at law and in equity
and may recover damages occasioned by the overflow." `claimantInjured`: it is the
claimant's property the overflow injured. -/
def remediesB (claimantInjured : Bool) (c : Case) : List Remedy :=
  if claimantInjured && unlawful c then [.atLaw, .inEquity, .damages] else []

/-- (b): the damages are those "occasioned by the overflow", not other loss. -/
def damagesB (claimantInjured : Bool) (c : Case) (fromOverflow _otherLoss : Cents) : Cents :=
  if claimantInjured && unlawful c then fromOverflow else 0

#guard remediesB true { overflow := damFloodsNeighbor } == [.atLaw, .inEquity, .damages]
#guard remediesB false { overflow := damFloodsNeighbor } == []
#guard remediesB true { overflow := damFloodsNeighbor, work := .floodControl .river .construction } == []
#guard remediesB true { overflow := damFloodsNeighbor, fill := some sloughFill } == []
#guard damagesB true { overflow := damFloodsNeighbor } 5_000_00 900_00 = 5_000_00

/-! ## § 11.0841: civil remedy -/

/-- Who sues. -/
inductive Claimant where
  | politicalSubdivision | privateCorporation | individual
  | otherClaimant
  deriving DecidableEq, Repr

/-- "any political subdivision of the state, private corporation, or individual" -/
def Claimant.named : Claimant → Bool
  | .politicalSubdivision | .privateCorporation | .individual => true
  | .otherClaimant => false

/-- § 11.0841(a): "Nothing in this chapter affects the right of any private
corporation, individual, or political subdivision that has a justiciable interest
in pursuing any available common-law remedy". `available`: the common law gives
the remedy. -/
def savedByA (who : Claimant) (justiciableInterest available : Bool) : Bool :=
  who.named && justiciableInterest && available

/-- The common-law remedy once § 11.086(d) is also read.

A choice: (d)'s "without liability to other property owners", the more specific
words, holds against the saving of § 11.0841(a)
(`CaseLaw.fillShieldAndCommonLaw`). -/
def commonLawRemedy (who : Claimant) (justiciableInterest available : Bool) (c : Case) : Bool :=
  savedByA who justiciableInterest available && !c.fill.any shieldedByD

#guard commonLawRemedy .individual true true
  { overflow := damFloodsNeighbor, work := .floodControl .river .construction }
#guard !commonLawRemedy .individual true true { overflow := damFloodsNeighbor, fill := some sloughFill }
#guard !commonLawRemedy .individual false true { overflow := damFloodsNeighbor }

structure CostsRequest where
  who : Claimant
  court : TrialCourt
  waterRightHolder : Bool
  prevails : Bool
  /-- The suit is "for injunctive relief". -/
  forInjunction : Bool
  /-- It is to redress "an unauthorized diversion, impoundment, or use of surface
  water in violation of this chapter or a rule adopted pursuant to this
  chapter". -/
  redressesViolation : Bool
  deriving DecidableEq, Repr

/-- § 11.0841(b): "A district court may award the costs of litigation, including
reasonable attorney fees and expert costs", to one of the three "that is a water
right holder and that prevails in a suit for injunctive relief". Permission, not
duty. -/
def mayAwardCosts (r : CostsRequest) : Bool :=
  r.court == .district && r.who.named && r.waterRightHolder && r.prevails && r.forInjunction &&
    r.redressesViolation

#guard mayAwardCosts ⟨.individual, .district, true, true, true, true⟩
#guard !mayAwardCosts ⟨.individual, .district, false, true, true, true⟩
#guard !mayAwardCosts ⟨.individual, .district, true, true, false, true⟩

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.WA, "5.122"), (.WA, "5.351"), (.WA, "5.352"), (.WA, "5.353"), (.WA, "5.354"), (.WA, "5.355"),
   (.WA, "5.356"), (.WA, "5.357"), (.WA, "11.086"), (.WA, "11.0841"), (.WA, "1.002"),
   (.GV, "311.014")]

#guard citesExist cites

/-- **The executive director never petitions**, however timely. § 5.356. -/
theorem director_never (holiday : Holidays) (c : Challenge) (filed : Day) :
    petitionOpen holiday .executiveDirector c filed = false := by
  simp [petitionOpen, mayPetition]

/-- **The period is never shorter than 30 days.** -/
theorem at_least_thirty (holiday : Holidays) (t : Day) : t.plus 30 ≤ thirtiethDay holiday t :=
  Day.le_rollPast _ _ _

/-- **The 30th day itself is in time**, for any commission act. -/
theorem thirtieth_day_in_time (holiday : Holidays) (a : CommissionAct) :
    petitionOpen holiday (.person true) (.commission a) (a.countedFrom.plus 30) = true := by
  have h := at_least_thirty holiday a.countedFrom
  simp [petitionOpen, mayPetition, exhaustionMet, lastDay, lastDayB, h]

/-- **An undecided appeal starts no period under (c)**: neither denied nor
overruled, there is nothing to count from. The text gives no date for an appeal
the commission grants either. -/
theorem undecided_appeal_no_date (holiday : Holidays) (m : Delegated) (a : Appeal)
    (hv : subsectionCApplies m.decided = true) (ha : m.appeal = some a)
    (hauth : appealAuthorized m a = true) (hd : a.denied = none) (ho : a.overruledByLaw = none) :
    lastDayDelegated holiday m = none := by
  simp [lastDayDelegated, triggerC, appealEnded, hv, ha, hauth, hd, ho]

/-- **A pending appeal makes no petition late**: only who petitions and
exhaustion are left to ask. -/
theorem pending_appeal_not_late (holiday : Holidays) (who : Petitioner) (m : Delegated)
    (a : Appeal) (filed : Day) (hv : subsectionCApplies m.decided = true) (ha : m.appeal = some a)
    (hauth : appealAuthorized m a = true) (hd : a.denied = none) (ho : a.overruledByLaw = none) :
    petitionOpen holiday who (.delegated m) filed = (mayPetition who && m.exhausted) := by
  have h := undecided_appeal_no_date holiday m a hv ha hauth hd ho
  simp [petitionOpen, lastDay, exhaustionMet, h, hv]

/-- **A later denial does not restart the period** once the appeal has been
overruled by operation of law. -/
theorem later_denial_no_restart (x y : Day) (h : x ≤ y) :
    appealEnded { overruledByLaw := some x, denied := some y } = some x := by
  have : y.earlier x = x := by
    unfold LawCore.Day.earlier
    split
    · rename_i h'
      exact congrArg LawCore.Day.mk (Nat.le_antisymm h' h)
    · rfl
  simp [appealEnded, this]

/-- **Nothing is presumed abandoned within the year.** -/
theorem no_presumption_in_year (holiday : Holidays) (p : Prosecution) (asOf : Day)
    (h : asOf ≤ oneYearLastDay holiday p.filed) : presumedAbandoned holiday p asOf = false := by
  have : ¬ oneYearLastDay holiday p.filed < asOf := Nat.not_lt.mpr h
  simp [presumedAbandoned, this]

/-- **Only the attorney general's motion makes dismissal mandatory.** -/
theorem dismissal_needs_ag (holiday : Holidays) (p : Prosecution) (m : DismissalMotion) (asOf : Day)
    (h : m.movant = .otherParty) : mustDismiss holiday p m asOf = false := by
  simp [mustDismiss, h]

/-- **A flood levee is outside (a) whatever damage it does.** -/
theorem levee_exempt (o : Overflow) (s : Stage) :
    unlawful { overflow := o, work := .floodControl .river s } = false := by
  simp [unlawful, exemptUnderC]

/-- **A channel that obstructs a natural drainage gets nothing from (c)**: (a)
alone decides. -/
theorem obstructing_channel (o : Overflow) (k : Channel) (s : Stage) (p : Purpose) (d : Drainage) :
    unlawful { overflow := o, work := .channel k s p (some d) } = withinA o := by
  simp [unlawful, exemptUnderC]

/-- **No statutory violation, no remedy under (b)**, but § 11.0841(a) still saves
an available common-law one where (d) is not in play. -/
theorem exempt_work_common_law (o : Overflow) :
    let c : Case := { overflow := o, work := .floodControl .river .construction }
    remediesB true c = [] ∧ commonLawRemedy .individual true true c = true := by
  simp [remediesB, unlawful, exemptUnderC, commonLawRemedy, savedByA, Claimant.named]

/-- **(d) and § 11.0841(a) answer one case two ways**: the fill (d) frees from
liability meets every condition of the saving of common-law remedies. -/
theorem fill_two_answers :
    shieldedByD sloughFill = true ∧ savedByA .individual true true = true := by decide

/-! ## Questions only case law can settle -/

namespace CaseLaw

def reviewStandard : OpenQuestion where
  sections := [(.WA, "5.351")]
  question := "§ 5.351 names no standard of review. What standard applies to a commission \
    decision that did not come out of a contested case and that no statute gives a standard?"
  assumed := "Abuse of discretion."

def reviewStandard_ruling : Ruling reviewStandard where
  citation := "Brazos Elec. Power Coop., Inc. v. Tex. Comm'n on Envtl. Quality, 576 S.W.3d 374 \
    (Tex. 2019) (No. 17-1003, May 3, 2019)"
  opinion := 4394116
  court := .highest
  words := "authorizing statute does not specify the standard of review. See TEX. WATER CODE \
    § 5.351. Under these circumstances, we review the Commission’s decision for an abuse of \
    discretion."
  holding := "§ 5.351 does not specify a standard. On review of a commission decision that was \
    not a contested case (a Tax Code § 11.31 use determination), the court reviews for abuse of \
    discretion, and questions of statutory construction de novo."
  changed := false
  currency := "§ 5.351(b) and (c) were last amended in 2021 (S.B. 211), which changed the words \
    on filing time and added no standard of review; § 5.351(a) is unchanged."

def petitionBeforeEffectiveDate : OpenQuestion where
  sections := [(.WA, "5.351")]
  question := "Is a petition filed before the effective date of a ruling, order or decision \
    filed 'within 30 days after the effective date'?"
  assumed := "Yes for timeliness: the words fix only the last day."

def exhaustionByAppeal : OpenQuestion where
  sections := [(.WA, "5.351"), (.WA, "5.122")]
  question := "Is an appeal to the commission that § 5.122(b) allows ('may appeal') an \
    administrative remedy that must be exhausted before a petition under § 5.351(c)?"
  assumed := "Exhaustion is a finding; the file does not infer its absence from an appeal not \
    taken."

def petitionWhileAppealPending : OpenQuestion where
  sections := [(.WA, "5.351")]
  question := "May a petition under § 5.351(c) be filed while an authorized appeal to the \
    commission is pending, before any denial or overruling fixes the 30th day?"
  assumed := "It is not late: the words fix only a last day. Exhaustion is a separate finding."

def formerLawAppealedDecision : OpenQuestion where
  sections := [(.WA, "5.351"), (.WA, "5.122")]
  question := "For a decision the executive director made before September 1, 2017 and that was \
    appealed to the commission, do the 30 days of § 5.351(b) run from the effective date of the \
    executive director's ruling or from the commission's disposition of the appeal?"
  assumed := "From the effective date of the ruling (`lastDayDelegated`)."

def dismissalBeforeYear : OpenQuestion where
  sections := [(.WA, "5.353")]
  question := "Must the court dismiss on the attorney general's motion for a delay within the \
    first year, before the presumption of abandonment can arise?"
  assumed := "No: the mandatory sentence is read with the presumption (`mustDismiss`)."

def otherLawDelegationTransition : OpenQuestion where
  sections := [(.WA, "5.351")]
  question := "H.B. 3177 (2017) § 3 applies the Act's changes to final decisions under § 5.122 \
    made on or after September 1, 2017. From when does § 5.351(c) reach a decision on a matter \
    delegated under 'other law'?"
  assumed := "From the same day, by the date of the decision."

def serviceWithinYear : OpenQuestion where
  sections := [(.WA, "5.353")]
  question := "Does 'within one year after it is filed' limit securing proper service as well \
    as prosecuting the suit?"
  assumed := "Both: service after the year does not prevent the presumption."

def predecessorsWork : OpenQuestion where
  sections := [(.WA, "11.086")]
  question := "Does one who did not make a diversion or impounding, such as a later owner of \
    the land, violate § 11.086(a) by letting it continue?"
  assumed := "Not by letting it continue: 'by him' means his own. If he himself diverts or \
    impounds with it, that is the other branch."

def unlawfulMeaning : OpenQuestion where
  sections := [(.WA, "11.086")]
  question := "Is the 'unlawful diversion or impounding' of § 11.086(b) only one that \
    § 11.086 forbids, or one unlawful on any ground?"
  assumed := "One that § 11.086 forbids: within (a) and saved by neither (c) nor (d)."

def canalMaintenance : OpenQuestion where
  sections := [(.WA, "11.086")]
  question := "§ 11.086(c) names the 'construction and maintenance' of levees but only the \
    'construction' of canals. Is maintaining a canal also outside (a)?"
  assumed := "No: (c) reaches only a canal's construction."

def ditchAsCanal : OpenQuestion where
  sections := [(.WA, "11.086")]
  question := "Is a ditch one of the 'canals' that § 11.086(c) takes out of (a), given that \
    the proviso names 'canal, lateral canal, or ditch'?"
  assumed := "No: the first sentence names only canals."

def fillAboveBanks : OpenQuestion where
  sections := [(.WA, "11.086")]
  question := "If the owner fills a gully's mouth higher than the adjoining banks, does \
    § 11.086(d) still protect the fill up to bank height?"
  assumed := "No: a fill higher than the banks is not within (d)."

def fillShieldAndCommonLaw : OpenQuestion where
  sections := [(.WA, "11.086"), (.WA, "11.0841")]
  question := "Does § 11.086(d)'s 'without liability to other property owners' bar a \
    common-law action, given that § 11.0841(a) says nothing in the chapter affects one?"
  assumed := "Yes: (d) is the more specific provision."

theorem petitionBeforeEffectiveDate_settled : Settled petitionBeforeEffectiveDate := sorry
theorem exhaustionByAppeal_settled : Settled exhaustionByAppeal := sorry
theorem petitionWhileAppealPending_settled : Settled petitionWhileAppealPending := sorry
theorem formerLawAppealedDecision_settled : Settled formerLawAppealedDecision := sorry
theorem dismissalBeforeYear_settled : Settled dismissalBeforeYear := sorry
theorem otherLawDelegationTransition_settled : Settled otherLawDelegationTransition := sorry
theorem serviceWithinYear_settled : Settled serviceWithinYear := sorry
theorem predecessorsWork_settled : Settled predecessorsWork := sorry
theorem unlawfulMeaning_settled : Settled unlawfulMeaning := sorry
theorem canalMaintenance_settled : Settled canalMaintenance := sorry
theorem ditchAsCanal_settled : Settled ditchAsCanal := sorry
theorem fillAboveBanks_settled : Settled fillAboveBanks := sorry
theorem fillShieldAndCommonLaw_settled : Settled fillShieldAndCommonLaw := sorry

end CaseLaw

end TxLaw.Rules.WA.OverflowAndCommissionReview
