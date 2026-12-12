# Gunter v. State

- Court: Court of Criminal Appeals of Texas
- Date: 6 December 1967, 421 S.W.2d 657, No. 40809
- CourtListener cluster: 1526207

## Facts

Gunter was arrested on a warrant about 8:00 p.m. on 19 January 1967 in Amarillo
and jailed. About 9:00 a.m. on 20 January a justice of the peace told him the
accusation and affidavit, that he need not make any statement, that any statement
would be used against him, that he could retain a lawyer or have one appointed,
and that he could have an examining trial. He asked for counsel; Robert Carnahan
was appointed and came. On 24 January Gunter told the jailer he wanted to talk
with Deputy Jackson. Jackson warned him again. He disclosed facts, then gave a
written statement in the district attorney's office after warnings that included
the right to have his lawyer present and to stop the questioning, and an express
waiver. The trial court found the statement voluntary and that he was not denied
counsel.

## What the court held

"appellant was clearly informed of and effectively waived his right to have
counsel present at the time the confession was made." The *Miranda* rule was not
violated. Affirmed.

## Results checked

1. The confession was taken without violating *Miranda*.
2. The confession was admissible.
3. Police could talk with him and use the statement although he had asked the
   magistrate for a lawyer, because he began the conversation.

## Formalization notes

- `prompt := .expressQuestion`: the findings say he volunteered, but `.volunteered`
  would make *Miranda* inapplicable and leave the court's waiver holding untested.
- `invocation := .lawyerClear` with `questionedAfterInvocation` and
  `accusedReinitiated`: he asked for counsel and later himself asked for the
  deputy.
- `warnings` includes the right to counsel's presence and to stop, as recited in
  the signed statement.
- `policeMayApproach`: `suspectInitiated := true` from the finding that he told
  the jailer he wanted to talk. The court did not reason from who began the
  conversation; it relied on the waiver. *Michigan v. Jackson*, which the block
  applies before 2009, did not yet exist in 1967; it does not bite here because he
  initiated.
- Not claimed: art. 15.17. Only the concurrence said he got the warnings "in effect
  at the time". `#rules` on the magistration shows `breached = true`, with
  `counselAtInterview` and `terminateInterview` missing: the block applies the
  warning list of the text after 28 August 1967 to this January 1967 arrest. The
  1965 text quoted in *Charles v. State*, 424 S.W.2d 909, has neither warning. That
  is a suspected block error for earlier arrests.

Not legal advice.
