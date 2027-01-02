import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 3791.0205, 3791.0401, 3791.0402, 3791.0502:
# a municipal management district's quorum, assessment petition, assessment lien and O&M tax

These four sections are boilerplate: the same sentences, with the chapter number
changed, stand in dozens of management-district chapters. This file reads them
once, in chapter 3791 (Lorena Municipal Management District No. 1), from the
official text as downloaded (current through 2025), together with the sections
they lean on: Local Government Code ch. 375, which § 3791.0107 applies "except
as otherwise provided by this chapter" (§§ 375.071, 375.114, 375.119, 375.121),
LG §§ 375.072 and 171.004 (when a conflicted director votes), Water Code §§
49.002, 49.053 and 49.107, Tax Code §§ 1.04, 32.01 and 32.05, and the Code
Construction Act §§ 311.021, 311.025–311.026.

The usual three parts: types, the text clause by clause, statements and proofs.
Money is in cents. A tax rate is a whole number of hundredths of a cent per
$100 of valuation (`10_00` is ten cents per $100). Days are whole numbers.

Where the words, read with the sections they borrow from, give two answers or
none, that is stated as a theorem with a witness rather than settled quietly:

* § 3791.0205 says who is not counted but not how many make a quorum. LG
  § 375.071(a) says "one-half of the serving directors"; Water Code § 49.053
  says "a majority of the membership". They differ whenever the count is even
  (`quorum_rules_agree_iff_odd`). Water Code § 49.002(a) yields to the more
  specific provision, so this file uses § 375.071 — a choice, not a defect.
* LG § 375.071(a)'s "a majority of a quorum" can mean a majority of the quorum
  *number* or of the directors present; on the first reading a motion and its
  opposite can both carry (`majority_of_a_quorum_two_readings`).
* § 3791.0402(b)(2) puts the assessment lien over another taxing unit's tax
  lien (a hospital district's, the district's own), while Tax Code § 32.05(b)
  puts every tax lien over every other lien (`b2_and_tax_code_disagree`).
  Gov't Code § 311.026(b) settles it for the local provision; the order used
  here is recorded as a choice.
* "A majority of the district voters voting at an election" in § 3791.0502(a)
  can count those who voted on the O&M proposition or everyone who voted at the
  election (`voters_voting_two_readings`).

