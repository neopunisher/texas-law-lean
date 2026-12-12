# Montoya v. State

- Court: Court of Criminal Appeals of Texas, en banc (White, J.; rehearing opinion by Duncan, J.)
- Decided: 18 February 1987; on rehearing 28 October 1987 (744 S.W.2d 15)
- CourtListener cluster: 1529929
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09)

## Facts (from the opinion)

On 16 January 1983 Officer John Pasco chased appellant, who had a pistol, and
was shot in the head and died. Appellant's written statement said he pointed the
pistol and fired; at trial he said it discharged as he tried to throw it away.
Convicted of capital murder of a peace officer (§ 19.03(a)(1)). The court
charged criminally negligent homicide but refused involuntary manslaughter and
murder.

## What the court decided

Affirmed. On point eleven, involuntary manslaughter is a lesser included offense
of capital murder (first step met), but nothing showed recklessness, only
criminal negligence (second step not met). On point twelve, an unlawful arrest
would not take the officer out of the lawful discharge of his duty.

> "Involuntary manslaughter is a lesser included offense of murder"

Results checked:

1. Involuntary manslaughter is a lesser included offense of capital murder.
2. It is a lesser included offense of murder.

## Formalization notes

- Governing date: the offense, 16 January 1983.
- Capital murder: knowing or intentional killing of a peace officer on duty,
  known to be one. Involuntary manslaughter: reckless killing.
- The second step is not checked: whether the testimony showed recklessness or
  only criminal negligence is what `Account.mentalShown` asks, so a claim would
  repeat the court. Likewise point twelve (lawful discharge is an input).
- The many other points (jury selection, search, statement, argument) are not
  modelled.
