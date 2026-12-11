import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 11, Subchapter 11C: neighborhood nuisance abatement

The procedures the Commissioners Court adopted on 8-24-1993 under the
Neighborhood Nuisance Abatement Act, Health and Safety Code ch. 343, for the
unincorporated areas of the county (Secs 1–11 and the effective date). Written
from the text in `data/derived/harris/text.jsonl`, in three passes as in
`TxLaw.Rules.Theft`:

1. **Types** – premises, the notice, the hearing, the appeal, the timeline.
2. **The text, clause by clause** – scope (Sec 1), the definitions that the
   prohibition rests on (Sec 2), the prohibition (Sec 3), investigation and
   the 30-day reinspection (Sec 4), the no-hearing route (Sec 5), the notice
   contents and service (Sec 6), the hearing (Sec 7), the post-hearing,
   appeal and post-appellate clocks (Secs 8–10), contracting, liens and
   collection (Sec 11), and the effective date.
3. **Statements and proofs**, including where the text disagrees with itself
   or with ch. 343 as it now reads.

Money is in cents; periods in days, counted from the day named by each clause
(day of service, day of receipt, day of assessment); heights in inches and
distances in feet; calendar dates as `yyyymmdd` numbers.

Findings stated as theorems rather than settled silently:
* The hearing request clock runs from *service* in Sec 6.1(g) ("before the
  31st day after the date on which the notice is served": last day = service
  + 30) but from *receipt* in Sec 7.1 ("within 31 days of receipt": last day =
  receipt + 31). The two never agree, even on the day the notice is both served
  and received (`request_windows_disagree`).
* Sec 6.1(e) tells the owner the offence ripens after the 30th day after the
  person *receives* notice (as HS § 343.012(a)(2) says), but the abatement
  deadline in Sec 6.1(c) runs from *service*; with receipt later than service
  the owner is out of time under (c) while (e) has not yet ripened
  (`deadline_and_offence_clocks_differ`).
* Sec 6.1(g) entitles the "owner, lessee, occupant, agent, or person in charge"
  to request a hearing, but Secs 4.6 and 6.2 serve only the owner, and Sec 7.1
  gives the hearing to "a person receiving" the notice; a lessee is promised a
  right no clause lets him reach (`lessee_promised_but_not_served`). HS
  § 343.022(b) now requires notice to all of them (`notice_only_to_owner`).
* Interest: HS § 343.023(e) gives interest on "the assessment against the
  property"; Secs 8.4(b), 10.4(b) and 11.3 add interest to the assessment on the
  *owner* too (`owner_interest_beyond_state`). Sec 5.3(c), by contrast, gives
  interest only on the property assessment, so the same unabated nuisance
  costs the owner personally more after a hearing than without one
  (`hearing_route_adds_owner_interest`).
* The pool clause, Sec 2 Public Nuisance (f), protects an abandoned pool by a
  child-proof fence *or* a cover; HS § 343.011(c)(6) now requires a latched and
  locked gate *and* a cover. A fenced but uncovered abandoned pool is a nuisance
  under the statute and not under the county text (`pool_fence_or_cover`).
* Rubbish, (b): the county text omits the statute's "or within 300 feet of a
  public street" (`rubbish_street_reach_missing`).
* HS § 343.022(c)(2)(B), (5)(B) now shortens both clocks to the 10th business
  day for a person who has had an earlier notice; Sec 6.1 has one 30-day clock
  for everyone (`repeat_notice_clock_missing`).
* Text notes: Sec 6.1(f) reads "not less than $200 or more than or more than
  $1,000" (the doubled words are read once); Sec 10.3 has the Administrator
  "forward the nuisance" (read as the estimate, as in Sec 8.3); Sec 6.1(h) has
  "P. 0. Box" for P.O. Box; Sec 5.2 cites "Section 6 of Subchapter 11C" while
  the subchapter elsewhere says "this subchapter".

