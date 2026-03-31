# Plane — Product Brief

Most teams building software eventually face the same decision: Linear or Jira. Linear wins on speed — it's fast, modern, and opinionated in the right ways. Jira wins on flexibility — it bends to fit large orgs, complex workflows, and regulated industries. But both lose on cost, and one of them loses on control.

Plane is what happens when you refuse to accept that tradeoff.

We built Plane because teams shouldn't have to choose between a product that moves fast and a product they actually own. Linear is expensive and cloud-only by design — you can't self-host it, you can't audit it, you can't run it air-gapped. Jira is the opposite: infinitely configurable, but so bloated that configuring it becomes the work. Teams spend real engineering time just managing their project management tool.

Plane is neither. It's a modern, fast, opinionated project management platform that's also open source, self-hostable, and 40–67% cheaper than the alternatives.

The permission model reflects how real teams operate. Three roles: Members who do the work, Admins who control the workspace, and Guests who observe. The rules aren't arbitrary — higher of workspace-level or project-level role wins, which means you can grant elevated access for specific projects without promoting someone globally. That's a real organizational pattern we built around.

Work is hierarchical by design. Epics contain issues; issues contain sub-issues; sub-issues have dependency trees. You can see all of it across four views — Gantt for PMs, Kanban for engineers, Calendar for planning, List for triage — and filters cascade across layouts. The same filter state follows you between views because that's what you actually want when you're in the middle of planning.

State machines, not free-form statuses. Admins define states and the valid transitions between them. That's not accidental rigidity — it's the only way automated workflows make sense. When you define a rule that moves an issue from "In Review" to "Done" on PR merge, that only works if the state transitions are predictable. Free-form statuses break automation. We made the call.

The business model follows the product philosophy. Free tier covers 12 seats and all core functionality — most small teams never hit the ceiling. Business tier unlocks unlimited seats, automated workflows, approvals, SSO, and audit trails. Enterprise is for air-gapped deployments and regulated industries that need custom SLAs and no external data dependencies.

Real-time collaboration is table stakes in 2024. We built it in. The tradeoff is that field updates require atomicity — two people editing the same field simultaneously creates a conflict the system has to resolve. We're transparent about this because it's a source of bugs and we'd rather document the known behavior than pretend it doesn't exist.

Plane isn't trying to be everything. It's trying to be the right thing for engineering-led teams who want the speed of Linear, the flexibility of Jira, and the ownership that neither of them offers.
