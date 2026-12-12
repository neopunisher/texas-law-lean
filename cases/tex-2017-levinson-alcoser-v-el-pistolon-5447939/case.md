# Levinson Alcoser Associates, L.P. v. El Pistolón II, Ltd.

- Court: Supreme Court of Texas
- Decided: 24 February 2017
- Docket / cite: 513 S.W.3d 487
- CourtListener cluster: 5447939

## Facts (from the opinion)

El Pistolón sued its architects and filed a certificate-of-merit affidavit. The
trial court denied the architects' motion to dismiss; they appealed under
§ 150.002(f) and the court of appeals affirmed on the negligence claim. The
architects argued a conflict with *Dunham Engineering v. Sherwin-Williams*.
(A later appeal between the same parties is a separate case.)

## What the court held

The statute allows the interlocutory appeal, but the Supreme Court's jurisdiction
does not ordinarily extend to such appeals (§ 22.225(b)(3)). The inconsistency
with *Dunham* sufficed under § 22.225(e). Reversed: the affidavit did not show
the affiant's knowledge.

> "This inconsistency is sufficient for our jurisdictional purposes."

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Order and filing days are stand-ins (the court of appeals decided in 2015); both are after 2003 and before September 2017.
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- `inconsistent := true`: the court applied § 22.225(e).
- The appeal is under § 150.002(f), not § 51.014(a), so `under51_014a` is empty.
- Not modelled: the certificate-of-merit requirements.

Not legal advice.
