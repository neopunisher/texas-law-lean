# Cook v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 7 April 1993
- CourtListener cluster: 1746084
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Anthony Quinn Cook was convicted of capital murder (murder in the course of
robbery) and sentenced to death. His co-defendant, Robert Brian Moore,
testified as an accomplice. Cook himself testified that he took part in the
kidnapping and robbery, holding the gun while the victim showed Moore the car
key and while Moore tied him up, at a roadside park where either Moore or Cook
then shot him. The victim's watch and wallet were recovered from Cook's person.

## What the court decided

Setting Moore's testimony aside, other evidence tended to connect Cook with the
offense, so art. 38.14 was satisfied (fifth point of error). His own testimony

> "established that he was, at a minimum, a party to capital murder."

and the victim's watch and wallet also tended to connect him. The other points
(jury selection, arrest, argument, punishment evidence) were overruled and the
judgment affirmed.

Results checked:

1. Moore was an accomplice whose testimony needed corroboration.
2. Cook's own testimony tends to connect him.
3. The watch and wallet found on him tend to connect him.
4. The conviction may rest on Moore's testimony so corroborated; appellant's
   complaint that it was uncorroborated is rejected.

## Formalization notes

- The opinion does not give the offense date; the decision date stands in.
  Art. 38.14 has not changed since 1965.
- Moore is treated as charged with the same offense: the opinion calls him the
  co-defendant and an accomplice witness.
- Cook's trial testimony is entered as `.ownAdmission`, the property as
  `.fruitsOrWeapon`, his being at the park with Moore as
  `.withAccompliceNearOffense`.
- Not formalized: party liability for capital murder (§ 7.02(b)). The court's
  remark would need findings it did not discuss (furtherance, anticipation).
- **A gap found, no claim made.** Point one upheld the State's challenge for
  cause to a venire member who would need guilt proved beyond "no shadow of a
  doubt" before imposing death, a stricter standard than the law's, under art.
  35.16(b)(3). `TxLaw.Rules.CR.AppealsArrestAndStrikes` has no `Stance` for a
  juror who would hold the State to more than proof beyond a reasonable doubt
  (`wouldNotRequireReasonableDoubt` is the opposite; `wantsMoreProofOfDangerousness`
  concerns future dangerousness and is not a ground), so the juror cannot be
  stated.
- The checker marks the claims *stale* for the 2001 amendment to art. 38.22,
  which none of them uses; art. 38.14 reads the same. All agree with the court.
