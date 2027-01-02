import TxLaw.Rules.Core

/-!
# Business & Commerce Code §§ 17.50, 17.505, 17.5052: DTPA damages and pre-suit notice

What a prevailing consumer may recover under the Deceptive Trade Practices Act,
the limits a rejected settlement offer puts on that recovery, and the 60-day
written notice a consumer must give before suing for damages.
Written from the official text as downloaded (current through 2025), read with
the definitions in § 17.45 and the tender defense in § 17.506(d). Three passes:

1. **Types** – the trier of fact's findings, the notice, the suit, the plea in abatement.
2. **The text, clause by clause** – § 17.50(b)(1), (c), (d), (h); § 17.5052(f)–(j);
   § 17.505(a)–(e).
3. **Statements and proofs** – the largest award never falls as the mental state
   rises (none, knowing, intentional); the earliest filing day is notice + 60;
   an abatement ends on the day (a) would let suit be filed on the served notice.

Money is in cents (`100_00` is $100). Days in §§ 1–3 are whole days counted
from any fixed origin; the dated rules of § 4 take a `Day`.

§§ 1–3 read today's text. § 4 adds the text before Acts 1995, 74th Leg.,
ch. 414 (H.B. 668), for § 17.50(b)(1), (c), (d) and the notice period and
contents of § 17.505(a), back to 27 August 1979.

Readings recorded rather than settled quietly:

* "not more than three times the amount of" in § 17.50(b)(1) is read as a
  ceiling on the total. **A choice**, resting mainly on § 17.50(h), which
  describes (b)(1) as authorizing "a total of not more than three times actual
  damages, in accordance with that subsection". The words of (b)(1) alone can
  also be read as three times *on top of* the actual damages, and the Supreme
  Court wrote that way in *Tony Gullo Motors v. Chapa*, 212 S.W.3d 299
  (Tex. 2006), without discussing (h) (`multipleIsTotalOrAdditional`).
* § 17.505(a) asks that notice be *given*; (c) and (d)(1) speak of *receipt*;
  the first sentence of (d) of notice *provided*. **A choice:** given and
  received are separate facts, and "provided" means given.
* § 17.505(d)'s second sentence abates on a verified, uncontroverted
  *allegation* of non-receipt; it does not ask whether the allegation is true.
  But if the original notice complied with (a), (e) ends the abatement before
  it starts (`complying_notice_ends_abatement_at_once`).
* § 17.505(e) ends abatement 60 days after notice "served in compliance with
  Subsection (a)", but notice served after suit is filed can never be "at least
  60 days before filing the suit" (`post_suit_notice_never_timely`). Read here
  as compliance with (a)'s content requirements. **A choice.**
* § 17.50(c) and (d) can both call for a fee award in one suit, and neither
  mentions the other (`both_fee_awards`).
* § 17.5052(g) measures a rejected offer against "the damages found by the trier
  of fact". **A choice:** economic and mental anguish damages, as (j) names them,
  not the multiple the trier of fact may award (`offerG`).
* § 17.5052(h) limits fees. **A choice:** only when the court has made both the
  (g) finding and the fee finding; otherwise fees are as under § 17.50(d),
  including those incurred after the offer (`offerH`).

Not modelled: whether there is a consumer, a violation or producing cause
(§ 17.50(a), § 17.45(4)); injunctions, restoration orders and other relief
(§ 17.50(b)(2)–(4)); prejudgment interest (§ 17.50(f)) beyond noting it is not
in the base; Chapter 41 CPRC (made inapplicable by § 17.50(g)); the inspection
request in § 17.505(a); the § 17.506(a)–(c) defenses; the windows for tendering
a settlement offer, what it must contain and when it counts as rejected
(§ 17.5052(a)–(e), taken as findings); mediation (§ 17.5051); § 17.501, to which
§ 17.5052(j) is subject; what "reasonable detail"
means; when a court-ordered abatement begins (the day of the order is taken as
a fact); holidays and weekends in day counts. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.DtpaDamagesAndNotice

/-! ## 1. Types -/

/-- What the trier of fact found about the defendant's conduct. § 17.50(b)(1),
with "knowingly" and "intentionally" as defined in § 17.45(9), (13). -/
inductive MentalState where
  | none | knowing | intentional
  deriving DecidableEq, Repr

/-- Order of culpability. -/
def MentalState.rank : MentalState → Nat
  | .none => 0 | .knowing => 1 | .intentional => 2

/-- The findings § 17.50(b)(1) computes an award from. -/
structure Findings where
  /-- "the amount of economic damages found by the trier of fact" (b)(1);
  pecuniary loss only, § 17.45(11). Excludes attorneys' fees, costs and
  prejudgment interest, which (e) keeps out of the computation. -/
  economic : Cents
  /-- "damages for mental anguish, as found by the trier of fact" (b)(1). -/
  mentalAnguish : Cents := 0
  /-- Knowingly or intentionally, as found. (b)(1) -/
  state : MentalState := .none
  deriving DecidableEq, Repr

/-- An offer of settlement tendered by the person sued, and what the court finds
about it. § 17.5052 -/
structure SettlementOffer where
  /-- "an amount of money or other consideration, reduced to its cash value, as
  settlement of the consumer's claim for damages" (d)(1). -/
  damages : Cents
  /-- The money offered for "reasonable and necessary attorneys' fees incurred as
  of the date of the offer" (d)(2). -/
  fees : Cents
  /-- The "reasonable and necessary attorneys' fees incurred by the consumer as of
  the date of the offer", as the court determines them. (h) -/
  feesIncurred : Cents
  /-- "complies with this section" (f) -/
  complies : Bool := true
  /-- "has been rejected by the consumer" (f); see (e). -/
  rejected : Bool := true
  /-- "filed with the court with an affidavit certifying its rejection" (f) -/
  filed : Bool := true
  /-- The damages tendered are "substantially the same as" the damages found,
  though less. (g) -/
  damagesSubstantiallySame : Bool := false
  /-- The fees tendered are "substantially the same as" the fees incurred, though
  less. (h) -/
  feesSubstantiallySame : Bool := false
  /-- "the offering party could not perform the offer at the time the offer was
  made" (i) -/
  couldNotPerform : Bool := false
  /-- "the offering party substantially misrepresented the cash value of the
  offer" (i) -/
  misrepresentedValue : Bool := false
  deriving DecidableEq, Repr

/-- A written notice. § 17.505(a), and the notice later served under (e). -/
structure Notice where
  /-- Day the consumer gave (served) the notice. (a), (e) -/
  day : Nat
  /-- "written notice" (a) -/
  written : Bool := true
  /-- "advising the person in reasonable detail of the consumer's specific complaint" (a) -/
  reasonableDetail : Bool := true
  /-- states "the amount of economic damages, damages for mental anguish, and
  expenses, including attorneys' fees" (a) -/
  statesAmounts : Bool := true
  /-- The person sued received it. Used by (c), which speaks of receipt.
  **A choice:** giving and receiving are independent facts, so (a)'s "give
  written notice to the person" can be met by a notice that never arrives. -/
  received : Bool := true
  deriving DecidableEq, Repr

