# Improvement Log

Tracks template changes made through the eval loop and their expected impact on scores. Each entry records what changed, why, and what the next run should verify.

---

## IMP-T001 — Persona Story Coverage Requirement

**Date**: 2026-03-29
**Gap addressed**: D4 (Cross-Layer Consistency) scored 75 on baseline run
**Root cause**: Templates had no requirement that every persona must appear in at least one user story. Admin/setup personas (like Priya, IT Admin) were treated as covered by workflows alone.
**Rubric change**: Removed Priya exemption from D4. All personas now require at least one story.
**Template change**: Added "Completeness Requirement" section to `0404_user_stories/040400_README.md` — explicit checklist: every persona in user_personas.md must appear in at least one GIVEN/WHEN/THEN block.
**Exemplar change**: Added US-EXPENSE-009 (Priya's deployment and configuration story) to `eval/v1/exemplar/user_stories.md`.

**Expected score impact on next run**:
- D4: 75 → 90 (all 4 personas covered, F-011 still has no story anchor — that would need a separate story to reach 100)
- Net weighted improvement: +2.25 points (15% weight × 15-point gain)

**Verification**: On the next full eval run, score D4. If generated docs include a Priya story, D4 should reach at least 90. If still missing, the template instruction was not followed — review the wording.

---

## IMP-T002 — PV Archetype Coverage Requirement

**Date**: 2026-03-29
**Gap addressed**: D7 (PV Test Coverage) scored 75 on baseline run
**Root cause**: Templates defined what a good PV test looks like but never named the 6 required archetypes or stated that Recovery is required for every primary persona. AI generating docs defaulted to happy-path archetypes (Ritual, Emergency) and skipped Recovery.
**Template change**: Added PV Archetype Coverage block to `0404_user_stories/040401_user_story_template.md` — lists all 6 archetypes with definitions, explicitly states "Recovery is required for every primary persona."
**Exemplar status**: `eval/v1/exemplar/pv_tests.md` already contains Recovery archetypes for Jordan, Maria, and David — no exemplar change needed.

**Expected score impact on next run**:
- D7: 75 → 100 (Recovery archetype now covered for all 3 primary personas)
- Net weighted improvement: +1.25 points (5% weight × 25-point gain)

**Verification**: On the next full eval run, check D7 coverage matrix. If Recovery row is populated for Jordan, Maria, and David, improvement confirmed.

---

## IMP-T003 — Technology Anchoring to Prevent Conceptual Staleness

**Date**: 2026-03-30
**Source**: Real project field report — AI audited docs, reached 85% confidence, remaining 15% was prose describing patterns that no longer apply (technology migrated, no explicit name to grep for)
**Gap addressed**: Structural completeness (rubric) ≠ semantic accuracy (real world). Docs can score 100 on rubric and still describe an Express backend that was replaced with Supabase.
**Root cause**: Templates allowed abstract system behavior descriptions ("the system validates the session") without requiring the specific file, service, or technology be named. Abstract descriptions are invisible to grep when the technology changes.

**Template changes**:
1. `0405_workflows/040501_workflow_template.md` — Added instruction: "System Support must name the specific technology, service, or file." Updated example column to show format: `"Stripe webhook handler (api/webhooks/stripe.ts)"`.
2. `0402_business_rules/040201_business_rule_template.md` — Added "Enforcement Location" column to Implementation Notes. Added instruction requiring specific file + function.
3. `0405_workflows/040500_README.md` — Added Staleness Check section with grep command, signs of drift, and maintenance guidance.

**Expected impact**: Not a rubric score improvement — the rubric doesn't measure this. Impact is real-world: docs stay accurate through codebase changes because named anchors make drift visible and grep-able. The 5-15% confidence gap in real projects narrows.

**Verification**: On a real project using updated templates, run `grep -r "System Support\|Enforcement Location" docs/` after a technology migration. Named anchors should flag every affected doc automatically.

---

## Summary

| Improvement | Gap | Expected Δ | Verified |
|-------------|-----|-----------|---------|
| IMP-T001 — Persona story coverage | D4: 75 | +2.25 pts | ❌ Pending next run |
| IMP-T002 — PV archetype coverage | D7: 75 | +1.25 pts | ❌ Pending next run |
| **Combined expected new score** | | **98.5** | ❌ Pending |

Previous baseline: **95.0**
Expected post-fix score: **98.5**

The remaining 1.5 points: F-011 (Admin Configuration Console) has no story anchor. Adding a dedicated F-011 story would close D4 fully to 100. That is the next improvement candidate after these two are verified.