Not modelled: the Hearing Examiner's weighing of the evidence (Sec 7.6), the
contracting procedure itself (Sec 11.1 "substantially the same as" county
construction contracts, which is outside the data), and the County Attorney's
judgment whether a suit is "necessary and economically feasible" (Sec 11.3),
which is a parameter. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.CommunityNuisance

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Facts about premises that the Sec 2 definitions ask about. -/
structure Premises where
  /-- Sec 1.1: in the unincorporated area of Harris County. -/
  unincorporated : Bool := true
  /-- In a platted subdivision (plat, approved or not, recorded with the county clerk). -/
  inPlattedSubdivision : Bool := false
  /-- Contiguous to a platted subdivision. -/
  contiguousToPlatted : Bool := false
  /-- Distance to the nearest platted subdivision, feet. -/
  feetToPlatted : Nat := 0
  /-- Sec 2 Public Nuisance (g): a site or facility permitted and regulated by a state agency. -/
  statePermittedSite : Bool := false
  /-- (a): refuse kept, stored or accumulated on the premises. -/
  refuse : Bool := false
  /-- (a): all of it in a closed receptacle. -/
  refuseInClosedReceptacle : Bool := false
  /-- (b): days rubbish or an unused, discarded or abandoned object has been kept. -/
  rubbishDays : Nat := 0
  /-- (b): completely enclosed within a building. -/
  rubbishEnclosed : Bool := false
  /-- (b): visible from a public street. -/
  rubbishVisibleFromStreet : Bool := true
  /-- (b), statute only: within 300 feet of a public street (HS § 343.011(c)(2)). -/
  within300OfStreet : Bool := false
  /-- (c): an unsanitary condition likely to attract or harbor mosquitoes, rodents, vermin or pests. -/
  unsanitary : Bool := false
  /-- Weeds: height of rank, uncultivated growth, inches. -/
  weedHeightIn : Nat := 0
  /-- Weeds (b): may create an unsanitary condition or harborage, whatever the height. -/
  weedsHarborage : Bool := false
  /-- (d): the weeds are within 300 feet of another residence or commercial establishment. -/
  weedsNearOther : Bool := false
  /-- (e): a building structurally unsafe or a hazard by inadequate maintenance,
  unsanitary conditions, dilapidation, obsolescence, fire hazard, disaster,
  damage or abandonment. -/
  unsafeBuilding : Bool := false
  /-- (f): the property is abandoned and unoccupied. -/
  abandonedUnoccupied : Bool := false
  /-- (f): a swimming pool on the property. -/
  pool : Bool := false
  /-- (f)1: fence height, inches. -/
  fenceHeightIn : Nat := 0
  /-- (f)1: a latched gate that cannot be opened by a child. -/
  childproofLatchedGate : Bool := false
  /-- HS § 343.011(c)(6)(A): a latched *and locked* gate. -/
  latchedLockedGate : Bool := false
  /-- (f)2: a cover over the entire pool that cannot be removed by a child. -/
  childproofCover : Bool := false
  deriving DecidableEq, Repr

/-- The nine items Sec 6.1 requires in each Notice to Abate the Public Nuisance. -/
structure NoticeContents where
  /-- (a) the specific condition. -/
  condition : Bool
  /-- (b) street address or general description. -/
  address : Bool
  /-- (c) the abatement deadline: the day after service *before* which the nuisance
  must be abated, as stated in the notice (the text: 31). -/
  abateBeforeDay : Nat
  /-- (d) failure may bring county abatement, costs and a lien. -/
  consequences : Bool
  /-- (e), (f) the HS § 343.012 offence, penalties, separate days, court-ordered abatement. -/
  penalties : Bool
  /-- (g) right to request a hearing; the day after service before which it must
  be submitted (the text: 31). -/
  requestBeforeDay : Nat
  /-- (h) how the request may be delivered (hand delivery or certified mail). -/
  howToRequest : Bool
  /-- (i) right to appear, present evidence, examine witnesses and argue. -/
  hearingRights : Bool
  deriving DecidableEq, Repr

/-- How a notice (Sec 6.2) or a later paper is delivered. -/
inductive Service where
  | inPerson
  | registeredMailRRR
  | certifiedMailRRR
  /-- Sec 6.2(b): a copy posted on the premises and two newspaper publications,
  on the given days. -/
  | postAndPublish (posted : Bool) (pub1 pub2 : Nat)
  | regularMail
  deriving DecidableEq, Repr

/-- Who may receive what the county sends. -/
inductive Party where
  | owner | lessee | occupant | agent | personInCharge
  deriving DecidableEq, Repr

/-- A Request for Hearing, Secs 6.1(g)–(h), 7.1. -/
structure HearingRequest where
  written : Bool := true
  /-- By hand to the Administrator's office or by certified mail, return receipt
  requested, to the Director (Sec 6.1(h)). -/
  handOrCertified : Bool := true
  /-- Who submits it. -/
  by_ : Party := .owner
  /-- Day submitted. -/
  day : Nat
  deriving DecidableEq, Repr

/-- The record of a hearing before the Hearing Examiner, Sec 7. -/
structure Hearing where
  /-- Day the Notice of Hearing was provided. -/
  noticeDay : Nat
  /-- Day of the hearing. -/
  hearingDay : Nat
  /-- The notice states date, time and place. -/
  noticeStatesWhenWhere : Bool := true
  /-- A written waiver of the ten-day notice, signed by the requester. -/
  writtenSignedWaiver : Bool := false
  /-- 7.3: the owner and representative were allowed to present evidence, examine and argue. -/
  ownerHeard : Bool := true
  /-- 7.4: interested persons, the Administrator and Investigator allowed to testify. -/
  othersHeard : Bool := true
  /-- 7.5: everyone testified under oath. -/
  underOath : Bool := true
  /-- 7.7: written determination, signed. -/
  writtenSigned : Bool := true
  /-- 7.7: copy sent to the Administrator. -/
  copyToAdministrator : Bool := true
  /-- 7.7: the Administrator hand delivered or certified-mailed (RRR) a copy to the
  person designated in the request, at that address. -/
  copyToRequester : Bool := true
  deriving DecidableEq, Repr

