import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 2: the Commissioners Court and its rules of procedure

Sec 2-1 (State Law Provisions) and Subchapter 2B, the *Rules of Conduct and
Decorum at Meetings of the Commissioners Court of Harris County, Texas*
(adopted April 1, 2003, last amended May 22, 2025), Secs II–VII. Written from
the text in `data/derived/harris/text.jsonl`, in three passes as in
`TxLaw.Rules.Theft`:

1. **Types** – members, meetings, agenda items, speakers, the officers who
   run a meeting.
2. **The text, clause by clause** – composition (Sec 2-1), meetings and
   business court (Sec II), openness (Sec III), the agenda, fiscal review,
   consent items, invocations, order of business and resolutions (Sec IV),
   votes and discussion time limits (Sec V), public participation, conduct and
   media (Sec VI), and court personnel (Sec VII).
3. **Statements and proofs**, including where the rules are open, disagree
   with themselves, or meet state law.

Times of day are minutes after midnight; durations are minutes (speaker time
in seconds where the text speaks of one minute); notice periods are hours or
business days as each clause states them.

Findings stated as theorems rather than settled silently:
* Sec IV.D says the senior member announces the introducing office "in
  accordance with Section V(E)"; Sec V has only parts A and B
  (`ivD_cross_reference_dangling`). The order of business is Sec IV(E).
* Sec IV.F lets the presiding member change the order of business "upon
  approval by a majority of Commissioners Court"; Sec IV.F(1) moves items with
  "a majority of the members present". With three members present two votes
  satisfy the second and not the first (`reorder_majorities_differ`).
* Sec IV.G lets each member place resolutions "without limitations, but may
  not present more than two (2)"; only the cap can be applied
  (`resolutions_without_limitation_is_capped`).
* Sec V.B requires a "super majority" for a third extension without defining
  it; it is a parameter here, and whatever its value, discussion by bare
  majority ends at 30 minutes (`majority_only_caps_at_30`).
* Sec V.A adopts on a majority of those present; with the statutory quorum of
  three (LG § 81.006(a), not repeated in the rules) two votes adopt
  (`two_votes_can_adopt`). For a tax levy LG § 81.006(c) wants three, and
  Sec V.A's "Texas law shall govern" decides it (`tax_levy_needs_state_rule`).
* Sec III names Regular, Special and Emergency meetings as open and Executive
  Sessions as closed; business court (Sec II.G) is in neither list
  (`business_court_openness_unstated`), though GV § 551.002 opens it anyway.
* Sec VII.C and VII.D assign a parliamentarian and a Clerk of the Court only
  for Regular, Special and Emergency meetings, but Sec V.B's timekeeping needs
  both and Sec IV.D schedules invocations for business court
  (`business_court_has_no_parliamentarian`).
* Sec VII.A makes the "senior (longest-serving) member" preside when the
  County Judge is absent; equal service is not resolved
  (`seniority_tie_unresolved`).
* Sec IV.A's supplemental items may be posted "in no event later than the
  Friday the week before the meeting"; against GV § 551.043(a)'s three business days that
  is enough only for a meeting on Wednesday or later
  (`friday_supplement_vs_three_business_days`), on the reading that the Friday
  counts.
* Sec IV.C's "remove an item to the consent agenda that was previously placed
  on the discussion list" is read as moving an item from discussion to consent.

Not modelled: Rosenberg's Rules of Order, which Sec V.A adopts by reference for
what the rules do not cover; the content of the Appearance Request Form; the
Texas Open Meetings Act itself beyond the notice period and openness. Sec I
(purpose) and the subchapter heading are recorded as narrative in
`data/harris/coverage/C02.csv`. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.AdministrationCourt

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- A member of Commissioners Court. `yearsServed` is what Sec VII.A's
"senior (longest-serving)" compares. -/
structure Member where
  /-- The County Judge (otherwise a County Commissioner). -/
  judge : Bool := false
  /-- The commissioners precinct, 1–4, for a commissioner. -/
  precinct : Nat := 0
  yearsServed : Nat := 0
  deriving DecidableEq, Repr

/-- The kinds of meeting the rules name (Secs II.F, II.G, III). -/
inductive MeetingKind where
  | regular | special | emergency | executive | business
  deriving DecidableEq, Repr

/-- The officers and offices the rules give duties to. -/
inductive Officer where
  | countyJudge | presidingOfficer | seniorMember | countyClerk | agendaDirector
  | agendaCoordinator | countyAdministrator | countyAttorney | parliamentarian
  | clerkOfCourt | bailiff | oca | omb | countyAuditor | commissionersCourt
  deriving DecidableEq, Repr

