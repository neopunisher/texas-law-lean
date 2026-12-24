# Tita v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1574-07
- Decided: 10 September 2008
- CourtListener cluster: 1793523
- Block: `TxLaw.Rules.CR.CriminalLimitations`
- Other records of the same opinion: clusters 2940091 and 2940090

## Facts (from the opinion)

Tita was tried for aggregated theft (Penal Code §§ 31.03(a), 31.09) of more
than $200,000 from one owner, on an indictment returned 3 July 2006 that
alleged a scheme from about 28 June 1999 through 31 October 2000. Four earlier
indictments, returned 14 March and 31 May 2005, had alleged the same owner over
overlapping periods; the trial indictment did not plead them, or any other
tolling fact. He moved before trial to dismiss it as barred by limitations. The
trial court denied the motion on the State's argument that the earlier
indictments had tolled the five-year period, and the Fourteenth Court of
Appeals affirmed.

## What the court decided

Reversed and remanded for a harm analysis. An indictment must show on its face
that the prosecution is not barred (art. 21.02(6)), so a State relying on art.
12.05(b) tolling must plead it. This one, on its face, was out of time:

> "it appeared from the face of the indictment that a prosecution thereunder was
> barred by the applicable five-year statute of limitations."

The court also held that the State did not have to prove at trial that the
prosecution was timely, because no jury instruction on limitations was asked.

Results checked:

1. Aggregated theft: five years from commission (art. 12.01(4)(A)).
2. Without tolling facts, an indictment of 3 July 2006 for a scheme ending
   31 October 2000 is untimely.
3. Rejected: the indictment as pleaded survives a motion to dismiss.

## Formalization notes

- Governing date: 31 October 2000, the end of the alleged scheme. The opinion
  (footnote 1, citing Graves v. State) runs limitations from the last theft;
  that rule is not in the block, which takes `committed` as a fact.
- `kind := .theft`: aggregation under § 31.09 does not change the offense for
  art. 12.01. `grade := .first` from "more than $200,000"; it does not change the
  period.
- `onItsFace` counts no tolled days because none were pleaded. That the earlier
  indictments would have tolled the period in substance was the State's case;
  the court did not decide it, and no claim says either way.
- The rejected result is the judgment below (motion to dismiss properly
  denied). The court of appeals got there by treating limitations as a defense
  an indictment need not negate (Penal Code § 2.03(b)), not by finding the
  face of the indictment timely. The pleading rule of art. 21.02(6) is not
  modelled, so the third statement is the same computation as the second.
- Not modelled: the second holding (limitations is forfeited as a trial issue
  without a requested instruction) and the harm analysis on remand.
- Not legal advice.

## Analysis

All three statements come out as the court decided, but the check marks them
stale: the block reads today's art. 12.01, which has been amended many times
since 2000, and has no dated version. The opinion (footnote 1) quotes the same
five-year period from the same place, art. 12.01(4)(A), that the block reads.

## Block change since the analysis above (December 2026)

The block now has dated texts of art. 12.01 (`periodOn`), but none for
31 October 2000: it answers `none` from 26 August 1985 until 1 September 2015.
The stale marks remain.
