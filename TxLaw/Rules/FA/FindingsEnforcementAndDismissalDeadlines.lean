import TxLaw.Rules.Core

/-!
# Family Code §§ 6.711, 153.193, 157.005, 157.166, 161.205 and 263.403: findings in a divorce, limits on possession, enforcement of child support, an order denying termination, and monitored return

From the official text as downloaded (current through 2025), with the transition
sections of the acts that changed the rules. A reading aid, not legal advice.

**Modelled.**
* § 6.711(a)–(c): when findings are owed after a property division, what they
  must cover, and that they are in addition to other findings. Dated: a judgment
  rendered from 1 September 2001, when the section was added, to 31 August 2017
  is under the former two-part (a) (S.B. 1237, §§ 2, 14). For an earlier
  judgment the block gives no answer (`none`).
* § 153.193: the terms of an order that denies or restricts a parent's possession
  or access may not exceed what the child's best interest requires.
* § 157.005(a), (b): how long the court keeps jurisdiction to punish by
  contempt and to render a money judgment. Dated by the day the proceeding is
  filed: the six months of the former (a) before 1 September 2007 (S.B. 228,
  § 66(b)); for a money judgment, the fourth anniversary of the 1995 text
  (H.B. 655) before 1 September 1999, then no anniversary limit before 18 June
  2005 (H.B. 260, § 33), then the tenth anniversary, on "a motion for
  enforcement" before 1 September 2023 (S.B. 869, § 15).
* § 157.166(a)–(c): what an enforcement order must contain.
* § 161.205: what a court does when it does not order termination.
* § 263.403(a), (a-1), (b), (c), (d): the monitored-return order, the further
  six months, and the dismissal dates. Dated by the day the suit is filed:
  the transition order, (a-1) and the second trigger in (c) begin with suits
  filed on or after 1 September 2017 (H.B. 7, § 73(c)); (a-1) was narrowed to
  transition returns for suits filed on or after 1 September 2021 (H.B. 567,
  § 15).

**Not modelled.**
* What is "disputed evidence", what terms are "required to protect the best
  interest", what is "ordinary and concise language", and when a child "must be
  moved": these stay findings.
* The times for requesting and filing findings, which § 6.711(b) leaves to the
  Rules of Civil Procedure.
* The time to enforce possession and access (§ 157.004), the amount of a
  judgment (§ 157.263), and enforcement that does not depend on § 157.005
  (withholding, liens).
* The 2021 addition of "medical support, and dental support" to § 157.005(b):
  the block does not split arrearages by kind (see § 154.183(a)(2)).
* The law on § 157.005 before the Family Code text of 20 April 1995: a filing
  before that day is not modelled, whatever the definitions return. The texts of
  § 157.166 before 1 September 1999, of § 161.205 before 1 September 2001
  ("dismiss" for "deny"), and of § 263.403 for suits filed before 15 June 2007.
* The transition sections of the 1999 amendment of § 157.005(b) (ch. 556) and of
  the 2001 act that added § 6.711 (ch. 297) were not read.
* What an order under § 161.205(2) must also satisfy under other law
  (§§ 153.131, 263.404).
* That a § 263.403 order must be made while the court still has jurisdiction
  (§ 263.401, `TxLaw.Rules.FA.DfpsDismissalDeadline`, which also computes the
  "original dismissal date"), and the bar on extending deadlines by agreement
  (§ 263.402).
-/

namespace TxLaw.Rules.FA.FindingsEnforcementAndDismissalDeadlines

open TxLaw.Rules

/-! ## § 6.711: findings of fact and conclusions of law -/

/-- S.B. 1237 took effect; it applies "only to an order that is rendered on or
after" that day. -/
def sb1237 : Day := date 2017 9 1

/-- § 6.711 was "Added by Acts 2001, 77th Leg., ch. 297, Sec. 1, eff. Sept. 1,
2001."

A choice: the text is picked by the day the judgment was rendered, as for S.B.
1237; the 2001 act's transition section was not read. See
`CaseLaw.findingsSectionByJudgmentDay`. -/
def acts2001 : Day := date 2001 9 1

/-- "all assets, liabilities, claims, and offsets" -/
inductive ItemKind where
  | asset | liability | claim | offset
  deriving DecidableEq, Repr

/-- One asset, liability, claim or offset, and what the findings say of it. -/
structure Item where
  kind : ItemKind
  /-- "on which disputed evidence has been presented" -/
  disputedEvidence : Bool
  /-- Part of "the community estate's" property and debts: asked only by the
  former (a)(2). -/
  communityEstate : Bool := true
  characterizationStated : Bool := false
  valueStated : Bool := false
  deriving DecidableEq, Repr

/-- What § 6.711(a) and (b) ask before findings are owed. -/
structure FindingsRequest where
  /-- "a suit for dissolution of a marriage" -/
  dissolutionSuit : Bool := true
  /-- The day "the court has rendered a judgment dividing the estate of the
  parties"; `none` if it has not. -/
  dividingJudgment : Option Day
  /-- "on request by a party" -/
  requestedByParty : Bool := true
  /-- (b): "A request ... under this section must conform to the Texas Rules of
  Civil Procedure." -/
  conformsToRules : Bool := true
  deriving DecidableEq, Repr

/-- § 6.711(a), (b): "on request by a party, the court shall state in writing its
findings of fact and conclusions of law". `none`: the judgment was rendered
before the section was added, which the block does not model. -/
def s6711_a_owed (r : FindingsRequest) : Option Bool :=
  if r.dividingJudgment.any (fun d => decide (d < acts2001)) then none
  else some
    (r.dissolutionSuit && r.dividingJudgment.isSome && r.requestedByParty && r.conformsToRules)

/-- § 6.711(a), current text: "including the characterization and value of all
assets, liabilities, claims, and offsets on which disputed evidence has been
presented."

A choice: an item with disputed evidence on either point gets both its
characterization and its value. See `CaseLaw.disputeOnOnePointGetsBoth`. -/
def s6711_a_covers (i : Item) : Bool :=
  !i.disputedEvidence || (i.characterizationStated && i.valueStated)

/-- The former (a)(1) and (2): "the characterization of each party's assets,
liabilities, claims, and offsets on which disputed evidence has been presented"
and "the value or amount of the community estate's assets, liabilities, claims,
and offsets on which disputed evidence has been presented". -/
def s6711_a_formerCovers (i : Item) : Bool :=
  !i.disputedEvidence || (i.characterizationStated && (!i.communityEstate || i.valueStated))

