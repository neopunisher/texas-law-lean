import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 25, Articles I and II: special events and street functions

Written from the printed code (Supplement No. 92; Chapter 25 as amended through
Ord. No. 2022-958), in three passes:

1. **Types** – the facts of a use of city property, an event, a filing (days
   before the event), deadlines counted in business days, money in cents.
2. **The text, clause by clause** – the § 25-1 policy, the § 25-2 definition of
   a special event, where a permit is needed (§§ 25-3, 25-4), the filing windows
   (§§ 25-5(c), 25-6(b)), the grounds for denial and revocation (§§ 25-7, 25-8,
   25-10), the security and traffic plan deadline (§ 25-9(b)), the appeal
   timetable (§ 25-11), transfers (§ 25-12), the ten percent share and fee
   waivers (§ 25-13), insurance (§ 25-14), indemnity (§ 25-15),
   co-sponsorship and revenue sharing (§§ 25-16, 25-17), the PPI adjustment
   (§ 25-19), the offense (§ 25-21); and for street functions (Article II) the
   major/minor line (§ 25-50), the permit (§§ 25-51, 25-52), police and traffic
   control and their deposits (§§ 25-53 to 25-56), indemnity and insurance
   (§§ 25-58, 25-59), the filing windows, review and hearing deadlines
   (§ 25-60), denial, revocation and appeal (§§ 25-61 to 25-63); and from
   Article III only the parade exemption (§ 25-114), as it bears on § 25-4.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **§ 25-1(b) and (c) each defer to the other.** (b) declares parks and streets
  open "Except as otherwise provided in this chapter or other applicable
  provisions of this Code"; (c) prohibits their use "Except as otherwise
  expressly permitted in this Code". If (c) is something "otherwise provided",
  a lawful walk in a park is prohibited; if (b) is an express permission, it is
  open (`policy_b_and_c_each_yields`). The second reading is modelled: (c) then
  only reaches property (b) does not open (`policy_reconciled`).
* **"Shall approve" and "may also deny".** § 25-52(a): the director "shall
  approve" a street function application unless one of two things is found;
  § 25-61(b) lets the director "also deny" it on others, such as a past failure
  (`approval_duty_and_denial_power_collide`). Read with § 25-61 as a further
  exception.
* **The § 25-3 area list does no work in § 25-4.** A permit is needed in a
  § 25-3 area "or any other area of any park, street, or other city property",
  and every special event uses city property by definition; so the permit duty
  is the same with or without the list (`area_list_is_vacuous`).
* **A march is a parade and so a special event, yet a demonstration without a
  reservation is not.** § 25-2 includes "a parade as described in article III"
  and excludes "a demonstration or expressive activity that does not involve
  the reservation" of city property; an unreserved protest march on a street
  meets both (`march_is_both`). § 25-4(b) sends a parade-only event to
  Article III "exclusively", which is how it would be read.
* **The plan deadline can be impossible to meet.** § 25-9(b): the security or
  traffic control plan is due "within three business days of receipt of the
  request but in no event less than ten business days prior to the special
  event"; the director's request has no deadline, and a request received fewer
  than ten business days out cannot be met (`late_request_cannot_be_met`).
* **The ten percent can reach far past the admissions.** § 25-13(b): when "an
  admission fee is charged", the fee "shall include ten percent of the gross
  revenue derived from the special event", and § 25-2 "gross revenues" includes
  sponsorship, broadcast and concession money. A $1 admission at an event with
  $1,000,000 of sponsorship costs $100,000.10; no admission costs nothing
  (`one_dollar_admission_cliff`). Both readings are modelled.
* **The insurance waiver has two sentences.** § 25-14(c) bars decreasing or
  waiving insurance for events selling alcohol, and allows it otherwise on a
  written request; then it lets the director "increase, decrease, or waive" on
  the listed criteria with neither condition (`waiver_sentences_differ`); read
  together, the specific bar would govern.
* **§ 25-19 has nothing to adjust.** It raises "the fees set out herein" each
  year by the PPI; Articles I to V set out no fee amount (every fee is in "the
  city fee schedule" or set "by motion"; the only number is the ten percent
  share, a rate) (`no_fees_set_out_herein`). The ratchet itself never lowers a
  fee (`ppi_never_lowers`).
* **Penalties differ by article.** § 25-21 fines up to $2,000 for an offense
  "under this article" (Article I), with no mental state stated, so § 1-6(b)
  requires knowledge. Article II makes an unpermitted street
  function "unlawful" (§ 25-51) but sets no penalty, so § 1-6(a) applies, up to
  $500 a day (`street_function_penalty_is_general`). The same unpermitted
  block party is a $2,000 offense if it is part of a larger special event, $500
  if it is the whole event (§ 25-4(b)).
* **"More than 120" and "not less than 120".** § 25-60(a): a major function
  must be filed "not less than 120 days" before; a minor function keeps its
  appeal to council only if filed "more than 120 days" before. At exactly 120
  days the major function is timely and the minor one has lost its appeal
  (`minor_at_120_loses_appeal`). Whether a major function has a council appeal
  at all is not said (§ 25-63 "where a right of appeal ... exists").
* **Ten days and ten business days.** A minor-function applicant has "ten days
  following the date the MOSE director mails the notice" to ask for a hearing
  (§ 25-60(b)); an Article I applicant has "ten business days" (§ 25-11)
  (`minor_hearing_window_shorter`).

Checked and found consistent: the major-function timetable fits (filed at 120
days, the ten-business-day completeness review ends at least 106 days out,
before the 90-day objection cut-off: `major_timetable_fits`); the § 25-11
appeal runs at most 30 business days to council notice (`appeal_bound`).

Choices, each marked "**A choice:**" where made: "N days prior" counts the
event day as day 0 and the filing day as day N (§ 1-2 "Computation of time");
business days are counted by the caller; money is in whole cents.

