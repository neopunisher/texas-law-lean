import TxLaw.Rules.FA.ConservatorshipAndStanding
import TxLaw.Rules.FA.DfpsDismissalDeadline

/-!
# Family Code: which court decides custody, mandatory transfer, and grandparent access

§§ 152.201, 155.201, 153.001 and 153.433, from the official text, current
through 2025, with the sections they turn on.

**Modelled.**
* § 152.201(a)(1)–(4), (b), (c): initial child custody jurisdiction, with "home
  state" and "person acting as a parent" (§ 152.102(7), (13)) and the ground for
  temporary emergency jurisdiction (§ 152.204(a)), which § 152.201(a) excepts
  from its "only if".
* § 155.201(a)–(d): mandatory transfer, with the motion and hearing deadlines of
  § 155.204(a)–(e), (g) and the ten working days of § 155.207(a). Deadlines that
  end on a Saturday, Sunday or legal holiday move on (Gov't Code § 311.014(b)).
* § 153.001(a)–(b): public policy, and the ban on conditioning possession on
  child support.
* § 153.433(a)–(b): grandparent possession or access, with the request and
  affidavit rules of § 153.432, the bar of § 153.434, and where the 2025 text of
  § 153.002(b)–(c) (S.B. 2052, suits pending on or after September 1, 2025),
  for a suit between a parent and a nonparent, pulls against § 153.433(a)(2).

**Not modelled.** § 152.204(b)–(d) (how long an emergency order lasts, and the
courts' duty to communicate); declining a case (§§ 152.206–152.208, taken as
findings); modification and continuing jurisdiction (§§ 152.202, 152.203);
the Indian Child Welfare Act carve-out (§ 152.104(a)) and the human-rights
exception for foreign law (§ 152.105(c)); the law before the 1999 enactment of
chapter 152. The law before H.B. 369 (2019): its changes to §§ 103.001, 155.201
and 155.204 (among them the adoption transfer of § 155.201(a-1)) "apply to a
motion to transfer ... filed on or after" September 1, 2019 (§ 6), and an earlier
motion stays under the former law; no definition here asks for that date.
Discretionary transfer (§ 155.202), transfers out of state
(§ 155.301), and what the clerks send. The duty of a chapter 262 court toward a
divorce court (§ 262.203(c)). The separate nonparent affidavit of § 102.0031
(added 2025), which a grandparent suing against a parent must also meet;
standing to seek conservatorship; how the best interest of the child
(§ 153.002(a)) guides the "may" of § 153.433(a). This is a reading aid, not
legal advice.
-/

namespace TxLaw.Rules.FA.ChildCustodyJurisdiction

open TxLaw.Rules
open TxLaw.Rules.FA.ConservatorshipAndStanding (Proof)
open TxLaw.Rules.FA.DfpsDismissalDeadline (firstMondayAfter)

/-! ## § 152.102: home state and person acting as a parent -/

/-- The child's most recent period of living in a state "with a parent or a
person acting as a parent". "A period of temporary absence of a parent or a
person acting as a parent is part of the period", so such an absence does not
end it. (§ 152.102(7)) -/
structure Stay where
  /-- The first day of it. -/
  came : Day
  /-- The day the child stopped living there; `none` if still living there. -/
  left : Option Day := none
  deriving DecidableEq, Repr

/-- The last day of the stay that counts for a proceeding commenced on `d`. -/
def Stay.lastDay (s : Stay) (d : Day) : Day :=
  match s.left with
  | none => d
  | some l => l.earlier d

/-- § 152.102(7), read as of day `t`: the child lived there "for at least six
consecutive months immediately before" `t`; "In the case of a child less than
six months of age", "from birth". Months are calendar months. -/
def homeStateAsOf (birth came t : Day) : Bool :=
  decide (came ≤ t) &&
    (if t < plusMonths birth 6 then decide (came ≤ birth) else decide (plusMonths came 6 ≤ t))

/-- A person other than a parent, as § 152.102(13) asks about one. -/
structure Caretaker where
  isParent : Bool := false
  /-- (A): "has physical custody of the child". -/
  hasCustodyNow : Bool := false
  /-- (A): a past or present period of physical custody, temporary absences
  included. -/
  custody : Option Stay := none
  /-- (B): "has been awarded legal custody by a court". -/
  awardedLegalCustody : Bool := false
  /-- (B): "claims a right to legal custody under the law of this state". -/
  claimsRight : Bool := false
  deriving Repr

/-- (13)(A), second branch: "has had physical custody for a period of six
consecutive months ... within one year immediately before the commencement". -/
def sixMonthsWithinYear (s : Stay) (commencement : Day) : Bool :=
  decide (plusMonths (s.came.later (minusMonths commencement 12)) 6 ≤ s.lastDay commencement)

/-- § 152.102(13): "Person acting as a parent". -/
def actsAsParent (c : Caretaker) (commencement : Day) : Bool :=
  !c.isParent && (c.hasCustodyNow || c.custody.any (sixMonthsWithinYear · commencement)) &&
    (c.awardedLegalCustody || c.claimsRight)

#guard actsAsParent { hasCustodyNow := true, claimsRight := true } (date 2026 6 1)
#guard !actsAsParent { hasCustodyNow := true } (date 2026 6 1)
#guard actsAsParent
  { custody := some ⟨date 2025 1 1, some (date 2025 12 1)⟩, awardedLegalCustody := true }
  (date 2026 6 1)
#guard !actsAsParent
  { custody := some ⟨date 2025 1 1, some (date 2025 11 30)⟩, awardedLegalCustody := true }
  (date 2026 6 1)

/-! ## § 152.201: initial child custody jurisdiction -/

/-- The sections a court may decline under. -/
inductive DeclineGround where
  /-- § 152.207, inconvenient forum. -/
  | inconvenientForum
  /-- § 152.208, unjustifiable conduct. -/
  | unjustifiableConduct
  | other
  deriving DecidableEq, Repr

structure Declined where
  ground : DeclineGround
  /-- The state the court called "the more appropriate forum". -/
  favors : String
  deriving DecidableEq, Repr

/-- What § 152.201 asks about one state. A foreign country (§ 152.105(a)) or a
tribe (§ 152.104(b)) is treated as a state. -/
structure StateFacts where
  name : String
  stay : Option Stay := none
  /-- The child is in the state when the proceeding commences. -/
  childPresent : Bool := false
  /-- "a parent or person acting as a parent continues to live in this state" -/
  parentLivesThere : Bool := false
  /-- (2)(A): the child has "a significant connection with this state other than
  mere physical presence". -/
  childConnected : Bool := false
  /-- (2)(A): at least one of the child's parents has one. -/
  parentConnected : Bool := false
  /-- (2)(A): a person acting as a parent has one. -/
  actingParentConnected : Bool := false
  /-- (2)(B): "substantial evidence is available in this state concerning the
  child's care, protection, training, and personal relationships". -/
  substantialEvidence : Bool := false
  /-- A court of this state declined to exercise jurisdiction. -/
  declined : Option Declined := none
  deriving Repr

structure CustodyCase where
  birth : Day
  /-- "Commencement" is "the filing of the first pleading" (§ 152.102(5)). -/
  commencement : Day
  /-- Every state with a possible claim. -/
  states : List StateFacts
  deriving Repr

def others (c : CustodyCase) (s : StateFacts) : List StateFacts :=
  c.states.filter (·.name != s.name)

/-- "this state is the home state of the child on the date of the commencement". -/
def isHomeState (c : CustodyCase) (s : StateFacts) : Bool :=
  s.stay.any fun t =>
    decide (c.commencement ≤ t.lastDay c.commencement) &&
      homeStateAsOf c.birth t.came c.commencement

/-- "was the home state of the child within six months before the commencement".
A choice: the day six months before counts (`CaseLaw.boundaryDayTwoHomeStates`). -/
def wasHomeStateWithinSixMonths (c : CustodyCase) (s : StateFacts) : Bool :=
  s.stay.any fun t =>
    decide (minusMonths c.commencement 6 ≤ t.lastDay c.commencement) &&
      homeStateAsOf c.birth t.came (t.lastDay c.commencement)

/-- § 152.201(a)(1). The child's absence and the parent who stays qualify only
the look-back branch. -/
def s152_201_a1 (c : CustodyCase) (s : StateFacts) : Bool :=
  isHomeState c s ||
    (wasHomeStateWithinSixMonths c s && !s.childPresent && s.parentLivesThere)

/-- Court `o` declined "on the ground that this state is the more appropriate
forum under Section 152.207 or 152.208", where "this state" is `s`. -/
def declinedFor (o s : StateFacts) : Bool :=
  o.declined.any fun d => d.ground != .other && d.favors == s.name

/-- (a)(2)(A): "the child and the child's parents, or the child and at least one
parent or a person acting as a parent". -/
def s152_201_a2A (s : StateFacts) : Bool :=
  s.childConnected && (s.parentConnected || s.actingParentConnected)

/-- § 152.201(a)(2). The "and:" reaches both openings, so (A) and (B) are needed
after a home state declines too. A choice: "the home state of the child" is the
home state § 152.102(7) defines, not one that only was within six months
(`CaseLaw.declinedHomeStateIsCurrent`). -/
def s152_201_a2 (c : CustodyCase) (s : StateFacts) : Bool :=
  (!(others c s).any (s152_201_a1 c) ||
      (others c s).any (fun o => isHomeState c o && declinedFor o s)) &&
    s152_201_a2A s && s.substantialEvidence

/-- § 152.201(a)(3): "all courts having jurisdiction under Subdivision (1) or
(2) have declined". A choice: there must be at least one such court; an empty
"all" gives nothing (`CaseLaw.allDeclinedNeedsACourt`). -/
def s152_201_a3 (c : CustodyCase) (s : StateFacts) : Bool :=
  let courts := (others c s).filter fun o => s152_201_a1 c o || s152_201_a2 c o
  !courts.isEmpty && courts.all (declinedFor · s)

/-- § 152.201(a)(4): "no court of any other state would have jurisdiction under
the criteria specified in Subdivision (1), (2), or (3)". -/
def s152_201_a4 (c : CustodyCase) (s : StateFacts) : Bool :=
  (others c s).all fun o => !(s152_201_a1 c o || s152_201_a2 c o || s152_201_a3 c o)

/-- § 152.201(a), "only if" (1), (2), (3) or (4), for the court of state `s`.
Temporary emergency jurisdiction, the "Except as otherwise provided" clause, is
joined to it in `mayMakeInitialDetermination`. -/
def initialJurisdiction (c : CustodyCase) (s : StateFacts) : Bool :=
  s152_201_a1 c s || s152_201_a2 c s || s152_201_a3 c s || s152_201_a4 c s

/-- Who is "subjected to or threatened with mistreatment or abuse". -/
inductive Endangered where
  | child | sibling | parent
  deriving DecidableEq, Repr

/-- § 152.204(a): "temporary emergency jurisdiction if the child is present in
this state and the child has been abandoned or it is necessary in an emergency
to protect the child because the child, or a sibling or parent of the child, is
subjected to or threatened with mistreatment or abuse". -/
def temporaryEmergency (childPresent abandoned necessaryInEmergency : Bool)
    (mistreated : Option Endangered) : Bool :=
  childPresent && (abandoned || (necessaryInEmergency && mistreated.isSome))

/-- § 152.201(a)–(c). (a) applies "Except as otherwise provided in Section
152.204", so a court with temporary emergency jurisdiction may also act; what it
then orders is temporary in the way § 152.204(b)–(c) say (not modelled). (b):
"Subsection (a) is the exclusive jurisdictional basis"; (c): "Physical presence
of, or personal jurisdiction over, a party or a child is not necessary or
sufficient". The last two arguments are therefore not read; the child's presence
matters to § 152.204 through `s.childPresent`. -/
def mayMakeInitialDetermination (c : CustodyCase) (s : StateFacts)
    (abandoned necessaryInEmergency : Bool) (mistreated : Option Endangered)
    (_physicalPresence _personalJurisdiction : Bool) : Bool :=
  initialJurisdiction c s ||
    temporaryEmergency s.childPresent abandoned necessaryInEmergency mistreated

/-! ## § 155.201: mandatory transfer -/

/-- The court of continuing, exclusive jurisdiction. -/
structure CcjCourt where
  court : String
  county : String
  deriving DecidableEq, Repr

/-- A suit filed somewhere else. -/
structure OtherSuit where
  court : String
  county : String
  /-- (a): "a suit for dissolution of the marriage of the child's parents". -/
  dissolutionOfParentsMarriage : Bool := false
  /-- (a-1): "a suit in which adoption of a child is requested". -/
  adoptionRequested : Bool := false
  pending : Bool := true
  deriving DecidableEq, Repr

structure SuitMotion where
  /-- The suit the motion shows. -/
  suit : OtherSuit
  /-- "requesting a transfer to that court" -/
  requestsTransfer : Bool := true
  /-- § 155.204(a): "a certification that all other parties, including the
  attorney general, if applicable, have been informed". -/
  certifiesOthersInformed : Bool := true
  deriving DecidableEq, Repr

/-- § 155.201(a-2): the motion "must comply with the requirements of Section
155.204(a)". It "may be filed at any time", so no date is asked. -/
def s155_201_a2 (m : SuitMotion) : Bool := m.certifiesOthersInformed

/-- § 155.201(a): the court the proceeding must go to, if the subsection applies. -/
def s155_201_a (ccj : CcjCourt) (m : SuitMotion) : Option String :=
  if m.suit.court != ccj.court && m.suit.dissolutionOfParentsMarriage && m.suit.pending &&
      m.requestsTransfer && s155_201_a2 m then some m.suit.court else none

/-- § 155.201(a-1): an adoption suit "in another court located in the county in
which the child resides as provided by Section 103.001". `childCounty` is that
county. -/
def s155_201_a1 (ccj : CcjCourt) (childCounty : String) (m : SuitMotion) : Option String :=
  if m.suit.court != ccj.court && m.suit.adoptionRequested && m.suit.county == childCounty &&
      m.suit.pending && m.requestsTransfer && s155_201_a2 m then some m.suit.court else none

/-- Who moves to transfer, with what § 155.204(b) asks about them. -/
inductive Movant where
  /-- "a petitioner or movant", whose initial pleadings were filed on that day. -/
  | petitionerOrMovant (initialPleadings : Day)
  /-- "another party": the "date of service of citation or notice of the suit",
  any hearing, and, for a motion filed on the hearing day, whether it came
  before the hearing began. -/
  | otherParty (served : Day) (hearing : Option Day) (beforeHearingBegan : Bool)
  /-- A suit under chapter 262 (§ 262.203(b)). -/
  | chapter262 (casePending : Bool)
  deriving DecidableEq, Repr

def closedDay (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- "the first Monday after the 20th day after" an event, moved past a holiday. -/
def mondayDeadline (holiday : Holidays) (event : Day) : Day :=
  (firstMondayAfter (event.plus 20)).rollPast (closedDay holiday)

/-- § 155.204(b) and § 262.203(b): is a motion under § 155.201(b) timely? A
choice: "at the time the initial pleadings are filed" is the same day
(`CaseLaw.atTheTimeOfThePleadings`). -/
def timely (holiday : Holidays) (who : Movant) (filed : Day) : Bool :=
  match who with
  | .petitionerOrMovant p => decide (filed ≤ p) && decide (p ≤ filed)
  | .otherParty served hearing before =>
    decide (filed ≤ mondayDeadline holiday served) &&
      (match hearing with
       | none => true
       | some h => decide (filed < h) || (decide (filed ≤ h) && before))
  | .chapter262 pending => pending

inductive FilingKind where
  | suitToModify | motionToEnforce | other
  deriving DecidableEq, Repr

structure CountyMotion where
  /-- What was filed in the court of continuing, exclusive jurisdiction. -/
  filing : FilingKind
  /-- The day it was filed. -/
  commenced : Day
  who : Movant
  motionFiled : Day
  /-- The county where the child's principal residence is (§ 155.203). -/
  childCounty : String
  inTexas : Bool := true
  /-- Since when; broken periods count (§ 155.203). -/
  residedSince : Day
  /-- (c): when an earlier suit to modify or motion to enforce, still pending,
  was filed. -/
  earlierPendingFiled : Option Day := none
  deriving Repr

/-- (b): "to another county in this state if the child has resided in the other
county for six months or longer", measured on day `d`: for (b), the day the
suit or motion is filed (§§ 155.202(a), 155.203 count to commencement). -/
def countyGround (ccj : CcjCourt) (m : CountyMotion) (d : Day) : Bool :=
  m.childCounty != ccj.county && m.inTexas && decide (plusMonths m.residedSince 6 ≤ d)

/-- § 155.201(c): with an earlier one pending, only "if the court could have
transferred the proceeding at the time the first motion or suit was filed". A
choice: "could have" asks for the residence ground then, not a timely motion
then (`CaseLaw.couldHaveTransferred`). Another: (c) says the court "may
transfer", but once the condition is met the transfer is treated as the "shall"
of (b) (`CaseLaw.subsequentSuitStillMandatory`). -/
def s155_201_c (ccj : CcjCourt) (m : CountyMotion) : Bool :=
  m.earlierPendingFiled.all (countyGround ccj m)

/-- § 155.201(b), limited by (c): the county the proceeding must go to. -/
def s155_201_b (holiday : Holidays) (ccj : CcjCourt) (m : CountyMotion) : Option String :=
  if m.filing != .other && timely holiday m.who m.motionFiled &&
      countyGround ccj m m.commenced && s155_201_c ccj m then some m.childCounty else none

/-- The three orders § 262.203(a) provides for. -/
inductive Ch262Order where
  /-- (a)(1): to the court of continuing, exclusive jurisdiction. -/
  | toContinuingCourt
  /-- (a)(2): "transfer of the suit from the court of continuing, exclusive
  jurisdiction". -/
  | fromContinuingCourt
  /-- (a)(3): to the court of proper venue. -/
  | toVenue
  deriving DecidableEq, Repr

/-- § 155.201(d) with §§ 155.204(i) and 155.207(a): on notice of an (a)(2)
order, the last day to send the files, "the 10th working day after the date an
order of transfer is signed". Two choices: a working day is a weekday that is
not a holiday (`CaseLaw.workingDay`), and the count runs from the chapter 262
court's signature, whenever notice arrives (`CaseLaw.clockFromSigning`). -/
def s155_201_d (holiday : Holidays) (order : Ch262Order) (noticeReceived : Bool)
    (signed : Day) : Option Day :=
  if order == .fromContinuingCourt && noticeReceived then
    some (plusBusinessDays holiday signed 10)
  else none

/-! ### The "time required by Section 155.204" -/

/-- § 155.204(d): a controverting affidavit is due "On or before the first
Monday after the 20th day after the date of notice of a motion to transfer is
served". -/
def controvertDeadline (holiday : Holidays) (noticeServed : Day) : Day :=
  mondayDeadline holiday noticeServed

/-- § 155.204(c): with no affidavit in time, transfer "not later than the 21st
day after the final date of the period allowed". -/
def s155_204_c (holiday : Holidays) (noticeServed : Day) : Day :=
  ((controvertDeadline holiday noticeServed).plus 21).rollPast (closedDay holiday)

/-- § 155.204(e): notice of the hearing "not less than 10 days before" it. -/
def s155_204_e (noticeDay hearing : Day) : Bool := decide (noticeDay.plus 10 ≤ hearing)

/-- § 155.204(g): "not later than the 21st day after the date the hearing is
concluded". -/
def s155_204_g (holiday : Holidays) (concluded : Day) : Day :=
  (concluded.plus 21).rollPast (closedDay holiday)

structure Contest where
  noticeServed : Day
  affidavitFiled : Option Day := none
  hearingConcluded : Option Day := none
  /-- (g): the court finds "that grounds for the transfer exist". -/
  groundsFound : Bool := false
  deriving Repr

/-- The last day to transfer on a timely motion under (a), (a-1) or (b); `none`
while a contested motion is undecided, or once it is decided against transfer. -/
def transferBy (holiday : Holidays) (c : Contest) : Option Day :=
  if c.affidavitFiled.any (· ≤ controvertDeadline holiday c.noticeServed) then
    match c.hearingConcluded with
    | some h => if c.groundsFound then some (s155_204_g holiday h) else none
    | none => none
  else some (s155_204_c holiday c.noticeServed)

/-- Where a "shall transfer" points. -/
inductive Destination where
  | court (name : String)
  | county (name : String)
  deriving DecidableEq, Repr

/-- Every place (a), (a-1) and (b) say the proceeding "shall" go. -/
def mandates (holiday : Holidays) (ccj : CcjCourt) (childCounty103 : String)
    (divorce adoption : Option SuitMotion) (county : Option CountyMotion) : List Destination :=
  ((divorce.bind (s155_201_a ccj)).map .court).toList ++
  ((adoption.bind (s155_201_a1 ccj childCounty103)).map .court).toList ++
  ((county.bind (s155_201_b holiday ccj)).map .county).toList

/-- One destination. A choice: when more than one applies, the divorce court,
then the adoption court, then the county (`CaseLaw.divorceAndCountyBoth`). -/
def mandatedTransfer (holiday : Holidays) (ccj : CcjCourt) (childCounty103 : String)
    (divorce adoption : Option SuitMotion) (county : Option CountyMotion) : Option Destination :=
  (mandates holiday ccj childCounty103 divorce adoption county).head?

/-! ## § 153.001: public policy -/

/-- (a)(1): "frequent and continuing contact with parents who have shown the
ability to act in the best interest of the child". -/
def s153_001_a1Reaches (parentHasShownAbility : Bool) : Bool := parentHasShownAbility

/-- (a)(2): "a safe, stable, and nonviolent environment for the child", with no
condition. -/
def s153_001_a2Reaches : Bool := true

/-- (a)(3): sharing rights and duties "after the parents have separated or
dissolved their marriage". -/
def s153_001_a3Reaches (separated dissolved : Bool) : Bool := separated || dissolved

inductive RightGiven where
  | possession | access | other
  deriving DecidableEq, Repr

inductive OrderCondition where
  | none | paymentOfChildSupport | other
  deriving DecidableEq, Repr

/-- One term of a proposed order. -/
structure OrderTerm where
  holderIsConservator : Bool
  right : RightGiven
  condition : OrderCondition
  deriving DecidableEq, Repr

/-- (b): "A court may not render an order that conditions the right of a
conservator to possession of or access to a child on the payment of child
support." -/
def s153_001_b (t : OrderTerm) : Bool :=
  !(t.holderIsConservator && (t.right == .possession || t.right == .access) &&
    t.condition == .paymentOfChildSupport)

/-! ## §§ 153.432–153.434: a grandparent's possession or access -/

inductive GrandparentTie where
  | biological | adoptive | other
  deriving DecidableEq, Repr

/-- Who an affidavit of waiver or relinquishment names as managing conservator. -/
inductive Designee where
  | dfps | childPlacingAgency | stepparent | otherPerson | nobody
  deriving DecidableEq, Repr

/-- "the Department of Family and Protective Services, a licensed child-placing
agency, or a person other than the child's stepparent". -/
def Designee.qualifies : Designee → Bool
  | .dfps | .childPlacingAgency | .otherPerson => true
  | .stepparent | .nobody => false

/-- One biological or adoptive parent of the grandchild. -/
structure ChildParent where
  biological : Bool := true
  dead : Bool := false
  rightsTerminated : Bool := false
  /-- § 153.434(1)(C): the designee in an executed affidavit of waiver of
  interest or of relinquishment; `none` if neither was executed. -/
  affidavit : Option Designee := none
  deriving DecidableEq, Repr

inductive Adopter where
  | stepparent | otherPerson
  deriving DecidableEq, Repr

/-- § 153.434(1)(A)–(C). A choice: "and the affidavit designates" reaches both
kinds of affidavit (`CaseLaw.waiverDesignation`). -/
def s153_434_1 (p : ChildParent) : Bool :=
  p.dead || p.rightsTerminated || p.affidavit.any Designee.qualifies

/-- § 153.434: may not request if "each of the biological parents" is in (1)
and (2) the grandchild "has been adopted, or is the subject of a pending suit
for adoption, by a person other than the child's stepparent". `parents` must
list both biological parents. -/
def s153_434_bars (parents : List ChildParent) (adoptedOrPendingBy : Option Adopter) : Bool :=
  (parents.filter (·.biological)).all s153_434_1 && adoptedOrPendingBy == some .otherPerson

/-- § 153.432(a)–(c): a biological or adoptive grandparent; an affidavit with
the impairment allegation and supporting facts, "sufficient to support the
relief" if true. Otherwise "The court shall deny the relief sought and dismiss
the suit". -/
def s153_432 (tie : GrandparentTie) (affidavitAttached allegesImpairment factsSufficient : Bool) :
    Bool :=
  tie != .other && affidavitAttached && allegesImpairment && factsSufficient

/-- A stretch in "jail or prison". -/
structure Confinement where
  start : Day
  release : Option Day := none
  deriving DecidableEq, Repr

/-- (a)(3)(A): "has been incarcerated in jail or prison during the three-month
period preceding the filing of the petition". A choice: at any time in the
period, not throughout it (`CaseLaw.incarceratedAnyTime`). -/
def s153_433_a3A (stints : List Confinement) (filed : Day) : Bool :=
  stints.any fun s =>
    decide (s.start < filed) && s.release.all (fun r => decide (minusMonths filed 3 ≤ r))

/-- The other reading: confined for the whole of the three months. -/
def incarceratedThroughout (stints : List Confinement) (filed : Day) : Bool :=
  stints.any fun s =>
    decide (s.start ≤ minusMonths filed 3) && s.release.all (fun r => decide (filed ≤ r.plus 1))

/-- The grandparent's own child, who is a parent of the grandchild, as things
stand when the relief is requested (`CaseLaw.statusAtFiling`). -/
structure LinkParent where
  confinements : List Confinement := []
  /-- (B): "has been found by a court to be incompetent". -/
  foundIncompetent : Bool := false
  dead : Bool := false
  actualPossession : Bool := false
  actualAccess : Bool := false
  courtOrderedPossession : Bool := false
  courtOrderedAccess : Bool := false
  rightsTerminated : Bool := false
  deriving Repr

/-- (D): "does not have actual or court-ordered possession of or access to the
child": none of the four. -/
def s153_433_a3D (p : LinkParent) : Bool :=
  !(p.actualPossession || p.actualAccess || p.courtOrderedPossession || p.courtOrderedAccess)

/-- (a)(3): "is a parent of a parent of the child and that parent" meets (A),
(B), (C) or (D). `none`: the grandparent's child is not a parent of this child.
A choice: a child of the grandparent whose rights were terminated still counts
as "a parent", though § 101.024(a) leaves such a person out of the word
(`CaseLaw.terminatedLinkParent`). -/
def s153_433_a3 (link : Option LinkParent) (filed : Day) : Bool :=
  link.any fun p =>
    s153_433_a3A p.confinements filed || p.foundIncompetent || p.dead || s153_433_a3D p

/-- (a)(1): "at least one biological or adoptive parent of the child has not had
that parent's parental rights terminated". A choice: a parent who has died
without termination still counts (`CaseLaw.deadParentCounts`). -/
def s153_433_a1 (parents : List ChildParent) : Bool := parents.any (!·.rightsTerminated)

/-- (a)(2): the presumption is overcome "by a preponderance of the evidence";
`proof` is how strongly it is shown that denial "would significantly impair the
child's physical health or emotional well-being". A choice: this stays the
standard although § 153.002(c), as amended in 2025, asks a nonparent in a suit
with a parent for clear and convincing evidence (and § 156.008(1) does so in a
modification suit),
because § 153.433 is the special provision (Gov't Code § 311.026(b))
(`CaseLaw.grandparentStandardAfter2025`). -/
def s153_433_a2 (proof : Proof) : Bool := proof != .none

/-- S.B. 2052 reaches a suit "pending in a trial court on or after" September 1,
2025 "or filed on or after that date". `lastPending` is the last day the suit
was pending in the trial court. -/
def sb2052Applies (lastPending : Day) : Bool := decide (date 2025 9 1 ≤ lastPending)

/-- The other reading of (a)(2): § 153.002(c) controls where S.B. 2052 reaches,
in the suits it speaks of, "a suit between a parent and a nonparent". -/
def standardIfGeneralRuleControls (proof : Proof) (lastPending : Day)
    (parentAndNonparent : Bool) : Bool :=
  if sb2052Applies lastPending && parentAndNonparent then
    FA.ConservatorshipAndStanding.nonparentOvercomes proof
  else s153_433_a2 proof

structure AccessRequest where
  /-- The day the petition was filed, when "the relief is requested". -/
  filed : Day
  tie : GrandparentTie := .biological
  parents : List ChildParent
  proof : Proof := .none
  link : Option LinkParent := none
  deriving Repr

/-- § 153.433(a): "The court may order reasonable possession of or access to a
grandchild by a grandparent if" (1), (2) and (3). It is "may": meeting them
does not require an order. -/
def s153_433_a (r : AccessRequest) : Bool :=
  r.tie != .other && s153_433_a1 r.parents && s153_433_a2 r.proof &&
    s153_433_a3 r.link r.filed

/-- (a) with the gates of §§ 153.432(c) and 153.434. -/
def reliefAvailable (r : AccessRequest) (affidavitAttached allegesImpairment factsSufficient : Bool)
    (adoptedOrPendingBy : Option Adopter) : Bool :=
  s153_432 r.tie affidavitAttached allegesImpairment factsSufficient &&
    !s153_434_bars r.parents adoptedOrPendingBy && s153_433_a r

/-- What the order states "with specificity". -/
structure OrderStates where
  /-- (b)(1). -/
  parentNotTerminated : Bool := false
  /-- (b)(2). -/
  presumptionOvercome : Bool := false
  /-- (b)(3), with the (A)–(D) fact. -/
  grandparentAndParentGround : Bool := false
  deriving DecidableEq, Repr

/-- § 153.433(b): an order granting a grandparent possession or access "rendered
over a parent's objections" must state all three. -/
def s153_433_b (grants overObjection : Bool) (o : OrderStates) : Bool :=
  !(grants && overObjection) ||
    (o.parentNotTerminated && o.presumptionOvercome && o.grandparentAndParentGround)

/-- (b) together with § 153.002(c)(1)–(2), which since September 1, 2025 asks
an order granting a nonparent relief "In a suit between a parent and a
nonparent" for "the specific facts" and "the extent" the presumption was
overcome. These add to (b) and do not conflict with it. -/
def orderSufficient (grants overObjection : Bool) (o : OrderStates)
    (lastPending : Day) (parentAndNonparent statesFacts statesExtent : Bool) : Bool :=
  s153_433_b grants overObjection o &&
    (!(sb2052Applies lastPending && parentAndNonparent) ||
      FA.ConservatorshipAndStanding.orderComplete grants statesFacts statesExtent)

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.FA, "152.201"), (.FA, "152.102"), (.FA, "152.104"), (.FA, "152.105"), (.FA, "152.204"),
   (.FA, "152.207"), (.FA, "152.208"), (.FA, "155.201"), (.FA, "155.203"), (.FA, "155.204"),
   (.FA, "155.207"), (.FA, "262.203"), (.FA, "103.001"), (.FA, "6.407"), (.FA, "153.001"),
   (.FA, "153.002"), (.FA, "153.432"), (.FA, "153.433"), (.FA, "153.434"), (.FA, "101.024"),
   (.FA, "161.206"), (.FA, "156.008"), (.FA, "102.0031"), (.FA, "155.202"), (.GV, "311.014"),
   (.GV, "311.026")]

#guard citesExist cites

/-! ### Jurisdiction -/

/-- **No gap:** whatever the facts, some listed state has initial jurisdiction,
because (a)(4) catches the case where none has it under (1)–(3). -/
theorem some_state_has_jurisdiction (c : CustodyCase) (h : c.states ≠ []) :
    ∃ s ∈ c.states, initialJurisdiction c s = true := by
  by_cases hx : ∃ s ∈ c.states,
      (s152_201_a1 c s || s152_201_a2 c s || s152_201_a3 c s) = true
  · obtain ⟨s, hs, h'⟩ := hx
    refine ⟨s, hs, ?_⟩
    simp only [initialJurisdiction, h', Bool.true_or]
  · obtain ⟨s, hs⟩ := List.exists_mem_of_ne_nil _ h
    refine ⟨s, hs, ?_⟩
    have h4 : s152_201_a4 c s = true := by
      unfold s152_201_a4
      rw [List.all_eq_true]
      intro o ho
      have ho' := (List.mem_filter.mp ho).1
      cases hh : (s152_201_a1 c o || s152_201_a2 c o || s152_201_a3 c o)
      · rfl
      · exact absurd ⟨o, ho', hh⟩ hx
    simp only [initialJurisdiction, h4, Bool.or_true]

/-- **Home state priority:** while another state has jurisdiction under (a)(1)
and no court has declined in this state's favor, this state has it only if it
too qualifies under (a)(1). -/
theorem home_state_priority (c : CustodyCase) (s o : StateFacts) (ho : o ∈ c.states)
    (hne : o.name ≠ s.name) (h1 : s152_201_a1 c o = true)
    (hnd : ∀ x ∈ c.states, declinedFor x s = false) :
    initialJurisdiction c s = s152_201_a1 c s := by
  have hm : o ∈ others c s := List.mem_filter.mpr ⟨ho, by simp [hne]⟩
  have h2 : s152_201_a2 c s = false := by
    have hany : (others c s).any (s152_201_a1 c) = true := List.any_eq_true.mpr ⟨o, hm, h1⟩
    have hdec : (others c s).any (fun x => isHomeState c x && declinedFor x s) = false := by
      rw [List.any_eq_false]
      intro x hx
      simp [hnd x (List.mem_filter.mp hx).1]
    simp [s152_201_a2, hany, hdec]
  have h3 : s152_201_a3 c s = false := by
    have hc : o ∈ (others c s).filter fun x => s152_201_a1 c x || s152_201_a2 c x :=
      List.mem_filter.mpr ⟨hm, by simp [h1]⟩
    have hall : ((others c s).filter fun x => s152_201_a1 c x || s152_201_a2 c x).all
        (declinedFor · s) = false := by
      rw [List.all_eq_false]
      exact ⟨o, hc, by simp [hnd o ho]⟩
    simp only [s152_201_a3, hall, Bool.and_false]
  have h4 : s152_201_a4 c s = false := by
    unfold s152_201_a4
    rw [List.all_eq_false]
    exact ⟨o, hm, by simp [h1]⟩
  simp only [initialJurisdiction, h2, h3, h4, Bool.or_false]

/-- **(c):** a party's presence and personal jurisdiction change nothing. -/
theorem presence_irrelevant (c : CustodyCase) (s : StateFacts) (a n : Bool)
    (m : Option Endangered) (p q p' q' : Bool) :
    mayMakeInitialDetermination c s a n m p q =
      mayMakeInitialDetermination c s a n m p' q' := rfl

/-- The exception of § 152.204 needs the child in the state: without that, (a)
is all there is. -/
theorem no_emergency_without_presence (c : CustodyCase) (s : StateFacts) (a n : Bool)
    (m : Option Endangered) (p q : Bool) (h : s.childPresent = false) :
    mayMakeInitialDetermination c s a n m p q = initialJurisdiction c s := by
  simp [mayMakeInitialDetermination, temporaryEmergency, h]

/-- The first opening of (a)(2)(A), "the child and the child's parents", adds
nothing: it already has "at least one parent". -/
theorem both_parents_branch_subsumed (s : StateFacts) (hc : s.childConnected = true)
    (hp : s.parentConnected = true) : s152_201_a2A s = true := by
  simp [s152_201_a2A, hc, hp]

/-- A child born in 2020 who moved from Oklahoma to Texas on 1 January 2026,
one parent staying behind. -/
def oklahoma : StateFacts :=
  { name := "OK", stay := some ⟨date 2020 3 1, some (date 2026 1 1)⟩, parentLivesThere := true }
def texas : StateFacts :=
  { name := "TX", stay := some ⟨date 2026 1 1, none⟩, childPresent := true,
    parentLivesThere := true, childConnected := true, parentConnected := true,
    substantialEvidence := true }
def moved (filed : Day) : CustodyCase :=
  { birth := date 2020 3 1, commencement := filed, states := [oklahoma, texas] }

/-- Four months after the move only Oklahoma has jurisdiction. -/
example : initialJurisdiction (moved (date 2026 5 1)) oklahoma = true ∧
    initialJurisdiction (moved (date 2026 5 1)) texas = false := by decide

/-- After more than six months only Texas does. -/
example : initialJurisdiction (moved (date 2026 7 2)) oklahoma = false ∧
    initialJurisdiction (moved (date 2026 7 2)) texas = true := by decide

/-- **Two answers:** on the day exactly six months after the move, Texas is the
home state and Oklahoma "was the home state of the child within six months". -/
theorem two_states_on_the_boundary_day :
    s152_201_a1 (moved (date 2026 7 1)) oklahoma = true ∧
    s152_201_a1 (moved (date 2026 7 1)) texas = true := by decide

/-- Four months after the move Texas has no jurisdiction under (a), but may act
for an abandoned child who is here. -/
example :
    mayMakeInitialDetermination (moved (date 2026 5 1)) texas true false none true true = true ∧
    mayMakeInitialDetermination (moved (date 2026 5 1)) texas false false none true true = false := by
  decide

/-- If Oklahoma declines under § 152.207 in Texas's favor, Texas may act early. -/
example : initialJurisdiction
    { moved (date 2026 5 1) with
      states := [{ oklahoma with declined := some ⟨.inconvenientForum, "TX"⟩ }, texas] }
    texas = true := by decide

/-- A four-month-old who has lived in Texas from birth has Texas as home state. -/
example : isHomeState
    { birth := date 2026 1 1, commencement := date 2026 5 1, states := [] }
    { name := "TX", stay := some ⟨date 2026 1 1, none⟩ } = true := by decide

/-- One born elsewhere and brought here a month later has none. -/
example : isHomeState
    { birth := date 2026 1 1, commencement := date 2026 5 1, states := [] }
    { name := "TX", stay := some ⟨date 2026 2 1, none⟩ } = false := by decide

example : temporaryEmergency true false true (some .sibling) = true ∧
    temporaryEmergency false true true (some .child) = false ∧
    temporaryEmergency true true false none = true := by decide

/-! ### Transfer -/

def bexar : CcjCourt := { court := "225th", county := "Bexar" }

def divorceInHarris : SuitMotion :=
  { suit := { court := "308th", county := "Harris", dissolutionOfParentsMarriage := true } }

def movedToTravis : CountyMotion :=
  { filing := .suitToModify, commenced := date 2026 7 1,
    who := .petitionerOrMovant (date 2026 7 1), motionFiled := date 2026 7 1,
    childCounty := "Travis", residedSince := date 2026 1 1 }

example : s155_201_a bexar divorceInHarris = some "308th" := by decide
example : s155_201_a bexar { divorceInHarris with certifiesOthersInformed := false } = none := by
  decide

/-- Six months "or longer": exactly six is enough, a day less is not. -/
example : s155_201_b noHolidays bexar movedToTravis = some "Travis" := by decide
example : s155_201_b noHolidays bexar { movedToTravis with residedSince := date 2026 1 2 } = none :=
  by decide

/-- (c): an earlier suit filed before the six months had run blocks it. -/
example : s155_201_b noHolidays bexar
    { movedToTravis with earlierPendingFiled := some (date 2026 5 1) } = none := by decide

/-- An adoption suit filed where the petitioners live (§ 103.001(b) allows it),
not where the child resides, does not force a transfer. -/
theorem adoption_elsewhere_not_mandatory (ccj : CcjCourt) (childCounty : String) (m : SuitMotion)
    (h : m.suit.county ≠ childCounty) : s155_201_a1 ccj childCounty m = none := by
  simp [s155_201_a1, h]

/-- **Two answers:** with a divorce pending in Harris County and the child six
months in Travis, (a) and (b) each say "shall transfer", to different places. -/
theorem two_mandates :
    mandates noHolidays bexar "Travis" (some divorceInHarris) none (some movedToTravis) =
      [.court "308th", .county "Travis"] := by decide

/-- Notice served Monday 1 June 2026: day 20 is Sunday 21 June, so the
affidavit is due Monday the 22nd, and an uncontested transfer by 13 July. -/
example : controvertDeadline noHolidays (date 2026 6 1) = date 2026 6 22 ∧
    s155_204_c noHolidays (date 2026 6 1) = date 2026 7 13 := by decide

/-- A day 20 that is itself a Monday gives the Monday a week later. -/
example : mondayDeadline noHolidays (date 2026 6 2) = date 2026 6 29 := by decide

example : timely noHolidays (.otherParty (date 2026 6 1) (some (date 2026 6 10)) false)
      (date 2026 6 10) = false ∧
    timely noHolidays (.otherParty (date 2026 6 1) (some (date 2026 6 10)) true)
      (date 2026 6 10) = true ∧
    timely noHolidays (.otherParty (date 2026 6 1) none false) (date 2026 6 23) = false := by decide

example : transferBy noHolidays
      { noticeServed := date 2026 6 1, affidavitFiled := some (date 2026 6 22),
        hearingConcluded := some (date 2026 7 6), groundsFound := true } = some (date 2026 7 27) ∧
    transferBy noHolidays
      { noticeServed := date 2026 6 1, affidavitFiled := some (date 2026 6 23) } =
      some (date 2026 7 13) := by decide

example : s155_204_e (date 2026 7 1) (date 2026 7 11) = true ∧
    s155_204_e (date 2026 7 2) (date 2026 7 11) = false := by decide

/-- Signed Friday 11 December 2026 and with no holidays given, the tenth
working day is 25 December; with that day a holiday it is the 28th. -/
example : s155_201_d noHolidays .fromContinuingCourt true (date 2026 12 11) =
    some (date 2026 12 25) := by decide
example : s155_201_d (fun d => decide (d = date 2026 12 25)) .fromContinuingCourt true
    (date 2026 12 11) = some (date 2026 12 28) := by decide
example : s155_201_d noHolidays .toVenue true (date 2026 12 11) = none := by decide

/-! ### Public policy -/

example : s153_001_a1Reaches false = false ∧ s153_001_a2Reaches = true ∧
    s153_001_a3Reaches false true = true ∧ s153_001_a3Reaches false false = false := by decide
example : s153_001_b ⟨true, .possession, .paymentOfChildSupport⟩ = false := by decide
example : s153_001_b ⟨true, .access, .other⟩ = true := by decide

/-- (b) speaks only of "a conservator": it does not reach a grandparent who has
access under § 153.433 without being one. -/
theorem policy_b_reaches_only_conservators (r : RightGiven) (c : OrderCondition) :
    s153_001_b ⟨false, r, c⟩ = true := by simp [s153_001_b]

/-! ### Grandparents -/

/-- A paternal grandmother whose son has died; the mother is alive. -/
def widowedSon : AccessRequest :=
  { filed := date 2026 6 1, parents := [{}, { dead := true }], proof := .preponderance,
    link := some { dead := true } }

example : s153_433_a widowedSon = true := by decide
example : s153_433_a { widowedSon with link := some { actualAccess := true } } = false := by decide
example : s153_433_a { widowedSon with proof := .none } = false := by decide
example : s153_433_a { widowedSon with link := none } = false := by decide
example : s153_433_a
    { widowedSon with link := some { actualPossession := true, foundIncompetent := true } } = true :=
  by decide

/-- Released exactly three months before filing counts; a day earlier does not;
and confinement that began on the filing day is not in the period "preceding the
filing of the petition". -/
example : s153_433_a3A [⟨date 2025 1 1, some (date 2026 3 1)⟩] (date 2026 6 1) = true ∧
    s153_433_a3A [⟨date 2025 1 1, some (date 2026 2 28)⟩] (date 2026 6 1) = false ∧
    s153_433_a3A [⟨date 2026 6 1, none⟩] (date 2026 6 1) = false := by decide

/-- The two readings of (A) part on a short stay in jail. -/
theorem incarceration_readings_differ :
    s153_433_a3A [⟨date 2026 5 1, some (date 2026 5 3)⟩] (date 2026 6 1) = true ∧
    incarceratedThroughout [⟨date 2026 5 1, some (date 2026 5 3)⟩] (date 2026 6 1) = false := by
  decide

/-- **With every parent's rights terminated there is no access**, whatever else
is shown. -/
theorem all_terminated_no_access (r : AccessRequest)
    (h : ∀ p ∈ r.parents, p.rightsTerminated = true) : s153_433_a r = false := by
  have h1 : s153_433_a1 r.parents = false := by
    unfold s153_433_a1
    rw [List.any_eq_false]
    intro p hp
    simp [h p hp]
  simp [s153_433_a, h1]

/-- Both parents dead and neither terminated: (a)(1) is met as written, but
§ 153.434 bars the request once a non-stepparent has adopted. -/
example : s153_433_a1 [{ dead := true }, { dead := true }] = true ∧
    s153_434_bars [{ dead := true }, { dead := true }] (some .otherPerson) = true ∧
    s153_434_bars [{ dead := true }, { dead := true }] (some .stepparent) = false ∧
    s153_434_bars [{}, { dead := true }] (some .otherPerson) = false := by decide

example : s153_434_1 { affidavit := some .stepparent } = false ∧
    s153_434_1 { affidavit := some .dfps } = true := by decide

example : reliefAvailable widowedSon true true true none = true ∧
    reliefAvailable widowedSon true true false none = false ∧
    reliefAvailable { widowedSon with tie := .other } true true true none = false := by decide

/-- **Two answers:** for a suit between a parent and a nonparent pending on or
after September 1, 2025, a preponderance satisfies § 153.433(a)(2) and fails
§ 153.002(c). -/
theorem two_standards :
    s153_433_a2 .preponderance = true ∧
    standardIfGeneralRuleControls .preponderance (date 2026 6 1) true = false := by decide

/-- A suit that is not between a parent and a nonparent gets nothing from
§ 153.002(c): neither its standard nor its statements. -/
theorem no_parent_no_general_rule (p : Proof) (d : Day) (grants overObjection : Bool)
    (o : OrderStates) (facts extent : Bool) :
    standardIfGeneralRuleControls p d false = s153_433_a2 p ∧
    orderSufficient grants overObjection o d false facts extent =
      s153_433_b grants overObjection o := by
  simp [standardIfGeneralRuleControls, orderSufficient]

/-- Before that date the two readings agree. -/
theorem standards_agree_before_2025 (p : Proof) (d : Day) (suit : Bool) (h : d < date 2025 9 1) :
    standardIfGeneralRuleControls p d suit = s153_433_a2 p := by
  have : sb2052Applies d = false := by
    simp only [sb2052Applies, decide_eq_false_iff_not]
    exact Nat.not_le.mpr h
  simp [standardIfGeneralRuleControls, this]

example : s153_433_b true true { parentNotTerminated := true, presumptionOvercome := true } =
    false ∧ s153_433_b true false {} = true := by decide

def fullStatements : OrderStates :=
  { parentNotTerminated := true, presumptionOvercome := true, grandparentAndParentGround := true }

example : orderSufficient true true fullStatements (date 2025 8 31) true false false = true ∧
    orderSufficient true true fullStatements (date 2025 9 1) true false false = false := by decide

/-- A grandparent's suit against a nonparent managing conservator alone, granted
in 2026 with no parent objecting: neither (b) nor § 153.002(c) asks for a
statement. -/
example : orderSufficient true false {} (date 2026 6 1) false false false = true := by decide

namespace CaseLaw

/-- `wasHomeStateWithinSixMonths`. -/
def boundaryDayTwoHomeStates : OpenQuestion where
  sections := [(.FA, "152.201"), (.FA, "152.102")]
  question := "If a proceeding commences exactly six months after the child moved, both the new \
    state and the old one can meet § 152.201(a)(1). Does 'within six months before' include that day?"
  assumed := "Yes: both states qualify on that day."

theorem boundaryDayTwoHomeStates_settled : Settled boundaryDayTwoHomeStates := sorry

/-- `s152_201_a2`. -/
def declinedHomeStateIsCurrent : OpenQuestion where
  sections := [(.FA, "152.201"), (.FA, "152.102")]
  question := "In § 152.201(a)(2), is 'the home state of the child' that has declined only the \
    current home state, or also one that was the home state within six months before?"
  assumed := "Only the home state as § 152.102(7) defines it; a declining former home state \
    reaches this state through (a)(3)."

theorem declinedHomeStateIsCurrent_settled : Settled declinedHomeStateIsCurrent := sorry

/-- `s152_201_a3`. -/
def allDeclinedNeedsACourt : OpenQuestion where
  sections := [(.FA, "152.201")]
  question := "Is § 152.201(a)(3) met when no court has jurisdiction under (a)(1) or (2), so that \
    'all' of them have trivially declined?"
  assumed := "No: at least one such court must exist and have declined."

def allDeclinedNeedsACourt_statute : StatuteAnswer allDeclinedNeedsACourt where
  citation := "Tex. Fam. Code § 152.201(a)(3)-(4)"
  code := .FA
  sect := "152.201"
  words := "all courts having jurisdiction under Subdivision (1) or (2) have declined to exercise \
    jurisdiction on the ground that a court of this state is the more appropriate forum"
  holding := "No. The words require courts that have declined, on a stated ground. The case of no such \
    court is covered separately by (a)(4). If (a)(3) were met by an empty set, every state \
    would have (a)(3) jurisdiction when no state had (1) or (2), and (a)(4) could never supply \
    jurisdiction that the other subdivisions did not."
  changed := false

/-- `timely`. -/
def atTheTimeOfThePleadings : OpenQuestion where
  sections := [(.FA, "155.204")]
  question := "Is a petitioner's motion to transfer made 'at the time the initial pleadings are \
    filed' only if filed the same day?"
  assumed := "Yes."

theorem atTheTimeOfThePleadings_settled : Settled atTheTimeOfThePleadings := sorry

/-- `s155_201_c`. -/
def couldHaveTransferred : OpenQuestion where
  sections := [(.FA, "155.201")]
  question := "Under § 155.201(c), does 'could have transferred' at the first filing ask only for \
    six months' residence then, or also for a timely motion on that filing?"
  assumed := "Only the residence ground."

theorem couldHaveTransferred_settled : Settled couldHaveTransferred := sorry

/-- `s155_201_b`. -/
def subsequentSuitStillMandatory : OpenQuestion where
  sections := [(.FA, "155.201")]
  question := "§ 155.201(c) says the court 'may transfer' on a subsequent suit. Where it could \
    have transferred at the first filing, must it, as under (b), or may it refuse?"
  assumed := "It must."

theorem subsequentSuitStillMandatory_settled : Settled subsequentSuitStillMandatory := sorry

/-- `s155_201_d`. -/
def workingDay : OpenQuestion where
  sections := [(.FA, "155.207")]
  question := "What is a 'working day' in § 155.207(a)?"
  assumed := "Monday to Friday, other than a legal holiday."

theorem workingDay_settled : Settled workingDay := sorry

/-- `s155_201_d`. -/
def clockFromSigning : OpenQuestion where
  sections := [(.FA, "155.201"), (.FA, "155.204"), (.FA, "155.207")]
  question := "For a transfer ordered by a chapter 262 court, do the ten working days run from \
    that court's signature or from notice to the court of continuing, exclusive jurisdiction?"
  assumed := "From the signature."

theorem clockFromSigning_settled : Settled clockFromSigning := sorry

/-- `mandatedTransfer`. -/
def divorceAndCountyBoth : OpenQuestion where
  sections := [(.FA, "155.201"), (.FA, "6.407")]
  question := "When § 155.201(a) (or (a-1)) and (b) require transfer to different places, which \
    controls?"
  assumed := "The divorce court, then the adoption court, then the county of residence."

theorem divorceAndCountyBoth_settled : Settled divorceAndCountyBoth := sorry

/-- `s153_434_1`. -/
def waiverDesignation : OpenQuestion where
  sections := [(.FA, "153.434")]
  question := "Does 'and the affidavit designates' in § 153.434(1)(C) apply to an affidavit of \
    waiver of interest as well as to one of relinquishment?"
  assumed := "Yes, to both."

theorem waiverDesignation_settled : Settled waiverDesignation := sorry

/-- `s153_433_a3A`. -/
def incarceratedAnyTime : OpenQuestion where
  sections := [(.FA, "153.433")]
  question := "Does 'has been incarcerated ... during the three-month period preceding the \
    filing' ask for confinement at any time in those months or throughout them?"
  assumed := "At any time in them."

theorem incarceratedAnyTime_settled : Settled incarceratedAnyTime := sorry

/-- `LinkParent`. -/
def statusAtFiling : OpenQuestion where
  sections := [(.FA, "153.433")]
  question := "As of when are § 153.433(a)(3)(B)–(D) tested: the filing of the petition or the \
    time of the order?"
  assumed := "When the relief is requested, as (a)(1) is."

theorem statusAtFiling_settled : Settled statusAtFiling := sorry

/-- `s153_433_a3`. -/
def terminatedLinkParent : OpenQuestion where
  sections := [(.FA, "153.433"), (.FA, "101.024"), (.FA, "161.206")]
  question := "Is a grandparent still 'a parent of a parent of the child' under § 153.433(a)(3) \
    when the grandparent's own child's rights have been terminated?"
  assumed := "Yes: termination of that parent alone does not end the grandparent's claim while \
    another parent's rights remain."

theorem terminatedLinkParent_settled : Settled terminatedLinkParent := sorry

/-- `s153_433_a1`. -/
def deadParentCounts : OpenQuestion where
  sections := [(.FA, "153.433")]
  question := "Does a parent who has died without termination count as one who 'has not had that \
    parent's parental rights terminated'?"
  assumed := "Yes."

theorem deadParentCounts_settled : Settled deadParentCounts := sorry

/-- `s153_433_a2`. -/
def grandparentStandardAfter2025 : OpenQuestion where
  sections := [(.FA, "153.433"), (.FA, "153.002"), (.FA, "156.008"), (.GV, "311.026")]
  question := "§ 153.433(a)(2) asks a grandparent for a preponderance; § 153.002(c) and, on \
    modification, § 156.008(1), added or amended in 2025, speak of a nonparent proving by clear \
    and convincing evidence. Which governs a grandparent's suit for possession or access against \
    a parent?"
  assumed := "§ 153.433(a)(2): a preponderance, as the special provision."

theorem grandparentStandardAfter2025_settled : Settled grandparentStandardAfter2025 := sorry

end CaseLaw

end TxLaw.Rules.FA.ChildCustodyJurisdiction
