import TxLaw.Authority

/-!
# Delaware: excusing the demand before a derivative suit for a limited partnership

Del. Code tit. 6, §§ 17-1001, 17-1003 and 17-403(c), and two Court of Chancery
decisions. None of these texts is in this project: every node's `words` are
what the Supreme Court of Texas quoted in *In re MorningStar Oil & Gas, LLC*,
No. 25-0557 (Tex. Dec. 4, 2026), and the model goes no further than that
opinion's account.

The point the model leaves open is the one certified: whether, when an entity
general partner has delegated its powers to a board, futility is pleaded as to
the entity (`Test.entity`) or director by director (`Test.directorByDirector`).
`excused` takes the test as an argument. A reading aid, not legal advice.
-/

namespace TxLaw.Precedent.DelawareDemandFutility

open TxLaw.Authority

def s17_1001 : Node :=
  { key := "DEL-6-17-1001", kind := .statute
    cite := "Del. Code Ann. tit. 6, § 17-1001"
    supplies := "A limited partner may sue derivatively without demand if an effort to cause the general partners with authority to sue is not likely to succeed."
    source := "data/raw/scotx/2026-12-04/txt/250557.txt"
    words := "general partners with authority to do so . . . bring the action” if “an effort to cause those general partners to bring the action is not likely to succeed" }

def s17_1003 : Node :=
  { key := "DEL-6-17-1003", kind := .statute
    cite := "Del. Code Ann. tit. 6, § 17-1003"
    supplies := "The complaint pleads with particularity the effort to secure action by a general partner, or the reasons for not making it."
    source := "data/raw/scotx/2026-12-04/txt/250557.txt"
    words := "set forth with particularity . . . the reasons for not making the effort” to “secure initiation of the action by a general partner"
    restsOn := ["DEL-6-17-1001"] }

def s17_403c : Node :=
  { key := "DEL-6-17-403c", kind := .statute
    cite := "Del. Code Ann. tit. 6, § 17-403(c)"
    supplies := "A general partner may delegate its powers, and delegates are not conflicted solely because the general partner is."
    source := "data/raw/scotx/2026-12-04/txt/250557.txt"
    words := "shall not be deemed conflicted solely by reason of the conflict of interest of the general partner" }

def interMarketing : Node :=
  { key := "2020_WL_756965", kind := .precedent
    cite := "Inter-Mktg. Grp. USA, Inc. v. Armstrong, No. 2017-0030-TMR, 2020 WL 756965, at *9 (Del. Ch. Jan. 31, 2020)"
    supplies := "The demand-futility inquiry generally focuses on the general partner as an entity, not its board."
    source := "data/raw/scotx/2026-12-04/txt/250557.txt"
    words := "the demand-futility inquiry generally focuses on “the general partner itself (as an entity), rather than on its board of directors.”"
    restsOn := ["DEL-6-17-1001", "DEL-6-17-1003"] }

def ywca : Node :=
  { key := "2026_WL_874818", kind := .precedent
    cite := "Young Women's Christian Ass'n of Rochester & Monroe Cnty. v. Hatteras Funds, LP, No. 2024-1264-JTL, 2026 WL 874818, at *18-19 (Del. Ch. Mar. 31, 2026)"
    supplies := "The analysis can shift to individual decision-makers where the partnership agreed to corporation-like governance that calls for it."
    source := "data/raw/scotx/2026-12-04/txt/250557.txt"
    words := "the analysis can shift to individual decision-makers if the limited partnership has agreed to include features of a corporation’s governance structure"
    restsOn := ["DEL-6-17-1001", "DEL-6-17-1003"] }

inductive Test where
  | entity | directorByDirector
  deriving DecidableEq, Repr

/-- What a derivative complaint pleads. -/
structure Pleading where
  /-- The general partners refused to bring the action. -/
  refused : Bool := false
  /-- Futility pleaded with particularity as to the general partner entity. -/
  entityFutility : Bool
  /-- Futility pleaded with particularity as to a majority of its board; `none`
  while no court has measured the pleading that way. -/
  boardMajorityFutility : Option Bool := none
  deriving DecidableEq, Repr

/-- Whether the plaintiff may proceed without demand under the test; `none` when
the test cannot yet be applied. -/
def excused (t : Test) (p : Pleading) : Option Bool :=
  if p.refused then some true
  else match t with
    | .entity => some p.entityFutility
    | .directorByDirector => p.boardMajorityFutility

theorem refusal_under_either_test (t : Test) (e : Bool) (b : Option Bool) :
    excused t ⟨true, e, b⟩ = some true := rfl

end TxLaw.Precedent.DelawareDemandFutility