Not modelled: the content of forms, maps and regulations (§§ 25-3(b), 25-4(c),
25-20); accounting and deposits of city revenue (§§ 25-18, 25-57); the
judgment standards (adequate resources, unreasonable interference, threat to
safety), which are Bool inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch25SpecialEvents

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Chapter 25 cites no Texas statute in Articles I and II; the authority for
enforcing a city ordinance by fine is Local Government Code § 54.001. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["25-1", "25-2", "25-3", "25-4", "25-5", "25-6", "25-7", "25-8", "25-9", "25-10",
   "25-11", "25-12", "25-13", "25-14", "25-15", "25-16", "25-17", "25-19", "25-21",
   "25-50", "25-51", "25-52", "25-53", "25-54", "25-55", "25-56", "25-58", "25-59",
   "25-60", "25-61", "25-62", "25-63", "25-114"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- Kinds of city property named in § 25-1. -/
inductive Place where
  | park | street | otherCityProperty
  deriving DecidableEq, Repr

/-- A use of city property, for § 25-1. -/
structure Use where
  place : Place
  /-- "generally accessible to the public" (§ 25-1(b)) -/
  generallyAccessible : Bool
  lawful : Bool
  /-- some provision of the Code other than § 25-1(b) expressly permits it -/
  expresslyPermittedElsewhere : Bool
  /-- some provision of this chapter or of the Code, other than § 25-1(c),
  provides otherwise than § 25-1(b) -/
  otherwiseProvided : Bool
  deriving DecidableEq, Repr

/-- The facts of a gathering, for the § 25-2 definition. -/
structure Event where
  /-- "involves the reservation and temporary use of all or a portion of a public
  park, park road, public street, or other city property" -/
  reservesCityProperty : Bool
  /-- one of the listed features: entertainment, dancing, music, ..., sale of
  merchandise, food, or alcohol, or mass participation sports "that require the
  significant provision or coordination of city services" (a judgment: an input) -/
  listedFeature : Bool
  /-- "the rental of a park building or other city facilities that are available
  to the general public for rental on a regular basis" -/
  regularFacilityRental : Bool
  /-- a street function (Article II) -/
  streetFunction : Bool
  /-- a parade (Article III) -/
  parade : Bool
  /-- a demonstration or expressive activity (§ 25-2) -/
  demonstration : Bool
  /-- it is in an area listed in § 25-3(a) -/
  inDesignatedArea : Bool
  /-- it is on a park, street, or other city property -/
  onCityProperty : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-! ### § 25-1: policy -/

/-- § 25-1(b): "Except as otherwise provided in this chapter or other applicable
provisions of this Code, all park areas and streets generally accessible to the
public are declared to be open to any person or group of persons for any lawful
use". § 25-1(c) is taken up by the two readings below. -/
def openUnderB (u : Use) : Bool :=
  (u.place == .park || u.place == .street) && u.generallyAccessible && u.lawful &&
    !u.otherwiseProvided

/-- § 25-1(c): "Except as otherwise expressly permitted in this Code, the use of
parks, streets or other city property is prohibited." Read with (b) as no
express permission: only a permission elsewhere counts. -/
def prohibitedLiteral (u : Use) : Bool := !u.expresslyPermittedElsewhere

/-- (b) on that reading: (c) is in "this chapter" and so is something "otherwise
provided", to which (b) yields. -/
def openUnderBYieldingToC (u : Use) : Bool := openUnderB u && !prohibitedLiteral u

/-- § 25-1(c), read with (b) as itself an express permission in "this Code".
**A choice:** this reading, so that (b) opens something. -/
def prohibitedReconciled (u : Use) : Bool :=
  !(u.expresslyPermittedElsewhere || openUnderB u)

/-! ### § 25-2: special event -/

/-- § 25-2 "Special event means a festival, celebration, or gathering that
involves the reservation and temporary use of ... city property that includes
one or more of the following ...". "The term includes a street function ... and
a parade". "The term does not include the rental of a park building ...
Additionally, the term does not include a demonstration or expressive activity
that does not involve the reservation of" city property. The inclusion of
street functions and parades is applied first, as written. -/
def isSpecialEvent (e : Event) : Bool :=
  e.streetFunction || e.parade ||
    (e.reservesCityProperty && e.listedFeature && !e.regularFacilityRental)

/-- The § 25-2 exclusion of demonstrations, on its own. -/
def excludedDemonstration (e : Event) : Bool := e.demonstration && !e.reservesCityProperty

/-! ### §§ 25-3, 25-4: where a permit is needed -/

/-- § 25-4(b): "any special event consisting solely of a street function or a
parade ... shall be governed exclusively under the provisions of such articles". -/
def governedByArticleI (e : Event) (otherParts : Bool) : Bool :=
  isSpecialEvent e && (otherParts || !(e.streetFunction || e.parade))

/-- A parade standing alone that Article III exempts: § 25-4(b) sends it there,
and § 25-114(a) says "no permit shall be required". `exempt25_114` is that
section's test (`Ch25ParadesMusicEvents.exempt`). -/
def exemptLoneParade (e : Event) (otherParts exempt25_114 : Bool) : Bool :=
  e.parade && !e.streetFunction && !otherParts && exempt25_114

/-- § 25-4(a): "It shall be unlawful for any person to conduct a special event
... in any of the areas designated in subsection (a) of section 25-3 of this
Code or any other area of any park, street, or other city property without first
having secured a permit"; not for a lone parade exempt under § 25-114. -/
def permitRequired (e : Event) (otherParts exempt25_114 : Bool) : Bool :=
  isSpecialEvent e && (e.inDesignatedArea || e.onCityProperty) &&
    !exemptLoneParade e otherParts exempt25_114

/-! ### §§ 25-5(c), 25-6(b): when an application may be filed -/

/-- An Article I filing. `daysBefore` is the number of days from filing to the
event date. **A choice:** the event day is day 0 and the filing day is day
`daysBefore` (§ 1-2 "Computation of time"). -/
structure Filing where
  daysBefore : Nat
  /-- "a request to close a freeway entrance ramp or any portion of a
  state-owned controlled access highway" -/
  closesFreeway : Bool
  deriving DecidableEq, Repr

/-- § 25-6(b): "No application shall be accepted for filing that is submitted
prior to 365 consecutive days immediately preceding the date(s) sought";
§ 25-5(c): a freeway closure "shall be filed not less than 90 days prior". -/
def acceptable (f : Filing) : Bool :=
  f.daysBefore ≤ 365 && (!f.closesFreeway || 90 ≤ f.daysBefore)

/-- § 25-6(b): "A permit application filed fewer than 30 days prior ... will
require an additional expedited processing fee", and the director "may ...
deny" it. -/
def expedited (f : Filing) : Bool := f.daysBefore < 30

/-- § 25-6(b): "An application received first in time shall be the first in
right; provided that if two or more conflicting applications are received
simultaneously, precedence shall be determined by an impartial means of
chance." `some true`: the first wins; `none`: chance decides. -/
def firstInRight (stampA stampB : Nat) : Option Bool :=
  if stampA < stampB then some true else if stampB < stampA then some false else none

/-! ### § 25-7: reasons the director "shall deny" -/

/-- § 25-7 (1)–(14). Several are judgments ("adequate personnel resources",
"inappropriate for the area", "sufficient safety"): inputs. -/
structure DenialGrounds where
  areaReserved : Bool            -- (1)
  feeUnpaid : Bool               -- (2)
  parkConsentMissing : Bool      -- (3) §§ 32-5, 32-8, 32-32, 32-301
  planMissing : Bool             -- (4)
  noPersonnel : Bool             -- (5)
  inappropriateForArea : Bool    -- (6)
  untimelyOrIncomplete : Bool    -- (7)
  falsehood : Bool               -- (8)
  insuranceLate : Bool           -- (9)
  pastFeesUnpaid : Bool          -- (10)
  unsafeSetup : Bool             -- (11)
  unlawful : Bool                -- (12)
  otherAgencyApproval : Bool     -- (13)
  restrictedArea : Bool          -- (14)
  deriving DecidableEq, Repr

/-- § 25-7: "the MOSE director shall deny an application if" any ground holds. -/
def mustDeny (g : DenialGrounds) : Bool :=
  g.areaReserved || g.feeUnpaid || g.parkConsentMissing || g.planMissing ||
  g.noPersonnel || g.inappropriateForArea || g.untimelyOrIncomplete || g.falsehood ||
  g.insuranceLate || g.pastFeesUnpaid || g.unsafeSetup || g.unlawful ||
  g.otherAgencyApproval || g.restrictedArea

/-- § 25-8(b): "If the denial is based upon item (1), (6), or (14) of section
25-7 ... the MOSE director shall advise the special event organizer of
alternative areas". -/
def mustOfferAlternatives (g : DenialGrounds) : Bool :=
  g.areaReserved || g.inappropriateForArea || g.restrictedArea

/-- § 25-7(7) "The application was not timely filed": a filing that § 25-5(c)
or § 25-6(b) would not accept. -/
def untimely (f : Filing) : Bool := !acceptable f

/-! ### § 25-9(b): the security or traffic control plan -/

/-- § 25-9(b): "The security control plan or traffic control plan shall be
provided within three business days of receipt of the request but in no event
less than ten business days prior to the special event." Counting business days
remaining before the event: the request arrives with `req` left; a plan handed
in with `p` left is on time if it is no later than three business days after the
request and at least ten before the event. -/
def planOnTime (req p : Nat) : Bool := p ≤ req && req ≤ p + 3 && 10 ≤ p

/-! ### §§ 25-10, 25-11: revocation and appeal -/

/-- § 25-10(a): grounds on which a permit "may be revoked" (1)–(4). -/
def mayRevoke (permitConditionBroken immediateThreat otherPermitMissing issuedInError : Bool) :
    Bool :=
  permitConditionBroken || immediateThreat || otherPermitMissing || issuedInError

/-- § 25-10(b), (c): revocation notice must be written unless an immediate
threat to health or safety lets the director give it "verbally". -/
def verbalNoticeAllowed (immediateThreat : Bool) : Bool := immediateThreat

/-- § 25-11 deadlines, in business days: file the request for a hearing
"within ten business days of the date of such denial"; hearing "within ten
business days of the receipt of such request"; written decision "within five
business days of the date of the hearing"; appeal to council "within five
business days of the date of such decision". § 25-10(d) applies them to
revocations. -/
def appealFileBD : Nat := 10
def hearingBD : Nat := 10
def decisionBD : Nat := 5
def councilNoticeBD : Nat := 5

/-- Is an appeal step on time: `elapsed` business days after the triggering day. -/
def withinBD (limit elapsed : Nat) : Bool := elapsed ≤ limit

/-! ### § 25-12: transfers -/

/-- § 25-12: "Permits may not be transferred or assigned under any circumstances." -/
def transferAllowed (_circumstance : Bool) : Bool := false

/-! ### § 25-13: fees, the ten percent share, waivers -/

/-- § 25-13(b): "In the event an admission fee is charged ... and in the absence
of a revenue sharing agreement under section 25-17 ..., the fee applicable
thereto shall include ten percent of the gross revenue derived from the special
event". Reading 1, as § 25-2 defines gross revenues (all revenues, including
sponsorship, broadcast and concessions). In cents. -/
def tenPercentAllRevenue (admissionCharged rsa : Bool) (grossRevenue : Cents) : Cents :=
  if admissionCharged && !rsa then grossRevenue / 10 else 0

