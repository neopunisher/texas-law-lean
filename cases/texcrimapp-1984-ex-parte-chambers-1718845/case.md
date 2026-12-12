# Ex parte Chambers

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 5 December 1984; rehearing denied 27 March 1985 (688 S.W.2d 483)
- CourtListener cluster: 1718845
- Blocks: `TxLaw.Rules.CR.HabeasCorpus`, `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Chambers was convicted of capital murder in 1976 and sentenced to death;
affirmed (568 S.W.2d 313). By art. 11.07 he contended that Dr. Grigson's
punishment-phase testimony came from an interview without any Fifth Amendment
warning, relying on Estelle v. Smith (1981), decided after the trial and
appeal. He had made no trial objection on the matter. A habeas hearing was held
to develop the facts.

## What the court held

The district court's findings of waiver by failure to object, and against
retroactivity, were rejected, following earlier post-Smith cases. The warning
had not been given. Relief granted.

> "This Court in other post-Smith cases involving trials occurring before the Smith decision has found the failure to object did not constitute a waiver"

(The quoted words are from the version of the opinion printed with a space,
"post- Smith".)

## Formalization notes

- `disposition := .death`.
- `couldHaveAppealed := false`, `newEvidence := true`: the facts needed a
  hearing outside the trial record.
- The missing objection is entered as `objectionToEvidence`.
- Filing day not stated (after Estelle v. Smith, May 1981); 1 January 1983
  stands in.
- Retroactivity and the Fifth Amendment merits are not computed by any block.

## Analysis

- `cognizable` agrees.
- **Vehicle (suspected block gap).** `screen1107` returns `wrongArticle` for any
  death judgment. The split into art. 11.071 dates from 1 September 1995 (Acts
  1995, 74th Leg., ch. 319); before that death cases went under art. 11.07.
  `vehicle` takes no day.
- **Waiver (the block lacks an exception).** `lostBySilence
  .objectionToEvidence` is `true` whatever the state of the law at trial. The
  court held that failure to object does not waive a right not recognized at
  the time of trial. The checker marks this claim stale (art. 1.14 amended
  since 1976), so it is not counted as a failure, but the missing exception has
  nothing to do with those amendments.

## Resolution (block review)

The vehicle gap is fixed: `screen1107` now follows the filing day (`vehicleOn`), so a 1983 death case is decided under art. 11.07.

## Block review (later)

The analysis above describes the block before this review. Waiver: `Right.objectionNotYetAvailable` was added (not forfeited by silence) and the case now uses it. The exception is case law, not words of art. 1.14(a); later treatment of it was not checked.