/-- The tasks the rules assign. -/
inductive Task where
  /-- Sec II.B: post Regular and Special meeting notices (GV § 551.043). -/
  | postNotices
  /-- Sec II.C: make available the proposed schedule of regular meeting dates and the agenda. -/
  | publishScheduleAndAgenda
  /-- Sec II.D: maintain the results of previous meetings and make them public. -/
  | keepResults
  /-- Sec IV.A: receive agenda requests (via CommissionersCourt@hctx.net). -/
  | receiveAgendaRequests
  /-- Sec IV.A: approve the form of agenda requests. -/
  | approveRequestForm
  /-- Sec IV.A: decide on late (supplemental) requests. -/
  | admitSupplementalItems
  /-- Sec IV.B: conduct the fiscal review. -/
  | fiscalReview
  /-- Sec IV.B: review strategic-plan alignment and recommend. -/
  | strategicReview
  /-- Sec IV.C: group Consent Items. -/
  | groupConsentItems
  /-- Sec IV.D: maintain the list of scheduled invocations. -/
  | keepInvocationList
  /-- Sec IV.D: announce the introducing office. -/
  | announceInvocation
  /-- Sec IV.F(2): read item number and title before discussion. -/
  | readItem
  /-- Secs V.B, VI.F: keep time. -/
  | keepTime
  /-- Sec V.B: signal start and end of timed discussion. -/
  | signalTime
  /-- Sec VI.F: silence the microphone on the second reminder. -/
  | silenceMicrophone
  /-- Sec VII.A: conduct all meetings. -/
  | conductMeetings
  /-- Sec VII.B: maintain order; remove persons on request. -/
  | maintainOrder
  /-- Sec VII.C: advise on the rules (not enforce them). -/
  | adviseOnRules
  /-- Sec VII.B–F: designate the bailiff, parliamentarian, agenda director, agenda coordinator. -/
  | designateBailiff | designateParliamentarian | designateAgendaDirector | designateAgendaCoordinator
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 2-1: composition -/

/-- Sec 2-1: "Each county in Texas is divided into four commissioners precincts." -/
def precincts : Nat := 4

/-- Sec 2-1: the commissioners (one per precinct, CN art. V § 18(b)) "with the
County Judge as presiding officer compose the County Commissioners Court". -/
def courtSize : Nat := precincts + 1

/-- Sec 2-1: "The County Judge is the presiding officer of Commissioners Court." -/
def statutoryPresider : Officer := .countyJudge

/-- LG § 81.006(a), which the rules do not restate: three members are a quorum
for county business other than levying a tax. -/
def quorum : Nat := 3

/-- LG § 81.006(c): a county tax needs at least three votes in favour. -/
def taxLevyVotes : Nat := 3

/-! ### Sec II: meetings -/

/-- Sec II.A: the court meets in the Commissioners Courtroom, 1001 Preston,
1st Floor, "or at another location as specified in the notice setting the
meeting". -/
def meetingPlace (noticePlace : Option String) : String :=
  noticePlace.getD "Commissioners Courtroom, Harris County Administration Building, 1001 Preston, 1st Floor, Houston, Texas 77002"

/-- Who does what (Secs II.B–D, IV, V.B, VI.F, VII). -/
def duties : List (Officer × Task) :=
  [(.countyClerk, .postNotices), (.agendaDirector, .publishScheduleAndAgenda),
   (.countyClerk, .keepResults), (.agendaDirector, .receiveAgendaRequests),
   (.agendaCoordinator, .approveRequestForm), (.agendaCoordinator, .admitSupplementalItems),
   (.omb, .fiscalReview), (.oca, .strategicReview), (.presidingOfficer, .groupConsentItems),
   (.oca, .keepInvocationList), (.seniorMember, .announceInvocation),
   (.countyJudge, .readItem), (.clerkOfCourt, .keepTime), (.parliamentarian, .signalTime),
   (.bailiff, .silenceMicrophone), (.presidingOfficer, .conductMeetings),
   (.bailiff, .maintainOrder), (.parliamentarian, .adviseOnRules),
   (.countyAdministrator, .designateAgendaDirector),
   (.countyAdministrator, .designateAgendaCoordinator),
   (.countyAttorney, .designateParliamentarian), (.commissionersCourt, .designateBailiff)]

/-- Sec II.B: a notice posting for a Regular or Special meeting. -/
structure Posting where
  /-- Hard copy in the lobby of the Criminal Justice Center, 1201 Franklin. -/
  cjcLobby : Bool
  /-- Hard copy in the first-floor lobby of the Administration Building, 1001 Preston. -/
  adminLobby : Bool
  /-- Business days before the scheduled date the notice has been up. -/
  businessDaysBefore : Nat
  deriving DecidableEq, Repr

/-- GV § 551.043(a), which Sec II.B follows: "at least three business days
before the scheduled date of the meeting". -/
def noticeBusinessDays : Nat := 3

/-- Sec II.B: posted at both lobbies and in time under GV § 551.043. -/
def postingComplies (p : Posting) : Bool :=
  p.cjcLobby && p.adminLobby && noticeBusinessDays ≤ p.businessDaysBefore

/-- Sec II.E: a Special Meeting is called "by the County Judge or three County
Commissioners" (LG § 81.005(b)). -/
def mayCallSpecial (byJudge : Bool) (commissioners : Nat) : Bool :=
  byJudge || 3 ≤ commissioners

/-- LG § 81.005(b): "The county judge or three county commissioners may call a
special term of the court." -/
def stateMayCallSpecial (byJudge : Bool) (commissioners : Nat) : Bool :=
  byJudge || 3 ≤ commissioners

/-- Sec II.F: Regular, Special, Emergency and Executive Session meetings are
called and conducted under GV ch. 551. Business court is not in the list. -/
def underOpenMeetingsClause : MeetingKind → Bool
  | .business => false
  | _ => true

