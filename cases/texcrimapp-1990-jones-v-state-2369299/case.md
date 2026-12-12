# Jones v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 2 May 1990 (opinion by White, J.)
- CourtListener cluster: 2369299
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

The appellant, arrested for DWI, was videotaped at the station. An officer read
her all the art. 38.22 warnings; she said she would like a lawyer. He then
explained and had her do sobriety tests, asking among other things whether she
knew what a field sobriety test was and whether she could read English, and told
her the lawyer did not have to be present for them. While doing the tests she
remarked, unasked, that had she wanted to do this she would have joined the
Marine Corps, that they were going to get her, and "Lock me up." An earlier
decision had held her request a clear invocation of the right to counsel that
she did not waive.

## What the court decided

Reversed the court of appeals and affirmed the conviction: the audio was
admissible. Requests to perform sobriety tests, directions, and queries about
the suspect's understanding are not interrogation, being normally attendant to
arrest and custody, and volunteered statements are never barred.

> "we hold that his conduct was not interrogation"

## Formalization notes

- Date: the opinion does not give the day of the arrest. The first court of
  appeals decision is from 1986; any day from 1 September 1981 gives the same
  results.
- `recording := some {}`: the videotape, with the warnings on it. No waiver.
- `remark` is `volunteered`: no question was pending; she was being given a
  direction. `answer` is `expressQuestion`: the officer asked a question and she
  answered it.
- `questionedAfterInvocation := true`: the officer did go on to put questions.
  The court's holding that they were not interrogation is not built into the
  facts.

## Analysis

**Two claims fail: suspected block errors, both in the *Miranda*/*Edwards*
layer.** Art. 38.22 itself (first claim) comes out as the court says.

1. `invocationViolated` does not look at the statement's own prompt. It bars
   `remark`, which was volunteered, because questioning went on after the
   request for counsel. *Edwards v. Arizona* protects against further
   *interrogation*; volunteered statements are not barred (*Miranda*, 384 U.S.
   at 478, quoted by the court here). The rule should require
   `interrogated x`, as `mirandaViolated` does.
2. `interrogated` counts every `expressQuestion` by an officer. *Rhode Island v.
   Innis* and this case except words "normally attendant to arrest and custody".
   The block has that exception only for `bookingQuestion` (name, address and
   the like), so a query whether the suspect understands a test or her rights
   counts as interrogation, and `answer` is barred three times over (*Miranda*,
   invocation, and § 3(a) for want of a waiver).

A caveat on the second: a formalizer could call such a query a
`bookingQuestion`, which the enum's docstring ("and the like asked to book him")
does not clearly reach. Switching `answer` to that would pass.

Art. 38.22 states neither rule in words the block can follow beyond "as a result
of custodial interrogation" (§ 3(a)) and "does not stem from custodial
interrogation" (§ 5). Not legal advice.

## Block change since the analysis above (December 2026)

An invocation now bars only what interrogation drew out, and `Prompt` has
`attendantToArrest`, which `answer` uses: the question was whether she knew what
a field sobriety test is. All claims hold.
