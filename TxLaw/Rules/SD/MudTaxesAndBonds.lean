import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 7887.0401–.0403, .0502–.0503:
# a utility district's tax and bond elections, and the road-bond cap

These sentences recur, word for word, in hundreds of district chapters of this
code. This file reads
them once, in chapter 7887, from the official text as downloaded (current
through 2025):

1. **Types** – a tally of votes, an obligation and what secures it, an
   operation and maintenance tax election, a contract, the district's road debt.
2. **The text, clause by clause** – one test per subdivision, named after it.
3. **Statements and proofs** – what follows from the words as written.

Money is in cents. A vote "of a two-thirds majority" is tested by
cross-multiplying, and "one-fourth of the assessed value" by multiplying the
debt by four, so nothing is rounded.

Two places where the words leave something open are stated as theorems with
a witness: "voters voting" does not say whether a ballot left blank on the
proposition counts (`blank_ballots_can_decide`); and "total principal amount"
does not say which debts are totalled (`readings_of_total_differ`). Nor does it
say whether debt that a refunding issue discharges is still among them; that one
is recorded as a choice, with worked cases (`RoadDebt.discharging`).

Three points that ordinary construction settles are recorded as choices in
`mayIssue`, not announced as defects: a bond payable from taxes *and* revenue
is reached by both (a) and (b), and (b), which is mandatory and points to
Water Code § 54.505, governs; (b) states no exception for refunding bonds,
while Water Code § 54.505 and Gov't Code § 1207.003(a) do, and the file
harmonizes them (Gov't Code § 311.026(a)); and (b) and (c) say "bonds" where
§ 7887.0503 says "bonds or other obligations", but the district's road power
is granted "Under Section 52, Article III" (§ 7887.0303), whose two-thirds
vote covers any issue of bonds or other lending of credit, so every
tax-backed road obligation needs that vote
(`s0401_bc_say_bonds_s0503_says_obligations`).

Not modelled: how an election is called, noticed and canvassed (Water Code
chs. 49 and 54, Election Code); who is a "district voter"; commission and
attorney general approval of bonds; the amount the bond tax must raise
(Water Code §§ 54.601–54.602); the recreational-facility limits of Water Code
§§ 49.107(h) and 49.4645; the tax-rate elections of Water Code
§§ 49.23601–49.23603, which reach a rate even under an unlimited operation
and maintenance authorization; tax and bond anticipation notes (Water Code
§ 49.154); the procedure for refunding (Water Code § 54.514, Gov't Code
ch. 1207); what a "road project" is (§ 7887.0303); municipal consent. This is
a reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.MudTaxesAndBonds

/-! ## 1. Types -/

/-- How one proposition fared at an election. -/
structure Tally where
  /-- District voters who voted for the proposition. -/
  yes : Nat := 0
  /-- District voters who voted against it. -/
  no : Nat := 0
  /-- District voters who voted at the election but left this proposition
  blank. §§ 7887.0401(c) and .0403(a) count "the district voters voting at an
  election" and do not say whether these are among them. -/
  blank : Nat := 0
  deriving DecidableEq, Repr

/-- A bond or other obligation the district proposes to issue (§ 7887.0501). -/
structure Obligation where
  /-- A bond, as opposed to an "other obligation" such as a note.
  § 7887.0401(a) and § 7887.0503 cover both; § 7887.0401(b) and (c) say only "bonds". -/
  isBond : Bool := true
  /-- Payable wholly or partly from the district's own ad valorem taxes
  (§§ 7887.0401(b)–(c), .0502, .0503). Payments under a § 7887.0403 contract
  are themselves raised by a tax, but (a)(2) names them separately, so they
  are `contractPayments`, not this. -/
  adValorem : Bool := false
  /-- Secured by "revenue other than ad valorem taxes" (§ 7887.0401(a)(1)).
  **A choice:** the impact fees, grants and "other district money" that
  § 7887.0501 lists are taken to be such revenue, since (a)(1) uses "revenue"
  widely enough to call taxes revenue. -/
  otherRevenue : Bool := false
  /-- Secured by "contract payments described by Section 7887.0403" (§ 7887.0401(a)(2)). -/
  contractPayments : Bool := false
  /-- Issued or incurred "to finance a road project" (§§ 7887.0401(c), .0503). -/
  roadProject : Bool := false
  /-- Issued to refund outstanding debt. § 7887.0401 does not ask; Water Code
  § 54.505 ("except refunding bonds"), § 54.514(g) (refunding "as provided by
  the general laws") and Gov't Code § 1207.003(a) ("Refunding bonds may be
  issued without an election") do. -/
  refunding : Bool := false
  /-- Principal amount, in cents (§ 7887.0503). -/
  principal : Cents := 0
  /-- For a refunding issue: principal of earlier tax-backed road obligations,
  still unpaid before this issue, that it discharges, whether by payment,
  exchange or a deposit under Water Code § 54.514(e) or Gov't Code ch. 1207,
  in cents. Ignored unless `refunding`. -/
  refunded : Cents := 0
  deriving DecidableEq, Repr

/-- What an operation and maintenance tax proposition may ask for.
Water Code § 49.107(d): "a specific maximum rate or ... an unlimited rate". -/
inductive RateAsked where
  /-- "Not to exceed" this rate, in ten-thousandths of a dollar per $100 of
  valuation (25 cents per $100 is `2500`). -/
  | notToExceed (rate : Nat)
  /-- "At an Unlimited Rate". -/
  | unlimited
  deriving DecidableEq, Repr

/-- An operation and maintenance tax election (§ 7887.0402(a)). -/
structure OmElection where
  /-- The vote on the proposition. -/
  tally : Tally
  /-- The rate the proposition put to the voters (§ 7887.0402(b)). -/
  asked : RateAsked
  deriving DecidableEq, Repr

/-- A contract the district would pay from a tax (§ 7887.0403). -/
structure Contract where
  /-- The election on the provisions of the contract, if one was held (§ 7887.0403(a)). -/
  election : Option Tally := none
  /-- The contract says the board may modify or amend it "without further
  voter approval" (§ 7887.0403(b)). -/
  boardMayAmend : Bool := false
  deriving DecidableEq, Repr

/-- The district's position when a road obligation is issued (§ 7887.0503). -/
structure RoadDebt where
  /-- "The assessed value of the real property in the district" at the time of
  issuance, in cents. Real property only: personal property is left out. -/
  assessedReal : Cents
  /-- Principal of every tax-backed road obligation issued or incurred before
  this one, in cents. -/
  priorIssued : Cents := 0
  /-- How much of `priorIssued` has been paid off, in cents. Assumed no more
  than `priorIssued`; bad data with more retired than issued would read as
  nothing outstanding. -/
  priorRetired : Cents := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "Approved by a majority of the district voters voting" (§ 7887.0403(a);
Water Code §§ 49.107(b), 49.108(b), 54.505): more than half.
**A choice:** the voters counted are those who voted for or against. -/
def Tally.majority (t : Tally) : Bool := t.yes + t.no < 2 * t.yes

/-- § 7887.0401(c): "a vote of a two-thirds majority of the district voters
voting". **A choice:** at least two-thirds, not more than two-thirds, of those
who voted for or against; and an election at which nobody votes for the
proposition approves nothing. -/
def Tally.twoThirds (t : Tally) : Bool := 0 < t.yes && 2 * (t.yes + t.no) ≤ 3 * t.yes

/-- The other reading of "voters voting at an election": everyone who cast a
ballot, including those who left this proposition blank. Not used below. -/
def Tally.twoThirdsOfAllVoting (t : Tally) : Bool :=
  0 < t.yes && 2 * (t.yes + t.no + t.blank) ≤ 3 * t.yes

/-- An election was held and the proposition met the test. -/
def carried (test : Tally → Bool) : Option Tally → Bool
  | none => false
  | some t => test t

/-- § 7887.0401(a)(1): "revenue other than ad valorem taxes". -/
def a1 (o : Obligation) : Bool := o.otherRevenue

/-- § 7887.0401(a)(2): "contract payments described by Section 7887.0403". -/
def a2 (o : Obligation) : Bool := o.contractPayments

/-- § 7887.0401(a): the district "may issue, without an election, bonds and
other obligations secured by" either source. Read as written: the words do not
say "only". -/
def a (o : Obligation) : Bool := a1 o || a2 o

/-- § 7887.0401(b), tax limb: the district "must hold an election ... to
obtain voter approval before the district may impose an ad valorem tax".
(b) gives no fraction; the Water Code chapters it points to say a majority
(§§ 49.107(b), 49.108(b), 54.505). -/
def bTax (election : Option Tally) : Bool := carried Tally.majority election

/-- § 7887.0401(b), bond limb: an election is needed to "issue bonds payable
from ad valorem taxes". Bonds only. **A choice:** "payable from" includes
payable partly from, as in § 7887.0502 and Water Code § 54.505. -/
def bBonds (o : Obligation) : Bool := o.isBond && o.adValorem

/-- § 7887.0401(c): "bonds payable from ad valorem taxes to finance a road
project" need the two-thirds vote. Bonds only. -/
def c (o : Obligation) : Bool := o.isBond && o.adValorem && o.roadProject

/-- The bond limb of § 7887.0401(b) as `mayIssue` applies it: tax bonds other
than refunding bonds. **A choice:** (b) states no exception for refunding
bonds, but it calls for an election "in the manner provided by Chapters 49 and
54, Water Code", and Water Code § 54.505 says "no bonds, except refunding
bonds, payable wholly or partially from ad valorem taxes shall be issued
until authorized by a majority vote"; § 54.514(g) lets a district refund "as
provided by the general laws", and Gov't Code § 1207.003(a) says "Refunding
bonds may be issued without an election". Gov't Code § 311.026(a) asks first
that general and special be "construed, if possible, so that effect is given
to both", and this reading does that. Were the conflict held irreconcilable,
§ 311.026(b) would let the later, local (b) prevail and refunding tax bonds
would need a vote; a court could take either path, so this is a choice, not
a defect. -/
def bBondsHarmonized (o : Obligation) : Bool := bBonds o && !o.refunding

/-- § 7887.0402(a): the tax may be imposed "if authorized at an election held
under Section 7887.0401", which is the tax limb of (b). -/
def s0402a (e : Option OmElection) : Bool := bTax (e.map (·.tally))

/-- § 7887.0402(b): "The rate may not exceed the rate approved at the
election." Where the voters approved an unlimited rate (Water Code
§ 49.107(d)) there is no figure for (b) to compare with. Other rate controls
(Water Code §§ 49.107(h), 49.23601–49.23603) still apply and are not modelled. -/
def s0402b (e : OmElection) (rate : Nat) : Bool :=
  match e.asked with
  | .notToExceed r => rate ≤ r
  | .unlimited => true

/-- § 7887.0402 as a whole: may the board set this operation and maintenance rate? -/
def omTax (e : Option OmElection) (rate : Nat) : Bool :=
  match e with
  | none => false
  | some el => s0402a e && s0402b el rate

/-- § 7887.0403(a): the district may impose the contract tax "after the
provisions of the contract have been approved by a majority of the district
voters voting at an election held for that purpose". -/
def s0403a (k : Contract) : Bool := carried Tally.majority k.election

/-- § 7887.0403(b): a voter-approved contract "may contain a provision stating
that the contract may be modified or amended by the board without further
voter approval". True when the board may amend on its own. The text does not
say what an amendment needs when the contract has no such provision. -/
def s0403b (k : Contract) : Bool := s0403a k && k.boardMayAmend

/-- § 7887.0502: when the district "issues bonds payable wholly or partly from
ad valorem taxes, the board shall provide for the annual imposition of a
continuing direct ad valorem tax, without limit as to rate or amount". True
when that duty arises. -/
def s0502 (o : Obligation) : Bool := o.isBond && o.adValorem

/-- The obligations § 7887.0503 counts: "bonds or other obligations issued or
incurred to finance road projects and payable from ad valorem taxes". -/
def inS0503 (o : Obligation) : Bool := o.adValorem && o.roadProject

/-- § 7887.0503: "At the time of issuance, the total principal amount ... may
not exceed one-fourth of the assessed value of the real property in the
district." The rule itself, given the total. -/
def s0503 (assessedReal total : Cents) : Bool := 4 * total ≤ assessedReal

/-- "Total principal amount", read as this issue plus road debt still unpaid.
**A choice:** the text says "total", not "outstanding", but counts obligations
"payable from ad valorem taxes", and a debt paid off is no longer payable.
Assumes `priorRetired ≤ priorIssued` (Nat subtraction stops at zero). -/
def RoadDebt.outstandingWith (d : RoadDebt) (new : Cents) : Cents :=
  d.priorIssued - d.priorRetired + new

/-- The same words read as everything ever "issued or incurred", paid or not.
The third reading, this issue alone, is just `new`. -/
def RoadDebt.everIssuedWith (d : RoadDebt) (new : Cents) : Cents := d.priorIssued + new

/-- The road debt with what a refunding issue discharges taken as paid off.
**A choice:** the cap is measured "At the time of issuance" on obligations
"payable from ad valorem taxes", and the same road debt is not counted twice,
as the old bonds and again as the bonds that refund them. Gov't Code
§ 1207.033(a) treats a deposit under chapter 1207 made by the payment date as
"firm banking and financial arrangements for the discharge and final payment"
of the refunded obligations. The district's own route, Water Code § 54.514(e),
deposits enough to pay the old bonds' principal and interest to maturity or to
a called option date, and is treated the same way. § 7887.0503 itself says
nothing about refunding, and until the old bonds are redeemed a court could
count both. -/
def RoadDebt.discharging (d : RoadDebt) (o : Obligation) : RoadDebt :=
  { d with priorRetired := d.priorRetired + if o.refunding then o.refunded else 0 }

/-- The road vote as `mayIssue` applies it: every obligation § 7887.0503
counts, not only the "bonds" of (c). **A choice:** (c) says "bonds", but the
district's road power is granted "Under Section 52, Article III, Texas
Constitution" (§ 7887.0303), and art. III, § 52(b) lets a district "issue
bonds or otherwise lend its credit" for roads only "upon a vote of two-thirds
majority of the voting qualified voters". A tax-backed road note lends the
district's credit, so it is given the same vote. Refunding road bonds are not
excepted: Gov't Code § 1207.003(b) keeps any election the constitution
requires. -/
def roadVote (o : Obligation) : Bool := inS0503 o

/-- May the district issue this obligation, on these sections alone?
**Choices:** where (a) and (b) both reach a bond (§ 7887.0501 allows "any
combination" of sources), (b) governs: it is mandatory where (a) is
permissive, and Water Code § 54.505, which (b) points to, confines the
no-election route to bonds "payable solely from revenues"; refunding tax
bonds are excepted from (b) (`bBondsHarmonized`); the two-thirds vote reaches
every tax-backed road obligation (`roadVote`); one tally answers both the
majority and the two-thirds tests, since Water Code § 49.106(c) lets one
election carry several propositions; and road debt that a refunding issue
discharges drops out of the cap's total (`RoadDebt.discharging`). -/
def mayIssue (o : Obligation) (election : Option Tally) (d : RoadDebt) : Bool :=
  (!bBondsHarmonized o || carried Tally.majority election) &&
  (!roadVote o || carried Tally.twoThirds election) &&
  (!inS0503 o || s0503 d.assessedReal ((d.discharging o).outstandingWith o.principal))

/-! ## 3. Statements and proofs -/

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.SD, "7887.0101"), (.SD, "7887.0302"), (.SD, "7887.0303"), (.SD, "7887.0401"),
   (.SD, "7887.0402"), (.SD, "7887.0403"), (.SD, "7887.0501"), (.SD, "7887.0502"),
   (.SD, "7887.0503"), (.WA, "49.002"), (.WA, "49.106"), (.WA, "49.107"), (.WA, "49.108"),
   (.WA, "49.154"), (.WA, "49.23601"), (.WA, "49.23602"), (.WA, "49.23603"),
   (.WA, "54.505"), (.WA, "54.514"), (.WA, "54.601"), (.WA, "54.602"), (.CN, "3.52"),
   (.GV, "311.026"), (.GV, "1207.001"), (.GV, "1207.002"), (.GV, "1207.003"),
   (.GV, "1207.033")]