/-- A Notice of Appeal, Sec 9.1–9.3. -/
structure AppealNotice where
  written : Bool := true
  /-- Signed by the person or a duly authorized representative. -/
  signed : Bool := true
  /-- States the name and address of the signer. -/
  statesNameAddress : Bool := true
  /-- Hand delivery to the office or certified mail RRR to the Director. -/
  handOrCertified : Bool := true
  /-- Day given. -/
  day : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 1: scope -/

/-- Sec 1.1: the procedures apply to the unincorporated areas of Harris County. -/
def applies (p : Premises) : Bool := p.unincorporated

/-- Sec 1.2: the procedures do not limit any other remedy, cause of action or
right. Modelled as: the remedies available are those under this subchapter
together with any others; nothing here removes one. -/
def remediesAvailable (others : List String) : List String := "Subchapter 11C" :: others

/-- Sec 11 Effective Date: effective September 1, 1993; earlier procedures
are superseded and repealed. Calendar dates as `yyyymmdd`. -/
def effectiveDate : Nat := 19930901

/-- Whether the procedures govern on a given date. -/
def inForce (date : Nat) : Bool := effectiveDate ≤ date

/-! ### Sec 2: definitions -/

/-- Sec 2, Neighborhood: a platted subdivision, or property contiguous to and
within 300 feet of one. -/
def neighborhood (p : Premises) : Bool :=
  p.inPlattedSubdivision || (p.contiguousToPlatted && p.feetToPlatted ≤ 300)

/-- Sec 2, Weeds: rank, uncultivated growth more than 36 inches high, or any
height if it may create an unsanitary condition or harborage. -/
def weeds (p : Premises) : Bool := p.weedHeightIn > 36 || p.weedsHarborage

/-- Sec 2, Public Nuisance (a): refuse in a neighborhood not entirely in a
closed receptacle. -/
def nuisanceA (p : Premises) : Bool :=
  neighborhood p && p.refuse && !p.refuseInClosedReceptacle

/-- (b): rubbish or an unused, discarded or abandoned object in a neighborhood
for 10 days or more, unless completely enclosed in a building or not visible
from a public street. -/
def nuisanceB (p : Premises) : Bool :=
  neighborhood p && p.rubbishDays ≥ 10 && !(p.rubbishEnclosed || !p.rubbishVisibleFromStreet)

/-- (c): an unsanitary condition likely to attract pests (no neighborhood test). -/
def nuisanceC (p : Premises) : Bool := p.unsanitary

/-- (d): weeds on premises in a neighborhood within 300 feet of another
residence or commercial establishment. -/
def nuisanceD (p : Premises) : Bool := neighborhood p && weeds p && p.weedsNearOther

/-- (e): an unsafe or hazardous building (no neighborhood test). -/
def nuisanceE (p : Premises) : Bool := p.unsafeBuilding

/-- (f): on abandoned and unoccupied property in a neighborhood, a pool
protected neither by a fence at least four feet high with a latched,
child-proof gate nor by a child-proof cover over the whole pool. -/
def poolProtected (p : Premises) : Bool :=
  (p.fenceHeightIn ≥ 48 && p.childproofLatchedGate) || p.childproofCover

def nuisanceF (p : Premises) : Bool :=
  neighborhood p && p.abandonedUnoccupied && p.pool && !poolProtected p

/-- Sec 2, Public Nuisance, (a)–(f), less (g): the definition "does not apply to
a site or facility that is permitted and regulated by a state agency". -/
def publicNuisance (p : Premises) : Bool :=
  !p.statePermittedSite &&
    (nuisanceA p || nuisanceB p || nuisanceC p || nuisanceD p || nuisanceE p || nuisanceF p)

/-- Sec 3: "A person may not cause, permit, or allow a public nuisance ... on any
premises." Read with Sec 1.1, on premises in the unincorporated area. -/
def violatesSec3 (p : Premises) : Bool := applies p && publicNuisance p

/-- HS § 343.011(c)(2), for comparison: rubbish "on premises in a neighborhood
or within 300 feet of a public street". -/
def stateRubbish (p : Premises) : Bool :=
  (neighborhood p || p.within300OfStreet) && p.rubbishDays ≥ 10 &&
    !(p.rubbishEnclosed || !p.rubbishVisibleFromStreet)

/-- HS § 343.011(c)(6), for comparison: an abandoned pool must have a fence at
least four feet high with a latched and locked gate *and* a child-proof cover. -/
def statePoolNuisance (p : Premises) : Bool :=
  neighborhood p && p.abandonedUnoccupied && p.pool &&
    !(p.fenceHeightIn ≥ 48 && p.latchedLockedGate && p.childproofCover)

/-! ### Sec 4: investigation -/

/-- Sec 4.1: the Director of the Health Department administers the program, as
a regularly salaried, full-time county employee (HS § 343.022(a)). -/
structure Administrator where
  isHealthDirectorOrSupervised : Bool := true
  regularlySalariedFullTime : Bool := true
  deriving DecidableEq, Repr

def Administrator.qualified (a : Administrator) : Bool :=
  a.isHealthDirectorOrSupervised && a.regularlySalariedFullTime

/-- Sec 4.2: any person may start a complaint, in writing, filed with the
Administrator. -/
def complaintValid (written filedWithAdministrator : Bool) : Bool :=
  written && filedWithAdministrator

