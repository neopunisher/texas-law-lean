# State v. Roberts

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 11 December 1996 (940 S.W.2d 655)
- CourtListener cluster: 1781142
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01)

## Facts (from the opinion)

Roberts was charged with misapplication of fiduciary property (Penal Code
§ 32.45). Before trial she moved to exclude the complainant's videotaped
deposition from an earlier civil suit, as hearsay and as not complying with
Code of Criminal Procedure chapter 39. She did not contend it was illegally
obtained. The trial court granted the motion and the State appealed under
art. 44.01(a)(5). The court of appeals affirmed on the merits.

## What the court decided

No jurisdiction: "motion to suppress evidence" in (a)(5) reaches only motions
to suppress illegally obtained evidence.

> "Therefore, the motion was not a “motion to suppress evidence” as contemplated under art. 44.01(a)(5)."

Judgment of the court of appeals vacated, with instructions to dismiss.

*State v. Medrano*, 67 S.W.3d 892 (Tex. Crim. App. 2002), later held that
(a)(5) reaches a pretrial order suppressing evidence on any ground, and
overruled *Roberts* on this point (stated in other sampled opinions, clusters
2335519 and 4278327).

Result checked:

1. The order excluding the deposition is not one the State may appeal under
   (a)(5). Recorded as disputed.

## Formalization notes

- The day of the order is not given; 1 January 1995 stands in (after the 1993
  civil suit and before the 1996 decision).
- The order is `kind := .grantsSuppression`: a pretrial order granting a motion
  to keep evidence out, which is what the block's docstring of that constructor
  covers ("on any ground", following *Medrano*). The block has no field for the
  ground of the motion, so the disagreement is carried by that reading, not
  computed from the ground.
- Jeopardy had not attached (pretrial). Signature, certification and timeliness
  are not stated and were not in issue, so only `s4401a5` is tested.
- Why disputed and not a failure: the words of (a)(5), "grants a motion to
  suppress evidence, a confession, or an admission", state no limit to illegally
  obtained evidence; the block follows the later controlling case. The block
  has no dated reading for orders between 1996 and 2002, when *Roberts* was
  the law.