#guard citesExist cites

/-! ### Votes -/

/-- A proposition that gets two-thirds also has a majority, so the road-bond
vote of (c) always satisfies the ordinary bond vote of (b). -/
theorem twoThirds_implies_majority (t : Tally) (h : t.twoThirds = true) :
    t.majority = true := by
  simp [Tally.twoThirds, Tally.majority] at *
  omega

/-- Not the other way: three votes to two is a majority and not two-thirds. -/
theorem majority_does_not_imply_twoThirds :
    ∃ t : Tally, t.majority = true ∧ t.twoThirds = false :=
  ⟨{ yes := 3, no := 2 }, by decide⟩

/-- **"Voters voting at an election" can be read two ways, and the reading can
decide the election.** Twenty for, ten against, three who voted in the election
but skipped the proposition: two-thirds of 30, short of two-thirds of 33. -/
theorem blank_ballots_can_decide :
    ∃ t : Tally, t.twoThirds = true ∧ t.twoThirdsOfAllVoting = false :=
  ⟨{ yes := 20, no := 10, blank := 3 }, by decide⟩

/-- A proposition that meets a stricter test at an election meets a looser one. -/
theorem carried_mono {p q : Tally → Bool} (h : ∀ t, p t = true → q t = true)
    (election : Option Tally) (hp : carried p election = true) : carried q election = true := by
  cases election with
  | none => simp [carried] at hp
  | some t => exact h t hp