/-- Do the findings as made satisfy § 6.711(a)? True when none are owed. The
text applied is the one for the day the judgment was rendered; `none` before 1
September 2001. -/
def s6711_a_satisfied (r : FindingsRequest) (inWriting : Bool) (items : List Item) :
    Option Bool :=
  (s6711_a_owed r).map (fun owed =>
    !owed ||
      (inWriting && items.all (fun i =>
        if r.dividingJudgment.any (fun d => decide (d < sb1237)) then s6711_a_formerCovers i
        else s6711_a_covers i)))

/-- § 6.711(c): the findings under this section "are in addition to any other
findings or conclusions required or authorized by law". Are any findings owed?
S.B. 1237 added (c); before it too, this section displaced no other duty here.
A duty under other law answers the question whatever the day; without one,
`none` before 1 September 2001. -/
def s6711_c (r : FindingsRequest) (owedUnderOtherLaw : Bool) : Option Bool :=
  if owedUnderOtherLaw then some true else s6711_a_owed r

/-! ## § 153.193: minimal restriction on a parent's possession or access -/

/-- What a term of an order does: "denies possession of a child to a parent or
imposes restrictions or limitations on a parent's right to possession of or
access to a child". -/
inductive TermEffect where
  | deniesPossession
  | restrictsPossession
  | restrictsAccess
  /-- Anything else, such as a term about support. -/
  | other
  deriving DecidableEq, Repr

structure PossessionTerm where
  effect : TermEffect
  /-- A finding: the term goes beyond what is "required to protect the best
  interest of the child". -/
  exceedsWhatIsRequired : Bool
  deriving DecidableEq, Repr

/-- § 153.193: "The terms of an order that denies possession of a child to a
parent or imposes restrictions or limitations on a parent's right to possession
of or access to a child may not exceed those that are required to protect the
best interest of the child."

A choice: the limit measures the terms that deny or restrict, not every term of
an order that has one. See `CaseLaw.onlyRestrictingTermsAreMeasured`. It is
applied to any "order", a protective order included
(`CaseLaw.limitReachesProtectiveOrders`). `againstParent` says the person denied
or restricted is a parent: the section speaks of no one else. -/
def s153_193 (againstParent : Bool) (terms : List PossessionTerm) : Bool :=
  !againstParent || terms.all (fun t => t.effect == .other || !t.exceedsWhatIsRequired)

/-! ## § 157.005: time limits on enforcing child support -/

/-- Acts 1999, ch. 556 took effect: the fourth anniversary limit of the 1995
text gave way to jurisdiction "until the date all current child support and
medical support and child support arrearages ... have been paid".

A choice: the text is picked by the day of filing, even where four years had
already run before this day; the 1999 act's transition section was not read. See
`CaseLaw.paidUpLimitByFilingDay`. -/
def acts1999 : Day := date 1999 9 1

/-- H.B. 260 took effect: the 10th anniversary limit on a money judgment
replaced the "until ... have been paid" text. -/
def hb260 : Day := date 2005 6 18

/-- S.B. 228 took effect: "sixth month after" became "second anniversary of". -/
def sb228 : Day := date 2007 9 1

/-- S.B. 869 took effect: "a motion for enforcement requesting a money
judgment" became "a motion requesting a money judgment". -/
def sb869 : Day := date 2023 9 1

/-- One of the two events a period runs from: on a day, still to come, or one
that will not happen (a child who died does not become an adult). -/
inductive Event where
  | on (d : Day)
  | notYet
  | never
  deriving DecidableEq, Repr

/-- The two dates (a) and (b) both count from. -/
structure SupportEvents where
  /-- "(1) the child becomes an adult". "Child" in a support case "includes a
  person over 18 years of age for whom a person may be obligated to pay child
  support" (§ 101.003(b)), so the day is a fact of the case. -/
  childBecomesAdult : Event
  /-- "(2) on which the child support obligation terminates under the order or
  by operation of law" (§ 154.006 lists events that end an order). -/
  obligationTerminates : Event
  deriving DecidableEq, Repr