/-- A DTPA suit, as § 17.505 looks at it. -/
structure Suit where
  /-- Seeks "damages under Subdivision (1) of Subsection (b) of Section 17.50" (a). -/
  seeksB1Damages : Bool := true
  /-- "the consumer's claim is asserted by way of counterclaim" (b) -/
  counterclaim : Bool := false
  /-- First day the consumer was in a position to give notice. (b) -/
  readyDay : Nat := 0
  /-- Last day suit may be filed before limitations runs, if known. (b) -/
  limitationsLastDay : Option Nat := none
  /-- Day the suit was filed. (a) -/
  filedDay : Nat
  /-- The notice given before suit, if any. (a) -/
  notice : Option Notice := none
  deriving DecidableEq, Repr

/-- A plea in abatement. § 17.505(c)–(d). -/
structure Plea where
  /-- Day the person sued filed an original answer. (c) -/
  answerDay : Nat
  /-- Day the plea was filed. (c), (d) -/
  pleaDay : Nat
  /-- (d)(1): "is verified" -/
  verified : Bool := true
  /-- (d)(1): "alleges that the person ... did not receive the written notice" -/
  allegesNonReceipt : Bool := true
  /-- (d)(2): day of the consumer's controverting affidavit, if any. -/
  affidavitDay : Option Nat := none
  deriving DecidableEq, Repr

/-- Who § 17.50(c)–(d) awards fees and costs to. -/
inductive Party where
  | consumer | defendant
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 17.50(b)(1), first sentence: "the amount of economic damages found by the
trier of fact" — recoverable whatever the mental state. -/
def b1Base (f : Findings) : Cents := f.economic

/-- § 17.50(b)(1): mental anguish is recoverable only "if the trier of fact
finds that the conduct ... was committed knowingly" or "intentionally". -/
def b1MentalAnguish (f : Findings) : Cents :=
  if f.state = .none then 0 else f.mentalAnguish

/-- Economic plus mental anguish actually recoverable, before any multiple. -/
def b1Actual (f : Findings) : Cents := b1Base f + b1MentalAnguish f

/-- § 17.50(b)(1), the largest award: knowing — "not more than three times the
amount of economic damages", with mental anguish beside it; intentional — "not
more than three times the amount of damages for mental anguish and economic
damages". The multiple caps the total, as (h) says of (b)(1): "a total of not
more than three times actual damages, in accordance with that subsection". So
the *additional* damages of (e) and (f) are the excess over actual damages.
**A choice:** for a knowing finding, mental anguish is placed outside the 3×
economic ceiling, since that clause measures the multiple by economic damages
alone; putting it inside would be a further, stricter reading.

This is the ceiling of § 17.50 alone. A rejected settlement offer can lower it:
§ 17.5052(g), `maxDamagesAfterOffer`. -/
def maxAward (f : Findings) : Cents :=
  match f.state with
  | .none => f.economic
  | .knowing => 3 * f.economic + f.mentalAnguish
  | .intentional => 3 * (f.economic + f.mentalAnguish)

/-- The **other** reading of (b)(1), not adopted: up to three times the stated
amount *on top of* the actual damages. (h)'s "a total of" cuts against it
(`additive_reading_rejected_by_h`); *Tony Gullo v. Chapa* (Tex. 2006) wrote
this way (`multipleIsTotalOrAdditional`). -/
def maxAwardAdditive (f : Findings) : Cents :=
  match f.state with
  | .none => f.economic
  | .knowing => f.economic + f.mentalAnguish + 3 * f.economic
  | .intentional => f.economic + f.mentalAnguish + 3 * (f.economic + f.mentalAnguish)

/-- "additional damages under Subsection (b)" (e), (f)(2): what the multiple adds. -/
def additional (f : Findings) : Cents := maxAward f - b1Actual f

/-- § 17.50(h): a claimant given the DTPA action by another law "may recover
any actual damages ... without regard to whether the conduct ... was committed
intentionally", and in applying (b)(1) "a total of not more than three times
actual damages, in accordance with that subsection". The text does not repeat
(b)(1)'s mental-state condition; it is drawn from "in accordance with that
subsection", so the multiple applies on a knowing or intentional finding.
**A choice:** the same 3× total for a knowing finding as for an intentional
one, since (h) names no other figure. -/
def hMax (actual : Cents) (s : MentalState) : Cents :=
  if s = .none then actual else 3 * actual

/-- § 17.50(c): "groundless in fact or law or brought in bad faith, or brought
for the purpose of harassment" — "the court shall award to the defendant"
fees and costs. § 17.50(d): "Each consumer who prevails shall be awarded court
costs and reasonable and necessary attorneys' fees." The list of parties the
two subsections, each read on its own words, award fees to. -/
def feeAwards (prevails groundless badFaith harassment : Bool) : List Party :=
  (if prevails then [.consumer] else []) ++
  (if groundless || badFaith || harassment then [.defendant] else [])

/-- § 17.5052(i): the court finds the offering party "could not perform the offer
at the time the offer was made or ... substantially misrepresented the cash value
of the offer" — then "Subsections (g) and (h) do not apply". -/
def offerI (o : SettlementOffer) : Bool := o.couldNotPerform || o.misrepresentedValue

/-- § 17.5052(f): a complying offer, "rejected by the consumer", filed "with an
affidavit certifying its rejection". **A choice:** (g) is reached only by a
filed offer, since (k) otherwise keeps an offer out of evidence. -/
def offerF (o : SettlementOffer) : Bool := o.complies && o.rejected && o.filed

/-- § 17.5052(g): the finding that "the amount tendered in the settlement offer
for damages ... is the same as, substantially the same as, or more than the
damages found by the trier of fact", on an offer within (f) and not within (i).
**A choice:** "the damages found" are economic and recoverable mental anguish
damages (`b1Actual`), as (j) names them, without the multiple. -/
def offerG (o : SettlementOffer) (f : Findings) : Bool :=
  offerF o && !offerI o && (b1Actual f ≤ o.damages || o.damagesSubstantiallySame)

/-- § 17.5052(g) and (j): with the (g) finding, "the consumer may not recover as
damages any amount in excess of the lesser of" the damages tendered and the
damages found, so no multiple is left; without it, § 17.50 applies (`maxAward`). -/
def maxDamagesAfterOffer (o : SettlementOffer) (f : Findings) : Cents :=
  if offerG o f then min o.damages (b1Actual f) else maxAward f

/-- § 17.5052(h): the (g) finding is made and "the amount tendered ... to
compensate the consumer for attorneys' fees ... is the same as, substantially
the same as, or more than" the fees incurred "as of the date of the offer".
**A choice:** the fee limit needs both findings, since (h) opens "If the court
makes the finding described by Subsection (g)". -/
def offerH (o : SettlementOffer) (f : Findings) : Bool :=
  offerG o f && (o.feesIncurred ≤ o.fees || o.feesSubstantiallySame)

