# In re State ex rel. Ogg

- Court: Court of Criminal Appeals of Texas
- Docket: WR-91,936-01
- Decided: 3 March 2021 (618 S.W.3d 361)
- CourtListener cluster: 4861774
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Straughan was charged with the misdemeanors of evading arrest and assault. He
asked for a bench trial. The State refused to consent to a jury waiver. The
trial court held that the Supreme Court's COVID-19 emergency order let it
suspend the consent requirement and set a bench trial; the court of appeals
denied the State mandamus.

## What the court decided

Mandamus conditionally granted: the emergency order did not give authority to
try the case without a jury over the State's refusal.

> "The judge simply does not have the authority to conduct a bench trial when the State has not consented."

## Formalization notes

- Governing date: the ruling ordering the bench trial, under the Seventeenth
  Emergency Order (issued 26 May 2020); 1 June 2020 stands in.
- `pleadingGuilty := false`: he sought a bench trial, so art. 1.13 (not art.
  27.14(a)) governs.
- `stateAgreed`, `stateSigned`, `stateFiledBeforePlea` are false: the State
  refused.
- The emergency order and Government Code § 22.0035 are not modelled; the claim
  shows what art. 1.13 gives if the order does not displace it, which is the
  question the court decided. So the test covers the art. 1.13 step only.
- The block's `mayTryWithoutJury` docstring cites this case.
