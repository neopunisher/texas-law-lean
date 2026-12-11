import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Harris County Sports & Convention Corporation

The Commissioners Court order of January 1999 approving the form of Articles
of Incorporation of a local government corporation for the Astrodomain
Complex, and the Articles themselves (Arts. I–XIII). Written from the text in
`data/derived/harris/text.jsonl`:

1. **Types** – a director's term, a liability claim, a dissolution.
2. **The text, clause by clause** – the order's directions and filing fee;
   the Articles: status, duration, purpose, no members, powers and budget
   approval, amendment, directors (number, appointment, initial lots, terms,
   removal, chairman), director liability, dissolution.
3. **Statements and proofs.**

Money is in cents; terms in years.

Findings stated as theorems or noted:
* The order says it was made "On this the 26th day of January, 1999"; its
  citation reads "(Order of 1-27-1999)"; Art. XIII says the resolution was
  adopted on the 26th (`order_dates_disagree`).
* The Articles' preamble incorporates under Transportation Code § 431.101
  *and* "Tex. Loc. Gov't Code Ann. § 394.001 et seq.", which in the corpus is
  the Texas Housing Finance Corporations Act – an odd authority for a sports
  and convention corporation (cited below; the mismatch is a comment, not a
  proof).
* Art. IX: the initial lots give three 3-year and two 2-year terms; with
  3-year terms thereafter the five seats expire in a fixed 3-year cycle of
  2, 3, 0 seats (`expirations_cycle`), so the Court fills either two seats, three
  seats or none in a given year.
* Art. IX also fixes five directors and allows a change "only by amendment",
  while Art. VII lets Commissioners Court amend the Articles "in its sole
  discretion" – so the Court alone can change the number
  (`court_alone_can_change_number`).
* Art. XII cites the Texas Non-Profit Corporation Act, art. 1396-6.02, a
  repealed civil statute outside the corpus.
* Art. VI gives the powers of "the Texas Non-Profit Corporation Act" – also
  superseded by the Business Organizations Code; not modelled further.

Not modelled: the lease terms and funding plan (left to later approval). This
is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsSportsConvention

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- A day as (year, month, day). -/
structure Day where
  y : Nat
  m : Nat
  d : Nat
  deriving DecidableEq, Repr

/-- The grounds of Art. XI on which a director stays liable. -/
structure Claim where
  breachOfLoyalty : Bool := false
  badFaithOrIntentionalOrKnowingViolation : Bool := false
  improperBenefit : Bool := false
  statutoryLiability : Bool := false
  deriving DecidableEq, Repr

/-- An asset at dissolution, Art. XII. -/
inductive Asset where
  /-- Held on a condition requiring return, transfer or conveyance that
  dissolution triggers. -/
  | conditional
  | other
  deriving DecidableEq, Repr

/-- Where an asset goes, Art. XII. -/
inductive Destination where
  | creditors
  | perCondition
  | harrisCounty
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### The order -/

/-- Order: the day the order recites ("the 26th day of January, 1999"). -/
def orderRecitedDay : Day := ⟨1999, 1, 26⟩

/-- Order: the day in its citation "(Order of 1-27-1999)". -/
def orderCitedDay : Day := ⟨1999, 1, 27⟩

/-- Order: the Court "finds that the formation of a Local Government
Corporation for the purpose of managing, operating, maintaining and developing
the Astrodomain Complex is advisable", and orders: -/
inductive OrderDirection where
  /-- the form of Articles approved; -/
  | approveArticles
  /-- the Corporation operates the Astrodomain under a county lease; -/
  | operateUnderLease
  /-- Sports & Convention Operations personnel assigned for support; -/
  | assignPersonnel
  /-- the Chairman negotiates the lease with the County Attorney; -/
  | negotiateLease
  /-- the Chairman develops a budget and funding plan with the Budget Officer; -/
  | developBudget
  /-- the lease, budget and plan go to the Court for approval; -/
  | presentForApproval
  /-- the filing fee is approved. -/
  | payFilingFee
  deriving DecidableEq, Repr

/-- Order: "filing fees for Articles of Incorporation in the amount of $25.00",
in cents. -/
def filingFee : Nat := 25_00

/-- Order: the lease, budget and funding plan take effect only on the Court's
approval. -/
def leaseEffective (courtApproved : Bool) : Bool := courtApproved

/-! ### The Articles -/

/-- Preamble: incorporators are natural persons, Harris County residents,
"above the age of eighteen years". -/
def incorporatorQualified (natural resident : Bool) (age : Nat) : Bool :=
  natural && resident && age > 18

/-- Art. I: the name. -/
def name : String := "Harris County Sports & Convention Corporation"

/-- Art. II: a public nonprofit corporation. -/
def publicNonprofit : Bool := true

/-- Art. III: duration perpetual (`none` = no end year). -/
def durationEndYear : Option Nat := none

/-- Art. IV: purposes – to aid and act on behalf of Harris County in managing,
operating, maintaining and developing the Astrodomain Complex, including the
transition and long-term plans, the Master Plan, other sports and
entertainment facilities, site development and transportation. -/
inductive Purpose where
  | manageAstrodomain | transitionPlan | longTermPlan | masterPlan
  | otherFacilities | siteDevelopment | transportation
  deriving DecidableEq, Repr