/-- § 17.5052(h) and (j): the most fees recoverable, where `otherwise` is what
§ 17.50(d) would award. Under (h) "the consumer may not recover attorneys' fees
greater than the amount of fees tendered"; else (j), "as provided by Section
17.50(d)". **A choice:** (h)'s first sentence has the court determine the fees
incurred before the offer; it is read as the measure for the second sentence,
not as itself cutting off later fees when the fee tender was short. -/
def maxFeesAfterOffer (o : SettlementOffer) (f : Findings) (otherwise : Cents) : Cents :=
  if offerH o f then min o.fees otherwise else otherwise

/-- § 17.505(a), contents: "written notice ... advising the person in
reasonable detail of the consumer's specific complaint and the amount of" the
damages and expenses. -/
def aContents (n : Notice) : Bool := n.written && n.reasonableDetail && n.statesAmounts

/-- § 17.505(a), timing: notice "at least 60 days before filing the suit". -/
def aTimely (noticeDay filedDay : Nat) : Bool := noticeDay + 60 ≤ filedDay

/-- First day suit may be filed after notice on `noticeDay`. (a) -/
def earliestFiling (noticeDay : Nat) : Nat := noticeDay + 60

/-- Last day to give notice for suit on `filedDay`; meaningful when `60 ≤ filedDay`. (a) -/
def latestNotice (filedDay : Nat) : Nat := filedDay - 60

/-- § 17.505(b), limitations: "the giving of 60 days' written notice is rendered
impracticable by reason of the necessity of filing suit in order to prevent the
expiration of the statute of limitations". **A choice:** impracticable when
the last day to sue comes before the earliest day suit could follow a notice
given on the first day the consumer was able to give one (`readyDay`). The
other reading measures from the day the consumer actually sets out to sue, so
that a consumer who waits until 10 days before limitations runs is excused;
`readyDay` was chosen because "rendered impracticable by reason of the
necessity of filing suit" points to the limitations period, not the consumer's
delay, as the cause. -/
def bLimitations (s : Suit) : Bool :=
  match s.limitationsLastDay with
  | some last => last < s.readyDay + 60
  | none => false

/-- § 17.505(b): limitations or counterclaim — "the notice ... is not required". -/
def b (s : Suit) : Bool := bLimitations s || s.counterclaim

/-- § 17.505(a): notice is a prerequisite to a suit "seeking damages under
Subdivision (1) of Subsection (b) of Section 17.50", unless (b) applies. -/
def aRequired (s : Suit) : Bool := s.seeksB1Damages && !b s

/-- Notice was given as (a) requires: right contents, at least 60 days before
suit. **A choice:** "give written notice to the person" is met by giving; the
person's receipt is a separate fact (`Notice.received`). -/
def aGiven (s : Suit) : Bool :=
  match s.notice with
  | some n => aContents n && aTimely n.day s.filedDay
  | none => false

/-- The person sued received notice "as required by Subsection (a)". (c) -/
def aReceived (s : Suit) : Bool :=
  match s.notice with
  | some n => aGiven s && n.received
  | none => false

/-- § 17.505(a) is met: notice not required, or given as required. -/
def aSatisfied (s : Suit) : Bool := !aRequired s || aGiven s

/-- § 17.505(b): the § 17.506(d) tender "may be made within 60 days after
service of the suit or counterclaim". -/
def bTenderTimely (serviceDay tenderDay : Nat) : Bool := tenderDay ≤ serviceDay + 60

/-- § 17.506(d): the ordinary tender, "within 30 days after the day on which
the defendant received the notice". -/
def tender506d (receivedDay tenderDay : Nat) : Bool := tenderDay ≤ receivedDay + 30

/-- § 17.505(c) applies to the suit: "This subsection does not apply if
Subsection (b) applies." **A choice:** (c) also needs a suit seeking (b)(1)
damages, since it speaks of notice "as required by Subsection (a)", and (a)
requires notice only for such suits. -/
def cApplies (s : Suit) : Bool := aRequired s

/-- § 17.505(c): the plea is filed "not later than the 30th day after the date
the person files an original answer". -/
def cTimely (p : Plea) : Bool := p.pleaDay ≤ p.answerDay + 30

/-- § 17.505(c): one "who does not receive written notice, as required by
Subsection (a), may file a plea in abatement" within the window. -/
def cPleaAllowed (s : Suit) (p : Plea) : Bool := cApplies s && !aReceived s && cTimely p

/-- § 17.505(d)(1): the plea "is verified and alleges that the person ... did
not receive the written notice". -/
def d1 (p : Plea) : Bool := p.verified && p.allegesNonReceipt

/-- § 17.505(d)(2): "not controverted by an affidavit filed by the consumer
before the 11th day after the date on which the plea in abatement is filed". -/
def d2 (p : Plea) : Bool :=
  match p.affidavitDay with
  | some a => !(a < p.pleaDay + 11)
  | none => true

/-- § 17.505(d), second sentence: automatic abatement "without the order of the
court beginning on the 11th day after the date a plea in abatement is filed
under Subsection (c)" if (d)(1) and (d)(2). **A choice:** "filed under
Subsection (c)" is read as filed within (c)'s window in a suit to which (c)
applies. Whether the person in fact received notice is *not* checked: the
sentence turns on a verified allegation of non-receipt left uncontroverted,
and its truth is left to the court under the first sentence (`dByCourt`). -/
def dAutomatic (s : Suit) (p : Plea) : Bool := cApplies s && cTimely p && d1 p && d2 p

/-- First day of automatic abatement. (d) -/
def autoStart (p : Plea) : Nat := p.pleaDay + 11

/-- § 17.505(d), first sentence: the court "shall abate the suit if the court,
after a hearing, finds that the person is entitled to an abatement because
notice was not provided as required by this section". **A choice:** the
entitlement comes from a plea under (c), so the plea must be timely under (c);
and "provided" is read as given (`aGiven`), the consumer's act under (a). -/
def dByCourt (s : Suit) (p : Plea) : Bool := cApplies s && cTimely p && !aGiven s

/-- § 17.505(e): an abatement under (d) "continues until the 60th day after the
date that written notice is served in compliance with Subsection (a)". The end
day, if a complying notice has been served; `none` means the abatement has no
end yet. **A choice:** "in compliance with Subsection (a)" means (a)'s
contents, not its timing (`post_suit_notice_never_timely`). -/
def eEnd : Option Notice → Option Nat
  | some n => if aContents n then some (n.day + 60) else none
  | none => none

/-- An abatement that begins on `start` is in force on `day`. **A choice:**
"until the 60th day" is exclusive — the suit may go forward on that day. -/
def runsOn (start : Nat) (served : Option Notice) (day : Nat) : Bool :=
  start ≤ day &&
    match eEnd served with
    | some e => day < e
    | none => true