/-! ### § 7887.0401 -/

/-- The road-bond rule of (c) is narrower than the bond rule of (b), and
strictly: a tax bond for waterworks is under (b) only. -/
theorem c_narrower_than_b :
    (∀ o, c o = true → bBonds o = true) ∧ ∃ o, bBonds o = true ∧ c o = false := by
  refine ⟨fun o h => ?_, { adValorem := true }, by decide⟩
  simp [c] at h
  simp [bBonds, h]

/-- **(b) and (c) say "bonds"; § 7887.0503 says "bonds or other obligations".**
Every bond (c) reaches is counted by § 7887.0503, but a tax-backed road note
is counted while neither (b)'s bond limb nor (c) names it. Under the choice
recorded in `roadVote` (§ 7887.0303 and Constitution art. III, § 52(b)), no
tax-backed road obligation, bond or not, may be issued without an election. -/
theorem s0401_bc_say_bonds_s0503_says_obligations :
    (∀ o, c o = true → inS0503 o = true) ∧
    (∃ o : Obligation, inS0503 o = true ∧ bBonds o = false ∧ c o = false) ∧
    (∀ o d, inS0503 o = true → mayIssue o none d = false) := by
  refine ⟨fun o h => ?_, ⟨{ isBond := false, adValorem := true, roadProject := true }, by decide⟩,
    fun o d h => ?_⟩
  · simp [c] at h
    simp [inS0503, h]
  · simp [mayIssue, roadVote, h, carried]