/-- The last day to file: the anniversary or month date, carried past a
Saturday, Sunday or legal holiday (Gov't Code § 311.014(b)).

A choice: the roll-over applies to these filing periods. See
`CaseLaw.lastFilingDayRollsForward`. -/
def lastFilingDay (holiday : Holidays) (d : Day) : Day :=
  d.rollPast (fun x => isWeekend x || holiday x)

/-- Is a filing on `filed` "not later than" the period counted from one event?
`count` is the anniversary or month date after the event. -/
def withinPeriod (holiday : Holidays) (count : Day → Day) (filed : Day) : Event → Bool
  | .on d => filed ≤ lastFilingDay holiday (count d)
  | .notYet => true
  | .never => false

/-- (a) and (b) both count from "the date: (1) the child becomes an adult; or
(2) on which the child support obligation terminates".

A choice: a filing inside either period is in time, so where the two dates
differ the later one runs. See `CaseLaw.laterOfAdulthoodAndTermination`. -/
def withinEither (holiday : Holidays) (count : Day → Day) (filed : Day) (e : SupportEvents) :
    Bool :=
  withinPeriod holiday count filed e.childBecomesAdult ||
    withinPeriod holiday count filed e.obligationTerminates

/-- § 157.005(a): "The court retains jurisdiction to render a contempt order for
failure to comply with the child support order if the motion for enforcement is
filed not later than the second anniversary of the date". In a proceeding
commenced before 1 September 2007, "not later than the sixth month after the
date". -/
def s157_005_a (holiday : Holidays) (filed : Day) (e : SupportEvents) : Bool :=
  if filed < sb228 then withinEither holiday (fun d => plusMonths d 6) filed e
  else withinEither holiday (fun d => plusYears d 2) filed e

/-- What § 157.005(b) asks of the motion. -/
structure ArrearsMotion where
  filed : Day
  /-- "a motion requesting a money judgment". Not asked from 1 September 1999 to
  17 June 2005. -/
  requestsMoneyJudgment : Bool := true
  /-- It is a motion for enforcement: asked before 1 September 1999, and from 18
  June 2005 to 31 August 2023. -/
  isMotionForEnforcement : Bool := true
  /-- Asked only from 1 September 1999 to 17 June 2005: "all current child
  support and medical support and child support arrearages, including interest
  and any applicable fees and costs, have been paid". -/
  everythingPaid : Bool := false
  deriving DecidableEq, Repr

/-- § 157.005(b): jurisdiction "to confirm the total amount of child support,
medical support, and dental support arrearages and render cumulative money
judgments ... if a motion requesting a money judgment is filed not later than
the 10th anniversary after the date" of either event.

The 1995 text (H.B. 655), applied to filings before 1 September 1999: "if a
motion for enforcement requesting a money judgment is filed not later than the
fourth anniversary after the date" of either event. From then to 17 June 2005:
"until the date all current child support and medical support and child support
arrearages ... have been paid". -/
def s157_005_b (holiday : Holidays) (m : ArrearsMotion) (e : SupportEvents) : Bool :=
  if m.filed < acts1999 then
    m.requestsMoneyJudgment && m.isMotionForEnforcement &&
      withinEither holiday (fun d => plusYears d 4) m.filed e
  else if m.filed < hb260 then !m.everythingPaid
  else
    m.requestsMoneyJudgment && (sb869 ≤ m.filed || m.isMotionForEnforcement) &&
      withinEither holiday (fun d => plusYears d 10) m.filed e

/-! ## § 157.166: contents of an enforcement order -/

/-- How an enforcement order shows "the provisions of the order for which
enforcement was requested". -/
inductive Provisions where
  /-- Written into the order; `ordinaryAndConcise` is (a)(1)'s "in ordinary and
  concise language". -/
  | setOut (ordinaryAndConcise : Bool)
  /-- Incorporated by express reference. -/
  | incorporatedByReference
  /-- Pointed out (say, by page and paragraph) but neither written in nor made
  part of the order. -/
  | identifiedOnly
  /-- Only the earlier order as a whole is named, or nothing is said. -/
  | notShown
  deriving DecidableEq, Repr

/-- What the enforcement order imposes. -/
inductive Sanction where
  | criminalIncarceration
  | criminalFine
  | civilIncarceration
  | other
  deriving DecidableEq, Repr

/-- One occasion of failure to comply. -/
structure Occasion where
  /-- It "was found to constitute criminal contempt". -/
  foundCriminalContempt : Bool
  /-- The order states its date. -/
  dateStated : Bool
  deriving DecidableEq, Repr

structure EnforcementOrder where
  provisions : Provisions
  /-- (a)(2): "the acts or omissions that are the subject of the order" -/
  actsOrOmissions : Bool
  /-- (a)(3): "the manner of the respondent's noncompliance" -/
  mannerOfNoncompliance : Bool
  /-- (a)(4): "the relief granted by the court" -/
  reliefGranted : Bool
  sanctions : List Sanction := []
  occasions : List Occasion := []
  /-- (c): "the specific conditions on which the respondent may be released from
  confinement" -/
  releaseConditions : Bool := false
  deriving DecidableEq, Repr

/-- § 157.166(a)(1): "in ordinary and concise language the provisions of the
order for which enforcement was requested". Express incorporation by reference
counts (`CaseLaw.enforcementOrderMayIncorporate_ruling`).

A choice: merely identifying the provisions, which (b) allows for its findings,
does not meet (a)(1). See `CaseLaw.identifyingAloneMeetsA1`. -/
def s157_166_a1 : Provisions → Bool
  | .setOut plain => plain
  | .incorporatedByReference => true
  | .identifiedOnly => false
  | .notShown => false

/-- § 157.166(a): all four of (1)–(4). -/
def s157_166_a (o : EnforcementOrder) : Bool :=
  s157_166_a1 o.provisions && o.actsOrOmissions && o.mannerOfNoncompliance && o.reliefGranted

/-- § 157.166(b): "If the order imposes incarceration or a fine for criminal
contempt" -/
def s157_166_b_applies (o : EnforcementOrder) : Bool :=
  o.sanctions.contains .criminalIncarceration || o.sanctions.contains .criminalFine

/-- § 157.166(b): "findings identifying, setting out, or incorporating by
reference the provisions of the order" -/
def s157_166_b_provisions : Provisions → Bool
  | .setOut _ => true
  | .incorporatedByReference => true
  | .identifiedOnly => true
  | .notShown => false

/-- § 157.166(b): those findings "and the date of each occasion when the
respondent's failure to comply with the order was found to constitute criminal
contempt". Punishment for criminal contempt rests on at least one such occasion,
so an order that records none states no date and does not comply. -/
def s157_166_b (o : EnforcementOrder) : Bool :=
  !s157_166_b_applies o ||
    (s157_166_b_provisions o.provisions &&
      o.occasions.any (fun x => x.foundCriminalContempt) &&
      o.occasions.all (fun x => !x.foundCriminalContempt || x.dateStated))

/-- § 157.166(c): "If the enforcement order imposes incarceration for civil
contempt, the order must state the specific conditions on which the respondent
may be released from confinement." -/
def s157_166_c (o : EnforcementOrder) : Bool :=
  !o.sanctions.contains .civilIncarceration || o.releaseConditions

def s157_166 (o : EnforcementOrder) : Bool := s157_166_a o && s157_166_b o && s157_166_c o

/-! ## § 161.205: order denying termination -/

/-- What the court does on a petition to terminate. -/
inductive Action where
  /-- (1) "deny the petition" -/
  | denyPetition
  /-- (2) "render any order in the best interest of the child"; the finding says
  whether the order is. -/
  | renderOrder (inBestInterest : Bool)
  deriving DecidableEq, Repr

/-- § 161.205: "If the court does not order termination of the parent-child
relationship, the court shall: (1) deny the petition; or (2) render any order in
the best interest of the child." True when the court ordered termination, since
the section then asks nothing.

A choice: the "or" is not exclusive, so a court may deny the petition and also
make orders. See `CaseLaw.denyAndAlsoOrder`. -/
def s161_205 (terminationOrdered : Bool) (actions : List Action) : Bool :=
  terminationOrdered || actions.any (fun a => a == .denyPetition || a == .renderOrder true)

/-! ## § 263.403: monitored return of the child to a parent -/

/-- H.B. 7 (2017): suits filed on or after this day. -/
def hb7 : Day := date 2017 9 1

/-- H.B. 567 (2021): suits filed on or after this day. Its § 15 speaks of "a suit
filed by the Department of Family and Protective Services"; the block takes every
suit here to be one. -/
def hb567 : Day := date 2021 9 1

/-- (a)(2): what the order tells the department to do with the child. -/
inductive Placement where
  /-- (A) "return the child to the child's parent" -/
  | returnToParent
  /-- (B) "transition the child ... from substitute care to the parent".
  `schedule`: "according to a schedule determined by the department or court".
  `requirementsSpecified`: the "remaining requirements imposed under a service
  plan" that are "necessary for the child's return" are "specified in the
  temporary order". -/
  | transition (schedule requirementsSpecified : Bool)
  | neither
  deriving DecidableEq, Repr

structure ReturnOrder where
  /-- The day the suit was filed, which picks the text. -/
  suitFiled : Day
  /-- The order is "a temporary order". -/
  temporary : Bool := true
  /-- (a)(1): "retaining jurisdiction under this section is in the best interest
  of the child" -/
  bestInterestFinding : Bool
  placement : Placement
  /-- (a)(3): the department continues "to serve as temporary managing
  conservator" -/
  departmentStaysConservator : Bool
  /-- (a)(4): the department must "monitor the child's placement" -/
  departmentMonitors : Bool
  /-- (b)(1), (d): "specific findings regarding the grounds for the order" -/
  specificFindings : Bool := false
  rendered : Day
  /-- (b)(2): the new dismissal date the order schedules, if any. -/
  newDismissalDate : Option Day := none
  deriving DecidableEq, Repr

/-- (a)(2). Before H.B. 7 the only order was to return the child. -/
def s263403_a2 (suitFiled : Day) : Placement → Bool
  | .returnToParent => true
  | .transition schedule specified => hb7 ≤ suitFiled && schedule && specified
  | .neither => false

/-- § 263.403(a): "Notwithstanding Section 263.401, the court may retain
jurisdiction and not dismiss the suit or render a final order as required by
that section if the court renders a temporary order that" does all of (1)–(4). -/
def s263403_a (o : ReturnOrder) : Bool :=
  o.temporary && o.bestInterestFinding && s263403_a2 o.suitFiled o.placement &&
    o.departmentStaysConservator && o.departmentMonitors

/-- § 263.403(b)(2): "not later than the 180th day after the date the temporary
order is rendered". Not moved for a weekend or holiday
(`CaseLaw.dismissalCapsNotRolled`). -/
def s263403_b2_latest (rendered : Day) : Day := rendered.plus 180

/-- § 263.403(b)(2): "schedule a new date ... for dismissal of the suit unless a
trial on the merits has commenced." -/
def s263403_b2 (o : ReturnOrder) (trialCommenced : Bool) : Bool :=
  trialCommenced || o.newDismissalDate.any (fun d => decide (d ≤ s263403_b2_latest o.rendered))

/-- § 263.403(b)(1) and (d), which say the same thing twice. -/
def s263403_d (o : ReturnOrder) : Bool := o.specificFindings

/-- § 263.403(b): what an order under this section must also do. -/
def s263403_b (o : ReturnOrder) (trialCommenced : Bool) : Bool :=
  o.specificFindings && s263403_b2 o trialCommenced

/-- Who asks for the further time. -/
inductive Requester where
  | department | parent | other
  deriving DecidableEq, Repr

structure ExtraTimeRequest where
  order : ReturnOrder
  requester : Requester
  /-- "the court has granted an extension under Section 263.401(b)" -/
  extensionUnder401b : Bool
  /-- There are "remaining requirements under a service plan" for a parent to
  complete. -/
  requirementsRemain : Bool
  /-- Former text only: they are "specified in the temporary order" and
  "mandatory for the child's return". -/
  mandatoryAndSpecified : Bool := false
  deriving DecidableEq, Repr

def isTransition : Placement → Bool
  | .transition _ _ => true
  | _ => false

/-- § 263.403(a-1): "Unless the court has granted an extension under Section
263.401(b), the department or the parent may request the court to retain
jurisdiction for an additional six months as necessary for a parent to complete
the remaining requirements under a service plan in a transition monitored return
under Subsection (a)(2)(B)."

For suits filed from 1 September 2017 to 31 August 2021 the requirements were
those "specified in the temporary order that are mandatory for the child's
return", with no mention of a transition return. Earlier suits had no (a-1).

A choice: in both versions the further time sits on an order that met all of
(a), a transition order included (its schedule and its specified requirements);
jurisdiction not retained under (a) cannot be retained for an "additional"
period. See `CaseLaw.furtherTimeNeedsSectionOrder`. -/
def s263403_a1_mayRequest (r : ExtraTimeRequest) : Bool :=
  hb7 ≤ r.order.suitFiled && !r.extensionUnder401b && r.requester != .other &&
    r.requirementsRemain && s263403_a r.order &&
    (if hb567 ≤ r.order.suitFiled then isTransition r.order.placement
     else r.mandatoryAndSpecified)

/-- (a-1): "an additional six months".

A choice: six calendar months from the dismissal date then scheduled. See
`CaseLaw.additionalSixMonthsFromScheduledDate`. -/
def s263403_a1_latest (scheduled : Day) : Day := plusMonths scheduled 6

/-- What § 263.403(c) asks when a return goes wrong. -/
structure Disruption where
  suitFiled : Day
  /-- The day the child is moved or the order terminating the transition is
  rendered. -/
  eventDay : Day
  /-- The child was "placed with a parent under this section". -/
  placedUnderSection : Bool
  /-- The child "must be moved from that home by the department". -/
  mustBeMoved : Bool
  /-- "the court renders a temporary order terminating the transition order
  issued under Subsection (a)(2)(B)" -/
  transitionOrderTerminated : Bool := false
  /-- "the original dismissal date established under Section 263.401" -/
  originalDismissalDate : Day
  dismissedOn : Option Day := none
  trialCommencedOn : Option Day := none
  deriving DecidableEq, Repr

/-- § 263.403(c), first sentence: must the court schedule a new dismissal date?
The event has to come "before the dismissal of the suit or the commencement of
the trial on the merits". The second limb, the order ending a transition, does
not depend on the child having been moved.

A choice: before both, so that the window closes at whichever comes first. For
suits filed before 1 September 2017 the text also said "unless a trial on the
merits has commenced", which settles it; H.B. 7 dropped those words. See
`CaseLaw.moveAfterTrialBeginsBeforeDismissal`. -/
def s263403_c_applies (x : Disruption) : Bool :=
  ((x.placedUnderSection && x.mustBeMoved) ||
      (hb7 ≤ x.suitFiled && x.transitionOrderTerminated)) &&
    x.dismissedOn.all (fun d => decide (x.eventDay < d)) &&
    x.trialCommencedOn.all (fun d => decide (x.eventDay < d))

/-- § 263.403(c), second sentence: "may not be later than the original dismissal
date established under Section 263.401 or the 180th day after the date the child
is moved or the order is rendered under this subsection, whichever date is
later." -/
def s263403_c_latest (x : Disruption) : Day :=
  x.originalDismissalDate.later (x.eventDay.plus 180)

/-- Is `newDate` a lawful new dismissal date under (c)? -/
def s263403_c_valid (x : Disruption) (newDate : Day) : Bool :=
  s263403_c_applies x && newDate ≤ s263403_c_latest x

/-! ## Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "6.711"), (.FA, "153.193"), (.FA, "157.005"), (.FA, "157.166"), (.FA, "161.205"),
   (.FA, "263.403"), (.FA, "101.003"), (.FA, "154.006"), (.FA, "154.183"), (.FA, "157.263"),
   (.FA, "263.401"), (.GV, "311.014")]

