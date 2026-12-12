# In re Liberty County Mutual Insurance Co.

- Court: Supreme Court of Texas (original proceedings, mandamus); Justice
  Hawkins; Justice Busby dissented, joined by Justices Lehrmann and Devine
- Dockets: 25-0880, 25-0932
- Date: 4 December 2026
- Opinions: `data/raw/scotx/2026-12-04/txt/250880_250932.txt`,
  `250880_250932d.txt` (dissent)

## Facts

Holman and her minor child, hurt in a collision, were treated at Fairfield
Emergency Room. A "Consent for Treatment" form assigned insurance benefits to
Fairfield, authorized release of information to facilitate payment, said the
third party's auto insurer would be billed, and authorized direct payment. The
plaintiffs sued the other driver, insured by Liberty. In January 2023, before
suit, Liberty's claims administrator ClaimTECH negotiated a discount with
Fairfield and paid the balances. The plaintiffs then sued Liberty and ClaimTECH
on seven theories, keeping only tortious interference and invasion of privacy by
oral argument. Relators attached the form to their answers; the petition does
not mention it. The plaintiffs raised no authenticity objection. The trial court
denied the Rule 91a motions; the First Court of Appeals denied mandamus.

## What the Court held

> "[I]n considering a Rule 91a motion to dismiss, the trial court must consider
> and give effect to the legal import of any undisputed instrument presented by
> either party at the pleadings stage."

Mandamus conditionally granted: vacate and dismiss all claims. Interference
fails because Fairfield did what it had a right to do, and because Relators were
justified. Privacy fails under the medical-privacy statutes and the patient's
own release. The assignment argument is a merits argument, not standing.

Results checked: in `Case.lean`.

## Formalization notes

- Governing date: the payment, January 2023. No day is given; 1 January is a
  placeholder.
- The form is an exhibit that is a written instrument, part of a defense,
  attached and referred to by the movant, with no dispute about its text.
  Whether it is "unambiguous" and undisputed is the Court's finding, taken as
  given (the field defaults).
- The claim "may be considered" runs the majority's rule; the dissent's reading
  (`mayConsiderPetitionOnly`) is run beside it. The two `example`s show the
  interference claim survives on the dissent's reading and the privacy claim
  does not on the Court's statutory ground.
- Interference: both bars turn on one input, whether the form may be used. That
  the form gave Fairfield the right to bill the auto insurer is the Court's
  construction of it, not computed here.
- Privacy: whether the exchange was "highly offensive" left to itself is set to
  true, so that only the statute and consent can shield it. The statutory
  result is computed from § 181.154; the Court's step from "permitted by
  statute" to "not highly offensive absent something more" is its holding, built
  into `IntrusionPrivacy.shielded`.
- § 181.154 reaches only **electronic** disclosure. The opinion does not say
  whether the communications were electronic. They are taken to be, the only
  case where the section could require authorization. It also does not mention
  § 181.154(e), and § 602.002 (chapter 602 does not apply to a HIPAA-bound
  entity) plays no part in the result.
- Not modelled: the five abandoned theories (the Court says they fail "largely
  the same" way), Rule 194.2, and whether review now is worth its cost
  (`benefitsOutweigh` is the Court's judgment).

## Doubts about the opinion

- It says the plaintiffs "irrevocably" transferred "to Relators" the right to
  the benefits Liberty paid. The assignment quoted runs to Fairfield.
- It cites *Valenzuela* and *Billings*, with "id.", for the statement that an
  ordinary individual must feel "severely offended, humiliated, or outraged".
  The *Valenzuela* majority states only two elements and has no such language
  (outrage appears in its separate opinions). *Billings* is not on disk; the
  words the opinion quotes from it are "outrage or cause mental suffering, shame
  or humiliation".
- It relies on *Bethel* for looking at matter in an answer. *Bethel* also says
  that an affirmative defense not conclusively established by the facts in the
  petition is not a proper basis for a Rule 91a motion; the majority does not
  quote that.
- The dissent says no party invoked the release, and that the assignment and
  payment clauses reach the patient's own insurers, not liability insurers. The
  blocks do not decide either point.
- The form is called both "Consent for Treatment" and "Consent to Treatment",
  and the release is quoted as "facilitate" and "facilitate in" payment.

Not legal advice.