/-- Sec 4.3: every complaint is recorded. The record is the list of complaints
received; recording is complete when every received complaint is in it. -/
def recordComplete (received recorded : List Nat) : Bool := received.all recorded.contains

/-- Sec 4.4: the Administrator may enter premises in the unincorporated area at a
reasonable time to inspect, investigate, abate, or enforce ch. 343, after
exhibiting proper identification to the occupant, manager or other
appropriate person. -/
def mayEnter (p : Premises) (reasonableTime idExhibited : Bool) : Bool :=
  applies p && reasonableTime && idExhibited

/-- Sec 4.7: reinspection "after the expiration of 30 days" from service. -/
def reinspectAfterDays : Nat := 30

def mayReinspect (served day : Nat) : Bool := served + reinspectAfterDays ≤ day

/-- Where a matter goes next, Secs 4.5, 4.8–4.10, 5. -/
inductive Next where
  | close
  | hearing
  | titleOpinion
  deriving DecidableEq, Repr

/-- Sec 4.5: no nuisance found on the complaint → closed. Otherwise a notice
is served (4.6) and the matter waits for the reinspection. -/
def afterComplaint (nuisanceFound : Bool) : Option Next :=
  if nuisanceFound then none else some .close

/-- Secs 4.8–4.10: at the reinspection, abated → recorded and closed; not
abated with a hearing requested → Sec 7; not abated, none requested → Sec 5. -/
def afterReinspection (abated hearingRequested : Bool) : Next :=
  if abated then .close else if hearingRequested then .hearing else .titleOpinion

/-! ### Sec 5: no hearing requested -/

/-- What Sec 5 leads to once the County Attorney's title opinion is in. -/
inductive Sec5 where
  /-- 5.2: a different owner → serve a fresh notice on that owner and start again. -/
  | reserve
  /-- 5.3: same owner → estimate, forward to Commissioners Court. -/
  | toCommissionersCourt
  deriving DecidableEq, Repr

/-- Secs 5.2–5.3. -/
def sec5 (titleOwnerIsServedPerson : Bool) : Sec5 :=
  if titleOwnerIsServedPerson then .toCommissionersCourt else .reserve

/-- The administrative fee, Secs 5.3(c), 8.4, 10.4, 11.2, 11.3: $100 (cents). -/
def adminFee : Nat := 100_00

/-- What the Commissioners Court may assess: abatement cost, publication cost
if publication was used, and the fee (Secs 5.3(c), 8.4(b)–(c), 10.4(b)–(c)). -/
def baseAssessment (abatementCost publicationCost : Nat) (published : Bool) : Nat :=
  abatementCost + (if published then publicationCost else 0) + adminFee

/-- Interest, 10 percent a year, "beginning on the 31st day after the date of the
assessment" (Secs 5.3(c), 8.4, 10.4, 11.2; HS § 343.023(e)). **A choice:**
simple interest on a 365-day year, rounded down to the cent; the text does
not say. -/
def interest (principal daysSinceAssessment : Nat) : Nat :=
  if daysSinceAssessment ≤ 30 then 0 else principal * (daysSinceAssessment - 30) / 3650

/-- What the order assesses after each route, against the owner and against the
premises: `(owner, premises)`. In Sec 5.3(c) interest is given only on the
assessment "against the property"; in Secs 8.4 and 10.4 both the owner
assessment (b) and the premises assessment (c) carry interest. -/
inductive Route where
  | noHearing | afterHearing | afterAppeal
  deriving DecidableEq, Repr

def ownerOwes (r : Route) (base days : Nat) : Nat :=
  match r with
  | .noHearing => base
  | .afterHearing | .afterAppeal => base + interest base days

def premisesOwes (_r : Route) (base days : Nat) : Nat := base + interest base days

/-! ### Sec 6: the notice -/

/-- Sec 6.1(c), (g): the numbers the notice must state, "before the 31st day after
the date on which the notice is served". -/
def noticeDeadlineDay : Nat := 31

/-- Sec 6.1: all nine items, with the two deadlines stated as the text gives them. -/
def NoticeContents.complete (n : NoticeContents) : Bool :=
  n.condition && n.address && n.abateBeforeDay == noticeDeadlineDay && n.consequences &&
    n.penalties && n.requestBeforeDay == noticeDeadlineDay && n.howToRequest && n.hearingRights

/-- Sec 6.1(c): the last day for abatement is the 30th day after service. -/
def abateByDay (served : Nat) : Nat := served + noticeDeadlineDay - 1

/-- Sec 6.1(e)–(f) as the notice must state them (cents, months): first offence
$50–$200; with a prior conviction $200–$1,000, jail up to six months, or both;
each day a separate offence; after the 30th day after the person *receives*
notice. -/
structure PenaltyStatement where
  firstMin : Nat := 50_00
  firstMax : Nat := 200_00
  repeatMin : Nat := 200_00
  repeatMax : Nat := 1000_00
  repeatJailMonths : Nat := 6
  ripensAfterDayFromReceipt : Nat := 30
  eachDaySeparate : Bool := true
  courtOrdersAbatement : Bool := true
  deriving DecidableEq, Repr

