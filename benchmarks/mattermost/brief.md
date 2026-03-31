# Mattermost — Product Brief

Slack is a great product. Teams is too, if you squint. But both of them made the same bet: your data lives in their cloud, and you live with that.

That bet works fine until it doesn't. Defense contractors, pharmaceutical companies, financial institutions — they operate in regulatory environments where that bet isn't theirs to make. Even when compliance isn't the issue, the cost calculus eventually turns: per-seat pricing across a 500-person org adds up fast. And customization? You get what they ship.

Mattermost is the answer to that. Real-time team messaging with the UX you already know — channels, threads, search, integrations — but running on your infrastructure, under your policies, governed by your team.

The scale is real. A single Mattermost server handles 60,000 concurrent users. Add clustering at the Enterprise tier and that number climbs past 200,000. The integration catalog covers 600+ tools, including the alerting and incident response workflows that regulated industries actually run on. This isn't a stripped-down self-hosted alternative. It's the same product, owned by you.

The permission model is deliberately layered. Five distinct roles: System Admin at the top, then Team Admin, Channel Admin, Member, and Guest. The hierarchy matters because permissions are not inherited — each role must be configured independently. A Team Admin who can invite users to their team has no visibility into system-level configuration. A Channel Admin who can pin messages and remove members from their channel has no workspace-level powers. That separation is intentional. In regulated environments, least-privilege isn't a preference, it's a requirement.

Guest access is a first-class concept, not an afterthought. Guests are external contractors and vendors who need channel access without getting directory access. They see only the channels they're explicitly invited to. They can't initiate DMs with arbitrary workspace members. They don't show up in directory search. The access boundary is real.

The business rules encode real product decisions. Channel URL slugs are immutable after creation — display names can change freely, but the URL is the identity. Town Square is the default channel but it's not a system dependency; no feature should assume it exists in any particular state. Archived channels go read-only but stay accessible for compliance. Data retention is configurable at the global level for all editions, and at the per-channel level for Enterprise. PostgreSQL is the database — MySQL support was dropped in v11, a hard breaking change.

Thread following works without requiring a reply. Group mentions don't auto-add people to channels. These aren't edge cases — they're deliberate design positions on the distinction between awareness and membership. Building around them correctly requires knowing the intent, not just reading the behavior.

Mattermost is for organizations that have already decided they can't let a SaaS vendor own their communications layer. The question they're asking isn't "is Slack better?" — it's "who controls this?" We built Mattermost for teams where that question has a non-negotiable answer.