/-- Reading 2: "the fee applicable thereto" is the fee on the admissions, so ten
percent of admission receipts only. -/
def tenPercentAdmissions (admissionCharged rsa : Bool) (admissionReceipts : Cents) : Cents :=
  if admissionCharged && !rsa then admissionReceipts / 10 else 0

/-- § 25-13(d): the director, with the appropriate director's concurrence, "may
waive fees for city produced or city sponsored special events or any special
event designated by the mayor ... provided funds are available". -/
def mayWaiveFees (cityProduced mayorDesignated fundsAvailable directorConcurs : Bool) : Bool :=
  (cityProduced || mayorDesignated) && fundsAvailable && directorConcurs

/-! ### §§ 25-14, 25-15, 25-59: insurance and indemnity -/

/-- § 25-14(a): commercial general liability "in an amount not less than
$500,000.00 per occurrence and $1,000,000.00 aggregate". In cents. -/
def minPerOccurrence : Cents := dollars 500_000
def minAggregate : Cents := dollars 1_000_000

/-- § 25-14(b): the insurer gives "15 business days advance written notice of
cancellation". -/
def cancellationNoticeBD : Nat := 15

/-- An insurance policy, for § 25-14(a), (b). -/
structure Policy where
  perOccurrence : Cents
  aggregate : Cents
  cancelNoticeBD : Nat
  cityAdditionalInsured : Bool
  texasCarrier : Bool
  subrogationWaived : Bool
  deriving DecidableEq, Repr

