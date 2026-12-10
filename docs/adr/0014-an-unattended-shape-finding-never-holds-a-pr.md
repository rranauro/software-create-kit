# An unattended shape finding never holds a PR

Superseded by [ADR 0023](0023-shape-takes-no-part-in-judging-a-pull-request.md):
no shape review takes part in judging a PR, so nothing applies, posts or labels
a shape finding on one, and the Claude review takes no shape vote.

An unattended pass applies each uncontested shape finding that carries an After,
wherever a shape pass runs — before the PR opens and over what the review round
added — and posts every other finding as a lead labelled `kit-shape-lead`. It
never holds the PR on shape. The shape vote in the Claude review reads findings
the same way, so it never asks for investigation on one; a shape pass that
failed still does. An attended run still offers the person the hold.

## Considered Options

**Hold on an accreted interface, or on a contested finding with a strong
candidate, because each is a pick that is cheapest before the merge.** Rejected:
neither carries a move the person at the hold can take — an accreted interface
writes no After, and its count often includes members the class had before the
diff. In practice the hold was released by hand with nothing reshaped, so it
cost a person's time and changed nothing.

## Consequences

The in-flight reshape (ADR 0007) is reached only from an attended hold. An After
applied after the review round gets no Copilot review, only the shape re-judge
and the ship gate on the head it leaves.
