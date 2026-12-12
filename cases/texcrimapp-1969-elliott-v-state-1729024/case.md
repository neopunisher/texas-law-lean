# Elliott v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 42043
- Decided: 21 May 1969 (444 S.W.2d 914); rehearing denied
- CourtListener cluster: 1729024
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (former art. 38.22, *Miranda*, voluntariness)

## Facts (from the opinion)

Appellant was held for an assault with intent to rape committed shortly after
midnight; the show-up and the statement were on 28 February 1967. A city judge
acting as magistrate told him of the accusation and of his rights to silence,
to retain a lawyer, to have one present in any interview, to an appointed one,
and to an examining trial, and that any statement may be used against him.
Sgt. Steele warned him that he need not make any statement, that it may be used
against him at trial, that he had a right to a lawyer before and during
questioning, a free one if he could not afford one, and to end the interview at
any time. At 4:05 a.m. appellant telephoned a lawyer, who came between 8 and 9,
talked with him and advised him not to make a statement. Appellant told Steele
he did not want counsel present, signed a sworn acknowledgment of both warnings
and a waiver, and made a written statement from 9:00 to 9:35 a.m.

## What the court held

The written confession was admissible under arts. 15.17 and 38.22 and
*Miranda*, although appellant had asked to call a lawyer. Judgment affirmed.

> "The contention that the confession was inadmissible for any of the reasons
> stated, or by reason of the remaining contention, that in considering the
> totality of the circumstances it was not voluntarily given, is overruled."

Results checked:

1. The warnings and signed statement satisfied former art. 38.22.
2. *Miranda* was satisfied.
3. The confession was admissible despite the earlier call to a lawyer.

## Formalization notes

- Governing date: 28 February 1967.
- `writing.showsWarnings` and `showsWaiver`: from the sworn acknowledgment
  executed with the statement.
- `invocation := .lawyerClear` and `questionedAfterInvocation := true`: he asked
  to telephone a lawyer, and afterwards Steele took his statement. The opinion
  does not say appellant reopened the subject, so `accusedReinitiated` is left
  false. This is the judgment claim 3 turns on.
- The voluntariness jury charge, the pistol search and the identification are
  not tested.

## Analysis of claim 3 (fails)

Claims 1 and 2 hold. Claim 3 fails: the block keeps the statement out as
`[.invocation]`. The court did not assume anything odd. The block's
`invocationViolated` is undated and states the rule of *Edwards v. Arizona*
(1981): after a request for counsel only the accused may reopen. In February
1967 the governing rule was *Miranda* itself (questioning stops until counsel is
had; a later knowing waiver was accepted), and *Edwards* does not reach a
conviction final before 1981. Appellant had spoken with his lawyer and then
waived counsel's presence. The likely fault is in the block: `invocationViolated`
should depend on the day (and on what the pre-1981 rule asked), as
`mirandaViolated` does. If instead the call to the lawyer was not a request for
counsel in *Miranda*'s sense (`invocation := .none`), the block agrees with the
court; the opinion does not decide that.

## Block change since the analysis above (December 2026)

Invocation is now dated. Before *Edwards* (18 May 1981) a later express, understanding
waiver after a request for counsel is accepted, so claim 3 holds.