/-- § 25-14(a), (b), unless the amount has been changed under (c). -/
def policyMeets (p : Policy) : Bool :=
  minPerOccurrence ≤ p.perOccurrence && minAggregate ≤ p.aggregate &&
  cancellationNoticeBD ≤ p.cancelNoticeBD && p.cityAdditionalInsured && p.texasCarrier &&
  p.subrogationWaived

/-- § 25-14(c), first sentence: "Except for special events in which the sale of
alcoholic beverages is authorized, the MOSE director may decrease or waive
insurance requirements after receipt of a written request from the special event
organizer". -/
def mayWaiveFirst (alcoholSales writtenRequest : Bool) : Bool := !alcoholSales && writtenRequest

/-- § 25-14(c), second sentence: "The MOSE director may increase, decrease, or
waive the amount of insurance required ... utilizing the following criteria"
(1)–(5), with no exception for alcohol. -/
def mayWaiveSecond (_alcoholSales : Bool) : Bool := true

/-- § 25-15 (and § 25-58 for street functions): the organizer and those on whose
behalf it applies "must covenant and agree in writing" to indemnify the city;
§ 25-59 applies § 25-14 to street functions. A permit's paper conditions. -/
def papersComplete (indemnitySigned : Bool) (p : Policy) (insuranceWaived : Bool) : Bool :=
  indemnitySigned && (insuranceWaived || policyMeets p)

/-! ### §§ 25-16, 25-17: co-sponsorship and revenue sharing -/

/-- § 25-16(a): the director "may approve a city co-produced or city
co-sponsored special event provided" (1) it is approved and funds and personnel
are available, and (2) it furthers a public purpose or promotes civic pride. -/
def coSponsorEligible (approved fundsAndPersonnel publicPurpose civicPride : Bool) : Bool :=
  approved && fundsAndPersonnel && (publicPurpose || civicPride)

/-- § 25-16(b): co-sponsorship of an event "involving commercial activity shall
require a revenue sharing agreement". -/
def needsRevenueSharing (commercial : Bool) : Bool := commercial

/-- § 25-16(c): event user fees for a co-sponsored event "consisting solely of
non-commercial activity shall be waived provided the special event organizer
maintains" the property in good order. -/
def coSponsorFeesWaived (commercial maintained : Bool) : Bool := !commercial && maintained

/-- § 25-17(b): "No revenue sharing agreement may be approved ... unless all
city costs are reasonably anticipated to be recovered, or such costs have been
approved for waiver". In cents. -/
def rsaApprovable (cityCosts anticipatedCityReturn : Cents) (waived : Bool) : Bool :=
  waived || cityCosts ≤ anticipatedCityReturn

/-! ### § 25-19: the PPI adjustment -/

/-- § 25-19: fees "shall be automatically increased on the first day of each
subsequent fiscal year by a percentage equal to the percentage increase to the
Producers Price Index, if any"; "If there is a decrease or if there is no
increase ..., the fees for that year shall remain the same". Fee in cents, index
values as whole numbers. -/
def ppiAdjust (fee : Cents) (prevIndex curIndex : Nat) : Cents :=
  if 0 < prevIndex ∧ prevIndex < curIndex then fee * curIndex / prevIndex else fee

/-- The dollar fees Articles I to V themselves "set out": none. Every fee is
"stated ... in the city fee schedule" (§§ 25-5(b), 25-6(b), 25-60(e),
25-102(f)(2), 25-105(e), 25-156.1, 25-163(b)) or "established by the city council
by motion" (§ 25-13(a)). -/
def feesSetOutHerein : List Cents := []

/-! ### § 25-21 and § 1-6: penalties -/

/-- § 25-21(b): "a fine not to exceed $2,000.00". -/
def maxFineArticleI : Cents := dollars 2_000

/-- § 25-21(a): conducting a special event "(1) Without an approved special
event permit; (2) After the approved special event permit is suspended or
revoked; or (3) In violation of an approved permit provisions". No mental state
is prescribed and the fine exceeds $500, so § 1-6(b) requires that "he acted
with knowledge with respect to the nature of his conduct or to circumstances
surrounding his conduct": `knowing` is that finding. -/
def offense25_21 (hasPermit suspendedOrRevoked violatesPermit knowing : Bool) : Bool :=
  (!hasPermit || suspendedOrRevoked || violatesPermit) &&
  (!knowledgeRequired maxFineArticleI false || knowing)

-- § 1-6(a): where "no specific penalty is provided", "a fine of not exceeding
-- $500.00" (`Common.generalFineCap`); "Each day any violation ... shall continue
-- shall constitute a separate offense" (`Common.perDay`).

/-- The fine that applies to conducting a function without a permit: § 25-21
if the function is part of a larger Article I special event, § 1-6 if it is a
street function or parade alone (§ 25-4(b)); none for a parade § 25-114
exempts. -/
def fineForUnpermitted (e : Event) (otherParts exempt25_114 : Bool) : Cents :=
  if exemptLoneParade e otherParts exempt25_114 then 0
  else if governedByArticleI e otherParts then maxFineArticleI else generalFineCap

/-! ### Article II: street functions -/

/-- A street function, for § 25-50. -/
structure Function where
  /-- closes a portion of a major thoroughfare or major collector street -/
  closesMajorStreet : Bool
  /-- "a race or fun run ... closed and opened on a rolling basis" -/
  rollingRace : Bool
  /-- within the central business district (with the named stretches of Allen
  Parkway and Memorial Drive) -/
  inCBD : Bool
  /-- the closure, in minutes of the day (start, end); an end before the start
  means it runs past midnight into the next day. A closure of a day or more is
  given piece by piece, and the function is major if any piece is. -/
  closureStart : Nat
  closureEnd : Nat
  /-- the day it starts is a Saturday, Sunday or a holiday on which city offices
  close -/
  weekendOrHoliday : Bool
  /-- the same for the next day; read only when the closure runs past midnight -/
  nextDayWeekendOrHoliday : Bool
  deriving DecidableEq, Repr

