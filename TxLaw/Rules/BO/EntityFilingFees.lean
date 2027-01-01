import TxLaw.Rules.Core

/-!
# Business Organizations Code §§ 4.151, 4.152, 4.154, 4.155: filing fees

What the secretary of state "shall impose" for filings by corporations,
limited liability companies and limited partnerships. Written from the official
text as downloaded (current through 2025; § 4.152 as amended effective
September 1, 2025).

* § 4.151: fees for every kind of entity (correction, names, merger or
  conversion, exchange, preclearance).
* § 4.152: for-profit corporations, items (1)–(16).
* § 4.154: an LLC pays "the same fee as the filing fee for a similar instrument
  under Section 4.152".
* § 4.155: limited partnerships, items (1)–(13), including the revival late fee
  of "the lesser of" $25 a month or part of a month and $100.

Also read because these sections point to them: § 4.153(1) and (3) (nonprofit
formation and merger fees, which § 4.151(5) needs), § 4.158 (general
partnership fees, which § 4.155(12) incorporates for LLPs), and § 21.908
(certificate of validation, which § 4.152(15) cites).

§ 4.155(10) prices a revival; § 153.310(a) limits when one can be made, to "not
later than the 120th day after the date of mailing of the notice of forfeiture"
(`s310a`, carried past a weekend or holiday by Gov't Code § 311.014(b)).
`lpFee (.revival m)` is the price only and does not say revival is still open.
§§ 153.311 (termination or revocation) and 153.312 (reinstatement) were read for
what follows.

Money is in cents: `$750` is `750_00`.

Recorded, not settled quietly:
* the registered-agent cap of § 4.152(7) carries to LLCs only through § 4.154's
  "similar instrument", and the text does not say whether LLC and corporation
  filings share one $750 cap, have one each, or whether the cap carries over at
  all (`llc_agent_batch_three_readings`, `llc_agent_batch_llcs_only`);
* the $750 ceiling in § 4.158(6) can be read to cap the per-partner part or the
  whole fee (`s158_6_two_readings`).

Choices recorded in docstrings: § 4.151's specific fees are taken to control the
residual items § 4.152(16) and § 4.155(13) (`s151`); a nonprofit's merger or
conversion goes to § 4.153(3) (`s151`); "month or part of a month" is counted as
whole months plus one for a part (`monthsOrPart`); an LP's amendment of its
certificate of formation is § 4.155(2), an amendment of its LLP registration is
§ 4.155(12) (`s155_12`).

Not modelled: fees of other entities (§§ 4.156–4.162) except as § 4.151(5)
needs nonprofit formation fees; whether a filing is "on behalf of a nonprofit
corporation" (an input here); which LLC instrument is "similar" to which
corporate one (an input here); fees set by other chapters; refunds, expedited
service and certified copies; whether the secretary of state has terminated or
revoked under § 153.311 after revival lapsed. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.BO.EntityFilingFees

/-! ## 1. Types -/

/-- The kinds of filing entity whose certificate-of-formation fee § 4.151(5)
may need for a newly created or converted entity. -/
inductive EntityKind where
  /-- § 4.152(1) -/
  | forProfitCorp
  /-- § 4.153(1) -/
  | nonprofitCorp
  /-- § 4.154, through § 4.152(1) -/
  | llc
  /-- § 4.155(1) -/
  | lp
  deriving DecidableEq, Repr

/-- The filings listed in § 4.151, items (1)–(7). -/
inductive AllEntityFiling where
  /-- (1) certificate of correction -/
  | correction
  /-- (2) application for reservation or registration of a name -/
  | nameReservationOrRegistration
  /-- (3) notice of transfer of a name reservation -/
  | nameTransfer
  /-- (4) application for renewal of registration of a name -/
  | nameRenewal
  /-- (5) certificate of merger, with the kind of each newly created filing entity -/
  | merger (newEntities : List EntityKind)
  /-- (5) certificate of conversion, with the kind of the converted entity -/
  | conversion (convertedTo : EntityKind)
  /-- (6) certificate of exchange -/
  | exchange
  /-- (7) preclearance of a filing instrument -/
  | preclearance
  deriving Repr

/-- The filings listed in § 4.152, items (1)–(16). -/
inductive CorpFiling where
  | formation | amendment | foreignRegistration | foreignAmendedRegistration
  | restated | changeOfficeOrAgent
  /-- (7) statements of change of name or address of a registered agent, filed
  simultaneously by one agent, one for each of `corporations` corporations
  (1 for an ordinary single filing). -/
  | agentNameOrAddress (corporations : Nat)
  | seriesResolution | termination | foreignWithdrawal | homeStateNonexistence
  | transferRestriction | reinstatementAfterTaxForfeiture | reinstatementAfterInvoluntary
  /-- (15) certificate of validation, with the fee of each new filing instrument
  attached as an exhibit "under Section 21.908(b)(3)(B)". Exhibits attached under
  § 21.908(b)(3)(A) (changes to an instrument already filed) carry no added fee. -/
  | validation (newExhibitFees : List Cents)
  /-- (16) any instrument for which § 4.152 "does not expressly provide a fee" -/
  | other
  deriving DecidableEq, Repr

/-- Filings of a limited liability partnership priced by § 4.158 (1)–(6). Counts
are of "partners", which § 4.155(12) reads as general partners for an LP. -/
inductive LLPFiling where
  /-- (1) LLP application -/
  | application (partners : Nat)
  /-- (2) LLP annual report: partners on the date of filing, or for a past due
  report, as of May 31 of the year it was due -/
  | annualReport (partners : Nat)
  /-- (3) application for registration by a foreign LLP: partners in this state -/
  | foreignRegistration (partnersInState : Nat)
  /-- (4) renewal of registration by a foreign LLP: partners in this state -/
  | foreignRenewal (partnersInState : Nat)
  /-- (5) certificate of amendment for a domestic LLP: partners added -/
  | domesticAmendment (partnersAdded : Nat)
  /-- (6) certificate of amendment for a foreign LLP: partners in this state added -/
  | foreignAmendment (partnersAdded : Nat)
  deriving DecidableEq, Repr

/-- The filings listed in § 4.155, items (1)–(13). -/
inductive LPFiling where
  | formationOrForeignRegistration | amendment | restated | changeOfficeOrAgent
  /-- (5) simultaneous statements by one registered agent for `partnerships` LPs -/
  | agentNameOrAddress (partnerships : Nat)
  | termination | foreignWithdrawal | reinstatementAfterInvoluntary | periodicReport
  /-- (10) revival; `monthsOrPart` counts each month "or part of a month that
  elapses after the date of the notice of forfeiture" (see `monthsOrPart`). -/
  | revival (monthsOrPart : Nat)
  | reinstatementCh153
  /-- (12) a document filed for a limited liability partnership -/
  | llpDocument (f : LLPFiling)
  | other
  deriving DecidableEq, Repr

/-- **A choice:** § 4.155(10)(A)'s "each month or part of a month" is counted as
whole calendar months elapsed, plus one if a part of a month has elapsed beyond
them, since each part month is charged like a full one. Calendar arithmetic is
left to the caller. -/
def monthsOrPart (wholeMonths : Nat) (partOfMonth : Bool) : Nat :=
  wholeMonths + if partOfMonth then 1 else 0

/-! ## 2. The text, clause by clause -/

/-! ### § 4.151: all entities -/

/-- § 4.151(1): "certificate of correction, $15" -/
def s151_1 : Cents := 15_00
/-- § 4.151(2): "reservation or registration of a name, $40" -/
def s151_2 : Cents := 40_00
/-- § 4.151(3): "notice of transfer of a name reservation, $15" -/
def s151_3 : Cents := 15_00
/-- § 4.151(4): "renewal of registration of a name, $40" -/
def s151_4 : Cents := 40_00
/-- § 4.151(6): "certificate of exchange, $300" -/
def s151_6 : Cents := 300_00
/-- § 4.151(7): "preclearance of a filing instrument, $50" -/
def s151_7 : Cents := 50_00

/-- § 4.153(1): nonprofit certificate of formation, "$25". Read because § 4.151(5)
can need it for a newly created or converted nonprofit. -/
def s153_1 : Cents := 25_00
/-- § 4.153(3): nonprofit "certificate of merger, conversion, or consolidation",
"$50". This is where a filing excluded from § 4.151(5) is priced. -/
def s153_3 : Cents := 50_00

/-! ### § 4.152: for-profit corporations -/

/-- § 4.152(1): "certificate of formation, $300" -/
def s152_1 : Cents := 300_00
/-- § 4.152(2): "certificate of amendment, $150" -/
def s152_2 : Cents := 150_00
/-- § 4.152(3): foreign corporation's "application ... for registration", "$750" -/
def s152_3 : Cents := 750_00
/-- § 4.152(4): foreign corporation's "amended registration", "$150" -/
def s152_4 : Cents := 150_00
/-- § 4.152(5): "restated certificate of formation and accompanying statement, $300" -/
def s152_5 : Cents := 300_00
/-- § 4.152(6): "change of registered office, registered agent, or both, $15" -/
def s152_6 : Cents := 15_00
/-- § 4.152(7): "change of name or address of a registered agent, $15, except
that the maximum fee for simultaneous filings by a registered agent for more
than one corporation may not exceed $750". `n` is the number of corporations. -/
def s152_7 (n : Nat) : Cents := if 1 < n then min (15_00 * n) 750_00 else 15_00 * n
/-- § 4.152(8): "statement of resolution establishing one or more series of shares, $15" -/
def s152_8 : Cents := 15_00
/-- § 4.152(9): "certificate of termination, $40" -/
def s152_9 : Cents := 40_00
/-- § 4.152(10): "certificate of withdrawal of a foreign corporation, $15" -/
def s152_10 : Cents := 15_00
/-- § 4.152(11): home-state certificate that the corporation "no longer exists", "$15" -/
def s152_11 : Cents := 15_00
/-- § 4.152(12): "bylaw or agreement restricting transfer of shares", "$15" -/
def s152_12 : Cents := 15_00
/-- § 4.152(13): reinstatement "following forfeiture under the Tax Code, $75" -/
def s152_13 : Cents := 75_00
/-- § 4.152(14): reinstatement "after involuntary termination or revocation, $75" -/
def s152_14 : Cents := 75_00
/-- § 4.152(15): "certificate of validation, $15, plus the filing fee imposed for
filing each new filing instrument that is attached as an exhibit" under
§ 21.908(b)(3)(B). -/
def s152_15 (newExhibitFees : List Cents) : Cents := 15_00 + newExhibitFees.sum
/-- § 4.152(16): "any instrument ... for which this section does not expressly
provide a fee, $15" -/
def s152_16 : Cents := 15_00

/-- The § 4.152 table. -/
def corpFee : CorpFiling → Cents
  | .formation => s152_1 | .amendment => s152_2 | .foreignRegistration => s152_3
  | .foreignAmendedRegistration => s152_4 | .restated => s152_5
  | .changeOfficeOrAgent => s152_6 | .agentNameOrAddress n => s152_7 n
  | .seriesResolution => s152_8 | .termination => s152_9 | .foreignWithdrawal => s152_10
  | .homeStateNonexistence => s152_11 | .transferRestriction => s152_12
  | .reinstatementAfterTaxForfeiture => s152_13 | .reinstatementAfterInvoluntary => s152_14
  | .validation l => s152_15 l | .other => s152_16

/-! ### § 4.154: limited liability companies -/

/-- § 4.154: "the same fee as the filing fee for a similar instrument under
Section 4.152". **A choice:** the caller names the similar § 4.152 instrument;
an LLC instrument with no counterpart is priced as § 4.152(16), the item for
"any instrument" without an express fee. For § 4.152(7), `agentNameOrAddress n`
counts LLCs only, so LLCs get a $750 cap of their own (see
`llc_agent_batch_three_readings` for the other readings). -/
def s154 (similar : CorpFiling) : Cents := corpFee similar

/-! ### § 4.158, as incorporated by § 4.155(12) -/

/-- § 4.158(1): "$200 for each partner" -/
def s158_1 (p : Nat) : Cents := 200_00 * p
/-- § 4.158(2): "$200 for each partner" on the filing date (or May 31 of the due year) -/
def s158_2 (p : Nat) : Cents := 200_00 * p
/-- § 4.158(3): "$200 for each partner in this state, except that the maximum
fee may not exceed $750" -/
def s158_3 (p : Nat) : Cents := min (200_00 * p) 750_00
/-- § 4.158(4): the same for a renewal of a foreign LLP's registration -/
def s158_4 (p : Nat) : Cents := min (200_00 * p) 750_00
/-- § 4.158(5): "$10, plus $200 for each partner added by the amendment" -/
def s158_5 (added : Nat) : Cents := 10_00 + 200_00 * added
/-- § 4.158(6): "$10, plus $200 for each partner in this state added by
amendment not to exceed $750". **A choice:** the ceiling is read with the nearest
words, so it caps the per-partner part and the whole can reach $760. -/
def s158_6 (added : Nat) : Cents := 10_00 + min (200_00 * added) 750_00
/-- The other reading of § 4.158(6): the ceiling caps the whole fee. -/
def s158_6WholeCapped (added : Nat) : Cents := min (10_00 + 200_00 * added) 750_00

/-! ### § 4.155: limited partnerships -/

/-- § 4.155(1): certificate of formation or foreign registration, "$750" -/
def s155_1 : Cents := 750_00
/-- § 4.155(2): "certificate of amendment or an amendment of registration", "$150" -/
def s155_2 : Cents := 150_00
/-- § 4.155(3): "restated certificate of formation, $300" -/
def s155_3 : Cents := 300_00
/-- § 4.155(4): "change of registered office, registered agent, or both, $15" -/
def s155_4 : Cents := 15_00
/-- § 4.155(5): "$15, except that the maximum fee for simultaneous filings by a
registered agent for more than one limited partnership may not exceed $750" -/
def s155_5 (n : Nat) : Cents := if 1 < n then min (15_00 * n) 750_00 else 15_00 * n
/-- § 4.155(6): "certificate of termination, $40" -/
def s155_6 : Cents := 40_00
/-- § 4.155(7): "certificate of withdrawal of a foreign limited partnership, $15" -/
def s155_7 : Cents := 15_00
/-- § 4.155(8): reinstatement "after involuntary termination or revocation", "$75" -/
def s155_8 : Cents := 75_00
/-- § 4.155(9): "periodic report required under Chapter 153, $50" -/
def s155_9 : Cents := 50_00
/-- § 4.155(10)(A): "$25 for each month or part of a month that elapses after
the date of the notice of forfeiture" -/
def s155_10A (m : Nat) : Cents := 25_00 * m
/-- § 4.155(10)(B): "$100" -/
def s155_10B : Cents := 100_00
/-- § 4.155(10): revival, "$50 plus a late fee in an amount equal to the lesser of" (A) or (B) -/
def s155_10 (m : Nat) : Cents := 50_00 + min (s155_10A m) s155_10B
/-- § 4.155(11): reinstatement under Chapter 153, "$50 plus a late fee of $100
and a reinstatement fee of $75" -/
def s155_11 : Cents := 50_00 + 100_00 + 75_00
/-- § 4.155(12): an LLP document pays "the same fee as the filing fee for a
general partnership under Section 4.158", counting general partners only.
Documents outside § 4.158(1)–(6) fall to § 4.158(7), "the filing fee imposed for
a similar instrument under Section 4.155". Item (12) prices no kind of instrument
of its own (it only routes LLP documents to § 4.158), so on its words (7) points
to the § 4.155 item for the same kind of instrument, e.g. (6) for a certificate
of termination. Such documents are entered as that § 4.155 item, so only
§ 4.158(1)–(6) appear here.

**A choice:** an LP that is also an LLP and files a certificate amending its
certificate of formation pays § 4.155(2), $150 (`LPFiling.amendment`); an
amendment to its LLP registration is a different instrument and is (12) through
§ 4.158(5) (`.llpDocument (.domesticAmendment _)`). Both are "for" the same
partnership; the file separates them by the instrument amended. -/
def s155_12 : LLPFiling → Cents
  | .application p => s158_1 p
  | .annualReport p => s158_2 p
  | .foreignRegistration p => s158_3 p
  | .foreignRenewal p => s158_4 p
  | .domesticAmendment a => s158_5 a
  | .foreignAmendment a => s158_6 a
/-- § 4.155(13): "any instrument ... for which this section does not expressly
provide a fee, $15" -/
def s155_13 : Cents := 15_00

/-- The § 4.155 table. -/
def lpFee : LPFiling → Cents
  | .formationOrForeignRegistration => s155_1 | .amendment => s155_2 | .restated => s155_3
  | .changeOfficeOrAgent => s155_4 | .agentNameOrAddress n => s155_5 n
  | .termination => s155_6 | .foreignWithdrawal => s155_7
  | .reinstatementAfterInvoluntary => s155_8 | .periodicReport => s155_9
  | .revival m => s155_10 m | .reinstatementCh153 => s155_11
  | .llpDocument f => s155_12 f | .other => s155_13

/-! ### § 4.151(5), which needs the formation fees above -/

/-- The certificate-of-formation fee for a filing entity of each kind. -/
def formationFee : EntityKind → Cents
  | .forProfitCorp => s152_1
  | .nonprofitCorp => s153_1
  | .llc => s154 .formation
  | .lp => s155_1

/-- § 4.151(5), merger: "$300 plus ... any fee imposed for filing a certificate
of formation for each newly created filing entity". -/
def s151_5Merger (newEntities : List EntityKind) : Cents :=
  300_00 + (newEntities.map formationFee).sum

/-- § 4.151(5), conversion: "$300 plus ... the fee imposed for filing a
certificate of formation for the converted entity". -/
def s151_5Conversion (convertedTo : EntityKind) : Cents :=
  300_00 + formationFee convertedTo

/-- § 4.151 as a table. Whether a filing is on behalf of a nonprofit is an
input, not decided here.

**A choice:** (5) applies "other than a filing on behalf of a nonprofit
corporation"; such a filing is priced by § 4.153(3), $50, reading "on behalf of"
as the same thing as § 4.153's "by or for", since § 4.153(3) is the item that
names nonprofit mergers and conversions.

**A choice:** § 4.152(16) and § 4.155(13) price "filing any instrument ... for
which this section does not expressly provide a fee", and §§ 4.152 and 4.155 set
no fee for, say, a certificate of correction or exchange. Read alone, those words
would add $15 to such a filing by a corporation or LP. The rule that the specific
provision controls the general settles this for § 4.151 alone, which is what this
table charges. (Preclearance, (7), is not "filing" an instrument at all, so the
residual items do not reach it on their words.) -/
def s151 (onBehalfOfNonprofit : Bool) : AllEntityFiling → Cents
  | .correction => s151_1
  | .nameReservationOrRegistration => s151_2
  | .nameTransfer => s151_3
  | .nameRenewal => s151_4
  | .merger l => if onBehalfOfNonprofit then s153_3 else s151_5Merger l
  | .conversion k => if onBehalfOfNonprofit then s153_3 else s151_5Conversion k
  | .exchange => s151_6
  | .preclearance => s151_7

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.BO, "4.151"), (.BO, "4.152"), (.BO, "4.153"), (.BO, "4.154"), (.BO, "4.155"),
   (.BO, "4.158"), (.BO, "21.908"), (.BO, "153.310"), (.BO, "153.311"), (.BO, "153.312"),
   (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The registered-agent cap, §§ 4.152(7) and 4.155(5) -/

/-- Up to 50 corporations, the agent pays $15 for each: the cap does not bind. -/
theorem s152_7_flat_through_50 (n : Nat) (h : n ≤ 50) : s152_7 n = 15_00 * n := by
  simp only [s152_7, Cents]; split <;> omega

/-- **The cap binds at 51 filings:** 51 corporations would be $765 at $15 each,
and the agent pays $750. -/
theorem s152_7_binds_at_51 : 15_00 * 51 = 765_00 ∧ s152_7 51 = 750_00 := by
  simp [s152_7]

/-- The fee never exceeds $750, whatever the number of corporations. -/
theorem s152_7_at_most_750 (n : Nat) : s152_7 n ≤ 750_00 := by
  simp only [s152_7, Cents]; split <;> omega

/-- With one statement per corporation, as modelled, the qualifier "for more
than one corporation" never changes the amount: a single filing is $15, already
under the cap, so the `if` in `s152_7` is redundant. (On the text the qualifier
also keeps the cap from several statements for one corporation, which `n` does
not represent.) -/
theorem s152_7_more_than_one_is_idle (n : Nat) : s152_7 n = min (15_00 * n) 750_00 := by
  simp only [s152_7, Cents]; split <;> omega

/-- More corporations never cost less. -/
theorem s152_7_monotone (n k : Nat) (h : n ≤ k) : s152_7 n ≤ s152_7 k := by
  simp only [s152_7, Cents]; split <;> split <;> omega

-- Check, not a finding: §§ 4.152(7) and 4.155(5), written out separately above,
-- give the same schedule.
example (n : Nat) : s152_7 n = s155_5 n := rfl

/-! § 4.154 gives LLCs "the same fee as ... a similar instrument under Section
4.152", and the § 4.152(7) fee carries a cap for "more than one corporation".
Three readings of one agent's simultaneous statements for `c` corporations and
`l` LLCs: -/

/-- Reading 1: LLCs count as corporations for the cap, and both share one $750 cap. -/
def llcAgentShared (c l : Nat) : Cents := s152_7 (c + l)
/-- Reading 2 (`s154`'s choice, matching § 4.155(5)'s own cap for LPs): LLCs get
a $750 cap of their own. -/
def llcAgentSeparate (c l : Nat) : Cents := s152_7 c + s152_7 l
/-- Reading 3: the cap is for "more than one corporation", and LLCs are not
corporations, so each LLC statement is $15 with no cap. -/
def llcAgentUncapped (c l : Nat) : Cents := s152_7 c + 15_00 * l

-- Check, not a finding: reading 2 is what `s154` computes.
example (c l : Nat) : llcAgentSeparate c l = s152_7 c + s154 (.agentNameOrAddress l) := rfl

/-- **The text does not say how the cap reaches LLCs.** One agent files name or
address changes for 60 corporations and 60 LLCs at once: $750, $1,500 or $1,650,
by reading. -/
theorem llc_agent_batch_three_readings :
    llcAgentShared 60 60 = 750_00 ∧ llcAgentSeparate 60 60 = 1_500_00 ∧
    llcAgentUncapped 60 60 = 1_650_00 := by
  simp [llcAgentShared, llcAgentSeparate, llcAgentUncapped, s152_7]

/-- Even with no corporations in the batch: an agent's statements for 60 LLCs
alone cost $750 if the cap carries to LLCs (readings 1 and 2), $900 if it does
not (reading 3). -/
theorem llc_agent_batch_llcs_only :
    llcAgentShared 0 60 = 750_00 ∧ llcAgentSeparate 0 60 = 750_00 ∧
    llcAgentUncapped 0 60 = 900_00 := by
  simp [llcAgentShared, llcAgentSeparate, llcAgentUncapped, s152_7]

/-! ### The LP revival late fee, § 4.155(10) -/

/-- Through the fourth month the late fee is $25 a month or part of a month. -/
theorem s155_10_linear_through_4 (m : Nat) (h : m ≤ 4) : s155_10 m = 50_00 + 25_00 * m := by
  simp only [s155_10, s155_10A, s155_10B, Cents]; omega

/-- **From the fourth month or part of a month the late fee is capped:** a revival
filing then costs $150 for any larger count. This is arithmetic about the price,
not a right to revive however long the forfeiture has run: see `s310a`. -/
theorem s155_10_capped_from_4 (m : Nat) (h : 4 ≤ m) : s155_10 m = 150_00 := by
  simp only [s155_10, s155_10A, s155_10B, Cents]; omega

/-- The late fee is nothing exactly when no month or part of a month has elapsed
after the date of the notice: (10)(A) has no minimum. -/
theorem s155_10_no_late_fee_iff (m : Nat) : s155_10 m = 50_00 ↔ m = 0 := by
  simp only [s155_10, s155_10A, s155_10B, Cents]; omega

/-- Revival under (10) always costs less than reinstatement under (11), whose
$225 is fixed. -/
theorem revival_below_reinstatement (m : Nat) : s155_10 m < s155_11 := by
  simp only [s155_10, s155_10A, s155_10B, s155_11, Cents]; omega

/-- A longer forfeiture never makes revival cheaper. -/
theorem s155_10_monotone (m k : Nat) (h : m ≤ k) : s155_10 m ≤ s155_10 k := by
  simp only [s155_10, s155_10A, s155_10B, Cents]; omega

/-! ### How long revival stays open, § 153.310(a) -/

/-- § 153.310(a): relieved from the forfeiture "by filing the required report not
later than the 120th day after the date of mailing of the notice of forfeiture".
The last day is carried past a weekend or holiday (Gov't Code § 311.014(b)).
After it there is no revival to price under § 4.155(10); once the certificate or
registration is terminated or revoked (§ 153.311), the way back is reinstatement
(§ 153.312), § 4.155(11), `s155_11`. -/
def s310a (holiday : Holidays) (mailed filed : Day) : Bool :=
  filed ≤ (mailed.plus 120).rollPast fun d => isWeekend d || holiday d

-- Notice mailed Monday 5 January 2026: day 120 is Tuesday 5 May.
#guard s310a noHolidays (date 2026 1 5) (date 2026 5 5)
#guard !s310a noHolidays (date 2026 1 5) (date 2026 5 6)
-- Mailed Friday 2 January 2026: day 120 is a Saturday, so Monday 4 May is in time.
#guard s310a noHolidays (date 2026 1 2) (date 2026 5 4)
-- Mailed 24 months ago: revival is closed, though `lpFee (.revival 24)` is $150.
#guard !s310a noHolidays (date 2024 12 23) (date 2026 12 23) && lpFee (.revival 24) == 150_00

/-! ### Merger and conversion, § 4.151(5) -/

/-- A conversion is priced as a merger creating exactly the converted entity:
the two halves of (5) agree. -/
theorem conversion_is_merger_of_one (k : EntityKind) :
    s151_5Conversion k = s151_5Merger [k] := by
  simp [s151_5Conversion, s151_5Merger]

/-- Each newly created entity adds its formation fee; none lowers the total. -/
theorem merger_adds_formation_fee (k : EntityKind) (l : List EntityKind) :
    s151_5Merger (k :: l) = s151_5Merger l + formationFee k := by
  simp only [s151_5Merger, List.map_cons, List.sum_cons, Cents]; omega

/-- The entity's kind matters through the formation fee: converting into an LP
costs $1,050, into an LLC or a for-profit corporation $600. -/
theorem conversion_by_kind :
    s151_5Conversion .lp = 1_050_00 ∧ s151_5Conversion .llc = 600_00 ∧
    s151_5Conversion .forProfitCorp = 600_00 := by
  simp [s151_5Conversion, formationFee, s154, corpFee, s152_1, s155_1]

/-! ### Limited liability partnerships, § 4.155(12) through § 4.158 -/

/-- **§ 4.158(6) can be read two ways.** A foreign LLP adding 4 partners in this
state: the ceiling on the $200-per-partner part gives $760; the ceiling on the
whole fee gives $750. -/
theorem s158_6_two_readings : s158_6 4 = 760_00 ∧ s158_6WholeCapped 4 = 750_00 := by
  simp [s158_6, s158_6WholeCapped]

/-- Through § 4.155(12), a domestic LLP application has no ceiling, while a
foreign LLP's registration never exceeds $750. -/
theorem domestic_llp_uncapped_foreign_capped (b p : Nat) :
    (∃ q, b < s155_12 (.application q)) ∧ s155_12 (.foreignRegistration p) ≤ 750_00 := by
  refine ⟨⟨b + 1, ?_⟩, ?_⟩ <;> simp only [s155_12, s158_1, s158_3, Cents] <;> omega

/-! ### Worked cases -/

-- Forming a corporation or an LLC: $300; an LP: $750.
example : corpFee .formation = 300_00 := rfl
example : s154 .formation = 300_00 := rfl
example : lpFee .formationOrForeignRegistration = 750_00 := rfl
-- A foreign corporation registers for $750, the same as a domestic LP forms.
example : corpFee .foreignRegistration = lpFee .formationOrForeignRegistration := rfl
-- Merger of two corporations into a new corporation and a new LP: $300 + $300 + $750.
example : s151 false (.merger [.forProfitCorp, .lp]) = 1_350_00 := by
  simp [s151, s151_5Merger, formationFee, s152_1, s155_1]
-- A nonprofit's merger filing is outside § 4.151(5): $50 under § 4.153(3).
example : s151 true (.merger [.nonprofitCorp]) = 50_00 := rfl
-- Revival 3 months and 10 days after the notice of forfeiture: 4 months or part, $150.
example : lpFee (.revival (monthsOrPart 3 true)) = 150_00 := by
  simp [lpFee, monthsOrPart, s155_10, s155_10A, s155_10B]
-- Revival 2 months to the day after the notice: $100.
example : lpFee (.revival (monthsOrPart 2 false)) = 100_00 := by
  simp [lpFee, monthsOrPart, s155_10, s155_10A, s155_10B]
-- An LP with 2 general partners (and any number of limited partners) applies
-- as an LLP: $400.
example : lpFee (.llpDocument (.application 2)) = 400_00 := by
  simp [lpFee, s155_12, s158_1]
-- Validation with one new certificate of amendment attached: $15 + $150.
example : corpFee (.validation [s152_2]) = 165_00 := by
  simp [corpFee, s152_15, s152_2]
-- An agent's statements for 80 corporations at once: capped at $750.
example : corpFee (.agentNameOrAddress 80) = 750_00 := by
  simp [corpFee, s152_7]

namespace CaseLaw

/-- `s154`, `llc_agent_batch_three_readings`, `llc_agent_batch_llcs_only`. -/
def llcAgentBatchCap : OpenQuestion where
  sections := [(.BO, "4.154"), (.BO, "4.152")]
  question := "Through § 4.154's \"similar instrument under Section 4.152\", does the $750 cap \
    of § 4.152(7) on simultaneous registered-agent filings apply to LLCs, and if so do LLCs \
    have a cap of their own or share one with corporations in a mixed batch?"
  assumed := "LLCs get their own $750 cap, counting LLCs only (`s154 (.agentNameOrAddress n)`), \
    matching § 4.155(5) for LPs; an LLC instrument with no § 4.152 counterpart is priced as \
    § 4.152(16), $15."

/-- `s151` on merger and conversion when `onBehalfOfNonprofit` is true. -/
def nonprofitMergerFee : OpenQuestion where
  sections := [(.BO, "4.151"), (.BO, "4.153")]
  question := "A merger or conversion filing \"on behalf of a nonprofit corporation\" is excluded \
    from § 4.151(5). Is it then priced under § 4.153(3) (\"by or for\" a nonprofit), and is \
    \"on behalf of\" the same test as § 4.153's \"by or for\"?"
  assumed := "Yes to both: such a filing costs $50 under § 4.153(3) (`s151 true`, `s153_3`)."

/-- `s151`: no extra residual fee on § 4.151 filings. -/
def residualItemsAndS151 : OpenQuestion where
  sections := [(.BO, "4.151"), (.BO, "4.152"), (.BO, "4.155")]
  question := "Do § 4.152(16) and § 4.155(13) (\"any instrument ... for which this section does \
    not expressly provide a fee, $15\") add $15 to a corporation's or LP's filing whose fee is \
    set only by § 4.151, such as a certificate of correction or exchange?"
  assumed := "No: § 4.151's specific fee controls and is the whole fee (`s151`); preclearance \
    under § 4.151(7) is not filing an instrument and is not reached at all."

/-- `monthsOrPart`, `s155_10A`, `s155_10`. -/
def revivalMonthCount : OpenQuestion where
  sections := [(.BO, "4.155")]
  question := "How is § 4.155(10)(A)'s \"each month or part of a month that elapses after the \
    date of the notice of forfeiture\" counted: calendar months from the notice date with any \
    remainder counted as one more, or some other measure (e.g. 30-day periods)?"
  assumed := "Whole calendar months elapsed plus one if a part month has elapsed \
    (`monthsOrPart`); calendar arithmetic is left to the caller."

/-- `s158_6`, `s158_6_two_readings`; `s155_12` for foreign LLP amendments. -/
def s158_6Ceiling : OpenQuestion where
  sections := [(.BO, "4.158"), (.BO, "4.155")]
  question := "In § 4.158(6), \"$10, plus $200 for each partner in this state added by amendment \
    not to exceed $750\": does the $750 ceiling cap only the per-partner part or the whole fee?"
  assumed := "Only the per-partner part, so the fee can reach $760 (`s158_6`), not \
    `s158_6WholeCapped`."

/-- `s155_12`, `lpFee` on `.amendment` versus `.llpDocument (.domesticAmendment _)`. -/
def lpThatIsLlpAmendment : OpenQuestion where
  sections := [(.BO, "4.155"), (.BO, "4.158")]
  question := "For a limited partnership that is also a limited liability partnership, is an \
    amendment priced under § 4.155(2) ($150) or under § 4.155(12) through § 4.158(5) \
    ($10 plus $200 per added partner)?"
  assumed := "By the instrument amended: an amendment of the certificate of formation is \
    § 4.155(2) (`LPFiling.amendment`); an amendment of the LLP registration is § 4.155(12) \
    (`.llpDocument (.domesticAmendment _)`)."

theorem llcAgentBatchCap_settled : Settled llcAgentBatchCap := sorry
theorem nonprofitMergerFee_settled : Settled nonprofitMergerFee := sorry
theorem residualItemsAndS151_settled : Settled residualItemsAndS151 := sorry

def revivalMonthCount_statute : StatuteAnswer revivalMonthCount where
  citation := "Tex. Gov't Code § 311.014(c); Tex. Bus. Orgs. Code § 4.155(10)(A)"
  code := .GV
  sect := "311.014"
  words := "If a number of months is to be computed by counting the months from a particular day, the \
    period ends on the same numerical day in the concluding month"
  holding := "Months are counted from the notice date to the same numerical day (or month end), and any \
    remainder is one more month. § 4.155(10)(A) counts months elapsing 'after the date of the \
    notice of forfeiture', which is counting from a particular day, so Gov't Code § \
    311.014(c), applied by Bus. Orgs. Code § 1.051, fixes where each month ends. Thirty-day \
    blocks are excluded, and the general 'calendar month' definition in § 312.011(7) does not \
    change that method of counting."
  changed := false

theorem s158_6Ceiling_settled : Settled s158_6Ceiling := sorry
theorem lpThatIsLlpAmendment_settled : Settled lpThatIsLlpAmendment := sorry

end CaseLaw

end TxLaw.Rules.BO.EntityFilingFees