/-- The suit is automatically abated on `day` under (d) and (e). -/
def abatedOn (s : Suit) (p : Plea) (served : Option Notice) (day : Nat) : Bool :=
  dAutomatic s p && runsOn (autoStart p) served day

/-- The suit is abated by court order on `day`, the order made on `orderDay`. (d), (e) -/
def courtAbatedOn (s : Suit) (p : Plea) (orderDay : Nat) (served : Option Notice)
    (day : Nat) : Bool :=
  dByCourt s p && runsOn orderDay served day

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.BC, "17.45"), (.BC, "17.50"), (.BC, "17.505"), (.BC, "17.5052"), (.BC, "17.506")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **The largest award never falls as the mental state rises**: none ≤
knowing ≤ intentional, for the same economic and mental anguish findings. -/
theorem maxAward_monotone (e m : Nat) (s t : MentalState) (h : s.rank ≤ t.rank) :
    maxAward { economic := e, mentalAnguish := m, state := s }
      ≤ maxAward { economic := e, mentalAnguish := m, state := t } := by
  cases s <;> cases t <;> simp [MentalState.rank] at h <;> simp [maxAward, Cents] at * <;> omega

/-- The largest award is never below what is actually recoverable: the
multiple only adds, so `additional` is a true excess. -/
theorem actual_le_maxAward (f : Findings) : b1Actual f ≤ maxAward f := by
  cases f with
  | mk e m s => cases s <;> simp [b1Actual, b1Base, b1MentalAnguish, maxAward, Cents] <;> omega

/-- On the ceiling reading, a knowing finding adds at most twice economic
damages — nothing on account of mental anguish. -/
theorem knowing_additional (e m : Nat) :
    additional { economic := e, mentalAnguish := m, state := .knowing } = 2 * e := by
  simp [additional, maxAward, b1Actual, b1Base, b1MentalAnguish, Cents]; omega

/-- **(h) and the additive reading part ways.** For any intentional finding with some
actual damages, `maxAward` is exactly "a total of not more than three times
actual damages" (h), while the additive reading always goes past that total. -/
theorem additive_reading_rejected_by_h (e m : Nat) (h : 0 < e + m) :
    maxAward { economic := e, mentalAnguish := m, state := .intentional }
        = 3 * b1Actual { economic := e, mentalAnguish := m, state := .intentional } ∧
    3 * b1Actual { economic := e, mentalAnguish := m, state := .intentional }
        < maxAwardAdditive { economic := e, mentalAnguish := m, state := .intentional } := by
  simp [maxAward, maxAwardAdditive, b1Actual, b1Base, b1MentalAnguish, Cents]; omega

/-- For a knowing violation the multiple is keyed to economic damages alone: a
consumer with only mental anguish gets no multiple unless the conduct was
intentional. -/
theorem mental_anguish_only_trebled_if_intentional :
    maxAward { economic := 0, mentalAnguish := 1_000_00, state := .knowing } = 1_000_00 ∧
    maxAward { economic := 0, mentalAnguish := 1_000_00, state := .intentional } = 3_000_00 := by
  decide

