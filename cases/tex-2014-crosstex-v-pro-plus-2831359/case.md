# Crosstex Energy Services, L.P. v. Pro Plus, Inc.

- Court: Supreme Court of Texas
- Docket: 12-0251
- Decided: 28 March 2014
- CourtListener cluster: 2831359
- Blocks: `TxLaw.Rules.CP.AppellateJurisdiction`, `TxLaw.Rules.CP.CertificateOfMerit`

## Facts (from the opinion)

A gas compression station exploded on 15 November 2008. Crosstex sued its
contractor Pro Plus, an engineering firm, on 14 April 2010 without a certificate
of merit (§ 150.002). Pro Plus moved to dismiss on 2 December 2010, after the
two-year limitations period on the negligence claims had run. The trial court
denied the motion and extended Crosstex's time to file the certificate to
8 April 2011 for good cause. The court of appeals reversed; a justice
dissented.

## What the court decided

The Supreme Court had jurisdiction over the interlocutory appeal because of the
dissent. The good-cause extension of § 150.002(c) is available only to a
plaintiff who files within ten days of the end of limitations and alleges that
this prevented preparing the affidavit. The certificate requirement is not
jurisdictional, so it can be waived, but Pro Plus did not waive it.

> "A plaintiff who files suit outside the ten-day window, as Crosstex did,
> cannot claim protection of the good cause exception."

> "We must conclude that the Legislature did not intend section 150.002(e) as a
> jurisdictional requirement."

Results checked:

1. The Supreme Court had jurisdiction (dissent below).
2. An affidavit filed within the extension the trial court gave is not timely.
3. The certificate requirement is not jurisdictional.

## Formalization notes

- The date of the trial court's order is not given; stand-in 15 January 2011
  (after the 2 December 2010 motion and within the extension).
- Limitations expiry taken as 15 November 2010, two years from the explosion.
- Claim 2 posits an affidavit filed on the last day of the extension; the
  opinion says Crosstex filed none. It tests the words of (c), which the block
  reads with `timely`. The block's `test` and `motion` answer `earlierText` for
  actions commenced before 10 June 2019 and are not used.
- The dissent is why § 22.225(b)(3) finality does not apply. `under51_014a` is
  empty: the appeal to the court of appeals was under § 150.002(f), which the
  block does not list.
- Claim 3: a suit against a private party, so § 311.034's last sentence does not
  reach it, and the statute does not speak of jurisdiction.
- Not modelled: the court of appeals' jurisdiction over the combined order
  (§ 150.002(f)), and waiver by conduct.
- Not legal advice.
