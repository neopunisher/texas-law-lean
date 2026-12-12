# O'Quinn v. State Bar of Texas

- Court: Supreme Court of Texas
- Docket: C-6790
- Decided: 14 December 1988
- CourtListener cluster: 2461515
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

The State Bar filed a disciplinary action against O'Quinn in February 1987. He
asked the district court for a temporary and permanent injunction against the
prosecution, on the ground that the State Bar Act and certain disciplinary
rules were unconstitutional. The court denied the injunction and expressly
found the statute and rules constitutional. O'Quinn appealed directly. The
State Bar moved to dismiss: disciplinary rules are not statutes.

## What the court held

Direct appeal jurisdiction lies under Gov't Code § 22.001(c); the disciplinary
rules are treated like statutes. The order denying the injunction is affirmed.

> "Having concluded that jurisdiction lies under Tex. Gov't Code Ann. § 22.001 (c)"

## Formalization notes

- Governing date: the order denying the injunction (1988; the opinion gives no
  day).
- `onConstitutionalGround := true` is the trial court's express finding. The
  State Bar's point, that a disciplinary rule is not a "statute of this state",
  is not a fact the block takes: its docstring records the answer from this
  case. So the claim tests the two statutory elements only.
- The merits and Rule 140's bar on contested facts are not modelled.
- The report marks the claim *stale*: §§ 22.001 and 22.225 were amended in 2003
  and 2017, and `c_directAppeal` takes no `Day`, so the checker cannot see that
  the rule it computes is unaffected. It holds under today's text.

Not legal advice.