#guard citesExist cites

/-! ## Worked examples -/

-- § 6.711
#guard s6711_a_owed { dividingJudgment := some (date 2026 3 2) } == some true
#guard s6711_a_owed { dividingJudgment := none } == some false
#guard s6711_a_owed { dividingJudgment := some (date 2026 3 2), requestedByParty := false }
  == some false
#guard s6711_a_owed { dividingJudgment := some (date 2026 3 2), conformsToRules := false }
  == some false
-- the section was added on 1 September 2001: nothing is answered before it
#guard s6711_a_owed { dividingJudgment := some (date 1998 3 2) } == none
#guard s6711_a_owed { dividingJudgment := some (date 2001 8 31) } == none
#guard s6711_a_owed { dividingJudgment := some (date 2001 9 1) } == some true
#guard s6711_a_satisfied { dividingJudgment := some (date 1998 3 2) } false [] == none
-- a disputed separate-property debt with its character stated but no value
#guard !s6711_a_covers ⟨.liability, true, false, true, false⟩
#guard s6711_a_formerCovers ⟨.liability, true, false, true, false⟩
#guard s6711_a_covers ⟨.asset, false, true, false, false⟩
#guard s6711_a_satisfied { dividingJudgment := some (date 2017 8 31) } true
  [⟨.liability, true, false, true, false⟩] == some true
