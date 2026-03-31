# Benchmark Reference Projects

## Why These Projects

SWE-bench (the original AI coding benchmark) draws almost entirely from scientific and ML libraries — NumPy, scikit-learn, Django internals, etc. Those codebases test algorithmic correctness and API conformance. They do not test whether an AI agent understands personas, workflows, or business rules, which is exactly what doc-standards documentation encodes.

The projects below are real, production business applications. Resolving their GitHub issues correctly requires understanding who the users are, what states a workflow can be in, and what constraints exist for business or legal reasons. This makes them ideal calibration targets for measuring whether doc-standards context actually improves agent performance.

The methodology mirrors SWE-bench: take real GitHub issues as tasks, run an AI agent with and without doc-standards documentation in context, and measure the difference in resolve rate and token usage.

---

## Reference Projects

| Project | GitHub | Category | Stars (approx) | Why it's a strong benchmark |
|---------|--------|----------|----------------|----------------------------|
| **Plane** | makeplane/plane | Project Management SaaS | 30k+ | Multi-persona (member, admin, owner), complex workflow states, enterprise business rules, TypeScript/React |
| **Mattermost** | mattermost/mattermost | Team Messaging | 30k+ | Enterprise SaaS, permission system, multi-workspace, strong persona differentiation |
| **Cal.com** | calcom/cal.com | Scheduling SaaS | 32k+ | Complex availability business rules, team routing, payment workflows |
| **Formbricks** | formbricks/formbricks | Survey/Feedback SaaS | 9k+ | Clear user segments, survey logic rules, SaaS onboarding workflows |
| **Documenso** | documenso/documenso | Document Signing | 9k+ | Approval workflows, legal business rules, multi-party coordination |

---

## Active Benchmarks

| Project | Status |
|---------|--------|
| **Plane** | ACTIVE — currently being built |
| **Mattermost** | ACTIVE — currently being built |
| Cal.com | Queued |
| Formbricks | Queued |
| Documenso | Queued |

---

## How the Benchmark Works

Each benchmark follows this six-step process:

1. **Write a product brief** for the project from a founder perspective, based on what the project actually does — its users, core workflows, and business rules.
2. **Generate doc-standards documentation** from that brief using the framework (all relevant layers: personas, workflows, business rules, etc.).
3. **Select 10–15 representative GitHub issues** from the project's history — a mix of bug reports and feature requests, spanning simple and complex issues.
4. **Run the AI agent on each issue WITHOUT doc-standards docs** — record resolve rate and tokens used per issue.
5. **Run the AI agent on each issue WITH doc-standards docs in context** — record resolve rate and tokens used per issue.
6. **Compute the delta** — the measured value of doc-standards on that project (resolve rate lift, token efficiency change).

---

## Metrics Being Tracked

| Metric | Description |
|--------|-------------|
| **Resolve rate** | Percentage of issues correctly resolved |
| **Token efficiency** | Tokens used per issue, with vs. without doc-standards |
| **Attempt count** | How many tries before correct resolution |
| **Issue type breakdown** | Bug vs. feature, simple vs. complex |

---

## What "Correctly Resolved" Means

An issue is counted as correctly resolved if all of the following are true:

- The code change addresses the reported issue
- No regression in adjacent functionality
- The resolution matches the intent of the original issue reporter
- Verified by running tests (where a test suite exists)