/-- Sec II.G: the categories of business a business court is limited to. -/
inductive BusinessItem where
  /-- (1) vendor invoices and audited claims, by the County Auditor or any department. -/
  | invoicesAndClaims
  /-- (2) plats, by the County Engineer. -/
  | plats
  /-- (3) vehicle control number attributes and destruction of records past retention, by Universal Services. -/
  | vehiclesAndRecords
  /-- (4) changes to the list of regular Deputies, by the Constables. -/
  | deputyList
  /-- (5) tax refund payments, by the Tax Assessor-Collector. -/
  | taxRefunds
  /-- (6) bids and proposals opened, by Purchasing. -/
  | bidsOpened
  /-- (7) awards, contracts, amendments, change orders, service outlet locations,
  authorizations to negotiate, by Purchasing, Engineering, the Toll Road Authority
  and the Flood Control District. -/
  | contracts
  /-- (8) resolutions designated by their author for business court that need no discussion. -/
  | resolution
  /-- (9) routine litigation expenses. -/
  | litigationExpenses
  /-- (10) grant applications and acceptance of grant funds. -/
  | grants
  /-- (11) donations. -/
  | donations
  /-- (12) time-sensitive items needing no discussion, approved by the Agenda Director. -/
  | timeSensitive
  /-- (13) acceptance of all Transmittals to the Court. -/
  | transmittals
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- An item offered for business court. -/
structure BItem where
  kind : BusinessItem
  /-- The item requires discussion (Sec II.G closing sentence). -/
  needsDiscussion : Bool := false
  /-- For a resolution: designated by its author for business court. -/
  authorDesignated : Bool := false
  /-- For a time-sensitive item: approved by the Agenda Director. -/
  directorApproved : Bool := false
  deriving DecidableEq, Repr

/-- Where an item goes. -/
inductive Disposition where
  | businessCourt | nextRegularMeeting | notEligible
  deriving DecidableEq, Repr

/-- Sec II.G: the conditions specific to items (8) and (12). -/
def BItem.eligible (i : BItem) : Bool :=
  match i.kind with
  | .resolution => i.authorDesignated && !i.needsDiscussion
  | .timeSensitive => i.directorApproved && !i.needsDiscussion
  | .other => false
  | _ => true

/-- Sec II.G: "Any business court item that requires any discussion will be
placed on the agenda of the next regular meeting." -/
def businessCourtDisposition (i : BItem) : Disposition :=
  if i.kind == .other then .notEligible
  else if i.needsDiscussion then .nextRegularMeeting
  else if i.eligible then .businessCourt
  else .notEligible

/-! ### Sec III: open meetings attendance -/

/-- Sec III: Regular, Special and Emergency meetings are open to the public and
media; Executive Sessions are not. `none` where the section says nothing. -/
def openUnderSecIII : MeetingKind → Option Bool
  | .regular | .special | .emergency => some true
  | .executive => some false
  | .business => none

/-- GV § 551.002: "Every regular, special, or called meeting of a governmental
body shall be open to the public, except as provided by this chapter" (the
chapter's exceptions include closed executive sessions). -/
def openUnderState : MeetingKind → Bool
  | .executive => false
  | _ => true

/-- Sec VI.A: "The public is invited to attend all meetings of the
Commissioners Court (except Executive Sessions)." -/
def publicInvited : MeetingKind → Bool
  | .executive => false
  | _ => true

/-! ### Sec IV: the agenda -/

/-- Who asks to place an item (Sec IV.A). -/
inductive Requester where
  | electedOfficial | department | courtOffice | other
  deriving DecidableEq, Repr

/-- An agenda request. -/
structure Request where
  requester : Requester
  /-- The item affects the requester's department or area of responsibility. -/
  ownArea : Bool := true
  /-- Submitted electronically to the Agenda Director. -/
  electronic : Bool := true
  /-- In the form approved by the Agenda Coordinator. -/
  approvedForm : Bool := true
  /-- Received by the (unstated) deadline. -/
  onTime : Bool := true
  /-- Has a fiscal impact (Sec IV.B definition, `hasFiscalImpact`). -/
  fiscalImpact : Bool := false
  /-- Previously considered and approved in the annual budget process. -/
  budgetApproved : Bool := false
  /-- Worked through the OMB portfolio team and a Fiscal Review Request Form submitted. -/
  fiscalReviewDone : Bool := false
  deriving DecidableEq, Repr

/-- Sec IV.B: "fiscal impact is defined as a requested expenditure or
commitment of any County funds in any fiscal year that would require
supplemental budget for that agency, department, or office, or that results in
new ongoing costs for the County." -/
def hasFiscalImpact (needsSupplementalBudget newOngoingCosts : Bool) : Bool :=
  needsSupplementalBudget || newOngoingCosts