#guard s6711_a_satisfied { dividingJudgment := some (date 2017 9 1) } true
  [⟨.liability, true, false, true, false⟩] == some false
#guard s6711_a_satisfied { dividingJudgment := some (date 2026 3 2) } false [] == some false
#guard s6711_c { dividingJudgment := none } true == some true
#guard s6711_c { dividingJudgment := none } false == some false
#guard s6711_c { dividingJudgment := some (date 1998 3 2) } true == some true
#guard s6711_c { dividingJudgment := some (date 1998 3 2) } false == none

-- § 153.193
#guard s153_193 true [⟨.restrictsAccess, false⟩, ⟨.other, true⟩]
#guard !s153_193 true [⟨.restrictsAccess, false⟩, ⟨.deniesPossession, true⟩]
#guard s153_193 false [⟨.restrictsPossession, true⟩]

-- § 157.005(a): 15 May 2026 is a Friday, the second anniversary
#guard s157_005_a noHolidays (date 2026 5 15) ⟨.on (date 2024 5 15), .on (date 2024 5 15)⟩
#guard !s157_005_a noHolidays (date 2026 5 16) ⟨.on (date 2024 5 15), .on (date 2024 5 15)⟩
-- 16 May 2026 is a Saturday: the last day is Monday the 18th
#guard lastFilingDay noHolidays (date 2026 5 16) == date 2026 5 18
#guard s157_005_a noHolidays (date 2026 5 18) ⟨.on (date 2024 5 16), .never⟩
#guard !s157_005_a noHolidays (date 2026 5 19) ⟨.on (date 2024 5 16), .never⟩
-- adult in 2024, support ran on to June 2025: the later date
#guard s157_005_a noHolidays (date 2027 5 3) ⟨.on (date 2024 1 10), .on (date 2025 6 1)⟩
-- a disabled adult child whose support has not ended
#guard s157_005_a noHolidays (date 2030 1 2) ⟨.on (date 2020 1 10), .notYet⟩
-- a child who died: only the termination date counts
#guard !s157_005_a noHolidays (date 2029 1 2) ⟨.never, .on (date 2026 1 2)⟩
-- six months before 1 September 2007, two years from that day
#guard !s157_005_a noHolidays (date 2007 8 1) ⟨.on (date 2007 1 10), .on (date 2007 1 10)⟩
#guard s157_005_a noHolidays (date 2007 9 4) ⟨.on (date 2007 1 10), .on (date 2007 1 10)⟩
-- § 157.005(b): ten years
#guard s157_005_b noHolidays { filed := date 2026 5 18 } ⟨.on (date 2016 5 16), .never⟩
#guard !s157_005_b noHolidays { filed := date 2026 5 19 } ⟨.on (date 2016 5 16), .never⟩
-- a motion that is not one for enforcement: only from 1 September 2023
#guard s157_005_b noHolidays { filed := date 2023 9 1, isMotionForEnforcement := false }
  ⟨.on (date 2020 1 6), .never⟩
#guard !s157_005_b noHolidays { filed := date 2023 8 31, isMotionForEnforcement := false }
  ⟨.on (date 2020 1 6), .never⟩
-- the 1995 text: four years. 2 June 1997 is a Monday, the fourth anniversary
#guard s157_005_b noHolidays { filed := date 1997 6 2 } ⟨.on (date 1993 6 2), .never⟩
#guard !s157_005_b noHolidays { filed := date 1997 6 3 } ⟨.on (date 1993 6 2), .never⟩
#guard !s157_005_b noHolidays { filed := date 1997 6 2 } ⟨.on (date 1975 1 6), .never⟩
#guard !s157_005_b noHolidays { filed := date 1999 8 31 } ⟨.on (date 1975 1 6), .never⟩
-- from 1 September 1999 to 17 June 2005 there was no anniversary limit
#guard s157_005_b noHolidays { filed := date 1999 9 1 } ⟨.on (date 1975 1 6), .never⟩
#guard s157_005_b noHolidays { filed := date 2005 6 17 } ⟨.on (date 1990 1 8), .never⟩
#guard !s157_005_b noHolidays { filed := date 2005 6 17, everythingPaid := true }
  ⟨.on (date 1990 1 8), .never⟩
#guard !s157_005_b noHolidays { filed := date 2005 6 20 } ⟨.on (date 1990 1 8), .never⟩

-- § 157.166
def sampleOrder : EnforcementOrder :=
  { provisions := .setOut true, actsOrOmissions := true, mannerOfNoncompliance := true,
    reliefGranted := true }

#guard s157_166 sampleOrder
#guard !s157_166 { sampleOrder with provisions := .setOut false }
#guard !s157_166 { sampleOrder with reliefGranted := false }
#guard s157_166 { sampleOrder with provisions := .incorporatedByReference }
#guard s157_166_b_provisions .identifiedOnly && !s157_166_a1 .identifiedOnly
#guard !s157_166_b { sampleOrder with sanctions := [.criminalFine], occasions := [⟨true, false⟩] }
-- punishment for criminal contempt with no occasion recorded, so no date stated
#guard !s157_166 { sampleOrder with sanctions := [.criminalFine] }
#guard !s157_166_b { sampleOrder with sanctions := [.criminalFine], occasions := [⟨false, true⟩] }
#guard s157_166_b { sampleOrder with sanctions := [.criminalIncarceration],
                                     occasions := [⟨true, true⟩, ⟨false, false⟩] }
