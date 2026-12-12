# Burns v. Burns Surveying, LLC

Supreme Court of Texas, No. 26-0493, per curiam, December 4, 2026.
Opinion: `data/raw/scotx/2026-12-04/txt/260493pc.txt`.

## Facts

Robert Burns and Jacob Pleasant sued several defendants, among them Burns
Surveying, LLC, a registered professional land surveyor, without a certificate
of merit. The trial court dismissed the claims against it without prejudice.
The plaintiffs amended to drop it, then three weeks later amended again to add
it back, with a certificate. The trial court denied a second motion to dismiss;
the court of appeals reversed on March 20, 2026.

## What was decided

As in *Studio E* (2026): with claims against other defendants still pending, the
plaintiffs needed no new suit; the amended petition with the certificate was
proper. Reversed and remanded.

## Formalization notes

* `Rules/CP/CertificateOfMerit` (§§ 150.001, 150.002) and
  `TxLaw/Precedent/CertificateOfMerit.lean` (*Studio E*, *Pedernal*).
* The holding turns on *Studio E*'s rule, which the module states as
  `meetsFilingRequirement`. Given a dismissal without prejudice, other
  defendants still in the suit and an amendment, its answer is whether the
  certificate is attached: the claim applies the holding and does not derive it.
  What the statute block computes is that a certificate was required and that
  the original petition, with none, had to be dismissed.
* The affiant's qualifications were not at issue and the opinion says nothing
  about them, so the second certificate is not tested against (a)(1)–(3).
* The day the suit was filed is not stated; a placeholder after September 1,
  2023 is used.
* The opinion states that the first dismissal was without prejudice and that
  claims against other defendants remained pending, and records no dispute about
  either.

## Doubts about the opinion

None found. It says "we reverse" and "remand ... to the trial court", which
matches.