/-- More economic damages never lower the largest award. -/
theorem maxAward_monotone_economic (e e' m : Nat) (s : MentalState) (h : e ≤ e') :
    maxAward { economic := e, mentalAnguish := m, state := s }
      ≤ maxAward { economic := e', mentalAnguish := m, state := s } := by
  cases s <;> simp [maxAward, Cents] at * <;> omega

/-- **A rejected offer never raises the damages ceiling.** -/
theorem offer_never_raises_damages (o : SettlementOffer) (f : Findings) :
    maxDamagesAfterOffer o f ≤ maxAward f := by
  unfold maxDamagesAfterOffer
  split
  · exact Nat.le_trans (Nat.min_le_right _ _) (actual_le_maxAward f)
  · exact Nat.le_refl _

/-- With the (i) finding, neither limit applies: damages are as under § 17.50 and
fees as under § 17.50(d). -/
theorem offer_i_no_limit (o : SettlementOffer) (f : Findings) (fees : Cents)
    (h : offerI o = true) :
    maxDamagesAfterOffer o f = maxAward f ∧ maxFeesAfterOffer o f fees = fees := by
  simp [maxDamagesAfterOffer, maxFeesAfterOffer, offerH, offerG, h]

/-- § 17.50(h) reaches past "economic damages only": with no culpable mental
state, $3,000 of economic loss and $2,000 more of other actual damages give
$3,000 under (b)(1) but $5,000 under (h). -/
theorem h_recovers_more :
    maxAward { economic := 3_000_00, mentalAnguish := 2_000_00 } = 3_000_00 ∧
    hMax 5_000_00 .none = 5_000_00 := by decide

/-- **(c) and (d) can both call for a fee award.** A consumer who prevails on a
claim the court finds was brought for harassment: (d) says the consumer "shall
be awarded" fees, (c) that the court "shall award to the defendant" fees.
Neither subsection mentions the other, nor says whether the awards offset. -/
theorem both_fee_awards :
    feeAwards true false false true = [.consumer, .defendant] := by decide

/-- **The earliest filing day, two ways.** Notice is timely for suit on `f`
exactly when `f` is on or after notice + 60, and exactly when `f` is at least
day 60 and the notice came no later than `f - 60`. -/
theorem earliest_filing_two_ways (n f : Nat) :
    (aTimely n f = true ↔ earliestFiling n ≤ f) ∧
    (aTimely n f = true ↔ 60 ≤ f ∧ n ≤ latestNotice f) := by
  simp [aTimely, earliestFiling, latestNotice]; omega

/-- **Notice served after suit is filed is never "at least 60 days before
filing the suit".** So "served in compliance with Subsection (a)" in (e) cannot
include (a)'s timing, or no abatement would ever end; it is read as (a)'s
content requirements (see `eEnd`). -/
theorem post_suit_notice_never_timely (n f : Nat) (h : f ≤ n) : aTimely n f = false := by
  simp [aTimely]; omega

/-- **An abatement ends on the day (a) would let suit be filed on the served
notice.** Once automatic abatement has begun, and a notice with (a)'s contents
has been served, the suit is out of abatement on a day exactly when that notice
would be timely under (a) for a suit filed that day. -/
theorem abatement_ends_when_notice_timely (s : Suit) (p : Plea) (n : Notice) (day : Nat)
    (ha : dAutomatic s p = true) (hc : aContents n = true) (hd : autoStart p ≤ day) :
    abatedOn s p (some n) day = false ↔ aTimely n.day day = true := by
  simp [abatedOn, runsOn, eEnd, ha, hc, hd, aTimely]

/-- With no complying notice ever served, an automatic abatement once begun
never ends: (e) gives it no other end. -/
theorem no_complying_notice_no_end (s : Suit) (p : Plea) (n : Notice) (day : Nat)
    (ha : dAutomatic s p = true) (hc : aContents n = false) (hd : autoStart p ≤ day) :
    abatedOn s p (some n) day = true ∧ abatedOn s p none day = true := by
  simp [abatedOn, runsOn, eEnd, ha, hc, hd]

/-- **A complying pre-suit notice ends any abatement at once.** If the notice
given before suit met (a), is taken as the notice "served" under (e), and the
plea comes after suit is filed, the abatement's end (notice + 60) is no later
than the filing day, so it ends before its 11th-day start. -/
theorem complying_notice_ends_abatement_at_once (s : Suit) (p : Plea)
    (hg : aGiven s = true) (hp : s.filedDay ≤ p.pleaDay) (day : Nat) :
    abatedOn s p s.notice day = false := by
  cases hn : s.notice with
  | none => simp [aGiven, hn] at hg
  | some n =>
    simp [aGiven, hn, aTimely] at hg
    simp [abatedOn, runsOn, eEnd, autoStart, hg.1]
    intro _ h
    have := of_decide_eq_true h
    omega

/-- **A false but uncontroverted plea triggers (d) for zero days.** Notice in
proper form, given and received 90 days before suit: (a) is met and a court
could not abate after a hearing. A verified plea alleging non-receipt, left
uncontroverted, meets (d)(1)–(2) all the same — but under (e) the original
notice already complies, so the suit is never abated. -/
theorem false_plea_abates_zero_days :
    let s : Suit := { filedDay := 100, notice := some { day := 10 } }
    let p : Plea := { answerDay := 120, pleaDay := 130 }
    aSatisfied s = true ∧ aReceived s = true ∧ dByCourt s p = false ∧
    dAutomatic s p = true ∧ ∀ day, abatedOn s p s.notice day = false := by
  refine ⟨by decide, by decide, by decide, by decide, ?_⟩
  exact complying_notice_ends_abatement_at_once _ _ (by decide) (by decide)

/-- A counterclaim needs no notice, and against it no plea in abatement lies:
"This subsection does not apply if Subsection (b) applies." -/
theorem counterclaim_needs_no_notice (s : Suit) (p : Plea) (h : s.counterclaim = true) :
    aSatisfied s = true ∧ cPleaAllowed s p = false ∧ dAutomatic s p = false ∧
    dByCourt s p = false := by
  simp [aSatisfied, aRequired, b, cApplies, cPleaAllowed, dAutomatic, dByCourt, h]

/-- A suit seeking no (b)(1) damages (say, only an injunction) needs no notice. -/
theorem no_damages_no_notice (s : Suit) (h : s.seeksB1Damages = false) : aSatisfied s = true := by
  simp [aSatisfied, aRequired, h]

/-- Limitations closing in: claim ready on day 0, limitations runs on day 40.
Suit on day 40 with no notice meets (a); the same suit with limitations a year
off does not. -/
theorem limitations_excuses_notice :
    aSatisfied { readyDay := 0, limitationsLastDay := some 40, filedDay := 40 } = true ∧
    aSatisfied { readyDay := 0, limitationsLastDay := some 365, filedDay := 40 } = false := by
  decide

/-- Under (b) the tender window (60 days after service) is longer than the
§ 17.506(d) window (30 days after notice): a tender 45 days out is late under
one and timely under the other. -/
theorem b_tender_window_longer :
    tender506d 0 45 = false ∧ bTenderTimely 0 45 = true := by decide

/-- A late plea is no plea: past the 30th day after the answer, neither (c) nor
either kind of abatement under (d) is available. -/
theorem plea_deadline (s : Suit) (p : Plea) (h : p.answerDay + 30 < p.pleaDay) :
    cPleaAllowed s p = false ∧ dAutomatic s p = false ∧ dByCourt s p = false := by
  have : cTimely p = false := by simp [cTimely]; omega
  simp [cPleaAllowed, dAutomatic, dByCourt, this]

/-- A controverting affidavit filed by the 10th day after the plea defeats
automatic abatement; one filed on the 11th day does not. (d)(2) -/
theorem affidavit_deadline :
    d2 { answerDay := 0, pleaDay := 20, affidavitDay := some 30 } = false ∧
    d2 { answerDay := 0, pleaDay := 20, affidavitDay := some 31 } = true := by decide

/-! ### Worked cases -/

/-- No notice at all; answer on day 100, plea on day 120, complying notice
served on day 125. Abated from day 131 (plea + 11) through day 184; the suit
may go forward on day 185 (notice + 60). -/
def noNoticeSuit : Suit := { filedDay := 50 }
def noNoticePlea : Plea := { answerDay := 100, pleaDay := 120 }
def servedLate : Notice := { day := 125 }

example : abatedOn noNoticeSuit noNoticePlea (some servedLate) 130 = false := by decide
example : abatedOn noNoticeSuit noNoticePlea (some servedLate) 131 = true := by decide
example : abatedOn noNoticeSuit noNoticePlea (some servedLate) 184 = true := by decide
example : abatedOn noNoticeSuit noNoticePlea (some servedLate) 185 = false := by decide
-- A served notice that omits the amounts does not end the abatement.
example : abatedOn noNoticeSuit noNoticePlea (some { day := 125, statesAmounts := false }) 400
    = true := by decide
-- The same suit, abated by court order on day 140, comes out on the same day 185.
example : courtAbatedOn noNoticeSuit noNoticePlea 140 (some servedLate) 184 = true ∧
    courtAbatedOn noNoticeSuit noNoticePlea 140 (some servedLate) 185 = false := by decide

-- Notice on day 0: suit on day 59 is premature, on day 60 timely.
example : aTimely 0 59 = false ∧ aTimely 0 60 = true := by decide
-- Intentional deception, $2,000 economic and $1,000 mental anguish: up to $9,000.
example : maxAward { economic := 2_000_00, mentalAnguish := 1_000_00, state := .intentional }
    = 9_000_00 := by decide
-- Same facts, knowing: up to $7,000 ($6,000 trebled economic plus $1,000 anguish).
example : maxAward { economic := 2_000_00, mentalAnguish := 1_000_00, state := .knowing }
    = 7_000_00 := by decide
-- No mental state found: mental anguish is not recoverable at all.
example : b1Actual { economic := 2_000_00, mentalAnguish := 1_000_00 } = 2_000_00 := by decide

-- § 17.5052: intentional finding, $10,000 economic damages; $10,000 tendered for damages
-- and $2,000 for fees, $1,500 incurred by then; rejected and filed. Damages stop at
-- $10,000, not $30,000, and $8,000 of fees at $2,000.
example :
    let o : SettlementOffer :=
      { damages := 10_000_00, fees := 2_000_00, feesIncurred := 1_500_00 }
    let f : Findings := { economic := 10_000_00, state := .intentional }
    maxAward f = 30_000_00 ∧ maxDamagesAfterOffer o f = 10_000_00 ∧
      maxFeesAfterOffer o f 8_000_00 = 2_000_00 := by decide
-- The same offer, never filed (f), or one the offering party could not perform (i): no limit.
example :
    let o : SettlementOffer :=
      { damages := 10_000_00, fees := 2_000_00, feesIncurred := 1_500_00 }
    let f : Findings := { economic := 10_000_00, state := .intentional }
    offerF { o with filed := false } = false ∧
      maxDamagesAfterOffer { o with filed := false } f = 30_000_00 ∧
      offerI { o with couldNotPerform := true } = true ∧
      maxDamagesAfterOffer { o with couldNotPerform := true } f = 30_000_00 ∧
      maxFeesAfterOffer { o with couldNotPerform := true } f 8_000_00 = 8_000_00 := by decide
-- $9,000 tendered against $10,000 found: no (g) finding unless "substantially the same",
-- and then the ceiling is the lesser figure, $9,000.
example :
    let o : SettlementOffer := { damages := 9_000_00, fees := 2_000_00, feesIncurred := 1_500_00 }
    let f : Findings := { economic := 10_000_00, state := .intentional }
    maxDamagesAfterOffer o f = 30_000_00 ∧ maxFeesAfterOffer o f 8_000_00 = 8_000_00 ∧
      maxDamagesAfterOffer { o with damagesSubstantiallySame := true } f = 9_000_00 := by decide
-- Enough for damages, short on fees: damages are limited, fees are not.
example :
    let o : SettlementOffer := { damages := 12_000_00, fees := 1_000_00, feesIncurred := 1_500_00 }
    let f : Findings := { economic := 10_000_00, state := .knowing }
    maxDamagesAfterOffer o f = 10_000_00 ∧ maxFeesAfterOffer o f 8_000_00 = 8_000_00 := by decide

/-! ## 4. Earlier text: before 1 September 1995

The words, and where they were read:

* § 17.50(b)(1), 1979 (ch. 603): "the amount of actual damages found by the
  trier of fact. In addition the court shall award two times that portion of the
  actual damages that does not exceed $1,000. If the trier of fact finds that
  the conduct of the defendant was committed knowingly, the trier of fact may
  award not more than three times the amount of actual damages in excess of
  $1,000". Quoted in *McKee Realtors v. Martin* (Tex. App. 1983), *Valencia v.
  Jim Walter Homes* (Tex. App. 1984) and *Lone Star Ford v. Hill* (Tex. App.,
  quoting Vernon Supp. 1994); struck through in H.B. 668 § 5 (1995).
* § 17.50(c): "groundless and brought in bad faith, or brought for the purpose
  of harassment". Quoted, with the pre-1979 text beside it, in *Donwerth v.
  Preston II*, 775 S.W.2d 634 (Tex. 1989); H.B. 668 § 5 struck the "and".
* § 17.50(d): the same words as today (H.B. 668 § 5 marks no change).
* § 17.505(a): "at least 30 days before filing the suit advising the person of"
  the complaint and "the amount of actual damages and expenses" (1979 text,
  quoted in *Hines v. Hash*, 843 S.W.2d 464 (Tex. 1992)); Acts 1989, ch. 380,
  § 3 made it 60 days and added "in reasonable detail" (same opinion). The
  abatement provisions now in (c)–(e) came with H.B. 668 § 6, which struck the
  settlement-offer subsections that stood there.

H.B. 668 § 20(b): the 1995 Act "applies to all causes of action that accrue on
or after" 1 September 1995, and to earlier ones "upon which suit is filed on or
after September 1, 1996"; others stay under "the law in effect immediately
prior". So the version turns on two days: accrual and filing.

Not versioned: the 1973 and 1977 texts (`versionOn` gives `none` for a claim
accrued before 27 August 1979); the comparative-responsibility paragraphs
1989 added to (b)(1); § 17.505(b)'s tender window, which ran from filing, not
service; the settlement-offer provisions; and § 17.50(h), which 1995 added. -/

/-- The texts this file can read. -/
inductive Version where
  | v1979 | v1995
  deriving DecidableEq, Repr

/-- The text governing a cause of action accrued on `accrued` with suit filed on
`filed`. H.B. 668 § 20(b). **A choice:** the 1979 text is applied to claims
accruing from the day it took effect, 27 August 1979; its own transition
clause was not read. -/
def versionOn (accrued filed : Day) : Option Version :=
  if date 1995 9 1 ≤ accrued ∨ date 1996 9 1 ≤ filed then some .v1995
  else if date 1979 8 27 ≤ accrued then some .v1979
  else none

/-- 1979 (b)(1), second sentence: "the court shall award two times that portion
of the actual damages that does not exceed $1,000", whatever the mental state. -/
def mandatory1979 (actual : Cents) : Cents := 2 * min actual 1_000_00

/-- 1979 (b)(1), third sentence: on a knowing finding, "not more than three
times the amount of actual damages in excess of $1,000". The most that can be
*added* for that excess: three times it, less the excess already recovered as
actual damages. That is the total reading, as for today's text, and the one
*Jim Walter Homes v. Valencia*, 690 S.W.2d 239, 241 (Tex. 1985), took. The 1979
text has no "intentionally"; an intentional violation is also a knowing one. -/
def discretionary1979 (actual : Cents) (s : MentalState) : Cents :=
  if s = .none then 0 else 3 * (actual - 1_000_00) - (actual - 1_000_00)

/-- The largest award under the 1979 (b)(1): actual damages, the mandatory
addition and the discretionary one. -/
def max1979 (actual : Cents) (s : MentalState) : Cents :=
  actual + mandatory1979 actual + discretionary1979 actual s

/-- The largest (b)(1) award under the text governing the claim. Before 1995 the
statute multiplied "actual damages"; `b1Actual f` supplies them. **A choice:**
mental anguish counts among them only on a knowing finding, which the 1979
words do not say; it is the pre-1995 case law (*Gulf States v. Low*, 79 S.W.3d
561, 566 (Tex. 2002)). -/
def maxAwardOn (accrued filed : Day) (f : Findings) : Option Cents :=
  (versionOn accrued filed).map fun
    | .v1979 => max1979 (b1Actual f) f.state
    | .v1995 => maxAward f

/-- What the multipliers add over actual damages, under the governing text. -/
def additionalOn (accrued filed : Day) (f : Findings) : Option Cents :=
  (maxAwardOn accrued filed f).map (· - b1Actual f)

/-- The part of the addition left to the trier of fact ("may award"): before
1995, over and above the mandatory sum; today, all of `additional`. -/
def discretionaryOn (accrued filed : Day) (f : Findings) : Option Cents :=
  (versionOn accrued filed).map fun
    | .v1979 => discretionary1979 (b1Actual f) f.state
    | .v1995 => additional f

/-- § 17.50(c)–(d) under the governing text. Before 1995 (c) asked for a suit
"groundless and brought in bad faith, or brought for the purpose of
harassment"; today either of the first two is enough. -/
def feeAwardsOn (accrued filed : Day) (prevails groundless badFaith harassment : Bool) :
    Option (List Party) :=
  (versionOn accrued filed).map fun
    | .v1979 => (if prevails then [.consumer] else []) ++
        (if (groundless && badFaith) || harassment then [.defendant] else [])
    | .v1995 => feeAwards prevails groundless badFaith harassment

/-- § 17.505(a): how many days before filing notice must be given. 30 in the 1979
text, 60 from Acts 1989, ch. 380. **A choice:** the 1989 change is applied to
suits filed on or after 1 September 1989. -/
def noticeDaysOn (accrued filed : Day) : Option Nat :=
  (versionOn accrued filed).map fun
    | .v1979 => if date 1989 9 1 ≤ filed then 60 else 30
    | .v1995 => 60

/-- § 17.505(a), contents, under the governing text: "in reasonable detail" dates
from 1989. -/
def aContentsOn (accrued filed : Day) (n : Notice) : Option Bool :=
  (noticeDaysOn accrued filed).map fun d =>
    if d = 30 then n.written && n.statesAmounts else aContents n

/-- § 17.505(a), timing, for notice given on the day `sent`. -/
def aTimelyOn (accrued sent filed : Day) : Option Bool :=
  (noticeDaysOn accrued filed).map fun d => decide (sent.n + d ≤ filed.n)

/-- Whether the statute itself provides for abating the suit, § 17.505(c)–(e).
`some false` says only that the text then in force had no such provision, not
that a court could not abate (*Hines v. Hash* did without one). -/
def statutoryAbatementOn (accrued filed : Day) : Option Bool :=
  (versionOn accrued filed).map (· == .v1995)

/-- Sections the dated rules account for. § 17.505 only in part: see the note
opening this section. -/
def versioned : List (Code × String) := [(.BC, "17.50"), (.BC, "17.505")]

/-- **Boundaries of § 20(b).** Accrual on 1 September 1995 is under the new text
whenever suit is filed; accrual the day before stays under the old if suit is
filed before 1 September 1996. -/
theorem versionOn_boundaries :
    versionOn (date 1995 9 1) (date 1995 9 1) = some .v1995 ∧
    versionOn (date 1995 8 31) (date 1996 8 31) = some .v1979 ∧
    versionOn (date 1995 8 31) (date 1996 9 1) = some .v1995 ∧
    versionOn (date 1979 8 27) (date 1980 1 1) = some .v1979 ∧
    versionOn (date 1979 8 26) (date 1980 1 1) = none := by decide

/-- A claim accrued on or after 1 September 1995 is read by today's rules. -/
theorem dated_rules_current (accrued filed : Day) (h : date 1995 9 1 ≤ accrued)
    (f : Findings) (p g b x : Bool) :
    maxAwardOn accrued filed f = some (maxAward f) ∧
    additionalOn accrued filed f = some (additional f) ∧
    feeAwardsOn accrued filed p g b x = some (feeAwards p g b x) := by
  have hv : versionOn accrued filed = some .v1995 := by simp [versionOn, h]
  simp [maxAwardOn, additionalOn, feeAwardsOn, additional, hv]

/-- **The 1979 ceiling on a knowing finding is three times actual damages**, at
any amount: the *Valencia* arithmetic. -/
theorem max1979_knowing (actual : Cents) (s : MentalState) (h : s ≠ .none) :
    max1979 actual s = 3 * actual := by
  simp [max1979, mandatory1979, discretionary1979, h, Cents] at *; omega

/-- Under the 1979 text the first $1,000 is trebled with no finding at all. -/
theorem max1979_first_thousand (actual : Cents) (s : MentalState) (h : actual ≤ 1_000_00) :
    max1979 actual s = 3 * actual := by
  cases s <;> simp [max1979, mandatory1979, discretionary1979, Cents] at * <;> omega

/-! ### Worked cases under the 1979 text -/

-- $10,500 and a knowing finding: $31,500, the figure *Gunn Infiniti v. O'Byrne* rendered.
example : maxAwardOn (date 1993 6 1) (date 1994 1 1) { economic := 10_500_00, state := .knowing }
    = some 31_500_00 := by decide
-- *Melody Home v. Barnes*, $3,100: $2,000 as of right, $4,200 more at most, $9,300 in all.
example : mandatory1979 3_100_00 = 2_000_00 ∧ discretionary1979 3_100_00 .knowing = 4_200_00 ∧
    max1979 3_100_00 .knowing = 9_300_00 := by decide
-- Bad faith alone: no defendant fees before 1995, fees today.
example : feeAwardsOn (date 1983 3 1) (date 1985 1 1) false false true false = some [] ∧
    feeAwards false false true false = [.defendant] := by decide

namespace CaseLaw

/-- `maxAward`, `maxAwardAdditive`, `discretionary1979`. -/
def multipleIsTotalOrAdditional : OpenQuestion where
  sections := [(.BC, "17.50")]
  question := "In § 17.50(b)(1), is 'not more than three times the amount of' damages a ceiling \
    on the whole award, or on damages added on top of the actual damages? Tony Gullo v. Chapa \
    (Tex. 2006) capped additional damages at three times economic damages; Valencia (Tex. 1985, \
    on the 1979 text) and Gunn Infiniti v. O'Byrne (Tex. 1999) treated three times as the total."
  assumed := "The total, under both texts (`maxAward`, `discretionary1979`); `maxAwardAdditive` \
    is today's text on the other reading."

/-- `maxAward` (knowing case), `knowing_additional`, `mental_anguish_only_trebled_if_intentional`. -/
def knowingAnguishOutsideCeiling : OpenQuestion where
  sections := [(.BC, "17.50")]
  question := "On a knowing finding, § 17.50(b)(1) lets the consumer recover mental anguish and \
    lets the trier of fact award 'not more than three times the amount of economic damages'. \
    Is mental anguish recovered on top of that 3x-economic total, or must the whole award \
    (economic plus mental anguish) stay within it?"
  assumed := "On top: the knowing maximum is 3 x economic + mental anguish (`maxAward`)."

/-- `hMax`, `h_recovers_more`. -/
def hMultipleMentalState : OpenQuestion where
  sections := [(.BC, "17.50")]
  question := "Under § 17.50(h), does the 'total of not more than three times actual damages, \
    in accordance with that subsection' still require a knowing or intentional finding, and is \
    the same 3x total available on a knowing finding as on an intentional one?"
  assumed := "Yes to both: no multiple without a knowing or intentional finding, and 3 x actual \
    damages for either (`hMax`)."

/-- `offerF`, `offerG`. -/
def offerMustBeFiled : OpenQuestion where
  sections := [(.BC, "17.5052")]
  question := "Do the limits of § 17.5052(g) and (h) require that the rejected offer have been \
    filed with the rejection affidavit that (f) says 'may be filed'?"
  assumed := "Yes: only a filed offer reaches the (g) finding, since (k) otherwise keeps an \
    offer out of evidence (`offerF`)."

/-- `offerG`, `maxDamagesAfterOffer`. -/
def offerDamagesFound : OpenQuestion where
  sections := [(.BC, "17.5052")]
  question := "In § 17.5052(g), are 'the damages found by the trier of fact' the economic and \
    mental anguish damages alone, or do they include the additional damages the trier of fact \
    awards under § 17.50(b)(1)?"
  assumed := "Economic and recoverable mental anguish damages alone, as (j) names them \
    (`offerG` compares the tender with `b1Actual`)."

/-- `offerH`, `maxFeesAfterOffer`. -/
def offerFeeLimit : OpenQuestion where
  sections := [(.BC, "17.5052")]
  question := "Does the fee limit of § 17.5052(h) require the (g) damages finding, and when (g) \
    is found but the fee tender was short, may the consumer still recover fees incurred after \
    the rejected offer?"
  assumed := "The limit needs both findings; otherwise fees are as under § 17.50(d), including \
    those incurred after the offer (`offerH`, `maxFeesAfterOffer`)."

/-- `Notice.received`, `aGiven`, `aReceived`, `aSatisfied`. -/
def givingWithoutReceipt : OpenQuestion where
  sections := [(.BC, "17.505")]
  question := "Does a consumer 'give written notice to the person' under § 17.505(a) by sending \
    a proper notice that the person never receives, given that (c) and (d)(1) speak of receipt?"
  assumed := "Yes: giving and receiving are separate facts; (a) is met by giving (`aGiven`), and \
    receipt (`Notice.received`) matters only to (c)."

/-- `dByCourt`. -/
def providedMeansGiven : OpenQuestion where
  sections := [(.BC, "17.505")]
  question := "In § 17.505(d)'s first sentence, is 'notice was not provided as required by this \
    section' about the consumer giving notice under (a), or about the person receiving it?"
  assumed := "Giving: a court abates only when notice was not given as (a) requires \
    (`dByCourt` uses `aGiven`)."

/-- `cApplies`, `cPleaAllowed`, `dAutomatic`, `dByCourt`, `no_damages_no_notice`. -/
def pleaOnlyInB1Suits : OpenQuestion where
  sections := [(.BC, "17.505")]
  question := "Does a plea in abatement under § 17.505(c) lie only in a suit seeking (b)(1) \
    damages, since it refers to notice 'as required by Subsection (a)', or in any suit under \
    the subchapter where (b) does not apply?"
  assumed := "Only in a suit seeking § 17.50(b)(1) damages to which (b) does not apply \
    (`cApplies` = `aRequired`)."

/-- `dAutomatic`, `abatedOn`, `false_plea_abates_zero_days`. -/
def automaticAbatementConditions : OpenQuestion where
  sections := [(.BC, "17.505")]
  question := "Does automatic abatement under § 17.505(d) ('a plea in abatement ... filed under \
    Subsection (c)') require that the plea be filed within (c)'s 30-day window in a suit to which \
    (c) applies, and does it occur on a verified, uncontroverted allegation of non-receipt even \
    if the person did in fact receive notice?"
  assumed := "Yes to both: `dAutomatic` requires `cApplies`, `cTimely`, (d)(1) and (d)(2), and \
    does not check actual receipt."

/-- `dByCourt`, `plea_deadline`. -/
def courtAbatementNeedsTimelyPlea : OpenQuestion where
  sections := [(.BC, "17.505")]
  question := "Can a court abate under § 17.505(d)'s first sentence ('entitled to an abatement \
    because notice was not provided') when no plea was filed within (c)'s 30-day window?"
  assumed := "No: the entitlement comes from a timely plea under (c) (`dByCourt` requires \
    `cTimely`)."

/-- `eEnd`, `runsOn`, `no_complying_notice_no_end`, `complying_notice_ends_abatement_at_once`. -/
def eComplianceMeansContents : OpenQuestion where
  sections := [(.BC, "17.505")]
  question := "In § 17.505(e), does notice 'served in compliance with Subsection (a)' mean a \
    notice with (a)'s contents (written, reasonable detail, amounts), since (a)'s 60-days-before-\
    suit timing cannot be met after suit is filed; and can a pre-suit notice that met (a) serve \
    as that notice?"
  assumed := "Contents only (`eEnd` checks `aContents`); a complying pre-suit notice counts, and \
    with no complying notice the abatement has no end."

/-- `runsOn`, the worked cases at day 184 / 185. -/
def untilSixtiethDayExclusive : OpenQuestion where
  sections := [(.BC, "17.505")]
  question := "Under § 17.505(e), an abatement 'continues until the 60th day after' service: may \
    the suit proceed on that 60th day, or only on the day after?"
  assumed := "On the 60th day: the abatement runs through notice + 59 (`runsOn`)."

/-- `bLimitations`, `b`, `limitations_excuses_notice`. -/
def limitationsImpracticability : OpenQuestion where
  sections := [(.BC, "17.505")]
  question := "Under § 17.505(b), is 60 days' notice 'rendered impracticable by reason of the \
    necessity of filing suit' to beat limitations measured from when the consumer was first \
    able to give notice, or from when the consumer actually set out to sue, so that a consumer \
    who waited until shortly before limitations ran is excused?"
  assumed := "From the first day the consumer could give notice (`Suit.readyDay`); a consumer \
    who delays is not excused (`bLimitations`)."

theorem multipleIsTotalOrAdditional_settled : Settled multipleIsTotalOrAdditional := sorry
theorem knowingAnguishOutsideCeiling_settled : Settled knowingAnguishOutsideCeiling := sorry
theorem hMultipleMentalState_settled : Settled hMultipleMentalState := sorry
theorem offerMustBeFiled_settled : Settled offerMustBeFiled := sorry
theorem offerDamagesFound_settled : Settled offerDamagesFound := sorry
theorem offerFeeLimit_settled : Settled offerFeeLimit := sorry
theorem givingWithoutReceipt_settled : Settled givingWithoutReceipt := sorry
theorem providedMeansGiven_settled : Settled providedMeansGiven := sorry

def pleaOnlyInB1Suits_statute : StatuteAnswer pleaOnlyInB1Suits where
  citation := "Tex. Bus. & Com. Code § 17.505(a), (c)"
  code := .BC
  sect := "17.505"
  words := "A person against whom a suit is pending who does not receive written notice, as required \
    by Subsection (a), may file a plea in abatement"
  holding := "Only in a suit seeking § 17.50(b)(1) damages to which (b) does not apply. The plea lies \
    for lack of notice 'as required by Subsection (a)', and (a) requires notice only as a \
    prerequisite to such a suit. Where none is required, none is missing."
  changed := false

theorem automaticAbatementConditions_settled : Settled automaticAbatementConditions := sorry
theorem courtAbatementNeedsTimelyPlea_settled : Settled courtAbatementNeedsTimelyPlea := sorry
theorem eComplianceMeansContents_settled : Settled eComplianceMeansContents := sorry
theorem untilSixtiethDayExclusive_settled : Settled untilSixtiethDayExclusive := sorry
theorem limitationsImpracticability_settled : Settled limitationsImpracticability := sorry

end CaseLaw

end TxLaw.Rules.BC.DtpaDamagesAndNotice