#guard s157_166_b { sampleOrder with sanctions := [.civilIncarceration], occasions := [⟨true, false⟩] }
#guard !s157_166_c { sampleOrder with sanctions := [.civilIncarceration] }
#guard s157_166_c { sampleOrder with sanctions := [.civilIncarceration], releaseConditions := true }

-- § 161.205
#guard s161_205 false [.denyPetition]
#guard s161_205 false [.renderOrder true]
#guard s161_205 false [.denyPetition, .renderOrder true]
#guard !s161_205 false [.renderOrder false]
#guard !s161_205 false []
#guard s161_205 true []

-- § 263.403
def sampleReturn : ReturnOrder :=
  { suitFiled := date 2026 1 5, bestInterestFinding := true, placement := .transition true true,
    departmentStaysConservator := true, departmentMonitors := true, specificFindings := true,
    rendered := date 2027 3 1, newDismissalDate := some (date 2027 8 28) }

#guard s263403_a sampleReturn && s263403_b sampleReturn false && s263403_d sampleReturn
#guard !s263403_a { sampleReturn with departmentMonitors := false }
#guard !s263403_a { sampleReturn with suitFiled := date 2017 8 31 }
#guard s263403_a { sampleReturn with suitFiled := date 2017 8 31, placement := .returnToParent }
#guard !s263403_b2 { sampleReturn with newDismissalDate := some (date 2027 8 29) } false
#guard !s263403_b2 { sampleReturn with newDismissalDate := none } false
#guard s263403_b2 { sampleReturn with newDismissalDate := none } true

def sampleRequest : ExtraTimeRequest :=
  { order := sampleReturn, requester := .parent, extensionUnder401b := false,
    requirementsRemain := true }

#guard s263403_a1_mayRequest sampleRequest
#guard !s263403_a1_mayRequest { sampleRequest with extensionUnder401b := true }
#guard !s263403_a1_mayRequest { sampleRequest with requester := .other }
#guard !s263403_a1_mayRequest
  { sampleRequest with order := { sampleReturn with placement := .returnToParent } }
-- a suit filed in 2020: the former (a-1) did not ask for a transition return
#guard s263403_a1_mayRequest
  { sampleRequest with
    order := { sampleReturn with suitFiled := date 2020 1 6, placement := .returnToParent },
    mandatoryAndSpecified := true }
-- a transition order without the schedule or the specified requirements, or
-- without the monitoring of (a)(4), supports no further time
#guard !s263403_a1_mayRequest
  { sampleRequest with order := { sampleReturn with placement := .transition false false } }
#guard !s263403_a1_mayRequest
  { sampleRequest with order := { sampleReturn with departmentMonitors := false } }
#guard s263403_a1_latest (date 2027 8 31) == date 2028 2 29

def sampleDisruption : Disruption :=
  { suitFiled := date 2026 1 5, eventDay := date 2027 9 1, placedUnderSection := true,
    mustBeMoved := true, originalDismissalDate := date 2027 12 13 }

#guard s263403_c_applies sampleDisruption
#guard s263403_c_latest sampleDisruption == date 2028 2 28
#guard s263403_c_valid sampleDisruption (date 2028 2 28)
#guard !s263403_c_valid sampleDisruption (date 2028 2 29)
-- an early move leaves the original date as the later one
#guard s263403_c_latest { sampleDisruption with eventDay := date 2027 1 4 } == date 2027 12 13
-- trial already begun on the day of the move, the suit not yet dismissed (a
-- choice: `CaseLaw.moveAfterTrialBeginsBeforeDismissal`)
#guard !s263403_c_applies { sampleDisruption with trialCommencedOn := some (date 2027 9 1) }
-- a suit filed before 1 September 2017: "unless a trial on the merits has commenced"
#guard !s263403_c_applies
  { sampleDisruption with suitFiled := date 2016 1 4, trialCommencedOn := some (date 2027 9 1) }
-- ending the transition order is enough by itself, for suits filed since 2017
#guard s263403_c_applies
  { sampleDisruption with mustBeMoved := false, transitionOrderTerminated := true }
#guard !s263403_c_applies
  { sampleDisruption with suitFiled := date 2016 1 4, mustBeMoved := false,
                          transitionOrderTerminated := true }

/-! ## What the text guarantees -/

/-- Findings that satisfy the current (a) also satisfy the former one: S.B. 1237
asked for more, item by item. -/
theorem current_findings_cover_former (i : Item) (h : s6711_a_covers i = true) :
    s6711_a_formerCovers i = true := by
  unfold s6711_a_covers at h
  unfold s6711_a_formerCovers
  cases hd : i.disputedEvidence <;> simp_all

/-- (c) never takes away a finding other law calls for. -/
theorem other_findings_survive (r : FindingsRequest) : s6711_c r true = some true := by
  simp [s6711_c]

/-- For a judgment rendered before the section was added, the block says neither
that findings were owed under it nor that they were not. -/
theorem no_answer_before_2001 (r : FindingsRequest) (d : Day) (h : r.dividingJudgment = some d)
    (hd : d < acts2001) : s6711_a_owed r = none := by
  simp [s6711_a_owed, h, hd]

/-- One term that goes too far spoils the order, wherever it stands in it. -/
theorem excessive_term_fails (terms : List PossessionTerm) (t : PossessionTerm) (ht : t ∈ terms)
    (hk : t.effect ≠ .other) (hx : t.exceedsWhatIsRequired = true) :
    s153_193 true terms = false := by
  simp only [s153_193, Bool.not_true, Bool.false_or, List.all_eq_false]
  exact ⟨t, ht, by simp [hk, hx]⟩