/-- For a tax-backed road obligation the whole of these sections comes to two
things: the two-thirds vote and the one-fourth cap. The majority of (b) adds
nothing once the two-thirds vote is met. -/
theorem road_obligation_rule (o : Obligation) (election : Option Tally) (d : RoadDebt)
    (h : inS0503 o = true) :
    mayIssue o election d =
      (carried Tally.twoThirds election &&
        s0503 d.assessedReal ((d.discharging o).outstandingWith o.principal)) := by
  cases htt : carried Tally.twoThirds election with
  | false => simp [mayIssue, roadVote, h, htt]
  | true =>
    have hm := carried_mono twoThirds_implies_majority election htt
    simp [mayIssue, roadVote, h, htt, hm]

/-- An obligation that is not payable from the district's ad valorem taxes
needs no election and meets no cap, whatever it finances, roads included. -/
theorem no_tax_no_vote_no_cap (o : Obligation) (d : RoadDebt) (h : o.adValorem = false) :
    mayIssue o none d = true := by
  simp [mayIssue, bBondsHarmonized, bBonds, roadVote, inS0503, h]

/-- **A tax bond needs a vote whatever (a) says.** A bond payable from taxes,
other than a refunding bond, is issued only after more voters approved it than
opposed it, even when it is also secured by revenue or contract payments so
that (a) reaches it. So the tax "without limit as to rate or amount" that
§ 7887.0502 attaches to such a bond never arises for new money without a
vote. -/
theorem tax_bond_issued_only_after_vote (o : Obligation) (election : Option Tally)
    (d : RoadDebt) (h₁ : bBonds o = true) (h₂ : o.refunding = false)
    (h₃ : mayIssue o election d = true) :
    ∃ t, election = some t ∧ t.no < t.yes := by
  have hb : bBondsHarmonized o = true := by simp [bBondsHarmonized, h₁, h₂]
  cases election with
  | none => simp [mayIssue, hb, carried] at h₃
  | some t =>
    refine ⟨t, rfl, ?_⟩
    simp [mayIssue, hb, carried, Tally.majority] at h₃
    omega