Two points that look like conflicts but are not: § 3791.0402(b)(1) ("first and
prior") is qualified by (b)(2) in the same subsection, read so that "the entire
statute is intended to be effective" (Gov't Code § 311.021(2))
(`rank_qualifies_b1`); and LG § 375.114 and § 3791.0401 are two "may not ...
unless" conditions, both of which apply, so an area-majority petition that
meets § 375.114(2) still fails § 3791.0401(b) (`area_majority_not_enough`).

Not modelled: what property is "subject to assessment" (LG §§ 375.161–375.164
and the like are taken as given, one flag per parcel); co-owned parcels; notice,
hearing, apportionment and levy of assessments (LG §§ 375.113–375.123); the
written consent of LG § 375.071(b); when a conflicted director may vote rather
than abstain (LG §§ 375.072(b), 171.004(c): when a majority of the board shares
the interest; § 375.072(b) also when all other similar business entities in the
district will receive a similar benefit) — `abstaining` counts only those who in
fact abstain; enforcement of the lien as for ad valorem taxes (§ 3791.0402(c),
second sentence); the exceptions to tax-lien priority in Tax Code § 32.05(c);
the order among the three excepted tax liens; how the O&M election is held
(§ 3791.0501, Water Code § 49.107(c)–(d)) and the 10-cent recreational cap of
§ 49.107(h); the purposes listed in § 3791.0502(a)(1)–(3). This is a reading
aid, not legal advice.
-/

namespace TxLaw.Rules.SD.ManagementDistrictAssessments

/-! ## 1. Types -/

/-- The board at a meeting, as § 3791.0205 sees it. -/
structure Board where
  /-- Voting director positions. § 3791.0201(a): "a board of five directors". -/
  seats : Nat := 5
  /-- Nonvoting directors appointed under § 3791.0204. § 3791.0205(3). -/
  nonvoting : Nat := 0
  /-- Voting positions "vacant for any reason, including death, resignation, or
  disqualification". § 3791.0205(1). -/
  vacant : Nat := 0
  /-- Directors "abstaining from participation in a vote because of a conflict
  of interest". § 3791.0205(2). -/
  abstaining : Nat := 0
  /-- Directors at the meeting who are counted: voting, filling a seat, not
  abstaining. **A choice:** a present director who is not counted toward the
  requirement is not counted toward meeting it either. Used by LG § 375.071(a). -/
  present : Nat := 0
  deriving DecidableEq, Repr

/-- A parcel on "the most recent certified tax appraisal roll for the county".
§ 3791.0401(b). -/
structure Parcel where
  /-- Who owns it. **A choice:** one owner per parcel; co-ownership is not modelled. -/
  owner : Nat
  /-- Assessed value on the roll, in cents. § 3791.0401(b). -/
  value : Cents
  /-- Whether it is real property "in the district subject to assessment".
  § 3791.0401(b). Taken as given. -/
  assessable : Bool := true
  /-- Surface area, in square feet. Used only by LG § 375.114(2). -/
  area : Nat := 0
  deriving DecidableEq, Repr

/-- A petition under § 3791.0401(a). -/
structure Petition where
  /-- "a written petition". § 3791.0401(a). -/
  written : Bool := true
  /-- "has been filed with the board". § 3791.0401(a). -/
  filed : Bool := true
  /-- The services or improvement projects the petition requests, by number.
  § 3791.0401(a): "requesting that service or improvement". -/
  requests : List Nat := []
  /-- Owners who signed. § 3791.0401(b). -/
  signers : List Nat := []
  deriving DecidableEq, Repr

/-- The liens and claims § 3791.0402(b)(2) and Tax Code § 32.05(b) rank. -/
inductive Claim where
  /-- The district's assessment lien, § 3791.0402(b). -/
  | assessment
  /-- "a lien or claim for county ... ad valorem taxes". § 3791.0402(b)(2). -/
  | countyTax
  /-- "school district ... ad valorem taxes". § 3791.0402(b)(2). -/
  | schoolTax
  /-- "municipal ad valorem taxes". § 3791.0402(b)(2). -/
  | municipalTax
  /-- A tax lien of any other taxing unit (a hospital district, the management
  district's own tax). Tax Code § 32.05(b). -/
  | otherTax
  /-- Any other lien or claim: a mortgage, a judgment, an owners' association. -/
  | privateLien
  deriving DecidableEq, Repr

/-- What the lien of § 3791.0402(b) secures. -/
inductive Charge where
  | assessment | reassessment | rollAddition | penaltyOrInterest | collectionExpense
  /-- "attorney's fees incurred by the district"; only reasonable ones are secured. -/
  | attorneyFees (reasonable : Bool)
  deriving DecidableEq, Repr

/-- The O&M tax election, § 3791.0502(a). -/
structure Election where
  /-- Votes for the proposition. -/
  yes : Nat
  /-- Votes against it. -/
  no : Nat
  /-- Voters who voted at the election but cast no vote on this proposition
  (Water Code § 49.107(c): it may share a ballot with other measures). -/
  skipped : Nat := 0
  deriving DecidableEq, Repr

/-- What the voters approved. Water Code § 49.107(d): the proposition "may be
for a specific maximum rate or for an unlimited rate". -/
inductive Approved where
  | upTo (rate : Nat)
  | unlimited
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 3791.0205 and LG § 375.071(a): quorum -/

/-- § 3791.0205(1): "a board position vacant for any reason" is not counted. -/
def q1 (b : Board) : Nat := b.vacant

/-- § 3791.0205(2): "a director who is abstaining ... because of a conflict of
interest" is not counted. -/
def q2 (b : Board) : Nat := b.abstaining

/-- § 3791.0205(3): "a nonvoting director" is not counted. -/
def q3 (b : Board) : Nat := b.nonvoting

/-- Everyone on the board, less those § 3791.0205 says are "not counted". -/
def counted (b : Board) : Nat := b.seats + b.nonvoting - q1 b - q2 b - q3 b

/-- A possible meeting: no more counted directors present than there are. -/
def wf (b : Board) : Bool := b.present ≤ counted b

/-- LG § 375.071(a): "One-half of the serving directors constitutes a quorum":
the fewest whole directors that are at least half of those counted.
**A choice:** rounded up, so a quorum is never less than half (with five
counted, three, not two). -/
def quorumLG (c : Nat) : Nat := (c + 1) / 2

/-- Water Code § 49.053: "A majority of the membership of the board constitutes
a quorum". Shown only to compare; see `quorum_rules_agree_iff_odd`. -/
def quorumWA (c : Nat) : Nat := c / 2 + 1

/-- Is there a quorum? **A choice:** LG § 375.071(a), which § 3791.0107 applies,
over Water Code § 49.053, which yields under Water Code § 49.002(a). -/
def hasQuorum (b : Board) : Bool := wf b && quorumLG (counted b) ≤ b.present

/-- LG § 375.071(a), "a concurrence of a majority of a quorum", read as a
majority of the counted directors present. **A choice**; see
`majority_of_a_quorum_two_readings`. -/
def carries (b : Board) (yes : Nat) : Bool :=
  hasQuorum b && yes ≤ b.present && b.present < 2 * yes

/-- The other reading: a majority of the quorum *number*. -/
def carriesByNumber (b : Board) (yes : Nat) : Bool :=
  hasQuorum b && yes ≤ b.present && quorumLG (counted b) < 2 * yes

/-! ### § 3791.0401: the petition -/

/-- Assessed value of the real property in the district subject to assessment. -/
def assessableValue : List Parcel → Nat
  | [] => 0
  | p :: ps => (if p.assessable then p.value else 0) + assessableValue ps

/-- Part of that value owned by the signers. -/
def signedValue : List Parcel → List Nat → Nat
  | [], _ => 0
  | p :: ps, s => (if p.assessable && s.contains p.owner then p.value else 0) + signedValue ps s

/-- § 3791.0401(a): "a written petition requesting that service or improvement
has been filed with the board". -/
def a (p : Petition) (project : Nat) : Bool := p.written && p.filed && p.requests.contains project

/-- § 3791.0401(b): "signed by the owners of a majority of the assessed value of
real property in the district subject to assessment". A majority is more than half. -/
def b (roll : List Parcel) (p : Petition) : Bool :=
  assessableValue roll < 2 * signedValue roll p.signers

/-- § 3791.0401 as a whole: the board may finance `project` with assessments. -/
def mayFinance (roll : List Parcel) (p : Petition) (project : Nat) : Bool := a p project && b roll p

/-- Surface area of the assessable parcels, and the signers' part of it. -/
def assessableArea : List Parcel → Nat
  | [] => 0
  | p :: ps => (if p.assessable then p.area else 0) + assessableArea ps

def signedArea : List Parcel → List Nat → Nat
  | [], _ => 0
  | p :: ps, s => (if p.assessable && s.contains p.owner then p.area else 0) + signedArea ps s

/-- LG § 375.114(2): "for a proposed assessment to be apportioned under Section
375.119(1), the owners of a majority of the surface area of the real property
subject to assessment". -/
def lg375_114_2 (roll : List Parcel) (p : Petition) (apportionedByArea : Bool) : Bool :=
  apportionedByArea && assessableArea roll < 2 * signedArea roll p.signers

/-- LG § 375.114 as a whole: "The board may not finance ... unless a written
petition has been filed ... requesting those improvements or services signed
by" (1) owners of a majority of assessed value or (2) the area majority. The
value test of (1) is computed as in § 3791.0401(b): every parcel modelled is real
property. -/
def lg375_114 (roll : List Parcel) (p : Petition) (project : Nat) (apportionedByArea : Bool) :
    Bool :=
  a p project && (b roll p || lg375_114_2 roll p apportionedByArea)

/-! ### § 3791.0402: assessments and the lien -/

/-- § 3791.0402(b), opening words: what the lien secures. Attorney's fees only
if "reasonable". -/
def secured : Charge → Bool
  | .attorneyFees r => r
  | _ => true

/-- LG § 375.121(c), for comparison: "An assessment or any reassessment and any
interest and penalties on that assessment or reassessment is a lien". An
assessment resulting from an addition to the roll is still an assessment. -/
def securedLG : Charge → Bool
  | .assessment | .reassessment | .rollAddition | .penaltyOrInterest => true
  | _ => false

/-- § 3791.0402(b)(1): "a first and prior lien against the property assessed",
on its own words: ahead of every other claim. (b)(2) qualifies it; see
`rank_qualifies_b1`. -/
def b1 (c : Claim) : Bool := c != .assessment

/-- The three tax liens § 3791.0402(b)(2) excepts. -/
def excepted (c : Claim) : Bool := c == .countyTax || c == .schoolTax || c == .municipalTax

/-- § 3791.0402(b)(2): "superior to any other lien or claim other than a lien or
claim for county, school district, or municipal ad valorem taxes". -/
def b2 (c : Claim) : Bool := c != .assessment && !excepted c

/-- Tax Code § 32.05(b): a tax lien "takes priority over ... the claim of any
holder of a lien". Silent between two tax liens. -/
def isTax (c : Claim) : Bool := excepted c || c == .otherTax

def tx32_05b (t c : Claim) : Bool := isTax t && !isTax c

/-- Rank used to order the claims. **A choice:** the three excepted tax liens on
top (Tax Code § 32.05(b)), then the assessment lien (§ 3791.0402(b)(2)), then
other tax liens, then everything else. Where § 3791.0402(b)(2) and Tax Code §
32.05(b) disagree (other tax liens), the local and later provision is followed
(Gov't Code § 311.026(b)). -/
def rank : Claim → Nat
  | .countyTax | .schoolTax | .municipalTax => 3
  | .assessment => 2
  | .otherTax => 1
  | .privateLien => 0

def outranks (x y : Claim) : Bool := rank y < rank x

/-- § 3791.0402(b)(3): the secured charges are a personal liability of the
owners "even if the owners are not named in the assessment proceedings". -/
def b3 (ch : Charge) (_ownerNamed : Bool) : Bool := secured ch

/-- § 3791.0402(c): "effective from the date of the board's resolution imposing
the assessment until the date the assessment is paid". **A choice:** the lien
is gone on the day of payment. -/
def c (resolution : Nat) (paid : Option Nat) (day : Nat) : Bool :=
  resolution ≤ day && match paid with
    | none => true
    | some p => day < p

/-- § 3791.0402(d): a correction or deletion "that does not increase the amount
of assessment of any parcel" needs no notice and hearing. The roll is a list of
amounts by parcel; a deleted parcel is 0. -/
def d (old new : List Nat) : Bool :=
  old.length == new.length && (old.zip new).all fun (x, y) => y ≤ x

/-! ### § 3791.0502: the O&M tax -/

/-- § 3791.0502(a): "authorized by a majority of the district voters voting at
an election", counting votes on the proposition. **A choice**; Water Code §
49.107(d)'s ballot is "for or against the proposition". -/
def a502 (e : Election) : Bool := e.yes + e.no < 2 * e.yes

/-- The other reading: a majority of everyone who voted at the election. -/
def a502AtElection (e : Election) : Bool := e.yes + e.no + e.skipped < 2 * e.yes

/-- § 3791.0502(b): "The rate may not exceed the rate approved at the election." -/
def b502 (ap : Approved) (rate : Nat) : Bool :=
  match ap with
  | .unlimited => true
  | .upTo r => rate ≤ r

def mayImpose (e : Election) (ap : Approved) (rate : Nat) : Bool := a502 e && b502 ap rate

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "3791.0101"), (.SD, "3791.0103"), (.SD, "3791.0107"), (.SD, "3791.0201"),
   (.SD, "3791.0204"), (.SD, "3791.0205"), (.SD, "3791.0401"), (.SD, "3791.0402"),
   (.SD, "3791.0501"), (.SD, "3791.0502"), (.SD, "3791.0505"),
   (.LG, "171.004"), (.LG, "375.061"), (.LG, "375.071"), (.LG, "375.072"), (.LG, "375.114"),
   (.LG, "375.119"), (.LG, "375.121"), (.LG, "375.161"), (.LG, "375.164"),
   (.WA, "49.001"), (.WA, "49.002"), (.WA, "49.053"), (.WA, "49.107"),
   (.TX, "1.04"), (.TX, "32.01"), (.TX, "32.05"),
   (.GV, "311.021"), (.GV, "311.025"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Quorum -/

/-- Another vacancy or another conflicted director never raises the number
needed for a quorum, and adding a nonvoting director changes nothing
(§ 3791.0205(1)–(3)). -/
theorem uncounted_never_raises_quorum (bd : Board) :
    quorumLG (counted { bd with vacant := bd.vacant + 1 }) ≤ quorumLG (counted bd) ∧
    quorumLG (counted { bd with abstaining := bd.abstaining + 1 }) ≤ quorumLG (counted bd) ∧
    counted { bd with nonvoting := bd.nonvoting + 1 } = counted bd := by
  simp only [quorumLG, counted, q1, q2, q3]
  refine ⟨?_, ?_, ?_⟩ <;> omega

/-- An impossible meeting (six counted directors present on a five-seat board)
yields no quorum rather than a result. -/
example : wf { present := 6 } = false ∧ hasQuorum { present := 6 } = false := by decide

/-- **Two quorum rules.** LG § 375.071(a) ("one-half of the serving directors")
and Water Code § 49.053 ("a majority of the membership") give the same number
exactly when the count is odd. With four counted, two are a quorum under one and
three under the other. Water Code § 49.002(a) lets the specific provision
control, so this is a choice (`hasQuorum`), not a defect. -/
theorem quorum_rules_agree_iff_odd (n : Nat) : quorumLG n = quorumWA n ↔ n % 2 = 1 := by
  simp only [quorumLG, quorumWA]
  omega

/-- Three of five directors conflicted out: one director is a quorum and carries
the vote alone. -/
theorem one_director_can_act :
    hasQuorum { abstaining := 3, present := 1 } = true ∧
    carries { abstaining := 3, present := 1 } 1 = true := by decide

/-- **"A majority of a quorum" has two readings.** Five counted, all present,
two for and three against: read as a majority of the quorum number (three), the
two carry the motion — and the three would carry its opposite. Read as a
majority of those present, only the three do. -/
theorem majority_of_a_quorum_two_readings :
    let bd : Board := { present := 5 }
    carriesByNumber bd 2 = true ∧ carriesByNumber bd 3 = true ∧
    carries bd 2 = false ∧ carries bd 3 = true := by decide

/-- On the reading used here, a motion and its opposite never both carry. -/
theorem carries_is_consistent (bd : Board) (yes no : Nat) (h : yes + no ≤ bd.present) :
    (carries bd yes && carries bd no) = false := by
  simp only [carries]
  cases hasQuorum bd <;> simp <;> omega

/-- § 3791.0205 alone: when every voting seat is vacant or held by an
abstaining director, nobody is counted, however many nonvoting directors there
are, and the quorum number is zero. LG §§ 375.072(b) and 171.004(c) let a
conflicted director vote when a majority of the board shares the interest, and
§ 375.072(b) also when all other similar business entities in the district will
receive a similar benefit; a director either one frees is not abstaining unless
he chooses to. -/
theorem all_abstain_counts_zero (bd : Board) (h : bd.vacant + bd.abstaining = bd.seats) :
    counted bd = 0 ∧ quorumLG (counted bd) = 0 := by
  simp only [counted, quorumLG, q1, q2, q3]
  omega

/-! ### The petition -/

/-- The signers never own more than the whole. -/
theorem signed_le_total (roll : List Parcel) (s : List Nat) :
    signedValue roll s ≤ assessableValue roll := by
  induction roll with
  | nil => simp [signedValue, assessableValue]
  | cons p ps ih =>
    simp only [signedValue, assessableValue]
    cases p.assessable <;> cases s.contains p.owner <;> simp <;> omega

/-- More signatures never spoil a petition. -/
theorem more_signers_never_hurt (roll : List Parcel) (s s' : List Nat)
    (h : ∀ o, s.contains o = true → s'.contains o = true) :
    signedValue roll s ≤ signedValue roll s' := by
  induction roll with
  | nil => simp [signedValue]
  | cons p ps ih =>
    simp only [signedValue]
    have hp := h p.owner
    cases hs : s.contains p.owner <;> cases hs' : s'.contains p.owner <;>
      cases p.assessable <;> simp_all <;> omega

/-- A five-parcel roll: one owner holds 60% of the value. -/
def lorenaRoll : List Parcel :=
  [{ owner := 1, value := 600_000_00, area := 10_000 },
   { owner := 2, value := 100_000_00, area := 50_000 },
   { owner := 3, value := 100_000_00, area := 50_000 },
   { owner := 4, value := 100_000_00, area := 50_000 },
   { owner := 5, value := 100_000_00, area := 50_000 }]

/-- **A majority by value is not a majority by head count.** One owner of five
is enough; the other four together are not. -/
theorem one_owner_is_a_majority :
    b lorenaRoll { signers := [1] } = true ∧ b lorenaRoll { signers := [2, 3, 4, 5] } = false := by
  decide

/-- LG § 375.114 and § 3791.0401 are both "may not ... unless" conditions, so
both must be met; once § 3791.0401 is met, § 375.114 adds nothing. -/
theorem chapter_and_lg_are_cumulative (roll : List Parcel) (p : Petition) (project : Nat)
    (ab : Bool) :
    (mayFinance roll p project && lg375_114 roll p project ab) = mayFinance roll p project := by
  simp only [mayFinance, lg375_114]
  cases a p project <;> cases b roll p <;> simp

/-- **An area majority is not enough.** The four small owners hold a majority
of the surface area, which meets LG § 375.114(2) for an area-apportioned
assessment, but not a majority of value, so § 3791.0401(b) still bars it. -/
theorem area_majority_not_enough :
    let p : Petition := { requests := [7], signers := [2, 3, 4, 5] }
    lg375_114 lorenaRoll p 7 true = true ∧ mayFinance lorenaRoll p 7 = false := by decide

/-- Exactly half is not a majority. -/
example : b [{ owner := 1, value := 50_00 }, { owner := 2, value := 50_00 }]
    { signers := [1] } = false := by decide

/-- A petition for one project does not finance another. -/
example : mayFinance lorenaRoll { requests := [7], signers := [1] } 7 = true ∧
    mayFinance lorenaRoll { requests := [7], signers := [1] } 8 = false := by decide

/-! ### The lien -/

/-- `rank` follows (b)(1)'s "first and prior" for every claim except the three
tax liens (b)(2) names: (b)(2) qualifies (b)(1), so that "the entire statute is
intended to be effective" (Gov't Code § 311.021(2)). A note, not a defect. -/
theorem rank_qualifies_b1 (x : Claim) (h : x ≠ .assessment) :
    outranks .assessment x = b1 x ↔ excepted x = false := by
  cases x <;> simp_all [outranks, rank, b1, excepted]

/-- **§ 3791.0402(b)(2) and Tax Code § 32.05(b) disagree** about a hospital
district's (or the management district's own) tax lien — a tax lien under Tax
Code § 32.01(a), since each is a "taxing unit" (§ 1.04(12)): the first puts the
assessment lien over it, the second puts it over the assessment lien. `rank`
follows the local provision (Gov't Code § 311.026(b)); a choice. -/
theorem b2_and_tax_code_disagree :
    b2 .otherTax = true ∧ tx32_05b .otherTax .assessment = true := by decide

/-- `rank` is exactly (b)(2) for the assessment lien. -/
theorem rank_follows_b2 (x : Claim) (h : x ≠ .assessment) :
    outranks .assessment x = b2 x := by
  cases x <;> simp_all [outranks, rank, b2, excepted]

/-- `rank` follows Tax Code § 32.05(b) everywhere except the one conflict above. -/
theorem rank_follows_tax_code (t x : Claim) (h : tx32_05b t x = true) :
    outranks t x = true ∨ (t = .otherTax ∧ x = .assessment) := by
  cases t <;> cases x <;> simp_all [tx32_05b, isTax, excepted, outranks, rank]

/-- Taxes on top: nothing outranks a county, school district or municipal tax
lien. -/
theorem taxes_on_top (t x : Claim) (h : excepted t = true) : outranks x t = false := by
  cases t <;> cases x <;> simp_all [excepted, outranks, rank]

/-- Sanity check on the encoding, not a statement about the statute: `outranks`
is a strict order. -/
theorem outranks_strict (x y z : Claim) :
    outranks x x = false ∧ (outranks x y = true → outranks y z = true → outranks x z = true) := by
  simp only [outranks, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-- The chapter's lien reaches further than LG § 375.121(c): everything that
section secures, and collection expenses and reasonable attorney's fees too. -/
theorem chapter_lien_is_wider :
    (∀ ch, securedLG ch = true → secured ch = true) ∧
    secured .collectionExpense = true ∧ securedLG .collectionExpense = false := by
  refine ⟨?_, by decide, by decide⟩
  intro ch h
  cases ch <;> simp_all [securedLG, secured]

/-- A lien imposed on day 100 and paid on day 400. -/
example : c 100 (some 400) 99 = false ∧ c 100 (some 400) 100 = true ∧
    c 100 (some 400) 399 = true ∧ c 100 (some 400) 400 = false ∧ c 100 none 10_000 = true := by
  decide

/-- The roll total under a list of amounts. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- A correction that (d) lets the board make without notice never raises the
total of the roll. -/
theorem d_never_raises_total (old new : List Nat) (h : d old new = true) :
    total new ≤ total old := by
  induction old generalizing new with
  | nil => cases new <;> simp_all [d, total]
  | cons x xs ih =>
    cases new with
    | nil => simp [d] at h
    | cons y ys =>
      simp only [d, List.length_cons, List.zip_cons_cons, List.all_cons, Bool.and_eq_true,
        beq_iff_eq, decide_eq_true_eq] at h
      have hrest : d xs ys = true := by simp [d, h.2.2]; omega
      have := ih ys hrest
      simp only [total]
      omega

/-- **(d) is narrower than "the total does not go up".** Moving $100 of
assessment from one parcel to another leaves the total unchanged but raises a
parcel, so (d) does not dispense with notice. -/
theorem shifting_is_not_a_d_correction :
    total [300_00, 200_00] = total [200_00, 300_00] ∧ d [300_00, 200_00] [200_00, 300_00] = false := by
  decide

/-! ### The O&M tax -/

/-- Counting everyone who voted at the election is the stricter reading. -/
theorem at_election_is_stricter (e : Election) (h : a502AtElection e = true) : a502 e = true := by
  simp only [a502AtElection, a502, decide_eq_true_eq] at *
  omega

/-- **"Voters voting at an election" has two readings.** 45 for, 40 against, 15
who voted for other things but skipped this proposition: a majority of those
voting on it, not of those voting at the election. -/
theorem voters_voting_two_readings :
    a502 { yes := 45, no := 40, skipped := 15 } = true ∧
    a502AtElection { yes := 45, no := 40, skipped := 15 } = false := by decide

/-- A tie defeats the proposition. -/
example : a502 { yes := 50, no := 50 } = false := by decide

/-- Voters approved up to 10 cents per $100; the board may set 10 cents, not 12.
Had they approved "an unlimited rate", (b) would set no cap. -/
example : mayImpose { yes := 60, no := 40 } (.upTo 10_00) 10_00 = true ∧
    mayImpose { yes := 60, no := 40 } (.upTo 10_00) 12_00 = false ∧
    mayImpose { yes := 60, no := 40 } .unlimited 12_00 = true := by decide

namespace CaseLaw

/-- `hasQuorum`, and through it `carries`, depend on this (`quorum_rules_agree_iff_odd`). -/
def whichQuorumRule : OpenQuestion where
  sections := [(.SD, "3791.0205"), (.SD, "3791.0107"), (.LG, "375.071"), (.WA, "49.053"),
    (.WA, "49.002")]
  question := "With an even number of directors counted under § 3791.0205, is the quorum \
    'one-half of the serving directors' (LG § 375.071(a)) or 'a majority of the membership' \
    (Water Code § 49.053), given that Water Code § 49.002(a) yields only to a directly \
    conflicting specific provision?"
  assumed := "LG § 375.071(a) controls (`hasQuorum`, `quorumLG`), not Water Code § 49.053 (`quorumWA`)."

/-- `quorumLG`, and so `hasQuorum` and `carries`, depend on this. -/
def oneHalfRoundsUp : OpenQuestion where
  sections := [(.LG, "375.071")]
  question := "When the number of serving directors is odd, is 'one-half of the serving \
    directors' in LG § 375.071(a) rounded up (three of five) or met by the whole number \
    just below half (two of five)?"
  assumed := "Rounded up: the quorum is (c + 1) / 2 of the c counted directors (`quorumLG`)."

/-- `carries` depends on this (`majority_of_a_quorum_two_readings`). -/
def majorityOfAQuorum : OpenQuestion where
  sections := [(.LG, "375.071")]
  question := "Does 'a concurrence of a majority of a quorum of directors' in LG § 375.071(a) \
    mean a majority of the directors present, or a majority of the number that makes a quorum?"
  assumed := "A majority of the counted directors present (`carries`), not of the quorum \
    number (`carriesByNumber`)."

/-- `Board.present`, `hasQuorum` and `carries` depend on this. -/
def abstainerCountsAsPresent : OpenQuestion where
  sections := [(.SD, "3791.0205"), (.LG, "375.071")]
  question := "Does a director who attends but is not counted under § 3791.0205(2) or (3) \
    (abstaining for a conflict, or nonvoting) count toward meeting the quorum that \
    § 3791.0205 computes without him?"
  assumed := "No: only counted directors are present for quorum and vote purposes (`Board.present`)."

/-- `rank` and `outranks` depend on this (`b2_and_tax_code_disagree`). -/
def assessmentLienOverOtherTaxLiens : OpenQuestion where
  sections := [(.SD, "3791.0402"), (.TX, "32.05"), (.GV, "311.026")]
  question := "Is the § 3791.0402(b)(2) assessment lien superior to a tax lien of a taxing \
    unit other than a county, school district or municipality, as (b)(2) says, or inferior \
    to it, as Tax Code § 32.05(b) says of every tax lien?"
  assumed := "Superior: the local provision controls under Gov't Code § 311.026(b) \
    (`rank`: excepted tax liens, then the assessment lien, then other tax liens, then the rest)."

/-- `c` depends on this. -/
def lienOnDayOfPayment : OpenQuestion where
  sections := [(.SD, "3791.0402")]
  question := "Under § 3791.0402(c), 'effective ... until the date the assessment is paid', \
    is the lien still in effect on the day of payment?"
  assumed := "No: the lien ends on the day of payment (`c`)."

/-- `a502` and `mayImpose` depend on this (`voters_voting_two_readings`). -/
def votersVotingAtElection : OpenQuestion where
  sections := [(.SD, "3791.0502"), (.WA, "49.107")]
  question := "Does 'a majority of the district voters voting at an election' in \
    § 3791.0502(a) count only votes cast for or against the O&M proposition, or everyone \
    who voted at the election?"
  assumed := "Only votes for or against the proposition (`a502`), not all who voted at the \
    election (`a502AtElection`)."

theorem whichQuorumRule_settled : Settled whichQuorumRule := sorry

def oneHalfRoundsUp_statute : StatuteAnswer oneHalfRoundsUp where
  citation := "Tex. Loc. Gov't Code § 375.071(a)"
  code := .LG
  sect := "375.071"
  words := "One-half of the serving directors constitutes a quorum"
  holding := "Rounded up. Two of five serving directors is less than one-half of them, so three are \
    needed."
  changed := false

theorem majorityOfAQuorum_settled : Settled majorityOfAQuorum := sorry
theorem abstainerCountsAsPresent_settled : Settled abstainerCountsAsPresent := sorry
theorem assessmentLienOverOtherTaxLiens_settled : Settled assessmentLienOverOtherTaxLiens := sorry
theorem lienOnDayOfPayment_settled : Settled lienOnDayOfPayment := sorry
theorem votersVotingAtElection_settled : Settled votersVotingAtElection := sorry

end CaseLaw

end TxLaw.Rules.SD.ManagementDistrictAssessments