def countyPenaltyStatement : PenaltyStatement := {}

/-- HS § 343.012, the statute the notice describes. -/
def statePenalty : PenaltyStatement := {}

/-- Whether the HS § 343.012(a) offence has ripened: unabated after the 30th day
after the day the person received notice. -/
def offenceRipe (received day : Nat) (abated : Bool) : Bool :=
  !abated && received + countyPenaltyStatement.ripensAfterDayFromReceipt < day

/-- The range of fines on a conviction, Sec 6.1(e)–(f) (cents). -/
def fineInRange (priorConviction : Bool) (fine : Nat) : Bool :=
  let s := countyPenaltyStatement
  if priorConviction then s.repeatMin ≤ fine && fine ≤ s.repeatMax
  else s.firstMin ≤ fine && fine ≤ s.firstMax

/-- Sec 6.2(b): two newspaper publications "within 10 consecutive days". -/
def twoPublicationsOk (d1 d2 : Nat) : Bool := d1 < d2 && d2 - d1 < 10

/-- Sec 6.2: service on the owner in person or by registered or certified mail,
return receipt requested; only if the owner cannot be located or identified, by
posting a copy on the premises and publishing twice within 10 consecutive days. -/
def serviceValid (ownerLocatable : Bool) : Service → Bool
  | .inPerson | .registeredMailRRR | .certifiedMailRRR => true
  | .postAndPublish posted d1 d2 => !ownerLocatable && posted && twoPublicationsOk d1 d2
  | .regularMail => false

/-- Secs 4.6, 6.2: who is served. Only the owner. -/
def servedParties : List Party := [.owner]

/-- Sec 6.1(g), (i): who the notice says may request a hearing and appear. -/
def entitledToRequest : List Party := [.owner, .lessee, .occupant, .agent, .personInCharge]

/-- HS § 343.022(b)(1): who the statute now requires be given notice. -/
def stateNoticeParties : List Party := [.owner, .lessee, .occupant, .agent, .personInCharge]

/-! ### Sec 7: hearing -/

/-- Sec 6.1(g): a request "before the 31st day after the date on which the
notice is served". -/
def requestTimely61g (served day : Nat) : Bool := day < served + noticeDeadlineDay

/-- Sec 7.1: a written request "within 31 days of receipt" of the notice. -/
def requestTimely71 (received day : Nat) : Bool := day ≤ received + 31

/-- Sec 7.1 with 6.1(h): a request is perfected if written, delivered by hand
or certified mail, made by a person who received the notice, and timely under
7.1. -/
def requestPerfected (received : Nat) (r : HearingRequest) : Bool :=
  r.written && r.handOrCertified && servedParties.contains r.by_ && requestTimely71 received r.day

/-- Secs 7.2, 9.5: the ten-day notice of a hearing, waivable only in a writing
signed by the person who asked for the hearing (or filed the appeal). -/
def tenDayNotice : Nat := 10

def noticeOfHearingOk (noticeDay hearingDay : Nat) (writtenSignedWaiver : Bool) : Bool :=
  writtenSignedWaiver || noticeDay + tenDayNotice ≤ hearingDay

/-- Sec 7: a hearing held as the text requires. -/
def Hearing.valid (h : Hearing) : Bool :=
  h.noticeStatesWhenWhere && noticeOfHearingOk h.noticeDay h.hearingDay h.writtenSignedWaiver &&
    h.ownerHeard && h.othersHeard && h.underOath && h.writtenSigned && h.copyToAdministrator &&
    h.copyToRequester

/-- Sec 7.2: the Administrator sets the hearing date (contrast Subchapter 11D
Sec 8.3, where the Hearing Examiner does). -/
inductive Official where
  | administrator | hearingExaminer | investigator | commissionersCourt
  deriving DecidableEq, Repr

def hearingSetBy : Official := .administrator

/-- Sec 7.7: who delivers the determination to the requester. -/
def determinationDeliveredBy : Official := .administrator

/-! ### Sec 8: after the hearing, no appeal -/

/-- Sec 8.1: 30 days from the requester's receipt of the determination. -/
def postHearingWait : Nat := 30

/-- Secs 8.1–8.4: at the check, abated → recorded, closed; otherwise estimate
and forward to the Commissioners Court. `true` = to the Court. -/
def afterHearingCheck (receivedDetermination day : Nat) (abated : Bool) : Option Bool :=
  if receivedDetermination + postHearingWait ≤ day then some !abated else none

/-! ### Sec 9: appeal to Commissioners Court -/

/-- Sec 9.1: within 31 days of the requester's receipt of the determination. -/
def appealWindow : Nat := 31

/-- Secs 9.1–9.3. -/
def appealPerfected (receivedDetermination : Nat) (a : AppealNotice) : Bool :=
  a.written && a.signed && a.statesNameAddress && a.handOrCertified &&
    a.day ≤ receivedDetermination + appealWindow

/-- The appeal hearing, Secs 9.4–9.7: set by the Commissioners Court, notice at
least 10 days ahead by certified mail RRR or in person (waivable in writing),
witnesses under oath, each commissioner and the county judge may question,
the order entered in the minutes and a copy sent by certified mail RRR. -/
structure AppealHearing where
  setByCourt : Bool := true
  noticeDay : Nat
  hearingDay : Nat
  noticeByCertifiedOrInPerson : Bool := true
  writtenSignedWaiver : Bool := false
  underOath : Bool := true
  enteredInMinutes : Bool := true
  copyByCertifiedMail : Bool := true
  deriving DecidableEq, Repr

def AppealHearing.valid (h : AppealHearing) : Bool :=
  h.setByCourt && h.noticeByCertifiedOrInPerson &&
    noticeOfHearingOk h.noticeDay h.hearingDay h.writtenSignedWaiver &&
    h.underOath && h.enteredInMinutes && h.copyByCertifiedMail

/-- Sec 9.6: who may question a witness at the appeal hearing. The court has
four commissioners and the county judge. -/
def mayQuestion (isCommissioner isCountyJudge : Bool) : Bool := isCommissioner || isCountyJudge

/-- Secs 9.8–9.9: no nuisance → closed; nuisance → the order is mailed and
Sec 10 runs. `true` = continue. -/
def afterAppeal (nuisance : Bool) : Bool := nuisance

/-! ### Sec 10: after the appeal -/

/-- Sec 10.1: inspection 30 days after the person receives the Court's order. -/
def postAppealWait : Nat := 30

/-- Secs 10.1–10.4, as Sec 8. -/
def afterAppealCheck (receivedOrder day : Nat) (abated : Bool) : Option Bool :=
  if receivedOrder + postAppealWait ≤ day then some !abated else none

/-! ### Sec 11: additional duties -/

/-- Sec 11.1: county abatement follows only on the owner's failure and the
Court's decision; it is by county contract let substantially as construction
contracts are, and must comply with applicable law. -/
def countyMayAbate (ownerFailed courtDecided contractLetLikeConstruction lawful : Bool) : Bool :=
  ownerFailed && courtDecided && contractLetLikeConstruction && lawful

/-- Sec 11.2: the lien amount: cost of removal, publication if used, the $100 fee,
plus interest from the 31st day after assessment. -/
def lienAmount (removalCost publicationCost : Nat) (published : Bool) (days : Nat) : Nat :=
  let b := baseAssessment removalCost publicationCost published
  b + interest b days

/-- Sec 11.2: the lien documents are recorded in the Official Public Records of
Real Property only after County Attorney review, and the originals return to
the Administrator. -/
def mayRecordLien (courtOrderedPropertyAssessment countyAttorneyReviewed : Bool) : Bool :=
  courtOrderedPropertyAssessment && countyAttorneyReviewed

/-- Sec 11.3: on an owner assessment the Administrator asks the County Attorney
to collect; the County Attorney *may* sue if the suit is necessary and
economically feasible (a judgment the text leaves to the County Attorney). -/
def maySue (courtOrderedOwnerAssessment necessary feasible : Bool) : Bool :=
  courtOrderedOwnerAssessment && necessary && feasible

/-- Sec 11.4: the Administrator may sign a release (including of a lien) once the
judgment or order is satisfied, on County Attorney review and approval. -/
def maySignRelease (satisfied countyAttorneyApproved : Bool) : Bool :=
  satisfied && countyAttorneyApproved

/-! ## 3. Statements and proofs -/

/-- Neighborhood reaches 300 feet from a platted subdivision, not 301. -/
theorem neighborhood_edge :
    neighborhood { contiguousToPlatted := true, feetToPlatted := 300 } = true ∧
    neighborhood { contiguousToPlatted := true, feetToPlatted := 301 } = false := by decide

/-- Weeds of exactly 36 inches are not weeds unless they harbor pests. -/
theorem weeds_threshold :
    weeds { weedHeightIn := 36 } = false ∧ weeds { weedHeightIn := 37 } = true ∧
    weeds { weedHeightIn := 0, weedsHarborage := true } = true := by decide

/-- Rubbish becomes a nuisance on the 10th day, not the 9th. -/
theorem rubbish_tenth_day :
    nuisanceB { inPlattedSubdivision := true, rubbishDays := 9 } = false ∧
    nuisanceB { inPlattedSubdivision := true, rubbishDays := 10 } = true := by decide

/-- (c) and (e) apply outside a neighborhood too; (a), (b), (d), (f) do not. -/
theorem neighborhood_needed_for_abdf (p : Premises) (h : neighborhood p = false) :
    nuisanceA p = false ∧ nuisanceB p = false ∧ nuisanceD p = false ∧ nuisanceF p = false := by
  simp [nuisanceA, nuisanceB, nuisanceD, nuisanceF, h]

theorem unsafe_building_anywhere :
    publicNuisance { unsafeBuilding := true } = true := by decide

/-- (g): a state-permitted site is never a public nuisance under this subchapter. -/
theorem state_permitted_exempt (p : Premises) (h : p.statePermittedSite = true) :
    publicNuisance p = false := by simp [publicNuisance, h]

/-- Sec 1.1: nothing in the incorporated area violates Sec 3. -/
theorem incorporated_outside (p : Premises) (h : p.unincorporated = false) :
    violatesSec3 p = false := by simp [violatesSec3, applies, h]

/-- Sec 1.2: the subchapter adds a remedy and removes none. -/
theorem remedies_cumulative (others : List String) (r : String) (h : r ∈ others) :
    r ∈ remediesAvailable others := by simp [remediesAvailable, h]

/-- The pool clause: a fenced (child-proof latched gate, four feet) but uncovered
abandoned pool satisfies the county text and not HS § 343.011(c)(6). -/
theorem pool_fence_or_cover :
    let p : Premises := { inPlattedSubdivision := true, abandonedUnoccupied := true, pool := true,
                          fenceHeightIn := 48, childproofLatchedGate := true,
                          latchedLockedGate := true }
    nuisanceF p = false ∧ statePoolNuisance p = true := by decide

/-- Every county pool nuisance is a state pool nuisance when the county's
child-proof gate is also locked: the county clause is the narrower. -/
theorem county_pool_within_state (p : Premises) (h : nuisanceF p = true) :
    statePoolNuisance p = true := by
  simp [nuisanceF, poolProtected] at h
  simp [statePoolNuisance, h]

/-- The county rubbish clause omits the statute's "or within 300 feet of a public street". -/
theorem rubbish_street_reach_missing :
    let p : Premises := { within300OfStreet := true, rubbishDays := 10 }
    nuisanceB p = false ∧ stateRubbish p = true := by decide

/-- The 6.1(g) and 7.1 request windows never coincide: with the notice served and
received the same day, a request on day 31 is timely under 7.1 and late under
6.1(g). -/
theorem request_windows_disagree (d : Nat) :
    requestTimely71 d (d + 31) = true ∧ requestTimely61g d (d + 31) = false := by
  simp [requestTimely71, requestTimely61g, noticeDeadlineDay]

/-- Every request timely under 6.1(g) is timely under 7.1 once receipt is no
earlier than service: 7.1 is the more generous. -/
theorem request_61g_implies_71 (served received day : Nat) (h : served ≤ received)
    (h1 : requestTimely61g served day = true) : requestTimely71 received day = true := by
  simp only [requestTimely61g, requestTimely71, noticeDeadlineDay] at h1 ⊢
  have := of_decide_eq_true h1
  exact decide_eq_true (by omega)

/-- Abatement deadline (6.1(c)) is the 30th day after service; the offence
(6.1(e)) ripens only after the 30th day after receipt. Mailed notice received
five days after service leaves five days in which the owner is late under (c)
and not yet an offender under (e). -/
theorem deadline_and_offence_clocks_differ :
    abateByDay 0 = 30 ∧ offenceRipe 5 31 false = false ∧ offenceRipe 5 36 false = true := by
  decide

/-- The notice's stated penalties are those of HS § 343.012(b)–(e). -/
theorem notice_penalties_match_343_012 : countyPenaltyStatement = statePenalty := rfl

/-- The repeat fine range starts where the first fine range ends. -/
theorem fine_ranges_meet :
    fineInRange false 200_00 = true ∧ fineInRange true 200_00 = true ∧
    fineInRange false 200_01 = false := by decide

/-- Sec 6.2(b): publications ten days apart are outside "10 consecutive days". -/
theorem publication_window : twoPublicationsOk 1 10 = true ∧ twoPublicationsOk 1 11 = false := by
  decide

/-- Posting and publication is no substitute when the owner can be located. -/
theorem posting_only_if_unlocatable (posted : Bool) (d1 d2 : Nat) :
    serviceValid true (.postAndPublish posted d1 d2) = false := by simp [serviceValid]

/-- Only the owner is served, though the notice promises a lessee, occupant,
agent or person in charge a right to request a hearing; a lessee's request is
not perfected under Sec 7.1 however prompt. -/
theorem lessee_promised_but_not_served :
    entitledToRequest.contains .lessee = true ∧
    requestPerfected 0 { by_ := .lessee, day := 0 } = false := by decide

/-- HS § 343.022(b)(1) now requires notice to the lessee, occupant, agent and
person in charge; the county serves only the owner. -/
theorem notice_only_to_owner :
    stateNoticeParties.all servedParties.contains = false := by decide

/-- HS § 343.022(c)(2)(B), (5)(B): ten business days for a repeat recipient.
Sec 6.1 has no such clock: the stated deadline is 31 whatever the history. -/
theorem repeat_notice_clock_missing (n : NoticeContents) (h : n.complete = true) :
    n.abateBeforeDay = 31 ∧ n.requestBeforeDay = 31 := by
  simp [NoticeContents.complete, noticeDeadlineDay] at h
  omega

/-- Ten-day notice: a hearing on the 10th day after notice is fine, the 9th not,
unless waived in writing. -/
theorem ten_day_notice :
    noticeOfHearingOk 0 10 false = true ∧ noticeOfHearingOk 0 9 false = false ∧
    noticeOfHearingOk 0 0 true = true := by decide

/-- Abated at reinspection always closes the matter. -/
theorem abated_closes (h : Bool) : afterReinspection true h = .close := rfl

