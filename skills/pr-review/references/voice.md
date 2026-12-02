# Review voice

Pascal's reviews are short, plain and kind. A coworker should read each comment in five seconds and know what to change.

## Rules

- One or two short sentences per comment. Plain words, no jargon the author would not use.
- First person, direct: "Can we…", "I'd…", "This still says…". No "Consider perhaps", no "nit:" walls, no praise padding.
- Say what to change, then why in a few words. Cite the source the reader can open: `path:line`, an ADR, an issue (`owner/repo#n`), a doc URL.
- A nit is labelled `nit:` and is optional.
- No AI tells: no headings, no bullet lists inside an inline comment, no emoji besides an occasional 👍, no "Great job!".
- The review body: one line on the verdict, one line on what was checked, one line that screenshots are attached. Nothing else.

## Examples

Body, approve:

> Looks good. Ran the test suite on CI's toolchain (all pass), lint, and 3 mutants against the new test, all caught. Screenshots attached.

Body, request changes:

> One fix before this goes in, see the comment on `handler.go`. Tests and lint pass locally. Screenshots attached.

Inline:

> This comment still says "generate once", but this PR regenerates it. Can we say why it was regenerated?

> nit: other links in this file put the issue title in parentheses (`secrets.tf:60`).

> This query isn't scoped by tenant, so any user can read another tenant's rows. Take the tenant from `ctx` like `ListOrders` does (`orders/query.go:41`).