/-- From 1 September 2023, a filing on or before the second anniversary of an
event is in time for contempt and for a judgment: no weekend rule is needed, and
ten years takes in two. -/
theorem within_two_years_both (holiday : Holidays) (filed d : Day) (h : filed ≤ plusYears d 2)
    (hf : sb869 ≤ filed) :
    s157_005_a holiday filed ⟨.on d, .never⟩ = true ∧
      s157_005_b holiday { filed := filed } ⟨.on d, .never⟩ = true := by
  have h10 : filed ≤ plusYears d 10 :=
    Nat.le_trans h (plusYears_mono (by decide) (Nat.le_refl d.n : d ≤ d))
  have a : filed ≤ lastFilingDay holiday (plusYears d 2) :=
    Nat.le_trans h (Day.le_rollPast _ _ _)
  have b : filed ≤ lastFilingDay holiday (plusYears d 10) :=
    Nat.le_trans h10 (Day.le_rollPast _ _ _)
  have h07 : ¬ filed < sb228 := Nat.not_lt.mpr (Nat.le_trans (by decide : sb228 ≤ sb869) hf)
  have h05 : ¬ filed < hb260 := Nat.not_lt.mpr (Nat.le_trans (by decide : hb260 ≤ sb869) hf)
  have h99 : ¬ filed < acts1999 := Nat.not_lt.mpr (Nat.le_trans (by decide : acts1999 ≤ sb869) hf)
  constructor
  · unfold s157_005_a
    rw [ite_eq_right h07]
    simp [withinEither, withinPeriod, a]
  · simp [s157_005_b, withinEither, withinPeriod, h99, h05, hf, b]

/-- From 1 September 2023, while the support obligation has not terminated, the
court keeps both powers, whatever has become of the other event. -/
theorem open_while_not_yet (holiday : Holidays) (filed : Day) (a : Event) (h : sb869 ≤ filed) :
    s157_005_a holiday filed ⟨a, .notYet⟩ = true ∧
      s157_005_b holiday { filed := filed } ⟨a, .notYet⟩ = true := by
  have h05 : ¬ filed < hb260 := Nat.not_lt.mpr (Nat.le_trans (by decide : hb260 ≤ sb869) h)
  have h99 : ¬ filed < acts1999 := Nat.not_lt.mpr (Nat.le_trans (by decide : acts1999 ≤ sb869) h)
  constructor
  · unfold s157_005_a
    split <;> simp [withinEither, withinPeriod]
  · simp [s157_005_b, withinEither, withinPeriod, h99, h05, h]

/-- An order that meets (a)(1) also shows the provisions well enough for (b). -/
theorem a1_meets_b (p : Provisions) (h : s157_166_a1 p = true) : s157_166_b_provisions p = true := by
  cases p <;> simp_all [s157_166_a1, s157_166_b_provisions]

/-- With no jail and no fine, (b) and (c) ask nothing: (a) is the whole rule. -/
theorem no_sanction_only_a (o : EnforcementOrder) (h : o.sanctions = []) :
    s157_166 o = s157_166_a o := by
  simp [s157_166, s157_166_b, s157_166_b_applies, s157_166_c, h]

/-- Punishment for criminal contempt with no occasion found to be contempt never
complies: there is no date to state. -/
theorem criminal_needs_an_occasion (o : EnforcementOrder) (h : s157_166_b_applies o = true)
    (ho : ∀ x ∈ o.occasions, x.foundCriminalContempt = false) : s157_166 o = false := by
  have hn : o.occasions.any (fun x => x.foundCriminalContempt) = false :=
    List.any_eq_false.mpr (fun x hx => by simp [ho x hx])
  simp [s157_166, s157_166_b, h, hn]

/-- Civil confinement without conditions of release never complies. -/
theorem civil_needs_conditions (o : EnforcementOrder)
    (h : o.sanctions.contains .civilIncarceration = true) (hr : o.releaseConditions = false) :
    s157_166 o = false := by
  unfold s157_166 s157_166_c
  rw [h, hr]
  simp

/-- A court that declines to terminate and does nothing has not complied. -/
theorem must_do_something : s161_205 false [] = false := rfl

/-- Denying the petition is always enough. -/
theorem denial_suffices (actions : List Action) (h : Action.denyPetition ∈ actions) :
    s161_205 false actions = true := by
  simp only [s161_205, Bool.false_or, List.any_eq_true]
  exact ⟨.denyPetition, h, rfl⟩

/-- No further six months after an extension under § 263.401(b), in any version. -/
theorem no_a1_after_extension (r : ExtraTimeRequest) (h : r.extensionUnder401b = true) :
    s263403_a1_mayRequest r = false := by
  simp [s263403_a1_mayRequest, h]

/-- No further six months without an order that met (a). -/
theorem a1_needs_section_order (r : ExtraTimeRequest) (h : s263403_a r.order = false) :
    s263403_a1_mayRequest r = false := by
  simp [s263403_a1_mayRequest, h]

/-- (c)'s cap is never earlier than the original date, nor than 180 days after
the event. -/
theorem c_latest_bounds (x : Disruption) :
    x.originalDismissalDate ≤ s263403_c_latest x ∧ x.eventDay.plus 180 ≤ s263403_c_latest x := by
  unfold s263403_c_latest
  refine ⟨Day.le_later _ _, ?_⟩
  rw [Day.le_def, Day.later_n]
  exact Nat.le_max_right _ _

/-! ## What the text leaves open -/

namespace CaseLaw

/-- `s6711_a_covers`. -/
def disputeOnOnePointGetsBoth : OpenQuestion where
  sections := [(.FA, "6.711")]
  question := "§ 6.711(a) asks for 'the characterization and value of all assets, liabilities, \
    claims, and offsets on which disputed evidence has been presented'. If the evidence on an \
    item disputes only its character, must the findings also state its value, and the reverse?"
  assumed := "Yes: an item with disputed evidence on either point gets both."

theorem disputeOnOnePointGetsBoth_settled : Settled disputeOnOnePointGetsBoth := sorry

/-- `acts2001`. -/
def findingsSectionByJudgmentDay : OpenQuestion where
  sections := [(.FA, "6.711")]
  question := "§ 6.711 was added effective 1 September 2001. Does it reach every judgment \
    dividing an estate rendered on or after that day, whenever the suit was filed?"
  assumed := "Yes: the day of the judgment picks the text. The 2001 act's transition section \
    was not read."

theorem findingsSectionByJudgmentDay_settled : Settled findingsSectionByJudgmentDay := sorry

/-- `s153_193`. -/
def onlyRestrictingTermsAreMeasured : OpenQuestion where
  sections := [(.FA, "153.193")]
  question := "§ 153.193 says 'The terms of an order that denies possession' or restricts it may \
    not exceed what is required. Does that measure every term of such an order, or the terms \
    that deny or restrict?"
  assumed := "The terms that deny possession or restrict possession or access."

theorem onlyRestrictingTermsAreMeasured_settled : Settled onlyRestrictingTermsAreMeasured := sorry

/-- `s153_193`. J.A.T. v. C.S.T. (Tex. App.—Houston [14th Dist.] 2022) presumed this
without deciding it. -/
def limitReachesProtectiveOrders : OpenQuestion where
  sections := [(.FA, "153.193")]
  question := "Does § 153.193 limit a family-violence protective order under Title 4, which \
    keeps a parent from a child, as well as an order in a suit affecting the parent-child \
    relationship?"
  assumed := "Yes: the text says 'an order', and the definition does not ask what kind."