/-! ### § 7887.0503 -/

/-- One-fourth computed two ways agrees: multiplying the debt by four, or
dividing the value by four and dropping the remainder. -/
theorem one_fourth_two_ways (assessedReal total : Cents) :
    s0503 assessedReal total = true ↔ total ≤ assessedReal / 4 := by
  simp [s0503, Cents]
  omega

/-- More assessed value, or less debt, never turns a lawful issue into an
unlawful one. -/
theorem cap_monotone (v w total less : Cents) (hv : v ≤ w) (ht : less ≤ total)
    (h : s0503 v total = true) : s0503 w less = true := by
  simp [s0503, Cents] at *
  omega

/-- The three readings of "total" are ordered: whatever passes counting all
debt ever issued passes counting outstanding debt, and whatever passes that
passes counting this issue alone. -/
theorem readings_of_total_ordered (d : RoadDebt) (new : Cents) :
    (s0503 d.assessedReal (d.everIssuedWith new) = true →
      s0503 d.assessedReal (d.outstandingWith new) = true) ∧
    (s0503 d.assessedReal (d.outstandingWith new) = true →
      s0503 d.assessedReal new = true) :=
  ⟨cap_monotone _ _ _ _ (Nat.le_refl _) (Nat.add_le_add_right (Nat.sub_le _ _) _),
   cap_monotone _ _ _ _ (Nat.le_refl _) (Nat.le_add_left _ _)⟩

