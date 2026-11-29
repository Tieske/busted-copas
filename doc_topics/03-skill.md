# Skill

`busted-copas` ships an AI agent skill, `check-async-test-hygiene`, that
reviews a Busted spec for two structural bugs around async Copas code —
the same two rules this library's own docs ask you to follow by hand (see
"The `finally()`-ordering requirement" in [Timeouts](02-timeouts.md.html)).
Neither bug is a `luacheck` violation; both are about *order* and
*pairing*, which only a reading review catches.

## What it checks

1. **Late `finally()`** — a resource (socket, lock, semaphore slot) whose
   cleanup is registered after the operation that could time out or fail,
   instead of immediately after acquisition. Registered late, the cleanup
   never runs if that operation is the one that aborts the test.
2. **Missing `after_each`** — a `before_each` that opens a socket or
   server without a matching `after_each` in the same `describe` to close
   it, leaking one per test instead of being caught at suite teardown.

Given a spec file (or none, to scan the whole `spec/`/`examples/` tree),
it reports each finding as the line, the offending snippet, and the
one-line fix — or says explicitly that a file is clean.

## Getting it

This is a [Claude Code](https://claude.com/product/claude-code) skill, not
a Lua module — it isn't part of the rockspec, so `luarocks install
busted-copas` does not install it. To use it in your own project, copy
`.agents/skills/check-async-test-hygiene/` from this repository's
[GitHub source](https://github.com/Tieske/busted-copas) into your own
project's `.agents/skills/` (or wherever your agent tooling discovers
skills from), alongside a symlink under `.claude/skills/` if that's how
your setup expects it to be found.

It has no runtime dependency on `busted-copas` itself: it reviews any
Busted spec testing Copas code, whether or not that project uses this
library's helper module.