theorem limitReachesProtectiveOrders_settled : Settled limitReachesProtectiveOrders := sorry

/-- `withinEither`. -/
def laterOfAdulthoodAndTermination : OpenQuestion where
  sections := [(.FA, "157.005")]
  question := "§ 157.005 counts from 'the date: (1) the child becomes an adult; or (2) on which \
    the child support obligation terminates'. When the two dates differ, which one runs?"
  assumed := "The later: a motion filed inside either period is in time."

theorem laterOfAdulthoodAndTermination_settled : Settled laterOfAdulthoodAndTermination := sorry

/-- `acts1999`, `s157_005_b`. -/
def paidUpLimitByFilingDay : OpenQuestion where
  sections := [(.FA, "157.005")]
  question := "Acts 1999, ch. 556 replaced the fourth-anniversary limit on a money judgment with \
    jurisdiction until the arrearages are paid. Does a motion filed on or after 1 September 1999 \
    get the new text even where the four years had run before that day?"
  assumed := "Yes: the day of filing picks the text. The 1999 act's transition section was not \
    read."

theorem paidUpLimitByFilingDay_settled : Settled paidUpLimitByFilingDay := sorry

/-- `lastFilingDay`. -/
def lastFilingDayRollsForward : OpenQuestion where
  sections := [(.FA, "157.005"), (.GV, "311.014")]
  question := "When the anniversary in § 157.005 is a Saturday, Sunday or legal holiday, may \
    the motion be filed on the next day that is not?"
  assumed := "Yes, by Gov't Code § 311.014(b)."

def lastFilingDayRollsForward_statute : StatuteAnswer lastFilingDayRollsForward where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. A motion must be filed not later than the second anniversary (contempt) or the 10th \
    (money judgment), so each limit is a period ending on that anniversary. Gov't Code § \
    311.014(b) extends any period whose last day is a Saturday, Sunday or legal holiday to the \
    next day that is not one. It applies to the Family Code (§ 311.002), and § 157.005 \
    provides no other rule."
  changed := false

/-- `s157_166_a1`. -/
def enforcementOrderMayIncorporate : OpenQuestion where
  sections := [(.FA, "157.166")]
  question := "§ 157.166(a)(1) says an enforcement order must include the provisions of the \
    order enforced, and only (b) speaks of 'incorporating by reference'. Does an enforcement \
    order meet (a)(1) by incorporating the provisions by express reference?"
  assumed := "Yes: it may either include the provisions or incorporate them by express reference."

def enforcementOrderMayIncorporate_ruling : Ruling enforcementOrderMayIncorporate where
  citation := "In re Turner, 177 S.W.3d 284, 290 (Tex. App.—Houston [1st Dist.] 2005, orig. \
    proceeding)"
  opinion := 1790393
  court := .appeals
  words := "The trial court erred in not either including in its enforcement order the specific \
    provisions sought to be enforced, or incorporating those provisions by express reference."
  holding := "Either will do. An order that only refers generally to the earlier order does not \
    meet (a)(1), though on these facts the contemner had enough notice that the order was not \
    void."
  changed := false
  currency := "§ 157.166 was last amended in 1999, before the opinion."

/-- `s157_166_a1`. -/
def identifyingAloneMeetsA1 : OpenQuestion where
  sections := [(.FA, "157.166")]
  question := "§ 157.166(b) lets the findings for criminal contempt identify the provisions. \
    Does an order that only identifies them, say by page and paragraph, also meet (a)(1)?"
  assumed := "No: (a)(1) asks for the provisions themselves, written in or incorporated."

theorem identifyingAloneMeetsA1_settled : Settled identifyingAloneMeetsA1 := sorry

/-- `s161_205`. -/
def denyAndAlsoOrder : OpenQuestion where
  sections := [(.FA, "161.205")]
  question := "§ 161.205 says the court shall '(1) deny the petition; or (2) render any order \
    in the best interest of the child'. May it do both?"
  assumed := "Yes: the two are not exclusive."

theorem denyAndAlsoOrder_settled : Settled denyAndAlsoOrder := sorry

/-- `s263403_a1_mayRequest`. -/
def furtherTimeNeedsSectionOrder : OpenQuestion where
  sections := [(.FA, "263.403")]
  question := "§ 263.403(a-1) speaks of 'a transition monitored return under Subsection \
    (a)(2)(B)'. May the further six months be requested where the temporary order lacks something \
    (a) asks, such as the schedule, the specified requirements or the monitoring of (a)(4)? The \
    same point arises under the text for suits filed from 1 September 2017 to 31 August 2021, which \
    did not name a transition return."
  assumed := "No: the further time is added to jurisdiction retained by an order that met (a)."

theorem furtherTimeNeedsSectionOrder_settled : Settled furtherTimeNeedsSectionOrder := sorry

/-- `s263403_c_applies`. -/
def moveAfterTrialBeginsBeforeDismissal : OpenQuestion where
  sections := [(.FA, "263.403")]
  question := "In a suit filed on or after 1 September 2017, a child must be moved after the \
    trial on the merits has commenced but before the suit is dismissed. Is that 'before the \
    dismissal of the suit or the commencement of the trial on the merits', so that the court \
    must schedule a new dismissal date?"
  assumed := "No: the event must come before both (`s263403_c_applies`)."

theorem moveAfterTrialBeginsBeforeDismissal_settled :
    Settled moveAfterTrialBeginsBeforeDismissal := sorry

/-- `s263403_a1_latest`. -/
def additionalSixMonthsFromScheduledDate : OpenQuestion where
  sections := [(.FA, "263.403")]
  question := "§ 263.403(a-1) allows jurisdiction to be retained 'for an additional six \
    months'. From what day do the six months run?"
  assumed := "From the dismissal date then scheduled, counted in calendar months."

theorem additionalSixMonthsFromScheduledDate_settled :
    Settled additionalSixMonthsFromScheduledDate := sorry

/-- `s263403_b2_latest`, `s263403_c_latest`. -/
def dismissalCapsNotRolled : OpenQuestion where
  sections := [(.FA, "263.403"), (.GV, "311.014")]
  question := "When the 180th day under § 263.403(b)(2) or (c) is a Saturday, Sunday or legal \
    holiday, may the court set the dismissal date on the next day that is not?"
  assumed := "No: the section caps the date the court may choose, and the cap is not moved."

theorem dismissalCapsNotRolled_settled : Settled dismissalCapsNotRolled := sorry

end CaseLaw

end TxLaw.Rules.FA.FindingsEnforcementAndDismissalDeadlines
