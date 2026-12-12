# Vidaurri v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 151-99
- Decided: 20 June 2001 (49 S.W.3d 880)
- CourtListener cluster: 1463709
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 44.02, appeal after a bargain)

## Facts (from the opinion)

Vidaurri pleaded guilty to indecency with a child and, on a plea bargain, got
ten years deferred adjudication. Later he pleaded not true to violating its
conditions, was adjudicated and sentenced to twelve years. He filed a general
notice of appeal and complained that he was given no punishment hearing. The
court of appeals dismissed that complaint for want of jurisdiction under
Tex. R. App. P. 25.2(b)(3), the successor of the proviso in art. 44.02.

## What the court held

The limitation is triggered by the original plea, whatever he pleaded to the
alleged violations; but it does not reach a complaint unrelated to the
conviction, such as the lack of a punishment hearing.

> "Therefore, the Rule 25.2(b)(3) limitations do not apply to appellant’s claim and the Court of Appeals erred in finding that it lacked jurisdiction to consider appellant’s claim."

(The complaint was then held not preserved.)

Results checked:

1. He could bring the punishment-hearing complaint without permission.
2. Rejected: he could not (court of appeals).

## Formalization notes

- `withinRecommendation := true` follows *Watson v. State*, 924 S.W.2d 711, which
  this court reaffirms in part II: after a recommendation of deferred
  adjudication, a term within the statutory range does not exceed it. It is the
  input least favorable to the court's result on the punishment claim.
- The court's holding in part II (the initial plea triggers the limitation) is
  not claimed: it is the same as putting `pleaded := true` in.

## Analysis: claims 1 and 2 fail

`needsPermission` is true for this appeal, so `mayProsecuteAppeal` is false,
and the block sides with the court of appeals. Art. 44.02 as printed says that
a defendant who pleaded and got no more than the recommendation "may prosecute
his appeal, he must have permission of the trial court, except on those matters
which have been raised by written motion filed prior to trial". Those words
have no exception for complaints unrelated to the conviction. The court took
that limit from *Feagin v. State*, 967 S.W.2d 417, construing the rule that had
replaced the proviso. `BargainAppeal` has no field for what the appeal attacks,
so the block cannot state it.

The report marks both claims stale, only because art. 26.13 (a primary
section of the block) was amended after 1998 and `needsPermission` takes no
day. Art. 44.02 has not been amended since 1977, so the staleness is not the
cause of the failure.

A second point for the block's author: the source note to art. 44.02 on the
official page says the proviso "was repealed" by the Court of Criminal Appeals'
order adopting the Rules of Appellate Procedure, effective 1 September 1986
(`data/raw/html/CR/cr.44.htm`). The block reads it as current law for every
day. Its successors (Rule 40(b)(1), then 25.2(b)(3), then 25.2(a)(2)) are not
the same words. Not legal advice.

## Block review (later)

The analysis above describes the block before this review. The block now says the art. 44.02 proviso was repealed and reads Rule 25.2(a)(2)'s "ruled on" and statute-authorized limbs. The court's exception for a complaint unrelated to the conviction is in neither art. 26.13(a)(3) ("any matter in the case") nor the current rule ("may appeal only"), so the claim is now `#disputed`. The former `#rejected` (court of appeals) was removed: it is the block's own reading of the words. The court construed former Rule 25.2(b)(3), whose words were not checked beyond what the opinion says.