/-- § 25-50 exception (2): no closure "during the hours of 7:00 a.m. through 6:00
p.m. on any day that is not a Saturday, Sunday or holiday". **A choice:**
"through" includes both ends, and a closure meets the window if they share a
minute. Past midnight, the first day is closed from the start to midnight and
the second from midnight to the end. -/
def closesInWeekdayDay (f : Function) : Bool :=
  if f.closureStart ≤ f.closureEnd then
    !f.weekendOrHoliday && decide (f.closureStart ≤ hm 18 0 ∧ hm 7 0 ≤ f.closureEnd)
  else
    (!f.weekendOrHoliday && decide (f.closureStart ≤ hm 18 0)) ||
    (!f.nextDayWeekendOrHoliday && decide (hm 7 0 ≤ f.closureEnd))

/-- § 25-50 "Major function ... means any function that will involve the closure
of any portion of a major thoroughfare or major collector street, except" (1) a
rolling race or (2) a CBD function with no weekday-daytime closure. -/
def isMajor (f : Function) : Bool :=
  f.closesMajorStreet && !f.rollingRace && !(f.inCBD && !closesInWeekdayDay f)

/-- § 25-51: a permit is needed to use a street for a function "requiring the
closing of the street or a portion thereof to normal vehicular traffic". -/
def streetPermitRequired (closesStreet : Bool) : Bool := closesStreet

/-- § 25-52(a) by itself: the director "shall approve the application ... unless"
the function "will unreasonably interfere" (a judgment, weighed on the (b)
criteria) or the organizer "fails to demonstrate that it will comply". -/
def mustApproveStreetAlone (unreasonableInterference failsToDemonstrate : Bool) : Bool :=
  !unreasonableInterference && !failsToDemonstrate

/-- § 25-52(a) with § 25-61, under which the director "may deny" (a), and "may
also deny" (b), on further grounds. **A choice:** those grounds
(`mayDenyStreet`) are a further exception to "shall approve"; otherwise they
would do nothing where neither § 25-52(a) ground exists. -/
def mustApproveStreet (unreasonableInterference failsToDemonstrate groundUnder25_61 : Bool) :
    Bool :=
  mustApproveStreetAlone unreasonableInterference failsToDemonstrate && !groundUnder25_61

/-- § 25-53: the organizer either (1) pays for police, with "a deposit
sufficient to cover the cost ... not less than 10 business days prior to the
event", or (2) furnishes a security control plan with officers it pays itself;
"no law enforcement officer who is regularly employed by the city may be
utilized under this item (2) unless the officer executes an understanding of
third party compensation"; and the chief "may require that all or a portion of
the designated number of peace officers be on-duty Houston Police Officers for
which the special event organizer shall make payment to the city under item (1)",
so the on-duty share is then paid for by deposit, as under (1). -/
inductive PoliceOption where
  | cityOfficers (depositBDBefore : Nat)
  | ownOfficers (usesCityEmployedOfficers allSigned chiefRequiresOnDuty : Bool)
      (onDutyDepositBDBefore : Nat)
  deriving DecidableEq, Repr

def policeOk : PoliceOption → Bool
  | .cityOfficers d => 10 ≤ d
  | .ownOfficers city signed onDuty d => (!city || signed) && (!onDuty || 10 ≤ d)

/-- § 25-54: "at least one lane ... capable of being opened at all times", "a
person on-site ... to coordinate", and a public address system "if the police
chief determines that the system is necessary or desirable to facilitate
emergency responses". -/
def emergencyOk (laneOpenable coordinatorOnSite paNecessary paDesirable paProvided : Bool) : Bool :=
  laneOpenable && coordinatorOnSite && (!(paNecessary || paDesirable) || paProvided)

/-- §§ 25-55, 25-56: Houston Public Works either deploys the devices itself (and
the organizer pays "not less than ten business days prior"), or requires the
organizer's own traffic control plan and personnel. -/
inductive TrafficOption where
  | cityDeploys (paidBDBefore : Nat)
  | organizerPlan (planApproved personnelHired : Bool)
  deriving DecidableEq, Repr

def trafficOk : TrafficOption → Bool
  | .cityDeploys d => 10 ≤ d
  | .organizerPlan a h => a && h

/-- A street function filing, for § 25-60(a). -/
structure FunctionFiling where
  major : Bool
  closesRamp : Bool
  daysBefore : Nat
  deriving DecidableEq, Repr

/-- § 25-60(a): "no sooner than 365 days prior" (moved to the next business day
if the 365th falls on a weekend or holiday: `earliestShift` days later); a major
function "not less than 120 days", a minor one "not less than 40 days", and a
minor one closing a freeway ramp "not less than 90 days". -/
def functionTimely (f : FunctionFiling) (earliestShift : Nat) : Bool :=
  f.daysBefore + earliestShift ≤ 365 &&
  (if f.major then 120 ≤ f.daysBefore else 40 ≤ f.daysBefore) &&
  (f.major || !f.closesRamp || 90 ≤ f.daysBefore)

/-- § 25-60(a)(i): "a special event organizer for a minor function who wishes to
retain the right of an appeal to city council shall file an application more
than 120 days prior". -/
def minorKeepsCouncilAppeal (f : FunctionFiling) : Bool := !f.major && 120 < f.daysBefore

/-- § 25-60(f): applications are accepted "between the hours of 8:00 a.m. and
5:00 p.m. on any day that is not a Saturday, Sunday, or day observed as a
holiday". -/
def acceptedAt (businessDay : Bool) (minute : Nat) : Bool :=
  businessDay && decide (hm 8 0 ≤ minute ∧ minute ≤ hm 17 0)

