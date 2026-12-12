# Bass v. State

- Court: Court of Criminal Appeals of Texas (panel)
- Docket: 59622
- Decided: January 31, 1979 (576 S.W.2d 400)
- CourtListener cluster: 2363218
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Bass pleaded guilty to delivery of marihuana on an agreement that the
prosecutor would make no recommendation on punishment. No recommendation was
made at the plea hearing, but at sentencing, after defense counsel asked for
probation, the prosecutor urged the maximum. Bass got 10 years and a $5,000
fine. The trial court did not reject any agreed recommendation; it overruled a
motion for new trial.

## What the court held

Art. 26.13 (the right to withdraw a plea when the court rejects a bargain) did
not reach the case, but the State's breach of the bargain entitled Bass to
relief under Santobello v. New York. Reversed and remanded. Dally, J.,
dissented: the trial judge found the prosecutor had kept faith.

> "This is not an instance where a trial court refused to follow an agreed
> recommendation upon a plea bargain and, thus, does not come within the ambit
> of Article 26.13"

## Formalization notes

- Governing date: the plea. The opinion does not give its day; the court's
  reference to art. 26.13's plea-bargain provision implies it was after
  August 29, 1977, and September 1, 1977 stands in.
- `mayWithdrawPlea true false`: there was a bargain and the court rejected
  none. This claim is close to the definition itself.
- `unfulfillablePromise := true` records that an unkept promise induced the
  plea: the prosecutor agreed not to recommend punishment, Bass pleaded on that
  agreement, and the majority found the record showed the prosecutor broke it.
  The second claim is therefore a thin test: it checks that the block treats a
  broken inducing promise as a bar, which is the court's Santobello ground (a
  federal constitutional rule the block folds into art. 26.13(b)).
- The dissent's view (no breach) is a disagreement about the facts, so it is
  not recorded as a rejected rule.
- The remedy and the Santobello choice between withdrawal and specific
  performance are not modelled.
- Not legal advice.
