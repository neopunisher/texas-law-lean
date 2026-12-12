# Davis v. State (Irving Alvin Davis)

- Court: Court of Criminal Appeals of Texas, AP-74,393
- Decided: 13 June 2007
- CourtListener cluster: 2939027
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Early on 5 June 2001 detectives asked Davis to come to the police station about
Medina's death. He agreed, was read his Miranda rights before leaving and again
at the station, signed an acknowledgment and waived them. He was not
handcuffed. He said Medina had got into a gray car. He was taken outside to
smoke and left unattended, free to leave. When another detective asked about
scratches on his neck, he asked to go home for an hour, said he did not want to
end the interview, spoke with his mother by telephone and then confessed to
strangling Medina. A detective gave the Miranda warnings again and he gave a
written statement.

## What the court decided

The Court affirmed the conviction (and reversed on punishment). The confession
was admissible: Davis was not in custody when he made the statements, so the
police had no duty under Miranda to honor a request to end the questioning.

> "Although the present case also involved a crucial oral admission before the taking of a written statement (and after the defendant had voluntarily accompanied the police to the station), the similarity ends there."

Results checked:

1. Not in custody when he first spoke (before the admission).
2. Not in custody when he gave the written statement (after it).

## Formalization notes

- Governing date: the statements, 5 June 2001.
- `probableCauseManifested` is false for the first statement and true for the
  written one: he had by then admitted strangling her, which supplied probable
  cause (the field's docstring covers "he made an admission that supplied it").
- `toldFreeToLeave := false`: a detective testified he *was* free to leave at
  the second smoke break, before the admission, but nothing says he was told.
- The custody dispute raised by his uncle's testimony was resolved by the trial
  court; the facts above are those the Court accepted.
- Not claimed: the refused jury instruction on invocation (the block's § 7 rule
  reaches warnings, waiver and recording only), and the punishment reversal.

## Analysis

Claim 2 fails: `inCustody` answers true. This is a **block error**, not a
formalization error. The block's last branch,

    (c.probableCauseManifested && c.atPoliceStation && !c.toldFreeToLeave)

makes a station-house admission that supplies probable cause decide custody by
itself. *Dowthitt v. State*, which the block cites for the branch, says the
opposite (931 S.W.2d 244, as quoted in opinions held locally): "situation four
does not automatically establish custody; rather, custody is established if the
manifestation of probable cause, combined with other circumstances, would lead a
reasonable person to believe that he is under restraint to the degree
associated with an arrest." *Davis* applies that: the voluntary trip to the
station, the short questioning, the unattended smoke break and the call to his
mother showed no police control. Arts. 38.22 and 38.23 state no custody test;
the test is case law. A fix would require some further sign of restraint beside
the manifested probable cause.

The report marks both claims *stale* only because `inCustody` takes no date and
art. 38.22 was amended after 2001; no amendment changed the custody test, so
the failure of claim 2 is a real finding.

## Block change since the analysis above (December 2026)

Manifested probable cause is no longer custody without other circumstances
(`otherRestraintSigns`, false here). Claim 2 holds.
