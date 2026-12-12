import TxLaw.Authority
import TxLaw.Rules.BC.DtpaConsumerStatus

/-!
# DTPA claims against upstream manufacturers and suppliers

*Amstadt v. United States Brass Corp.*, 919 S.W.2d 644, 649-52 (Tex. 1996):
privity is not required, but the DTPA does not reach upstream manufacturers
whose misrepresentations never reached the consumer, and the defendant's
deceptive conduct must occur in connection with the consumer's transaction. A
manufacturer that controlled the design of the product, trained installers and
marketed it to builders was still outside it: it had no role in the sale to the
homeowners, its marketing was not incorporated into the marketing of the homes,
and its products were independently evaluated.
-/

namespace TxLaw.Precedent.UpstreamDtpa

open TxLaw.Authority

def amstadt : Node :=
  { key := "919_SW2d_644", kind := .precedent
    cite := "Amstadt v. U.S. Brass Corp., 919 S.W.2d 644, 649-52 (Tex. 1996)"
    supplies := "The DTPA does not reach upstream manufacturers and suppliers whose misrepresentations are not communicated to the consumer, and a defendant's deceptive conduct must occur in connection with a consumer transaction."
    source := "data/raw/scotx/precedents/919_SW2d_644.txt"
    words := "we are not persuaded that the Legislature intended the DTPA to reach upstream manufacturers and suppliers when their misrepresentations are not communicated to the consumer"
    restsOn := ["BC-17.45", "BC-17.50"]
    alsoRelies := ["Cameron v. Terrell & Garrett, Inc., 618 S.W.2d 535 (Tex. 1981)"] }

/-- A defendant's connection to the plaintiff's purchase. -/
structure Link where
  /-- The defendant did not sell or lease to the plaintiff: it stands upstream. -/
  upstream : Bool
  /-- Its representation reached the consumer, in time to bear on the transaction. -/
  reachedConsumer : Bool
  /-- Its conduct occurred in connection with the consumer's transaction: the
  court's judgment on the whole record. -/
  connectedToTransaction : Bool
  deriving DecidableEq, Repr

/-- Whether the DTPA reaches the defendant. -/
def reaches (l : Link) : Bool := !l.upstream || (l.reachedConsumer && l.connectedToTransaction)

/-- What never reached the consumer cannot make an upstream party liable. -/
theorem unheard_upstream_not_reached (l : Link) (hu : l.upstream = true)
    (h : l.reachedConsumer = false) : reaches l = false := by
  simp [reaches, hu, h]

/-- Reaching the consumer is not enough: advertising may be heard and still be
unconnected to the sale. -/
theorem heard_is_not_enough :
    reaches { upstream := true, reachedConsumer := true, connectedToTransaction := false }
      = false := by decide

end TxLaw.Precedent.UpstreamDtpa