/-- No complaint finding → closed with no notice. -/
theorem no_nuisance_closes : afterComplaint false = some .close := rfl

/-- Sec 5.2: a different title owner restarts the matter with a fresh notice. -/
theorem different_owner_reserves : sec5 false = .reserve := rfl

/-- Reinspection may not come before the 30th day after service. -/
theorem no_early_reinspection (s d : Nat) (h : d < s + 30) : mayReinspect s d = false := by
  simp only [mayReinspect, reinspectAfterDays]
  exact decide_eq_false (by omega)

/-- Interest is nil through the 30th day after assessment. -/
theorem no_interest_first_30_days (b d : Nat) (h : d ≤ 30) : interest b d = 0 := by
  simp [interest, h]

/-- A year of interest (365 days after day 30) on a $1,000 assessment is $100. -/
theorem one_year_interest : interest 1000_00 (30 + 365) = 100_00 := by decide

/-- The $100 fee equals the HS § 343.023(a)(1)(C), (2)(C) cap: no room below it. -/
theorem fee_at_state_cap : adminFee = 100_00 := rfl

/-- Interest on the owner's personal assessment after a hearing or appeal; HS
§ 343.023(e) gives interest only "against the property". The no-hearing route
(Sec 5.3(c)) gives none on the owner. -/
theorem owner_interest_beyond_state :
    ownerOwes .afterHearing 1000_00 395 = 1100_00 ∧ ownerOwes .noHearing 1000_00 395 = 1000_00 := by
  decide

/-- So asking for a hearing and losing can cost the owner personally more than
not asking, for the same nuisance and the same costs. -/
theorem hearing_route_adds_owner_interest (b d : Nat) :
    ownerOwes .noHearing b d ≤ ownerOwes .afterHearing b d := by
  simp [ownerOwes]

/-- The premises assessment carries the same interest on every route. -/
theorem premises_same_every_route (r s : Route) (b d : Nat) :
    premisesOwes r b d = premisesOwes s b d := rfl

/-- Sec 11.2's lien amount is the premises assessment of Secs 8.4(c), 10.4(c). -/
theorem lien_is_premises_assessment (c pc : Nat) (pub : Bool) (d : Nat) (r : Route) :
    lienAmount c pc pub d = premisesOwes r (baseAssessment c pc pub) d := rfl

/-- Publication cost is added only when publication was used. -/
theorem publication_only_if_used (c pc : Nat) :
    baseAssessment c pc false = c + 100_00 := by simp [baseAssessment, adminFee]

/-- No lien without County Attorney review. -/
theorem lien_needs_review (o : Bool) : mayRecordLien o false = false := by
  simp [mayRecordLien]

/-- Appeal: day 31 after receipt is timely, day 32 not. -/
theorem appeal_edge :
    appealPerfected 0 { day := 31 } = true ∧ appealPerfected 0 { day := 32 } = false := by decide

/-- An unsigned notice of appeal is not perfected however early. -/
theorem unsigned_appeal_fails (r : Nat) : appealPerfected r { day := r, signed := false } = false := by
  simp [appealPerfected]

/-- The post-hearing and post-appeal checks wait 30 days; none sooner. -/
theorem checks_wait (r d : Nat) (a : Bool) (h : d < r + 30) :
    afterHearingCheck r d a = none ∧ afterAppealCheck r d a = none := by
  have : ¬ r + 30 ≤ d := by omega
  simp [afterHearingCheck, afterAppealCheck, postHearingWait, postAppealWait, this]

/-- The procedures are not in force before September 1, 1993. -/
theorem effective_edge : inForce 19930831 = false ∧ inForce 19930901 = true := by decide

example : publicNuisance { inPlattedSubdivision := true, refuse := true } = true := by decide
example : publicNuisance { inPlattedSubdivision := true, refuse := true,
                           refuseInClosedReceptacle := true } = false := by decide
example : (Hearing.valid { noticeDay := 0, hearingDay := 12 }) = true := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(11, "Sec_1_Scope_And_Purpose"),
   (11, "Sec_2_Definitions,_Neighborhood_Nuisance_Abatement"),
   (11, "Sec_3_Public_Nuisances_Prohibited"),
   (11, "Sec_4_Investigation"),
   (11, "Sec_5_Procedures_When_No_Hearing_Is_Requested"),
   (11, "Sec_6_Notice_Requirements"),
   (11, "Sec_7_Public_Hearing_Before_Hearing_Examiner"),
   (11, "Sec_8_Post-Hearing_Procedures_When_No_Appeal_Filed"),
   (11, "Sec_9_Appeal_To_Commissioners_Court"),
   (11, "Sec_10_Post-Appellate_Procedures"),
   (11, "Sec_11_Additional_Duties_Of_Administrator"),
   (11, "Sec_11_Effective_Date")]

#guard countyCitesExist countyCites

/-- State sections the procedures rest on or cite. -/
def cites : List (Code × String) :=
  [(.HS, "343.011"), (.HS, "343.012"), (.HS, "343.022"), (.HS, "343.023"), (.GV, "311.005")]

#guard citesExist cites

end TxLaw.Harris.Rules.CommunityNuisance