/-- Sec IV.B: departments other than a Commissioners Court office need OMB's
fiscal review (and OCA's strategic review) for an item with fiscal impact,
unless the item was already approved in the budget process. -/
def needsFiscalReview (r : Request) : Bool :=
  r.requester != .courtOffice && r.fiscalImpact && !r.budgetApproved

/-- Sec IV.A: who may place an item, how. "With the exception of funding
requests as addressed in Section IV.B" is read as: an item needing fiscal
review must have had it. -/
def mayPlace (r : Request) : Bool :=
  (r.requester == .electedOfficial || r.requester == .department || r.requester == .courtOffice)
    && r.ownArea && r.electronic && r.approvedForm
    && (!needsFiscalReview r || r.fiscalReviewDone)

/-- Sec IV.A: a late request "may be posted as supplemental items at the
discretion of the Agenda Coordinator, but in no event later than the Friday the
week before the meeting". `postedOnOrBeforeFriday` is that outer limit. -/
def maySupplement (coordinatorAgrees postedOnOrBeforeFriday : Bool) : Bool :=
  coordinatorAgrees && postedOnOrBeforeFriday

/-- Sec IV.B: OCA's recommendation. If OCA does not recommend approval it
"will request that the item be pulled from the agenda for no action". -/
def ocaRequestsPull (recommendsApproval : Bool) : Bool := !recommendsApproval

/-- Sec IV.C: consent designations are due "no later than 24 hours prior to
the final posting". Times in hours on one clock. -/
def consentDesignationHours : Nat := 24

def consentDesignationTimely (designatedAt finalPostingAt : Nat) : Bool :=
  designatedAt + consentDesignationHours ≤ finalPostingAt

/-- Which list an item is on. -/
inductive ListKind where
  | consent | discussion
  deriving DecidableEq, Repr

/-- Sec IV.C: once a meeting has commenced a member may move an item from
consent to discussion or back; without a request "the Judge or presiding
officer shall proceed with the discussion list and consent agenda as
presented". -/
def listAtMeeting (posted : ListKind) (memberMoves : Bool) : ListKind :=
  if memberMoves then (match posted with | .consent => .discussion | .discussion => .consent)
  else posted

/-- Sec IV.C: consent items "may be approved by the Court on a single motion". -/
def motionsNeeded (consentItems discussionItems : Nat) : Nat :=
  (if consentItems = 0 then 0 else 1) + discussionItems

/-- Sec IV.D: changes to the invocation list are due by close of business two
business days before Court meets in regular session or business court. -/
def invocationNoticeBusinessDays : Nat := 2

def invocationChangeTimely (businessDaysBefore : Nat) : Bool :=
  invocationNoticeBusinessDays ≤ businessDaysBefore

/-- The parts of Sec V. Sec IV.D cites "Section V(E)". -/
def secVParts : List String := ["A", "B"]

/-- Sec IV.E: the order of business. -/
inductive Business where
  | callToOrder | prayer | usPledge | texasPledge | publicComments | publicHearings
  | lunch | corrections | consent | discussion | resolutions | photographs
  | executiveSession | adjournment
  deriving DecidableEq, Repr

def orderOfBusiness : List Business :=
  [.callToOrder, .prayer, .usPledge, .texasPledge, .publicComments, .publicHearings,
   .lunch, .corrections, .consent, .discussion, .resolutions, .photographs,
   .executiveSession, .adjournment]

/-- Sec IV.E: "Lunch Break (one hour, generally prior to 1 pm)". -/
def lunchMinutes : Nat := 60

/-- Sec IV.E: resolutions begin "at 4:00 pm or upon completion of the regular
order of business (whichever is earlier)". Minutes after midnight. -/
def resolutionsStart (regularBusinessDoneAt : Nat) : Nat := min (16 * 60) regularBusinessDoneAt

/-- Sec IV.F: the presiding member may modify the order of business "upon
approval by a majority of Commissioners Court" – read as a majority of the
full court. -/
def reorderApprovedIVF (yes : Nat) : Bool := courtSize < 2 * yes

/-- Sec IV.F(1): items move out of order "with a majority of the members
present required to support moving items". -/
def moveApprovedIVF1 (yes present : Nat) : Bool := present < 2 * yes

/-- Sec IV.G: resolutions a member may present at one meeting. -/
def resolutionsAllowed (kind : MeetingKind) (n : Nat) : Bool :=
  match kind with
  | .business => true
  | .regular => n ≤ 2
  | _ => true

/-! ### Sec V: court procedure -/

/-- Sec V.A(1): "All motions, amendments or changes presented to the Court
will only require a majority of members present to vote in favor". -/
def adopted (yes present : Nat) : Bool := present < 2 * yes

/-- The business before the court, for Sec V.A(2) "To the extent Texas law
conflicts with these rules, Texas law shall govern." -/
inductive Matter where
  | taxLevy | ordinary
  deriving DecidableEq, Repr

/-- State law on the same vote (LG § 81.006): a quorum of three, and three
votes for a tax levy at a meeting with at least four present. -/
def stateAllows (m : Matter) (yes present : Nat) : Bool :=
  match m with
  | .taxLevy => 4 ≤ present && taxLevyVotes ≤ yes
  | .ordinary => quorum ≤ present

/-- Sec V.A with V.A(2): adopted under the rules and not barred by state law. -/
def adoptedWithLaw (m : Matter) (yes present : Nat) : Bool :=
  adopted yes present && stateAllows m yes present

/-- Sec V.B: discussion time for one item, in minutes. Ten, plus up to two
10-minute extensions by majority, plus any further 10-minute extensions by the
undefined "super majority". -/
def baseMinutes : Nat := 10
def extensionMinutes : Nat := 10
def majorityExtensionsMax : Nat := 2

/-- Sec V.B: was an extension request granted? `k` is the number of extensions
already given; `superThreshold` is the undefined super majority (votes). -/
def extensionGranted (superThreshold k yes present : Nat) : Bool :=
  if k < majorityExtensionsMax then present < 2 * yes else superThreshold ≤ yes

/-- Sec V.B: the total minutes after `n` extensions. -/
def allowedMinutes (n : Nat) : Nat := baseMinutes + extensionMinutes * n

/-- Sec V.B: the limit binds "discussion/debate among the Members of the Court
and the length of presentations by Department heads"; public speakers are under
Sec VI.F instead. -/
inductive Speaker where
  | member | departmentHead | publicSpeaker | invitedSpeaker
  deriving DecidableEq, Repr

def underSecVBLimit : Speaker → Bool
  | .member | .departmentHead => true
  | _ => false

/-! ### Sec VI: public participation -/

/-- Sec VI.A: each member "may allow verbal comments from up to three members
of the public not present in the Courtroom with notice of at least one hour
prior"; County employees are not counted. -/
def remoteCommentersPerMember : Nat := 3
def remoteNoticeMinutes : Nat := 60

def remoteCommentAllowed (allowedSoFarByMember noticeMinutes : Nat) (employee : Bool) : Bool :=
  employee || (allowedSoFarByMember < remoteCommentersPerMember && remoteNoticeMinutes ≤ noticeMinutes)

/-- A member of the public who wants to speak. -/
structure PublicSpeaker where
  /-- Appearance Request Form completed and submitted (Sec VI.B). -/
  formSubmitted : Bool
  /-- Minutes before the meeting commenced that it was submitted. -/
  minutesBefore : Nat
  /-- The issue the person speaks on is one listed on the form. -/
  onRegisteredIssue : Bool := true
  /-- Recognized by the Presiding Officer (Sec VI.C). -/
  recognized : Bool := true
  /-- Refused recognition after earlier disorderly conduct (Sec VI.G). -/
  refusedForPriorConduct : Bool := false
  deriving DecidableEq, Repr

/-- Sec VI.B: forms "must be completed and submitted one hour before the
commencement of a meeting". -/
def formLeadMinutes : Nat := 60

/-- Secs VI.B, VI.C, VI.G: may this person address the Court on this issue? -/
def mayAddress (s : PublicSpeaker) : Bool :=
  s.formSubmitted && formLeadMinutes ≤ s.minutesBefore && s.onRegisteredIssue
    && s.recognized && !s.refusedForPriorConduct

/-- Sec VI.D: public comment on an item must be considered before the vote on
it. Times on one clock. -/
def commentOrderOk (commentAt voteAt : Nat) : Bool := commentAt < voteAt

/-- Sec VI.F: "limited to one minute", in seconds. -/
def speakerSeconds : Nat := 60

/-- Sec VI.F: seconds counted against the speaker: the interpreter's time is
not counted; a Court member may give an invited speaker more. -/
def countedSeconds (spoken interpreted : Nat) : Nat := spoken - interpreted

def withinTime (spoken interpreted extraFromMember : Nat) (invited : Bool) : Bool :=
  countedSeconds spoken interpreted ≤ speakerSeconds + (if invited then extraFromMember else 0)

/-- Sec VI.F: speakers on no specific agenda item go after all agenda-related
speakers. Ranks the queue: agenda speakers first. -/
def speakerRank (onAgendaItem : Bool) : Nat := if onAgendaItem then 0 else 1

/-- Sec VI.F: the Bailiff silences the microphone "upon the second reminder
from the Clerk that a speaker's time has expired". -/
def micSilenced (remindersGiven : Nat) : Bool := 2 ≤ remindersGiven

/-- Sec VI.G: a sign, placard, poster or banner displayed in the Courtroom
during a meeting. -/
structure Display where
  impedesAisles : Bool := false
  interferesWithSeating : Bool := false
  obstructsView : Bool := false
  disturbsMeeting : Bool := false
  /-- A display or visual aid used in connection with a presentation to the Court. -/
  presentationAid : Bool := false
  deriving DecidableEq, Repr

/-- Sec VI.G: a display is forbidden only if used in one of the named ways,
and never if it is a presentation aid. -/
def displayAllowed (d : Display) : Bool :=
  d.presentationAid || !(d.impedesAisles || d.interferesWithSeating || d.obstructsView || d.disturbsMeeting)

/-- Things a speaker might bring to the podium (Sec VI.G). -/
inductive PodiumItem where
  /-- With `forReadingOrTranslation`. -/
  | cellphone (forReadingOrTranslation : Bool)
  | tapeRecorder | bag | handbagOrPurse | briefcaseOrSatchel | box | envelope
  /-- Other loose item, with whether it is used for the speaker's comments. -/
  | looseItem (usedForComments : Bool)
  deriving DecidableEq, Repr

/-- Sec VI.G: what may be brought to the speakers' podium. -/
def podiumAllowed : PodiumItem → Bool
  | .cellphone b => b
  | .looseItem b => b
  | _ => false

/-- Sec VI.G: audience conduct. -/
structure Conduct where
  profaneInsultingThreatening : Bool := false
  slurs : Bool := false
  /-- Applauding, booing, stamping, whistling, yelling, snapping or otherwise
  audibly expressing approval or disapproval in a loud and raucous manner
  calculated to disturb the meeting. -/
  raucousOutburst : Bool := false
  /-- Public recognition initiated by the Court (the exception). -/
  courtInitiatedRecognition : Bool := false
  forbiddenDisplay : Bool := false
  deriving DecidableEq, Repr

def disorderly (c : Conduct) : Bool :=
  c.profaneInsultingThreatening || c.slurs || (c.raucousOutburst && !c.courtInitiatedRecognition)
    || c.forbiddenDisplay

/-- Secs VI.G, VII.B: a disorderly person is ordered to leave (and the Bailiff
removes them) "at the request of the presiding officer or a majority of the
Court". -/
def removalOrdered (c : Conduct) (presiderRequests : Bool) (membersRequesting : Nat) : Bool :=
  disorderly c && (presiderRequests || courtSize < 2 * membersRequesting)

/-- Sec VI.G: refusing to abide by the Court's order "may result in a Contempt
of Court Citation". -/
def contemptPossible (orderedToLeave refused : Bool) : Bool := orderedToLeave && refused

/-- Sec VI.H: a media activity during a meeting. -/
structure MediaActivity where
  /-- Personnel or equipment (cameras, microphones, lights) located behind the bench. -/
  behindBench : Bool := false
  /-- Movements or setup that disrupt deliberations or the public's view. -/
  disruptive : Bool := false
  /-- An interview inside the Courtroom while the Court is in session. -/
  interviewInSession : Bool := false
  /-- Audio or video recording of the meeting. -/
  recording : Bool := false
  deriving DecidableEq, Repr

/-- Sec VI.H: recording is permitted (subject to reasonable rules); the three
named things are not. -/
def mediaAllowed (m : MediaActivity) : Bool :=
  !m.behindBench && !m.disruptive && !m.interviewInSession

/-! ### Sec VII: court personnel -/

/-- Sec VII.A: the County Judge presides; "When the County Judge is not
present, the senior (longest-serving) member of the Court present shall serve
as the Presiding Officer". The members tied for longest service. -/
def seniorCandidates (present : List Member) : List Member :=
  let top := present.foldl (fun m x => max m x.yearsServed) 0
  present.filter (·.yearsServed == top)

/-- Sec VII.A: the presiding officer, if the text determines one. -/
def presiding (present : List Member) : Option Member :=
  match present.find? (·.judge) with
  | some j => some j
  | none => match seniorCandidates present with
    | [m] => some m
    | _ => none

/-- Secs VII.C and VII.D: the meetings for which a parliamentarian and a Clerk
of the Court are assigned ("each Regular, Special, and Emergency meeting"). -/
def parliamentarianAssigned : MeetingKind → Bool
  | .regular | .special | .emergency => true
  | _ => false

def clerkAssigned : MeetingKind → Bool
  | .regular | .special | .emergency => true
  | _ => false

/-- Sec VII.B: a Bailiff serves "at all meetings". -/
def bailiffAssigned (_ : MeetingKind) : Bool := true

/-- Sec V.B timekeeping can run at a meeting only if both the Clerk (who keeps
time) and the Parliamentarian (who says when to start and stop) are there. -/
def timekeepingProvided (k : MeetingKind) : Bool := clerkAssigned k && parliamentarianAssigned k

/-- Sec VII.C: "The parliamentarian is not charged with enforcement of these Rules." -/
def parliamentarianEnforces : Bool := false

/-- Sec VII.B–F: who designates whom, and from where. -/
def designator : Officer → Option Officer
  | .bailiff => some .commissionersCourt
  | .parliamentarian => some .countyAttorney
  | .agendaDirector => some .countyAdministrator
  | .agendaCoordinator => some .countyAdministrator
  | _ => none

/-- Sec VII.D: the Clerk of the Court is "The Deputy County Clerk, or designee". -/
def clerkOfCourtFrom : Officer := .countyClerk

/-! ## 3. Statements and proofs -/

/-- Sec 2-1 against CN art. V § 18(b): four precincts, a five-member court. -/
theorem court_has_five_members : courtSize = 5 := rfl

/-- The quorum is a majority of the court. -/
theorem quorum_is_majority : courtSize < 2 * quorum ∧ ¬ courtSize < 2 * (quorum - 1) := by decide

/-- Sec II.E matches LG § 81.005(b) exactly. -/
theorem special_call_matches_state (j : Bool) (c : Nat) :
    mayCallSpecial j c = stateMayCallSpecial j c := rfl

/-- Three commissioners can call a special meeting and are themselves a quorum. -/
theorem three_commissioners_are_quorum : mayCallSpecial false 3 = true ∧ quorum ≤ 3 := by decide

/-- A notice up two business days is too late under GV § 551.043. -/
theorem two_days_notice_insufficient :
    postingComplies { cjcLobby := true, adminLobby := true, businessDaysBefore := 2 } = false := by decide

/-- Posting in only one of the two lobbies fails Sec II.B whatever the timing. -/
theorem both_lobbies_needed (n : Nat) :
    postingComplies { cjcLobby := true, adminLobby := false, businessDaysBefore := n } = false := by
  simp [postingComplies]

/-- Sec II.G: any item needing discussion leaves business court for the next
regular meeting. -/
theorem discussion_goes_to_regular (i : BItem) (hk : i.kind ≠ .other) (h : i.needsDiscussion = true) :
    businessCourtDisposition i = .nextRegularMeeting := by
  have : (i.kind == .other) = false := by simp [hk]
  simp [businessCourtDisposition, this, h]

/-- A time-sensitive item the Agenda Director has not approved does not go to business court. -/
theorem time_sensitive_needs_director :
    businessCourtDisposition { kind := .timeSensitive } = .notEligible := by decide

/-- **Business court openness.** Sec III says nothing about business court,
and Sec II.F leaves it out of the Open Meetings clause; state law opens it. -/
theorem business_court_openness_unstated :
    openUnderSecIII .business = none ∧ underOpenMeetingsClause .business = false
    ∧ openUnderState .business = true ∧ publicInvited .business = true := by decide

/-- Where Sec III does speak, it agrees with GV § 551.002 and with Sec VI.A. -/
theorem sec_III_agrees_with_state (k : MeetingKind) (b : Bool) (h : openUnderSecIII k = some b) :
    openUnderState k = b ∧ publicInvited k = b := by
  cases k <;> simp [openUnderSecIII] at h <;> subst h <;> decide

/-- Sec IV.B: an item approved in the budget process needs no fiscal review. -/
theorem budget_items_exempt (r : Request) (h : r.budgetApproved = true) : needsFiscalReview r = false := by
  simp [needsFiscalReview, h]

/-- Sec IV.B: a Commissioners Court office never needs the fiscal review. -/
theorem court_office_exempt (r : Request) (h : r.requester = .courtOffice) : needsFiscalReview r = false := by
  simp [needsFiscalReview, h]

/-- A department's unreviewed request with fiscal impact cannot be placed. -/
theorem unreviewed_fiscal_item_blocked :
    mayPlace { requester := .department, fiscalImpact := true } = false := by decide

/-- Members of the public cannot place agenda items (Sec IV.A names only County
Elected Officials and Departments). -/
theorem public_cannot_place (r : Request) (h : r.requester = .other) : mayPlace r = false := by
  simp [mayPlace, h]

/-- Sec IV.C: a consent agenda of any size costs one motion. -/
theorem consent_one_motion (n d : Nat) (h : 0 < n) : motionsNeeded n d = d + 1 := by
  have : n ≠ 0 := by omega
  simp [motionsNeeded, this]; omega

/-- Moving an item twice puts it back. -/
theorem move_twice_restores (k : ListKind) :
    listAtMeeting (listAtMeeting k true) true = k := by cases k <;> rfl

/-- **Dangling cross-reference.** Sec IV.D's "Section V(E)" names a part
Sec V does not have. -/
theorem ivD_cross_reference_dangling : "E" ∉ secVParts := by decide

/-- The order of business has 14 steps; public comments precede the consent
agenda and the items for discussion, consistent with Sec VI.D. -/
theorem order_of_business_shape :
    orderOfBusiness.length = 14
    ∧ orderOfBusiness.idxOf .publicComments < orderOfBusiness.idxOf .consent
    ∧ orderOfBusiness.idxOf .publicComments < orderOfBusiness.idxOf .discussion
    ∧ orderOfBusiness.idxOf .executiveSession < orderOfBusiness.idxOf .adjournment := by decide

/-- Resolutions never start after 4:00 pm. -/
theorem resolutions_by_four (t : Nat) : resolutionsStart t ≤ 960 := by
  simp [resolutionsStart]; omega

/-- **Two majorities.** With three members present, two votes move items
under Sec IV.F(1) but do not approve a change of order under Sec IV.F. -/
theorem reorder_majorities_differ : moveApprovedIVF1 2 3 = true ∧ reorderApprovedIVF 2 = false := by
  decide

/-- With the full court present the two agree. -/
theorem reorder_majorities_agree_full (y : Nat) : moveApprovedIVF1 y courtSize = reorderApprovedIVF y := rfl

/-- **"Without limitations, but ... not more than two".** Only the cap can be
applied at a regular meeting; business court is unlimited. -/
theorem resolutions_without_limitation_is_capped :
    resolutionsAllowed .regular 2 = true ∧ resolutionsAllowed .regular 3 = false
    ∧ resolutionsAllowed .business 50 = true := by decide

/-- **Bare quorum.** Two votes of three present adopt under Sec V.A. -/
theorem two_votes_can_adopt : adopted 2 3 = true ∧ adoptedWithLaw .ordinary 2 3 = true := by decide

/-- **Texas law governs.** A tax levy carried 2–1 with three present passes
Sec V.A but fails LG § 81.006(b)–(c). -/
theorem tax_levy_needs_state_rule : adopted 2 3 = true ∧ adoptedWithLaw .taxLevy 2 3 = false := by
  decide

/-- With fewer than a quorum present, no ordinary motion stands, whatever the tally. -/
theorem no_quorum_no_action (y p : Nat) (h : p < quorum) : adoptedWithLaw .ordinary y p = false := by
  have : ¬ quorum ≤ p := by omega
  simp [adoptedWithLaw, stateAllows, this]

/-- **Super majority undefined.** Whatever the super-majority threshold,
extensions by bare majority stop after two, so a majority alone gets an item at
most 30 minutes. -/
theorem majority_only_caps_at_30 :
    allowedMinutes majorityExtensionsMax = 30 := rfl

/-- A third extension turns on the undefined threshold: 3 of 5 votes suffice
if the super majority is 3, not if it is 4 (two-thirds of five, rounded up). -/
theorem third_extension_depends_on_threshold :
    extensionGranted 3 2 3 5 = true ∧ extensionGranted 4 2 3 5 = false := by decide

/-- The first two extensions need only a majority, whatever the threshold. -/
theorem first_extensions_by_majority (s k y p : Nat) (h : k < 2) :
    extensionGranted s k y p = (p < 2 * y) := by
  simp [extensionGranted, majorityExtensionsMax, h]

/-- Public speakers are not under the Sec V.B ten-minute rule. -/
theorem public_under_VI_not_V : underSecVBLimit .publicSpeaker = false := rfl

/-- Sec VI.A: at most fifteen remote public commenters a meeting (three per
member, five members), employees aside. -/
theorem remote_commenters_max : remoteCommentersPerMember * courtSize = 15 := rfl

/-- A fourth remote commenter for the same member is not allowed. -/
theorem fourth_remote_refused : remoteCommentAllowed 3 120 false = false := by decide

/-- A form submitted 59 minutes before the meeting is too late. -/
theorem form_59_minutes_late :
    mayAddress { formSubmitted := true, minutesBefore := 59 } = false
    ∧ mayAddress { formSubmitted := true, minutesBefore := 60 } = true := by decide

/-- No form, no address, whatever else. -/
theorem no_form_no_speech (s : PublicSpeaker) (h : s.formSubmitted = false) : mayAddress s = false := by
  simp [mayAddress, h]

/-- Interpretation time is free: a speaker using 60 seconds plus 60 seconds of
interpretation is within time. -/
theorem interpreter_time_free : withinTime 120 60 0 false = true ∧ withinTime 120 0 0 false = false := by
  decide

/-- The microphone stays live after the first reminder. -/
theorem first_reminder_not_silenced : micSilenced 1 = false ∧ micSilenced 2 = true := by decide

/-- A phone is allowed at the podium only for reading prepared comments or
translation; a briefcase never is. -/
theorem podium_rules : podiumAllowed (.cellphone true) = true ∧ podiumAllowed (.cellphone false) = false
    ∧ podiumAllowed .briefcaseOrSatchel = false := by decide

/-- Applause the Court itself initiated is not disorderly. -/
theorem court_recognition_allowed :
    disorderly { raucousOutburst := true, courtInitiatedRecognition := true } = false := by decide

/-- An orderly person is never removed, whoever asks. -/
theorem orderly_not_removed (c : Conduct) (h : disorderly c = false) (p : Bool) (n : Nat) :
    removalOrdered c p n = false := by simp [removalOrdered, h]

/-- Recording a meeting is allowed; an interview in the Courtroom in session is not. -/
theorem media_rules :
    mediaAllowed { recording := true } = true ∧ mediaAllowed { interviewInSession := true } = false := by
  decide

/-- The County Judge, when present, presides. -/
theorem judge_presides (ms : List Member) :
    presiding ({ judge := true } :: ms) = some { judge := true } := by
  simp [presiding, List.find?]

/-- **Seniority tie.** Two commissioners with eight years each and no judge
present: the text names no presiding officer. -/
theorem seniority_tie_unresolved :
    presiding [{ precinct := 1, yearsServed := 8 }, { precinct := 2, yearsServed := 8 },
               { precinct := 3, yearsServed := 2 }] = none := by decide

/-- **No parliamentarian at business court.** Secs VII.C–D assign neither
officer to business court, so Sec V.B timekeeping has no one to run it, though
business court has invocations (Sec IV.D) and a Bailiff (Sec VII.B). -/
theorem business_court_has_no_parliamentarian :
    parliamentarianAssigned .business = false ∧ timekeepingProvided .business = false
    ∧ bailiffAssigned .business = true := by decide

/-- Timekeeping is provided at every meeting that Sec VII names. -/
theorem timekeeping_for_named (k : MeetingKind) (h : k = .regular ∨ k = .special ∨ k = .emergency) :
    timekeepingProvided k = true := by
  rcases h with h | h | h <;> subst h <;> rfl

/-- Both agenda officers are designated by the County Administrator. -/
theorem agenda_officers_from_administrator :
    designator .agendaDirector = some .countyAdministrator
    ∧ designator .agendaCoordinator = some .countyAdministrator := ⟨rfl, rfl⟩

/-- Every task in `duties` has exactly one holder except none: each task listed
appears once. -/
theorem duties_unique : (duties.map Prod.snd).Nodup := by decide

/-- **Friday supplements against three business days.** Weekdays Monday = 0 …
Friday = 4. A supplemental item posted on the Friday before a meeting on
weekday `d` has been up `d + 1` business days before the meeting (counting the
Friday), which meets GV § 551.043(a) only from Wednesday on. -/
def businessDaysFromFriday (meetingWeekday : Nat) : Nat := meetingWeekday + 1

theorem friday_supplement_vs_three_business_days :
    (businessDaysFromFriday 1 < noticeBusinessDays) ∧ (noticeBusinessDays ≤ businessDaysFromFriday 2) := by
  decide

/-! ### Worked cases -/

-- Plats with no discussion go to business court; a contract someone wants to debate goes to the next regular meeting.
example : businessCourtDisposition { kind := .plats } = .businessCourt := by decide
example : businessCourtDisposition { kind := .contracts, needsDiscussion := true } = .nextRegularMeeting := by
  decide
-- A resolution its author designated for business court, needing no discussion.
example : businessCourtDisposition { kind := .resolution, authorDesignated := true } = .businessCourt := by
  decide
-- A department item that needs a supplemental budget, reviewed by OMB: may be placed.
example : hasFiscalImpact true false = true
    ∧ mayPlace { requester := .department, fiscalImpact := true, fiscalReviewDone := true } = true := by
  decide
-- Consent designation at hour 70 for a final posting at hour 96: timely; at hour 73: late.
example : consentDesignationTimely 70 96 = true ∧ consentDesignationTimely 73 96 = false := by decide
-- Regular business done at 2:30 pm: resolutions start at 2:30 pm.
example : resolutionsStart (14 * 60 + 30) = 870 := by decide
-- Five present, three in favour: adopted.
example : adopted 3 5 = true := by decide
-- A tax levy with four present and three votes: adopted under both.
example : adoptedWithLaw .taxLevy 3 4 = true := by decide
-- An item discussed with both majority extensions: 30 minutes.
example : allowedMinutes 2 = 30 := rfl
-- An invited speaker given 2 extra minutes by a Court member speaks 150 seconds: within time.
example : withinTime 150 0 120 true = true := by decide
-- The judge absent, the 12-year commissioner presides.
example : presiding [{ precinct := 1, yearsServed := 12 }, { precinct := 4, yearsServed := 3 }]
    = some { precinct := 1, yearsServed := 12 } := by decide
-- Waving a banner that blocks the aisle; the presiding officer asks: removal.
example : removalOrdered { forbiddenDisplay := !(displayAllowed { impedesAisles := true }) } true 0
    = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(2, "Sec_2-1_-_State_Law_Provisions"),
   (2, "Sec_II_Meetings"),
   (2, "Sec_III_Open_Meetings_Attendance"),
   (2, "Sec_IV_Agenda"),
   (2, "Sec_V_Court_Procedure"),
   (2, "Sec_VI_Public_Participation"),
   (2, "Sec_VII_Court_Personnel")]

#guard countyCitesExist countyCites

/-- State provisions the rules cite or rest on. -/
def cites : List (Code × String) :=
  [(.CN, "5.18"), (.LG, "81.001"), (.LG, "81.005"), (.LG, "81.006"), (.GV, "551.002"),
   (.GV, "551.043"), (.GV, "551.045")]

#guard citesExist cites

end TxLaw.Harris.Rules.AdministrationCourt
