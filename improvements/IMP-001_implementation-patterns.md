# IMP-001: Add Implementation Pattern Section to Business Rules

**Status**: 🔄 In Progress — applied, not yet re-tested
**Target metric**: M1 (one-shot build rate / correct diagnosis on first attempt)
**Motivating evidence**: MM-001 run (2026-03-29)
**Framework area**: Layer 02 — Business Rules (business_rules.md template)

---

## Evidence That Motivated This Hypothesis

**MM-001 result** (`eval/harness/results/mm001/run-2026-03-29.json`):

Both conditions (with-docs and without-docs) failed to produce the correct fix for the Authorization header bug.

The with-docs agent:
- Correctly cited BR-001: "Authorization headers not used for session resolution must pass through"
- Identified the correct intended behavior
- Still chose the wrong mechanical approach: add a conditional flag at parse time
- **Never moved the deletion 60 lines down to after session validation**

The without-docs agent:
- Chose the same wrong approach (conditional flag at parse time)
- No behavioral difference from with-docs

The correct fix was **positional, not conditional**: move `r.Header.Del(model.HeaderAuth)` from line ~X to after `GetSession` succeeds. If GetSession fails, the early return preserves the header. No flag needed.

**What this reveals**: The business rule described WHAT the intended behavior is. It did not describe WHERE in the code flow the behavior should be enforced. The agent interpreted "preserve headers not used for session resolution" as "add a check at parse time" rather than "enforce only after session resolution completes."

**Pattern**: "Docs help with WHAT, not HOW."

---

## Hypothesis

**If** business rules include an Implementation Pattern section that captures WHERE in the code flow a rule is enforced (not just WHAT the rule says), **then** an agent will be less likely to implement the correct behavior in the wrong location.

This is not about adding code to the docs. It is about adding architectural context: "This rule is enforced at session validation time, not at parse time. The enforcement point is after GetSession returns success."

---

## Change Made

Added `## Implementation Pattern` section to the business rules template in `_DOC_STANDARDS/templates/business_rules.md`.

The new section structure:

```markdown
## Implementation Pattern
**Enforcement point**: [where in the code flow — parsing, validation, session resolution, response assembly, etc.]
**Location constraint**: [after X, before Y, only when Z condition is true]
**Common wrong approach**: [the approach that seems right but isn't — optional, fill when a known mistake exists]
```

Example (for BR-001 equivalent):
```
## Implementation Pattern
**Enforcement point**: After session resolution, not at header parse time.
**Location constraint**: Remove the Authorization header only after GetSession succeeds.
  If GetSession fails or returns early, the header must remain intact.
**Common wrong approach**: Guarding deletion with a flag at parse time (e.g., tokenFromAuthHeader=true).
  This fails because 3rd-party Bearer tokens are also marked tokenFromAuthHeader=true.
```

---

## Why This Might Not Work

The agent may not read the Implementation Pattern section, or may still choose the "obvious" approach even when the doc says not to. If the wrong approach is the one the agent has seen most often in training data, a doc saying "don't do this" may not outweigh prior training.

This is worth testing, but the hypothesis may need to be strengthened: instead of just documenting the wrong approach, provide a test that would distinguish correct from incorrect implementation (i.e., include the test case that the wrong approach fails).

---

## What "Confirmed" Looks Like

Run MM-001 again with the updated Mattermost documentation (updated to include Implementation Pattern sections for BR-001 through BR-007). The with-docs condition must:
1. Produce the positional fix (move the header deletion, not add a flag)
2. Pass the `TestAuthenticateTokenHelper` test including the third-party subtest
3. Without-docs condition must still fail (if both pass, the improvement is confounded by other changes)

A confirmed improvement = with-docs passes, without-docs fails.

---

## Re-run Status

**Not yet run.** The Mattermost documentation needs to be updated first (add Implementation Pattern sections to each of the 7 business rules in `eval/projects/mattermost-docs/business_rules.md`). Then re-run MM-001 via `eval/harness/run-issue.sh MM-001`.

Next action: Update `eval/projects/mattermost-docs/business_rules.md` to add Implementation Pattern sections.