/-- § 25-60(b), (c), (g) deadlines: minor decision "within ten business days";
hearing request "within ten days following the date the MOSE director mails the
notice"; major completeness review "within ten business days"; objections
received "not later than 90 days prior"; a modified location "not more than two
calendar days after receipt of notice". -/
def minorDecisionBD : Nat := 10
def minorHearingRequestDays : Nat := 10
def majorCompletenessBD : Nat := 10
def objectionCutoffDays : Nat := 90
def modifyLocationDays : Nat := 2

/-- Calendar days that `n` business days can span at most, with no holidays:
a run of business days starting on a Friday crosses each weekend. -/
def calendarSpan (bd : Nat) : Nat := bd + 2 * ((bd + 4) / 5)

/-- § 25-61: the director "may deny" a street function permit on (a) or
(b)(1)–(5). -/
def mayDenyStreet (applicationDefective unwilling unwillingApp pastFailure servicesAffected
    refusedToModify : Bool) : Bool :=
  applicationDefective || unwilling || unwillingApp || pastFailure || servicesAffected ||
    refusedToModify

/-- § 25-62(a)(1)–(5): grounds to revoke a street function permit (one more than
§ 25-10: unwillingness to follow the application). -/
def mayRevokeStreet (cond threat otherPermit error unwilling : Bool) : Bool :=
  cond || threat || otherPermit || error || unwilling

/-- § 25-63: "Where a right of appeal to city council exists" the appeal follows
§ 25-11; otherwise "the decision of the hearing officer shall exhaust" remedies. -/
inductive AppealPath where
  | toCouncil | hearingOfficerFinal
  deriving DecidableEq, Repr

def appealPath (councilRight : Bool) : AppealPath :=
  if councilRight then .toCouncil else .hearingOfficerFinal

/-! ## 3. Statements and proofs -/

/-- The same lawful walk in a park: prohibited if (b) yields to (c), open if (b)
is (c)'s express permission. -/
theorem policy_b_and_c_each_yields :
    let u : Use := ⟨.park, true, true, false, false⟩
    (prohibitedLiteral u = true ∧ openUnderBYieldingToC u = false) ∧
    (openUnderB u = true ∧ prohibitedReconciled u = false) := by decide