/-- **"Total principal amount" can be read three ways, and the reading can
decide the issue.** Real property assessed at $100 million, $20 million
proposed. With $10 million of earlier road bonds all paid off, the total is
$30 million (over the $25 million cap) or $20 million (under it). With that
$10 million still unpaid, this issue alone is under the cap and the
outstanding total is over it. -/
theorem readings_of_total_differ :
    (∃ (d : RoadDebt) (new : Cents), s0503 d.assessedReal (d.everIssuedWith new) = false ∧
      s0503 d.assessedReal (d.outstandingWith new) = true) ∧
    (∃ (d : RoadDebt) (new : Cents), s0503 d.assessedReal (d.outstandingWith new) = false ∧
      s0503 d.assessedReal new = true) :=
  ⟨⟨{ assessedReal := 100_000_000_00, priorIssued := 10_000_000_00,
      priorRetired := 10_000_000_00 }, 20_000_000_00, by decide⟩,
   ⟨{ assessedReal := 100_000_000_00, priorIssued := 10_000_000_00 }, 20_000_000_00,
    by decide⟩⟩

/-- A road bond can win its election and still not be issuable. Unanimous
approval of $30 million against $100 million of real property fails the cap;
the same vote for $25 million passes. -/
theorem vote_passes_cap_fails :
    let t : Tally := { yes := 40, no := 0 }
    let d : RoadDebt := { assessedReal := 100_000_000_00 }
    let bond (p : Cents) : Obligation := { adValorem := true, roadProject := true, principal := p }
    t.twoThirds = true ∧ mayIssue (bond 30_000_000_00) (some t) d = false ∧
      mayIssue (bond 25_000_000_00) (some t) d = true := by
  decide

/-! ### § 7887.0402 -/

/-- The voted ceiling is exact: once the proposition carries, a rate is lawful
just when it is no higher than the rate on the ballot. -/
theorem om_cap_is_sharp (t : Tally) (r rate : Nat) (h : t.majority = true) :
    omTax (some { tally := t, asked := .notToExceed r }) rate = true ↔ rate ≤ r := by
  simp [omTax, s0402a, s0402b, bTax, carried, h]

