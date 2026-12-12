# University of Texas at Arlington v. Williams

- Court: Supreme Court of Texas
- Decided: 20 March 2015
- Docket / cite: 459 S.W.3d 48; No. 13-0338
- CourtListener cluster: 2831470

## Facts (from the opinion)

Williams fell while watching a soccer game at a UTA stadium and sued. UTA filed a
plea to the jurisdiction relying on the recreational use statute; the trial court
denied it and the court of appeals affirmed. UTA argued the Supreme Court had
jurisdiction under § 51.014(a)(8), and because the decision conflicted with *City
of Bellmead v. Torres* and *Sam Houston State v. Anderson*.

## What the court held

Interlocutory appeals are generally final in the court of appeals unless there is
a dissent or a conflict; § 51.014(a)(8) by itself does not reach the Supreme
Court. The conflict met § 22.225(e). The judgment was affirmed.

> "The conflict here satisfies that definition and thus supports our jurisdiction."

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Order and filing days are stand-ins (the court of appeals decided in 2013).
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- `inconsistent := true`: the court applied § 22.225(e).
- Not modelled: whether watching a game is "recreation" under chapter 75.

Not legal advice.
