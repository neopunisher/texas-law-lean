# State v. West

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0236-20
- Decided: 27 October 2021 (majority, cluster 5293761; Yeary, J., dissenting, cluster 5293762)
- CourtListener cluster: 5293761
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

On 13 September 2016 West was indicted on three counts of obtaining or
attempting to possess Tramadol by fraud (H&S Code § 481.129(a)(5)(A)),
committed on or about 21 January, 2 April and 5 June 2015. On 5 June 2018,
"three years to the day after the last alleged offense", the State re-indicted
word for word but with Oxycodone in place of Tramadol, and the Tramadol
indictment was dismissed 13 June. The second indictment was quashed on
21 June (no tolling paragraphs); a third, with tolling paragraphs, was filed
26 June 2018 and also quashed. The El Paso court of appeals reversed, holding
limitations tolled by the Tramadol indictment.

## What the court decided

Reversed; the trial court's quashal affirmed. Under *Hernandez*, a prior
indictment tolls only if it alleges the same conduct, act or transaction, and
the Tramadol indictment did not give notice of the Oxycodone charge:

> "The statute of limitations was not tolled, and the trial court did not err
> when it granted Appellee's motion to quash."

Judge Yeary, dissenting, would apply art. 12.05(b) as written: any pending
"indictment, information, or complaint" tolls.

Results checked:

1. Residual three-year felony period.
2. Barred (the court), with pendency entered as art. 12.05(b) reads.
3. Barred, with only the pendency the court's test allows.
4. Timely (court of appeals, reversed): should fail.

## Formalization notes

- Governing date: count 3, 5 June 2015 (counts 1 and 2 are earlier, so a
  fortiori). The opinion cites the three-year period as art. 12.01(8), the
  residual subdivision's number then; it is (11) now.
- `kind := .other`, `grade := .second` (Schedule II, § 481.129(d)(1)).
- `dates.pendingDays`: art. 12.05(b) excludes "the time during the pendency of
  an indictment"; the block's field is the days during "the pendency of an
  indictment, information or complaint" with no same-conduct condition. The
  Tramadol indictment (13 Sept. 2016 – 13 June 2018) and the first Oxycodone
  indictment (5–21 June 2018) overlap; the union is entered once.
- `datesCourt.pendingDays`: only the first Oxycodone indictment (the court did
  not decide whether it tolls; including it does not save the prosecution).

## Analysis

Claim 2 fails and claim 4 holds: this is a real disagreement between the
block's literal reading of art. 12.05(b) and the court's judge-made gloss.
The block's `Dates.pendingDays` docstring counts the pendency of any
"indictment, information or complaint" ("the sum of `t_c` over each one");
the court, following *Hernandez v. State*, 127 S.W.3d 768 (2004), and *Marks*
(2018), excludes an indictment that does not allege the same conduct. The
block, as written, sides with the dissent (Yeary, J.) and with the reversed
court of appeals. When the facts are entered under the court's test (claim 3),
the block agrees with the court. Not a staleness issue: art. 12.05(b) has not
changed in the relevant part.