/-- Raising the voted ceiling never makes a lawful rate unlawful. -/
theorem om_ceiling_monotone (t : Tally) (r r' rate : Nat) (hr : r ≤ r')
    (h : omTax (some { tally := t, asked := .notToExceed r }) rate = true) :
    omTax (some { tally := t, asked := .notToExceed r' }) rate = true := by
  simp [omTax, s0402a, s0402b, bTax, carried] at *
  exact ⟨h.1, Nat.le_trans h.2 hr⟩

/-! ### Worked cases -/

-- A tax bond for waterworks, no election held: not yet (§ 7887.0401(b)).
example : mayIssue { adValorem := true } none { assessedReal := 100_000_000_00 } = false := by
  decide
-- The same bond also secured by water revenue: (a) reaches it, (b) still governs.
example : a { adValorem := true, otherRevenue := true } = true ∧
    mayIssue { adValorem := true, otherRevenue := true } none
      { assessedReal := 100_000_000_00 } = false := by decide
-- The same bond after a 6–5 vote: a majority is enough.
example : mayIssue { adValorem := true } (some { yes := 6, no := 5 })
    { assessedReal := 100_000_000_00 } = true := by decide
-- A refunding tax bond for waterworks, no election (the choice in `bBondsHarmonized`).
example : mayIssue { adValorem := true, refunding := true } none
    { assessedReal := 100_000_000_00 } = true := by decide
-- A road bond on that 6–5 vote: short of two-thirds (§ 7887.0401(c)).
example : mayIssue { adValorem := true, roadProject := true, principal := 1_000_000_00 }
    (some { yes := 6, no := 5 }) { assessedReal := 100_000_000_00 } = false := by decide
-- Exactly two-thirds, 2–1, carries it.
example : mayIssue { adValorem := true, roadProject := true, principal := 1_000_000_00 }
    (some { yes := 2, no := 1 }) { assessedReal := 100_000_000_00 } = true := by decide
-- A tax-backed road note on a 6–5 vote: short of two-thirds (the choice in `roadVote`).
example :
    mayIssue { isBond := false, adValorem := true, roadProject := true, principal := 1_000_000_00 }
      (some { yes := 6, no := 5 }) { assessedReal := 100_000_000_00 } = false := by decide
-- $20 million of road bonds outstanding against $100 million of real property, all
-- refunded by a new $20 million issue: the total is $20 million, not $40 million.
example : mayIssue
    { adValorem := true, roadProject := true, refunding := true,
      principal := 20_000_000_00, refunded := 20_000_000_00 }
    (some { yes := 2, no := 1 })
    { assessedReal := 100_000_000_00, priorIssued := 20_000_000_00 } = true := by decide
-- The same issue discharging nothing adds to the old debt and is over the cap.
example : mayIssue
    { adValorem := true, roadProject := true, refunding := true,
      principal := 20_000_000_00 }
    (some { yes := 2, no := 1 })
    { assessedReal := 100_000_000_00, priorIssued := 20_000_000_00 } = false := by decide
-- $25,000,000.00 is one-fourth of $100 million; one cent more is over (§ 7887.0503).
example : s0503 100_000_000_00 25_000_000_00 = true := by decide
example : s0503 100_000_000_00 25_000_000_01 = false := by decide
-- Voters approved "not to exceed" $1.00 per $100; the board may set $0.85, not $1.05.
example : omTax (some { tally := { yes := 9, no := 2 }, asked := .notToExceed 10000 }) 8500
    = true := by decide
example : omTax (some { tally := { yes := 9, no := 2 }, asked := .notToExceed 10000 }) 10500
    = false := by decide
-- An unlimited-rate authorization: § 7887.0402(b) has no figure to compare with, so
-- it passes any rate; the controls of Water Code §§ 49.107(h) and 49.23601–49.23603
-- are not modelled.
example : omTax (some { tally := { yes := 9, no := 2 }, asked := .unlimited }) 50000
    = true := by decide
-- A tied contract election approves nothing (§ 7887.0403(a)).
example : s0403a { election := some { yes := 4, no := 4 } } = false := by decide
-- "Without an election" in § 7887.0401(a)(2) is not "without a vote": a note secured by
-- contract payments may issue with no election, but the contract tax that funds those
-- payments waits on the voters' approval of the contract (§ 7887.0403(a)).
example : a { contractPayments := true } = true ∧
    mayIssue { contractPayments := true } none { assessedReal := 100_000_000_00 } = true ∧
    s0403a { election := none } = false := by decide
-- A contract approved 7–3 with a board-amendment clause may be amended without a new
-- vote (§ 7887.0403(b)).
example : s0403b { election := some { yes := 7, no := 3 }, boardMayAmend := true } = true := by
  decide

namespace CaseLaw

/-- `Tally.majority`, `Tally.twoThirds` and everything built on them (`blank_ballots_can_decide`). -/
def whoAreVotersVoting : OpenQuestion where
  sections := [(.SD, "7887.0401"), (.SD, "7887.0403"), (.WA, "54.505")]
  question := "In § 7887.0401(c) and § 7887.0403(a), do \"the district voters voting\" include \
    voters who cast a ballot at the election but left the proposition blank?"
  assumed := "No: only votes for or against count (`Tally.majority`, `Tally.twoThirds`), \
    not all ballots cast (`Tally.twoThirdsOfAllVoting`)."

/-- `Tally.twoThirds`. -/
def twoThirdsAtLeast : OpenQuestion where
  sections := [(.SD, "7887.0401")]
  question := "Does \"a two-thirds majority\" in § 7887.0401(c) mean at least two-thirds or more \
    than two-thirds, and does an election with no votes for the proposition approve it?"
  assumed := "At least two-thirds, and an election with zero yes votes approves nothing \
    (`Tally.twoThirds`)."

/-- `bBonds`, `bBondsHarmonized`, `mayIssue`. -/
def payablePartlyFromTaxes : OpenQuestion where
  sections := [(.SD, "7887.0401"), (.SD, "7887.0502"), (.WA, "54.505")]
  question := "Are bonds payable partly from ad valorem taxes and partly from other revenue \
    \"bonds payable from ad valorem taxes\" under § 7887.0401(b)?"
  assumed := "Yes, as § 7887.0502 and Water Code § 54.505 say \"wholly or partly\" (`bBonds`)."

/-- `Obligation.otherRevenue`, `a1`. -/
def whatIsOtherRevenue : OpenQuestion where
  sections := [(.SD, "7887.0401"), (.SD, "7887.0501")]
  question := "Are impact fees, grants and other district money listed in § 7887.0501 \
    \"revenue other than ad valorem taxes\" under § 7887.0401(a)(1)?"
  assumed := "Yes (`Obligation.otherRevenue`, `a1`)."

/-- `mayIssue`: the (b) election is required even when (a) is also met. -/
def aOrBGoverns : OpenQuestion where
  sections := [(.SD, "7887.0401"), (.SD, "7887.0501"), (.WA, "54.505")]
  question := "When a bond is secured by both ad valorem taxes and other revenue, so that \
    § 7887.0401(a) permits it without an election and § 7887.0401(b) requires one, which governs?"
  assumed := "(b) governs: it is mandatory, (a) permissive, and Water Code § 54.505 confines the \
    no-election route to bonds payable solely from revenues (`mayIssue`)."

/-- `bBondsHarmonized`, `mayIssue`. -/
def refundingTaxBonds : OpenQuestion where
  sections := [(.SD, "7887.0401"), (.WA, "54.505"), (.WA, "54.514"), (.GV, "1207.003"),
    (.GV, "311.026")]
  question := "Do refunding bonds payable from ad valorem taxes need an election under \
    § 7887.0401(b), which states no exception, given Water Code §§ 54.505 and 54.514(g) and \
    Gov't Code § 1207.003(a)?"
  assumed := "No: harmonized under Gov't Code § 311.026(a), refunding tax bonds are excepted \
    from (b)'s bond limb (`bBondsHarmonized`)."

/-- `roadVote`, `mayIssue`, `s0401_bc_say_bonds_s0503_says_obligations`. -/
def roadVoteReach : OpenQuestion where
  sections := [(.SD, "7887.0401"), (.SD, "7887.0303"), (.SD, "7887.0503"), (.CN, "3.52"),
    (.GV, "1207.003")]
  question := "Does the two-thirds vote of § 7887.0401(c), which names only \"bonds\", reach other \
    tax-backed road obligations and refunding road bonds, given § 7887.0303 and art. III, § 52(b)?"
  assumed := "Yes: every obligation § 7887.0503 counts needs the two-thirds vote, refunding road \
    bonds included (`roadVote`)."

/-- `mayIssue`: one `Option Tally` answers both tests. -/
def oneElectionBothTests : OpenQuestion where
  sections := [(.SD, "7887.0401"), (.WA, "49.106")]
  question := "May the same election and proposition supply both the majority vote of \
    § 7887.0401(b) and the two-thirds vote of (c), which must be \"at an election held for that \
    purpose\"?"
  assumed := "Yes: one tally answers both tests (`mayIssue`), since Water Code § 49.106(c) lets \
    one election carry several propositions."

/-- `RoadDebt.outstandingWith`, `mayIssue`, `readings_of_total_differ`. -/
def whichDebtsTotalled : OpenQuestion where
  sections := [(.SD, "7887.0503")]
  question := "Does \"the total principal amount of bonds or other obligations issued or incurred\" \
    in § 7887.0503 count road debt already paid off, or only debt still outstanding plus this issue?"
  assumed := "Outstanding road debt plus this issue (`RoadDebt.outstandingWith`), not everything \
    ever issued (`RoadDebt.everIssuedWith`)."

/-- `RoadDebt.discharging`, `mayIssue`. -/
def refundedDebtInCap : OpenQuestion where
  sections := [(.SD, "7887.0503"), (.WA, "54.514"), (.GV, "1207.033")]
  question := "When road bonds payable from ad valorem taxes are refunded, does the \"total \
    principal amount\" of § 7887.0503 at the time of issuance count the principal being \
    refunded as well as the refunding principal?"
  assumed := "No: principal the refunding issue discharges by payment, exchange or a deposit \
    under Water Code § 54.514(e) or Gov't Code ch. 1207 is not counted (`RoadDebt.discharging`)."

theorem whoAreVotersVoting_settled : Settled whoAreVotersVoting := sorry

def twoThirdsAtLeast_statute : StatuteAnswer twoThirdsAtLeast where
  citation := "Tex. Spec. Dist. Code § 7887.0401(c)"
  code := .SD
  sect := "7887.0401"
  words := "approved by a vote of a two-thirds majority of the district voters voting at an election \
    held for that purpose."
  holding := "A two-thirds majority is met by exactly two-thirds; the words do not say 'more than'. With \
    no votes for the proposition there is no majority of any kind and no approval by vote."
  changed := false

theorem payablePartlyFromTaxes_settled : Settled payablePartlyFromTaxes := sorry
theorem whatIsOtherRevenue_settled : Settled whatIsOtherRevenue := sorry
theorem aOrBGoverns_settled : Settled aOrBGoverns := sorry
theorem refundingTaxBonds_settled : Settled refundingTaxBonds := sorry
theorem roadVoteReach_settled : Settled roadVoteReach := sorry
theorem oneElectionBothTests_settled : Settled oneElectionBothTests := sorry
theorem whichDebtsTotalled_settled : Settled whichDebtsTotalled := sorry
theorem refundedDebtInCap_settled : Settled refundedDebtInCap := sorry

end CaseLaw

end TxLaw.Rules.SD.MudTaxesAndBonds