/-- With (b) yielding to (c), no use is both open and prohibited. -/
theorem yielding_never_open_and_prohibited (u : Use) (h : openUnderBYieldingToC u = true) :
    prohibitedLiteral u = false := by
  simp only [openUnderBYieldingToC, Bool.and_eq_true, Bool.not_eq_true'] at h
  exact h.2

/-- A provision elsewhere that provides otherwise takes a park out of (b). -/
example : openUnderB ⟨.park, true, true, false, true⟩ = false := by decide

/-- Read with (b) as an express permission, no use (b) opens is prohibited;
(c) still reaches other city property. -/
theorem policy_reconciled (u : Use) (h : openUnderB u = true) :
    prohibitedReconciled u = false := by
  simp [prohibitedReconciled, h]

example : prohibitedReconciled ⟨.otherCityProperty, true, true, false, false⟩ = true := by decide

/-- Every special event that is not a street function or parade reserves city
property, so it is on city property, and § 25-4's duty does not depend on the
§ 25-3 list: with `onCityProperty` following from the reservation, adding or
removing the designated area changes nothing. -/
theorem area_list_is_vacuous (e : Event) (o x : Bool) (h : e.onCityProperty = true) :
    permitRequired e o x = permitRequired { e with inDesignatedArea := false } o x := by
  cases e; simp_all [permitRequired, exemptLoneParade, isSpecialEvent]

/-- A small parade that meets § 25-114 needs no permit and draws no fine; one
that does not meet it needs a permit, $500; the exemption does not reach a parade
that is part of a larger event. -/
example :
    let p : Event := ⟨false, false, false, false, true, false, false, true⟩
    permitRequired p false true = false ∧ fineForUnpermitted p false true = 0 ∧
    permitRequired p false false = true ∧ fineForUnpermitted p false false = dollars 500 ∧
    permitRequired p true true = true ∧ fineForUnpermitted p true true = dollars 2_000 := by decide

/-- An unreserved protest march on a street is a parade, so a special event,
and also a demonstration that § 25-2 says is not one. -/
theorem march_is_both :
    let e : Event := ⟨false, false, false, false, true, true, false, true⟩
    isSpecialEvent e = true ∧ excludedDemonstration e = true ∧
      governedByArticleI e false = false := by decide

/-- A demonstration that is not a march and reserves nothing is never a special event. -/
theorem demonstration_without_reservation (e : Event)
    (h1 : e.reservesCityProperty = false) (h2 : e.streetFunction = false) (h3 : e.parade = false) :
    isSpecialEvent e = false := by
  simp [isSpecialEvent, h1, h2, h3]

/-- A plan requested with `req` business days left can be handed in on time
exactly when `req` is at least ten. -/
theorem plan_feasible_iff (req : Nat) : (∃ p, planOnTime req p = true) ↔ 10 ≤ req := by
  constructor
  · rintro ⟨p, hp⟩
    simp [planOnTime] at hp; omega
  · intro h; exact ⟨req, by simp [planOnTime]; omega⟩

/-- So a request received nine business days out cannot be met. -/
theorem late_request_cannot_be_met : ∀ p, planOnTime 9 p = false := by
  intro p; simp [planOnTime]; omega

/-- A request received 20 business days out: the plan is due by the 17th. -/
example : planOnTime 20 17 = true ∧ planOnTime 20 16 = false := by decide

/-- From denial to the last day for notice to council: at most 30 business days. -/
theorem appeal_bound : appealFileBD + hearingBD + decisionBD + councilNoticeBD = 30 := by decide

/-- A permit is never transferable. -/
theorem never_transferable (c : Bool) : transferAllowed c = false := rfl

/-- $1 of admission at an event with $1,000,000 in sponsorship: under the
all-revenue reading the city's share is $100,000.10; with no admission charged,
nothing; under the admissions reading, ten cents. -/
theorem one_dollar_admission_cliff :
    tenPercentAllRevenue true false (1_000_000_00 + 1_00) = 100_000_10 ∧
    tenPercentAllRevenue false false 1_000_000_00 = 0 ∧
    tenPercentAdmissions true false 1_00 = 10 := by decide

/-- A revenue sharing agreement displaces the ten percent under either reading. -/
theorem rsa_displaces (adm : Bool) (g : Cents) :
    tenPercentAllRevenue adm true g = 0 ∧ tenPercentAdmissions adm true g = 0 := by
  cases adm <;> simp [tenPercentAllRevenue, tenPercentAdmissions]

/-- The admissions reading never charges more than the all-revenue one when
admission receipts are part of gross revenue. -/
theorem admissions_reading_le (adm rsa : Bool) (a g : Cents) (h : a ≤ g) :
    tenPercentAdmissions adm rsa a ≤ tenPercentAllRevenue adm rsa g := by
  simp only [tenPercentAdmissions, tenPercentAllRevenue]
  split <;> simp [Nat.div_le_div_right h]

/-- The aggregate minimum is twice the per-occurrence minimum. -/
theorem aggregate_is_two_occurrences : minAggregate = 2 * minPerOccurrence := by decide

/-- § 25-14(c)'s two sentences agree only for an event not selling alcohol whose
organizer has asked in writing. -/
theorem waiver_sentences_differ (a r : Bool) :
    mayWaiveFirst a r = mayWaiveSecond a ↔ a = false ∧ r = true := by
  cases a <;> cases r <;> decide

/-- A policy of exactly the minimums meets § 25-14; a dollar less per occurrence does not. -/
example : policyMeets ⟨dollars 500_000, dollars 1_000_000, 15, true, true, true⟩ = true ∧
    policyMeets ⟨dollars 499_999, dollars 1_000_000, 15, true, true, true⟩ = false := by decide

/-- A commercial co-sponsored event never gets the automatic fee waiver of
§ 25-16(c), and always needs a revenue sharing agreement. -/
theorem commercial_needs_rsa (m : Bool) :
    coSponsorFeesWaived true m = false ∧ needsRevenueSharing true = true := by
  cases m <;> decide

/-- § 25-17(b): an agreement returning less than the city's costs needs a waiver. -/
example : rsaApprovable (dollars 50_000) (dollars 40_000) false = false ∧
    rsaApprovable (dollars 50_000) (dollars 40_000) true = true := by
  decide

/-- The PPI ratchet never lowers a fee. -/
theorem ppi_never_lowers (fee prev cur : Nat) : fee ≤ ppiAdjust fee prev cur := by
  unfold ppiAdjust
  by_cases h : 0 < prev ∧ prev < cur
  · simp only [h, and_self, ↓reduceIte]
    rw [Nat.le_div_iff_mul_le h.1]
    exact Nat.mul_le_mul_left fee (Nat.le_of_lt h.2)
  · simp [h]

/-- A 3% rise in the index raises a $1,000.00 fee to $1,030.00; a fall leaves it. -/
example : ppiAdjust 1_000_00 100 103 = 1_030_00 ∧ ppiAdjust 1_000_00 103 100 = 1_000_00 := by
  decide

/-- § 25-19 adjusts "the fees set out herein", and there are none. -/
theorem no_fees_set_out_herein : (feesSetOutHerein.map fun f => ppiAdjust f 100 103) = [] := rfl

/-- Holding the event after revocation is an offense even with a permit in hand,
if done knowingly (§ 1-6(b)). -/
example : offense25_21 true true false true = true ∧ offense25_21 true true false false = false ∧
    offense25_21 true false false true = false := by decide

/-- § 25-13(d): without the appropriate director's concurrence, no waiver. -/
example : mayWaiveFees true false true false = false ∧ mayWaiveFees true false true true = true := by
  decide

/-- § 25-14(c), first sentence: no written request, no waiver. -/
example : mayWaiveFirst false false = false ∧ mayWaiveFirst false true = true := by decide

/-- A past failure: § 25-52(a) alone says "shall approve", § 25-61(b)(3) says
"may also deny". -/
theorem approval_duty_and_denial_power_collide :
    mustApproveStreetAlone false false = true ∧
    mayDenyStreet false false false true false false = true := by decide

example : mustApproveStreet false false (mayDenyStreet false false false true false false) = false ∧
    mustApproveStreet false false (mayDenyStreet false false false false false false) = true := by
  decide

/-- A block party on its own, unpermitted: § 1-6, $500 a day; the same block
party as part of a festival: § 25-21, $2,000. -/
theorem street_function_penalty_is_general :
    let bp : Event := ⟨true, true, false, true, false, false, false, true⟩
    fineForUnpermitted bp false false = dollars 500 ∧
    fineForUnpermitted bp true false = dollars 2_000 := by decide

/-- Three days of an unpermitted street function: up to $1,500. -/
example : perDay generalFineCap 3 = dollars 1_500 := by decide

/-- A downtown closure of a major street from 7 p.m. to 11 p.m. on a weekday is
a minor function; from 5 p.m. it is major. -/
theorem cbd_evening_is_minor :
    isMajor ⟨true, false, true, hm 19 0, hm 23 0, false, false⟩ = false ∧
    isMajor ⟨true, false, true, hm 17 0, hm 23 0, false, false⟩ = true := by decide

/-- On a Saturday the same downtown closure is minor at any hour. -/
example : isMajor ⟨true, false, true, hm 9 0, hm 17 0, true, true⟩ = false := by decide

/-- Past midnight: a weekday closure from 5 p.m. to 2 a.m. is major, and so is
one from 8 p.m. to 10 a.m. into another weekday; into a Saturday it is minor. -/
example : isMajor ⟨true, false, true, hm 17 0, hm 2 0, false, false⟩ = true ∧
    isMajor ⟨true, false, true, hm 20 0, hm 10 0, false, false⟩ = true ∧
    isMajor ⟨true, false, true, hm 20 0, hm 10 0, false, true⟩ = false ∧
    isMajor ⟨true, false, true, hm 20 0, hm 2 0, false, false⟩ = false := by decide

/-- A rolling fun run on a thoroughfare is never major. -/
theorem rolling_race_never_major (f : Function) (h : f.rollingRace = true) :
    isMajor f = false := by simp [isMajor, h]

/-- At exactly 120 days a major function is timely, while a minor one at 120
days has lost its appeal to council; at 121 it keeps it. -/
theorem minor_at_120_loses_appeal :
    functionTimely ⟨true, false, 120⟩ 0 = true ∧
    minorKeepsCouncilAppeal ⟨false, false, 120⟩ = false ∧
    minorKeepsCouncilAppeal ⟨false, false, 121⟩ = true := by decide

/-- A minor function closing a freeway ramp needs 90 days; without the ramp, 40. -/
example : functionTimely ⟨false, true, 60⟩ 0 = false ∧ functionTimely ⟨false, false, 60⟩ 0 = true := by
  decide

/-- If the 365th day is a Saturday, filing 365 days out is too early. -/
example : functionTimely ⟨false, false, 365⟩ 2 = false ∧ functionTimely ⟨false, false, 363⟩ 2 = true := by
  decide

/-- Ten business days span at most fourteen calendar days without holidays. -/
example : calendarSpan 10 = 14 := by decide

/-- The major-function timetable fits: filed at the latest (120 days), the
completeness review ends at least 106 days out, before the 90-day objection
cut-off. -/
theorem major_timetable_fits : objectionCutoffDays < 120 - calendarSpan majorCompletenessBD := by
  decide

/-- The minor-function hearing window (ten calendar days) is shorter than the
Article I appeal window (ten business days, fourteen calendar days without holidays). -/
theorem minor_hearing_window_shorter : minorHearingRequestDays < calendarSpan appealFileBD := by
  decide

/-- Filing at 5:00 p.m. on a business day is accepted; at 5:01 p.m., not. -/
example : acceptedAt true (hm 17 0) = true ∧ acceptedAt true (hm 17 1) = false := by decide

/-- City officers paid by deposit nine business days out are not enough under
§ 25-53; ten are. -/
example : policeOk (.cityOfficers 9) = false ∧ policeOk (.cityOfficers 10) = true := by decide

/-- Under § 25-53(2), off-duty city officers need the signed understanding;
officers not employed by the city do not; an on-duty share the chief requires is
paid by deposit ten business days out. -/
example : policeOk (.ownOfficers true false false 0) = false ∧
    policeOk (.ownOfficers false false false 0) = true ∧
    policeOk (.ownOfficers false false true 9) = false ∧
    policeOk (.ownOfficers false false true 10) = true := by decide

/-- § 25-62 reaches everything § 25-10 does. -/
theorem street_revocation_extends (c t o e : Bool) :
    mayRevoke c t o e = true → mayRevokeStreet c t o e false = true := by
  cases c <;> cases t <;> cases o <;> cases e <;> decide

/-- Each § 25-8(b) item is a § 25-7 ground: alternatives are offered only on a denial. -/
theorem alternatives_only_on_denial (g : DenialGrounds) :
    mustOfferAlternatives g = true → mustDeny g = true := by
  intro h
  simp only [mustOfferAlternatives, Bool.or_eq_true] at h
  simp only [mustDeny, Bool.or_eq_true]
  rcases h with (h | h) | h <;> simp [h]

/-- A freeway-closing application filed 89 days out is untimely, a § 25-7(7)
ground; at 90 it is accepted. 366 days out is too early. -/
example : untimely ⟨89, true⟩ = true ∧ untimely ⟨90, true⟩ = false ∧ untimely ⟨366, false⟩ = true := by
  decide

/-- Filed 29 days out: the expedited fee applies; 30 days out, it does not. -/
example : expedited ⟨29, false⟩ = true ∧ expedited ⟨30, false⟩ = false := by decide

/-- First in time is first in right; a tie goes to chance. -/
example : firstInRight 5 9 = some true ∧ firstInRight 9 5 = some false ∧ firstInRight 7 7 = none := by
  decide

/-- An appeal request on the tenth business day is on time; on the eleventh, not. -/
example : withinBD appealFileBD 10 = true ∧ withinBD appealFileBD 11 = false := by decide

/-- A function with one lane always openable and an on-site coordinator, where
the chief finds a public address system neither necessary nor desirable, meets
§ 25-54; a finding of either requires one. -/
example : emergencyOk true true false false false = true ∧
    emergencyOk true true true false false = false ∧
    emergencyOk true true false true false = false := by
  decide

/-- Traffic control paid nine business days out fails § 25-56(1). -/
example : trafficOk (.cityDeploys 9) = false ∧ trafficOk (.organizerPlan true true) = true := by decide

/-- Without a council right, the hearing officer's decision is final (§ 25-63). -/
example : appealPath false = .hearingOfficerFinal := rfl

/-! ### Questions for case law -/

namespace CaseLaw

def tenPercentBase : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 25-13(b): when an admission fee is charged, is the city's \
    ten percent taken from all gross revenue of the event (as § 25-2 defines it, with \
    sponsorship and broadcast money) or only from the admission fees?"
  assumed := "Both readings are modelled (`tenPercentAllRevenue`, `tenPercentAdmissions`)."

def policyExpressPermission : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 25-1: is the opening of parks and streets in (b) an \
    'express permission' that takes those uses outside the prohibition in (c)?"
  assumed := "Yes (`prohibitedReconciled`); on the other reading (b) gives way and the use \
    is prohibited (`openUnderBYieldingToC`)."

def streetDenialException : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 25-52(a), 25-61: when neither § 25-52(a) ground exists but a \
    § 25-61 ground does, must the MOSE director approve the street function permit, or may \
    the director deny it?"
  assumed := "May deny: § 25-61 is a further exception to 'shall approve' (`mustApproveStreet`)."

def majorFunctionAppeal : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 25-60(a), 25-63: does an applicant for a major street \
    function have a right of appeal to city council, and does a minor-function \
    applicant filing exactly 120 days out keep one?"
  assumed := "Only a minor-function applicant filing more than 120 days out is shown to \
    keep it (`minorKeepsCouncilAppeal`); the major-function question is left as an input \
    (`appealPath`)."

theorem tenPercentBase_settled : Settled tenPercentBase := sorry
theorem policyExpressPermission_settled : Settled policyExpressPermission := sorry
theorem majorFunctionAppeal_settled : Settled majorFunctionAppeal := sorry
theorem streetDenialException_settled : Settled streetDenialException := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch25SpecialEvents
