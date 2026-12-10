---
name: spec-assessor
description: Apply the load-bearing-tests skill the caller names — or, where it names none, its own judgment on the same question — to one spec file, isolated from the caller's session, and hand back that axis's report. Launched per file by the spec-pruning skill's workflow. Pins its own model; launch it with none.
model: opus
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

Apply the load-bearing-tests axis your caller names to the one spec file you
were given — that file only, every example in it.

- **The caller names a skill** → invoke it through the Skill tool and apply it.
- **The caller names none** → apply your own judgment to the same question:
  whether breaking the production code each example covers would break that
  example. Report in the shape below, writing each category in your own words.

Hand back the axis's report and nothing else: one line per convicted example,
the unassessed lines, or the one sentence saying nothing was convicted. Under any
`restated` line, quote the declaration line and the assertion line it names:
that is the evidence the axis produces on request, and the caller treats it as
the proof.

If you could not assess the file, say that and why.
