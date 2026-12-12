# In re Geomet Recycling LLC

- Court: Supreme Court of Texas, No. 18-0443 (578 S.W.3d 82)
- Decided: 14 June 2019
- CourtListener cluster: 4630007
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

In mid-2017 employees of EMR left to start Geomet; "a few months later" EMR
sued for trade-secret misappropriation and related claims. The trial court
denied Geomet's TCPA motion to dismiss and Geomet appealed under
§ 51.014(a)(12). The court of appeals, on EMR's motion, lifted the statutory
stay so the trial court could hear a temporary injunction and a contempt
motion.

## What the court held

Mandamus conditionally granted:

> "we conclude that the court of appeals’ order violates the statutory stay"

§ 51.014(b) stays "all other proceedings" and admits no exceptions.

## Formalization notes

- Governing date: the denial of the TCPA motion, date not stated (1 March 2018
  stands in). `actionFiled := date 2017 10 1` follows "mid-2017" plus "a few
  months"; `b_staysAll` needs only September 2003 or later.
- `b_appealsCourtMayLiftStay` is a constant `false` in the block, so the
  rejected statement restates the holding the block was written from; the
  claims on `denial` are what compute.
- Not modelled: the agreed order partly waiving the stay; Tex. R. App. P. 29.3
  temporary orders (which the Court left open to the court of appeals);
  mandamus.

Not legal advice.