/-- Art. V: no members. -/
def memberCount : Nat := 0

/-- Art. VI: the budget "including any amendments thereto" needs
Commissioners Court approval. -/
def budgetEffective (courtApproved : Bool) : Bool := courtApproved

/-- Art. VII: the Articles and Bylaws may be amended by the Board with the
Court's approval, or by the Court "in its sole discretion". -/
def amendmentValid (boardAdopted courtApproved courtActsAlone : Bool) : Bool :=
  (boardAdopted && courtApproved) || courtActsAlone

/-- Art. IX: five directors; the number changes "only by amendment to these
Articles". -/
def directorCount : Nat := 5

def numberChangeValid (byAmendment : Bool) : Bool := byAmendment

/-- Art. IX: the Court appoints directors for new terms, fills vacancies,
may remove a director "at any time, with or without cause", and appoints the
Chairman. -/
def appointedBy : Appointer := .commissionersCourt
def removedBy : Appointer := .commissionersCourt
def chairmanAppointedBy : Appointer := .commissionersCourt

/-- Art. IX: initial terms by lot, "three of which shall be for three years,
and two of which shall be for two years". -/
def initialTerms : List Nat := [3, 3, 3, 2, 2]

/-- Art. IX: "Thereafter, terms shall be for three years." -/
def laterTerm : Nat := 3

/-- The Board as a `Body`. No quorum rule appears in the Articles; the
`majorityOfSeats` default here is a named choice (state law default), not
text. -/
def board : Body where
  name := name
  seats := [{ count := directorCount, appointedBy := .commissionersCourt }]
  termYears := some laterTerm
  quorum := .majorityOfSeats
  officers := ["Chairman"]

/-- Does a seat whose first term was `first` years expire in year `t` (years
since organization, `t ≥ 1`)? -/
def expiresIn (first t : Nat) : Bool :=
  t ≥ first && (t - first) % laterTerm == 0

/-- Number of seats expiring in year `t`. -/
def expiringIn (t : Nat) : Nat := (initialTerms.filter fun f => expiresIn f t).length

/-- Art. XI: a director is not liable for money damages for an act or
omission as director unless one of grounds (i)–(iv) is found. -/
def directorLiable (c : Claim) : Bool :=
  c.breachOfLoyalty || c.badFaithOrIntentionalOrKnowingViolation ||
    c.improperBenefit || c.statutoryLiability

/-- Art. XI: repeal or amendment of the article is "prospective only": an act
before the change keeps the old protection. Years. -/
def protectionApplies (actYear changeYear : Nat) (oldProtects newProtects : Bool) : Bool :=
  if actYear < changeYear then oldProtects else newProtects

/-- Art. XII: on dissolution, liabilities first; then conditional assets per
their condition; the remainder to Harris County. -/
def destination (liabilitiesPaid : Bool) : Asset → Destination
  | a => if !liabilitiesPaid then .creditors
         else match a with
           | .conditional => .perCondition
           | .other => .harrisCounty

/-- Art. XIII: the Court adopted the resolution approving the Articles on
"the 26th day of January, 1999". -/
def resolutionDay : Day := ⟨1999, 1, 26⟩

/-! ## 3. Statements -/

theorem order_dates_disagree : orderRecitedDay ≠ orderCitedDay ∧ resolutionDay = orderRecitedDay := by
  decide

theorem initial_terms_count : initialTerms.length = directorCount := rfl

/-- Expirations by year: 2 seats in year 2, 3 in year 3, none in year 4,
then 2, 3, 0 again. -/
theorem expirations_cycle :
    (List.range 9).map (fun t => expiringIn (t + 1)) = [0, 2, 3, 0, 2, 3, 0, 2, 3] := by
  decide

/-- Every seat is filled once per three-year cycle. -/
theorem cycle_fills_all : expiringIn 2 + expiringIn 3 + expiringIn 4 = directorCount := by decide

theorem court_alone_can_change_number :
    numberChangeValid true = true ∧ amendmentValid false false true = true := by decide

theorem board_without_court_cannot_amend (b : Bool) : amendmentValid b false false = false := by
  cases b <;> rfl

theorem no_liability_without_ground : directorLiable {} = false := rfl

theorem county_gets_remainder : destination true .other = .harrisCounty := rfl

example : filingFee = 2500 := rfl
example : incorporatorQualified true true 18 = false := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(3, "ORDER_APPROVING_THE_FORM_OF_ARTICLES_OF_INCORPORATION_OF_A_LOCAL_GOVERNMENT_CORPORATION_AND_AUTHORIZING_ITS_INCORPORATION"),
   (3, "ARTICLES_OF_INCORPORATION_OF_Harris_County_Sports_And_Convention_Corporation"),
   (3, "I"), (3, "II"), (3, "III"), (3, "IV"), (3, "V"), (3, "VI"), (3, "VII"),
   (3, "IX"), (3, "XI"), (3, "XII"), (3, "XIII")]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.TN, "431.101"), (.LG, "394.001")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsSportsConvention
