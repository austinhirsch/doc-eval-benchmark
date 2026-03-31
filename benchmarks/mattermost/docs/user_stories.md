---
status: not_started
implementation: 0%
last_updated: 2026-03-28
updated_by: doc-standards-kit eval
phase: 1
priority: high
modules: [messaging, channel-management, permissions, guest-access, data-retention, search, notifications, threads, scheduled-posts, admin-console]
code_paths: []
depends_on: [personas, business_rules]
blocks: [features]
needs_work: []
tags: [requirements, user-stories, messaging, permissions, channels, retention, search]
---

# User Stories — Mattermost

> **Purpose**: User requirements for Mattermost's core feature areas, written from the perspective of specific personas with Gherkin acceptance criteria including edge cases, exact HTTP status codes where relevant, and references to governing business rules.

---

## Overview

Mattermost is a self-hosted enterprise team messaging platform serving four primary personas: Jamie (Member, PER-001), Morgan (System Admin, PER-002), Riley (Team Admin, PER-003), and Drew (Guest, PER-004). Stories are organized by feature area. Every story references the persona's RBAC level and governing business rules.

**Primary Personas**: PER-001 Jamie, PER-002 Morgan, PER-003 Riley, PER-004 Drew
**Related Workflows**: [[workflows#daily-messaging]], [[workflows#channel-lifecycle]], [[workflows#guest-onboarding]], [[workflows#incident-response]], [[workflows#compliance-audit]]

---

## Epic: Core Messaging

### Description
Send, receive, and search messages in channels, direct messages, and threads. The foundational capability of the platform.

### Business Value
Replaces email threads and Slack for async team communication. Every other feature depends on reliable, fast message delivery.

---

## User Stories

### US-MSG-001: Send a Message to a Channel

**As a** Jamie (Software Engineer, Member — PER-001)
**Role/Permissions**: Member. Can post to any channel they are a member of. Cannot post to archived channels (BR-009). @channel/@all/@here configurable per BR-005.
**I want to** type a message in a channel and have it delivered to all channel members immediately
**So that** I can keep my team informed without switching to email or a separate tool

**Real Why**:
> During incidents, seconds matter. Jamie needs to post an acknowledgment to #incidents within 30 seconds of seeing an alert. If posting requires more than two actions (click the input, type, Enter), or if the message confirmation takes longer than 200ms, the delay accumulates and MTTR increases. "Delivered" must mean the other person can see it, not that it entered a queue.

**Current Workaround**:
> Slack — which requires a per-seat subscription and cannot be self-hosted. Email threads are used for non-real-time communication but are unsuitable for incident coordination.

**Success Metric**:
> Message delivery confirmation (optimistic UI update + server acknowledgment) in <200ms for 95th percentile sends under normal load.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — standard channel message
GIVEN Jamie is logged in and viewing the #engineering channel
WHEN Jamie types "Build pipeline passed for PR #1234" and presses Enter
THEN the message appears in the channel immediately (optimistic insert)
AND server confirmation arrives within 200ms
AND all channel members' clients receive the message within 500ms (WebSocket delivery)

# Happy path — markdown formatting
GIVEN Jamie is composing a message
WHEN Jamie types "**Critical**: database CPU at 98%" and presses Enter
THEN the message renders with "Critical" in bold
AND the raw markdown is stored in the post body

# Error path — posting to an archived channel
GIVEN the #project-alpha channel has been archived by Riley
WHEN Jamie navigates to #project-alpha and attempts to type in the message input
THEN the message input is disabled and shows "This channel is archived and read-only."
AND a POST to /api/v4/channels/{channel_id}/posts returns HTTP 403
AND the error body contains { "id": "api.post.create_post.archived_channel.app_error" }

# Error path — @channel mention permission revoked
GIVEN Morgan has revoked @channel permission from the Member role for the team
WHEN Jamie types @channel in a message and submits
THEN the message is sent BUT @channel is treated as plain text (no notifications sent)
AND the system does NOT return an error — the mention silently does not notify (BR-005)

# Edge case — message at 16,384 character limit
GIVEN Jamie is composing a very long message
WHEN Jamie's input reaches exactly 16,384 characters
THEN the input accepts no additional characters
AND a counter shows "16384/16384"
AND submitting the message at limit succeeds normally

# Edge case — message exceeds limit (paste over limit)
GIVEN Jamie pastes text that makes the message 16,385+ characters
THEN the message is truncated to 16,384 characters on paste
AND the counter shows "16384/16384"

# Edge case — channel member message when offline then reconnects
GIVEN Jamie's WebSocket connection drops during composition
WHEN the connection is restored
THEN any pending message (if input was not cleared) is still in the compose box
AND Jamie is shown a "Reconnected" indicator
AND submitting the message after reconnect succeeds normally
```

**Business Rules Applied**:
- BR-009: Archived channels are read-only → "This channel is archived and read-only." + HTTP 403
- BR-005: @channel/@all/@here permissions are role-configurable; revoking from Member does not generate error — mention becomes no-op

**How It Looks**:
- **Layout**: Message compose box pinned to bottom of channel view, full width of the channel content area
- **Components**: Multiline textarea, formatting toolbar (bold/italic/code/link), emoji picker, file attachment button, send button
- **Content**: Character counter appears when message is within 500 characters of the 16,384 limit
- **Interaction**: Enter sends; Shift+Enter inserts newline; send button click sends. Compose box retains draft if user navigates to another channel and returns.
- **States**: Empty (placeholder text), Composing (character counter at limit), Sending (optimistic insert — message appears greyed), Delivered (message normal weight), Error (message shows red outline + "Failed to send. Retry?" link)

**PV Walkthrough**:

```
PV-001: Jamie acknowledges an incident page in real time
Context: It's 11pm. Jamie received a PagerDuty page. Jamie is on mobile, on a call with
         on-call rotation. Needs to post acknowledgment to #incidents within 60 seconds
         of the alert firing.

Step 1: Jamie opens Mattermost mobile app and navigates to #incidents. Can the persona:
  - See the channel immediately without waiting >500ms for load?
  - See the most recent alert message without scrolling?
  - Tap the compose area and begin typing without an intermediate step?

Step 2: Jamie types "ACK - investigating DB CPU spike. ETA 10 min." and taps Send. Can the persona:
  - See the message appear in the channel immediately (optimistic insert)?
  - Confirm delivery within 200ms without refreshing?

Step 3: Jamie sees another team member reply in the thread. Does this lead to:
  - The reply appearing in Jamie's view without manual refresh?
  - Jamie being able to reply in-thread without navigating away from #incidents?

Success metric: Jamie can go from app-closed to message delivered in #incidents
in under 30 seconds while on a phone call.

RBAC verification:
  - Jamie CAN post to #incidents (Member in that channel) — verify message sends
  - Jamie CANNOT post to #project-alpha if it has been archived — verify input disabled + HTTP 403
  - If @channel is revoked from Member role — verify Jamie's message sends but nobody is notified
```

**Technical Notes**:
- WebSocket delivery to other clients is the critical path; REST API confirmation is secondary
- Optimistic UI insert must be rolled back visibly if the server returns a non-2xx response
- Mobile and desktop clients share the same delivery SLA expectations

**Out of Scope**:
- Message editing and deletion (separate story)
- File attachment in message (separate story)

**Dependencies**: None (foundational feature)

**Related Stories**: US-MSG-002, US-MSG-003, US-THR-001

---

### US-MSG-002: Search Message History

**As a** Jamie (Software Engineer, Member — PER-001)
**Role/Permissions**: Member. Can search all channels they are a member of. Cannot search channels they are not a member of. Archived channels (BR-009) are included in compliance search for System Admins; for Members, archived channel search depends on membership at time of archiving.
**I want to** search message history by keyword and get results in under 2 seconds
**So that** I can find past decisions, runbook links, and discussion context without asking a teammate

**Real Why**:
> Jamie frequently needs to find "the message where we decided X" — architectural decisions, incident runbooks, configuration choices. These are in message history. If search takes longer than asking a human, Jamie asks the human. Every "ask a human" is a context switch that breaks the asker's and answerer's flow.

**Current Workaround**:
> Slack search (on SaaS) or email search. Neither is available in a self-hosted environment without Mattermost's own search.

**Success Metric**:
> Full-text search returns first-page results in <2 seconds from final keystroke for any query against up to 90 days of history.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — keyword search
GIVEN Jamie is logged in and presses Ctrl+K or clicks the search icon
WHEN Jamie types "database migration runbook" and presses Enter
THEN search results appear within 2 seconds
AND results show: channel name, message author, message snippet with search terms highlighted, timestamp
AND results are ordered by relevance (then recency as tiebreaker)

# Happy path — search with date filter
GIVEN Jamie opens search
WHEN Jamie types "incident" and adds "after:2026-01-01 before:2026-02-01"
THEN results are filtered to messages within that date range only
AND the date filter is reflected in the active filter chips above results

# Happy path — search in specific channel
GIVEN Jamie is in the #incidents channel
WHEN Jamie types "in:#incidents CPU"
THEN only messages from #incidents matching "CPU" are returned
AND no results from other channels appear

# Error path — search with no results
GIVEN Jamie searches for "xqzjmk9" (no messages match)
THEN search returns zero results with the message: "No results found for 'xqzjmk9'"
AND a suggestion to try broader terms is shown
AND the HTTP response is 200 with an empty results array (NOT 404)

# Error path — search on Entry edition beyond 10,000 message history
GIVEN the team is on Entry edition (BR-001: 10,000 message history limit per channel)
WHEN Jamie searches for a term that only appears in messages older than the 10,000-message cutoff
THEN results do not include those older messages
AND no error is shown — the API returns what it has access to
AND Jamie has no indication that older messages exist (this is a known limitation of Entry edition)

# Edge case — special characters in search
GIVEN Jamie types "@channel" in the search box
THEN "@" is treated as a literal character in the search query, not a mention trigger
AND results show messages containing the text "@channel"

# Edge case — search across private channels
GIVEN Jamie is a member of #backend-private channel
WHEN Jamie searches for a term that appears only in #backend-private
THEN results include that message from #backend-private
AND the channel name is shown as "#backend-private (Private)"

# Edge case — search returns results from a channel Jamie has since left
GIVEN Jamie was previously a member of #project-beta but has since left
WHEN Jamie searches for a term from a message they sent in #project-beta
THEN whether results include #project-beta messages is determined by system configuration
AND in the default configuration, members see their own messages from channels they've left
```

**Business Rules Applied**:
- BR-001: Entry edition 10,000 message history limit — older messages not returned in search
- BR-009: Archived channels appear in search for compliance (System Admin); Member search of archived channels depends on membership status

**How It Looks**:
- **Layout**: Search bar at top of left sidebar or triggered by Ctrl+K. Results appear in a right-side panel overlaying the channel list.
- **Components**: Results list with: channel badge (public/private/DM icon), author avatar + name, message snippet (3 lines max, search terms bolded), timestamp
- **Content**: Relative timestamps for recent results ("2 hours ago"), absolute for older ("Jan 15, 2026")
- **Interaction**: Clicking a result navigates to the message in its channel, highlighting the match in context
- **States**: Loading (spinner in results panel), Empty (no results message), Populated (results list), Error (search service unavailable — "Search is temporarily unavailable. Try again." — HTTP 503 from search API)

**PV Walkthrough**:

```
PV-002: Jamie finds the database migration decision from last sprint before starting work
Context: Jamie is about to make a schema change. Suspects there was a previous decision
         about migration tooling. Has 90 seconds before a standup call.

Step 1: Jamie presses Ctrl+K and types "migration tooling decision". Can the persona:
  - Get results in <2 seconds?
  - See enough context in each snippet to know which result is the right one without clicking each?
  - Identify the channel and date of the message?

Step 2: Jamie clicks the relevant result. Does the persona:
  - Land on the message in context in the correct channel?
  - See surrounding messages for context without navigating further?

Step 3: Jamie finds the answer. Does this lead to:
  - Jamie being able to proceed with confidence?
  - Or does Jamie still need to ask a teammate?

Success metric: Jamie can go from "I need to find the migration decision" to "I have the answer"
in under 60 seconds, while preparing for a standup.

RBAC verification:
  - Jamie CAN search channels they are a member of — verify results include those channels
  - Jamie CANNOT see results from private channels they are not a member of — verify those are absent
  - On Entry edition — Jamie does not see messages beyond 10,000 per channel — verify and note the limitation in UI
```

**Technical Notes**:
- Search requires a full-text search index (Elasticsearch or Bleve depending on edition)
- The 2-second SLA applies to the API response from the search service, not to index build time
- Entry edition without Elasticsearch uses Bleve; performance characteristics differ

**Out of Scope**:
- File content search (indexed separately)
- @mention-specific search (use the "Recent Mentions" view, not general search)

**Dependencies**: Message indexing must be configured by Morgan (PER-002)

**Related Stories**: US-MSG-001, US-ADM-003

---

### US-THR-001: Follow a Thread Without Replying

**As a** Jamie (Software Engineer, Member — PER-001)
**Role/Permissions**: Member. All authenticated users can follow threads per BR-014.
**I want to** follow a thread and receive notifications for new replies without needing to post in the thread
**So that** I stay informed on decisions that affect my work without adding noise to the conversation

**Real Why**:
> Jamie frequently needs to monitor a design discussion or incident thread where adding a reply would be off-topic. Without follow, the only way to get notifications is to post something. This creates ghost replies ("👍", "+1") that dilute the thread's signal.

**Current Workaround**:
> Post a "+1" or emoji reaction, then manually check the thread later. Neither provides reliable notifications.

**Success Metric**:
> Jamie can follow any thread they can read and receive notifications identical to reply-based notifications, confirmed by receiving a push notification within 5 seconds of a new reply.

**Priority**: P2 (High)

**Acceptance Criteria**:

```gherkin
# Happy path — follow a thread
GIVEN Jamie is reading a thread in #architecture with 5 replies
WHEN Jamie clicks the "Follow" button (thread header area) without posting
THEN the Follow button changes to "Following" (active state)
AND Jamie receives a ThreadMembership record (following=true, has_replied=false per BR-014)

# Happy path — notification for followed thread
GIVEN Jamie is following a thread in #architecture but has not replied
WHEN a new reply is added to that thread by Morgan
THEN Jamie receives a notification: "[Morgan] replied in a thread you're following in #architecture"
AND the notification arrives within 5 seconds (desktop + push)
AND clicking the notification navigates to that reply in context

# Happy path — unfollow a thread
GIVEN Jamie is following a thread (Following button active)
WHEN Jamie clicks "Following" (toggle off)
THEN the button reverts to "Follow"
AND Jamie no longer receives notifications for new replies
AND the ThreadMembership record is updated (following=false)

# Error path — follow a thread in an archived channel
GIVEN the channel containing a thread has been archived (BR-009)
WHEN Jamie attempts to follow the thread (if the UI allows navigation to the thread)
THEN the Follow button is disabled or absent (archived channel = read-only per BR-009)
AND a POST to the thread follow API for an archived channel's thread returns HTTP 403

# Edge case — thread with only 1 message (no replies yet)
GIVEN a message in #engineering has no replies (it is not yet a thread)
WHEN Jamie clicks "Follow" on that message
THEN the follow action is accepted
AND if a reply is later added (creating the thread), Jamie is notified as a follower

# Edge case — following vs. posting distinction
GIVEN Jamie has followed a thread but has not posted
WHEN the thread appears in the Threads panel
THEN Jamie's avatar does NOT appear in the thread participants list
AND the thread is marked "Following" but not counted as a contributor
```

**Business Rules Applied**:
- BR-014: Following ≠ posting. Notifications are sent for followed threads identical to reply-based notifications.
- BR-009: Archived channels are read-only; follow action is unavailable for threads in archived channels.

**How It Looks**:
- **Layout**: Follow button appears in the thread header when the thread is expanded (reply count area) or in the thread panel
- **Components**: Toggle button: "Follow" (outlined, inactive) / "Following" (filled, active)
- **States**: Unfollowed, Following, Disabled (archived channel)

**PV Walkthrough**:

```
PV-003: Jamie monitors an architecture decision thread without becoming a contributor
Context: The #architecture channel has a thread debating two migration approaches.
         Jamie is affected by the outcome but should not vote — the decision belongs to
         the platform team. Jamie needs to know when the thread concludes.

Step 1: Jamie opens the thread and sees the "Follow" button. Can the persona:
  - Follow the thread in one click without posting?
  - Confirm the follow was successful via button state change?

Step 2: Two hours later, a new reply is posted. Does Jamie:
  - Receive a desktop/push notification?
  - Navigate directly to the new reply via the notification?

Step 3: The thread concludes. Jamie wants to stop receiving notifications. Does Jamie:
  - Unfollow in one click?
  - Stop receiving notifications for that thread immediately?

Success metric: Jamie can monitor a thread from follow to notification to unfollow
without posting a single message in the thread.

RBAC verification:
  - Jamie (Member) CAN follow any thread in channels they belong to — verify success
  - Follow is UNAVAILABLE for threads in archived channels — verify button disabled + HTTP 403
```

**Technical Notes**:
- ThreadMembership table stores per-user per-thread follow state; `has_replied` and `following` are separate boolean fields
- Notification pipeline for followed threads uses the same worker as reply notifications; no separate queue

**Out of Scope**: Thread muting (separate feature), notification preference per thread

**Related Stories**: US-MSG-001, US-NOT-001

---

### US-MSG-003: Schedule a Post for Future Delivery

**As a** Jamie (Software Engineer, Member — PER-001)
**Role/Permissions**: Member. Can schedule posts in channels they are a member of.
**I want to** write a message now and have it sent at a future date and time
**So that** I can communicate across time zones without waking teammates at 2am

**Real Why**:
> Jamie's team spans three time zones. Writing a message at 6pm PST and sending it immediately wakes teammates in Europe at 2am. Jamie wants to write when the thought is fresh but deliver during the recipient's working hours.

**Current Workaround**:
> Write the message in a notes app, set a calendar reminder, manually paste and send the next day. ~40% of these reminder-based sends are forgotten.

**Success Metric**:
> Scheduled post is delivered within 60 seconds of the scheduled time. Zero silent delivery failures.

**Priority**: P2 (High)

**Acceptance Criteria**:

```gherkin
# Happy path — schedule a message
GIVEN Jamie is composing a message in #team-eu
WHEN Jamie clicks the dropdown arrow on the Send button and selects "Schedule message"
AND selects tomorrow at 9:00 AM CET
THEN the message is saved as a ScheduledPost with type="send_draft" (BR-015: type required)
AND a confirmation appears: "Message scheduled for [date] at [time] [timezone]"
AND the scheduled post appears in Jamie's "Scheduled Posts" panel

# Happy path — scheduled post is delivered on time
GIVEN Jamie has a post scheduled for 9:00 AM CET tomorrow
WHEN the scheduled delivery time arrives (system clock ≥ scheduled_at)
THEN the message is posted to the channel as a normal message
AND it appears in the channel feed with the scheduled author and a "Sent via Scheduled Post" label (configurable)
AND delivery occurs within 60 seconds of the scheduled time

# Happy path — cancel a scheduled post
GIVEN Jamie has a post scheduled for tomorrow
WHEN Jamie opens the "Scheduled Posts" panel and clicks "Cancel" on the post
THEN the ScheduledPost record is deleted
AND the message is not sent
AND a confirmation toast: "Scheduled message cancelled."

# Error path — NULL type field on ScheduledPost (BR-015)
GIVEN a ScheduledPost was created via a third-party integration that did not set the type field
WHEN the scheduler attempts to retrieve the post for delivery
THEN the retrieval returns a validation error (internal server error)
AND the post is NOT delivered
AND an error is logged: "ScheduledPost {id} has null type — skipping delivery"
AND the System Admin is alerted via the system error log (Morgan, PER-002, must be able to find this)

# Error path — scheduling a post to an archived channel
GIVEN #project-alpha was archived after Jamie created a scheduled post targeting it
WHEN the scheduled post delivery time arrives
THEN delivery is attempted and fails with HTTP 403 (BR-009: archived channel read-only)
AND the ScheduledPost is marked as failed_delivery with reason "channel_archived"
AND Jamie receives a notification: "Your scheduled message to #project-alpha could not be delivered — the channel is archived."

# Edge case — editing a scheduled post before delivery
GIVEN Jamie has a scheduled post for tomorrow
WHEN Jamie opens the Scheduled Posts panel and edits the message body
THEN the updated message body is saved
AND the scheduled_at time is preserved unchanged
AND the type field remains set (BR-015)

# Edge case — scheduling to a private channel
GIVEN Jamie is a member of #backend-private
WHEN Jamie schedules a post to #backend-private
THEN the scheduling succeeds (membership check at schedule time)
AND if Jamie leaves #backend-private before delivery, the delivery fails with "You are no longer a member of this channel" notification
```

**Business Rules Applied**:
- BR-015: `type` field on ScheduledPost is required. NULL type causes validation error on retrieval — post is not delivered. Must be set at write time.
- BR-009: Posting to an archived channel returns HTTP 403 — scheduled posts targeting archived channels fail delivery.

**How It Looks**:
- **Layout**: Schedule option in Send button dropdown (arrow). Scheduled Posts accessible from the left sidebar or channel compose area.
- **Components**: Date/time picker (timezone-aware), "Scheduled Posts" panel showing pending posts, edit/cancel actions per post
- **States**: Scheduled (pending delivery), Delivered (post appears in channel), Failed (error notification to composer), Cancelled

**PV Walkthrough**:

```
PV-004: Jamie schedules an EU team update from PST working hours
Context: It's 5:30pm Friday PST. Jamie needs to share a sprint summary with the EU team
         who start Monday at 9am CET. Jamie has 10 minutes before leaving for the weekend.

Step 1: Jamie composes the message and selects "Schedule message." Can the persona:
  - Set the delivery time to Monday 9:00am CET in under 3 clicks?
  - See a clear confirmation of what was scheduled (message preview, time, timezone)?

Step 2: Jamie checks the Scheduled Posts panel. Does the persona:
  - See the pending post with correct delivery time?
  - Have a clear path to edit or cancel if needed?

Step 3: Monday 9:00am CET arrives. Does the post:
  - Appear in #team-eu within 60 seconds?
  - Show correctly attributed to Jamie?

Success metric: Jamie schedules the post in <3 minutes on Friday and the EU team sees it
first thing Monday without Jamie being online.

RBAC verification:
  - Jamie (Member) CAN schedule posts to channels they're a member of — verify scheduling succeeds
  - Scheduling to an archived channel fails at delivery time — verify failure notification
  - NULL type is prevented at creation — verify HTTP 400 if type is missing
```

**Technical Notes**:
- Scheduled post delivery is handled by a background worker polling the ScheduledPost table
- Delivery tolerance is ±60 seconds; exact-second delivery is not guaranteed
- Timezone handling must account for DST transitions — store scheduled_at in UTC, display in user's local timezone

**Out of Scope**: Recurring scheduled posts

**Related Stories**: US-MSG-001

---

## Epic: Channel Management

### Description
Create, configure, manage membership, and archive channels. Channel lifecycle is Riley's primary domain.

---

### US-CHN-001: Create a Channel

**As a** Riley (Team Lead, Team Admin — PER-003)
**Role/Permissions**: Team Admin. Can create public and private channels. Cannot create channels on behalf of other teams.
**I want to** create a new channel with a name, URL slug, purpose, and visibility (public or private)
**So that** the team has a dedicated communication space for a new project or topic

**Real Why**:
> Every project needs a channel. The faster Riley can create and configure it, the sooner work starts. The channel URL slug (BR-007: immutable) means the creation decision is permanent — Riley needs the form to make the immutability obvious before submission.

**Current Workaround**:
> On Slack (previous tool), per-seat cost created anxiety about creating channels. Self-hosted Mattermost removes that. But if channel creation is slow or unclear about immutability, Riley avoids creating channels and overloads existing ones.

**Success Metric**:
> Channel creation from clicking "New Channel" to the channel appearing in the sidebar takes <5 seconds total (API round-trip + sidebar update).

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — create public channel
GIVEN Riley is logged in as Team Admin and opens "Create Channel"
WHEN Riley enters Name="project-aurora", sets visibility=Public, enters Purpose="Project Aurora planning"
AND clicks Create
THEN the channel is created with URL slug "project-aurora" (auto-generated from name)
AND the channel appears in Riley's sidebar under Public Channels immediately
AND a success toast: "Channel #project-aurora created."
AND the total time from clicking Create to channel in sidebar is <5 seconds

# Happy path — URL slug auto-generation
GIVEN Riley types Channel Name="Project Aurora 2026"
THEN the URL Slug field auto-populates as "project-aurora-2026" (lowercase, spaces→hyphens, special chars stripped)
AND a label beneath the slug field reads: "This URL cannot be changed after the channel is created." (BR-007)

# Error path — duplicate channel name
GIVEN a channel named "project-aurora" already exists in this team
WHEN Riley submits the form with the same name
THEN a POST to /api/v4/channels returns HTTP 400
AND the error message: "A channel with this URL already exists. Choose a different name." appears below the name field
AND the form remains open with Riley's input preserved

# Error path — invalid characters in channel name
GIVEN Riley types Channel Name="Aurora!@#$%"
THEN the URL Slug field shows only the valid characters: "aurora"
AND if the resulting slug is empty after stripping (e.g., name="!!!"), the Create button is disabled
AND the field shows: "Channel name must contain at least one letter or number."

# Edge case — display name change after creation (BR-007)
GIVEN Riley has created #project-aurora with URL slug "project-aurora"
WHEN Riley later changes the Display Name to "Aurora Initiative"
THEN the display name updates to "Aurora Initiative" in the sidebar and channel header
AND the URL slug remains "project-aurora" (unchanged)
AND deep links using /team-name/channels/project-aurora continue to work

# Edge case — Riley attempts to change the URL slug via the UI after creation
THEN the URL slug field is read-only (greyed out) in the Edit Channel modal
AND a label reads: "Channel URL cannot be changed after creation."
AND a PATCH to /api/v4/channels/{id} with a new name field is ignored — original slug is returned in the response

# Edge case — creating a private channel
GIVEN Riley selects Private visibility
THEN the channel is created and only visible to explicitly invited members
AND the channel does NOT appear in public channel search
AND the URL slug is still immutable (BR-007 applies equally to private channels)
```

**Business Rules Applied**:
- BR-007: Channel URL slug is immutable after creation. Display name can change; URL cannot. → "This URL cannot be changed after the channel is created."

**How It Looks**:
- **Layout**: "Create Channel" button in left sidebar. Opens a modal (480px wide).
- **Components**: Display Name field, URL Slug field (auto-fills, becomes read-only after creation), Purpose textarea (optional, 250 char max), Header textarea (optional), Public/Private toggle, Create button
- **Content**: URL slug auto-generation rule: lowercase, spaces→hyphens, strip non-alphanumeric except hyphens, max 64 characters
- **Interaction**: URL slug updates as user types Display Name (unless user has manually edited slug). Warning label about immutability is always visible. Create button disabled until Display Name is non-empty and valid.
- **States**: Empty, Validating (duplicate check on blur), Error (field-level), Creating (button spinner), Success (modal closes + toast)

**PV Walkthrough**:

```
PV-005: Riley sets up project channel before a kickoff call
Context: Riley has a project kickoff in 20 minutes. The project manager just confirmed
         the project name. Riley needs the channel created, purpose set, and ready
         to share the link before the call starts.

Step 1: Riley clicks "Create Channel." Can the persona:
  - See the URL slug auto-generate from the name?
  - Read the immutability warning and understand the consequence before submitting?
  - Set public vs. private in one click?

Step 2: Riley submits the form. Does the persona:
  - See the channel in the sidebar in <5 seconds?
  - Get a copyable channel link (the immutable URL) immediately?

Step 3: Riley shares the channel link in the project tracker. Does this lead to:
  - The link working for all team members who click it?
  - The link working permanently (URL is immutable per BR-007)?

Success metric: Riley can create and share a channel link in <2 minutes before a kickoff call.

RBAC verification:
  - Riley (Team Admin) CAN create channels — verify creation succeeds
  - Riley CANNOT change the URL slug after creation — verify slug field is read-only in edit modal
  - A Member (Jamie) CAN also create channels (default permission) — verify Jamie's create path works
```

**Technical Notes**:
- URL slug uniqueness is enforced per-team, not globally. Two teams can have channels with the same slug.
- PATCH /api/v4/channels/{id} must silently ignore the `name` field if the channel already exists (idempotent non-update)

**Related Stories**: US-CHN-002, US-CHN-003

---

### US-CHN-002: Invite Members to a Channel

**As a** Riley (Team Lead, Team Admin — PER-003)
**Role/Permissions**: Team Admin. Can invite any team member to any channel. Can invite guests (Drew, PER-004) to specific channels if guest accounts are enabled (BR-004).
**I want to** invite one or multiple team members to a channel
**So that** the right people have access to the project space as soon as it's created

**Real Why**:
> Inviting people one at a time for a 10-person team is 10 interactions. Riley needs multi-select invite. Also, a silent invite failure means the new member doesn't see the channel in their sidebar — they assume they were added and miss messages until they notice or someone tells them.

**Current Workaround**:
> On Slack: invite one-by-one or use Slack's multi-add. On Mattermost before this story: single-add only.

**Success Metric**:
> Invite for up to 10 members at once completes with each invited member seeing the channel in their sidebar within 15 seconds of the invite being confirmed.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — single invite
GIVEN Riley is in #project-aurora (Team Admin)
WHEN Riley opens "Add Members" and searches for "Jamie"
AND selects Jamie from the results and clicks Invite
THEN Jamie is added to the channel
AND Jamie sees #project-aurora appear in their sidebar within 5 seconds (real-time WebSocket event)
AND Riley sees Jamie in the channel member list immediately

# Happy path — multi-member invite
GIVEN Riley selects 5 members in the Add Members search (multi-select)
WHEN Riley clicks Invite All (5)
THEN all 5 members are added in a single API call (POST /api/v4/channels/{id}/members/batch)
AND all 5 see the channel in their sidebar within 15 seconds
AND Riley sees a confirmation: "5 members added to #project-aurora"

# Happy path — invite a guest (Drew, PER-004)
GIVEN Morgan has enabled guest accounts system-wide
AND Drew has an active guest account
WHEN Riley searches for Drew in Add Members and invites Drew to #project-aurora
THEN Drew is added to #project-aurora ONLY
AND Drew does NOT automatically gain access to other channels (BR-004)
AND Drew's entry in the member list shows a "Guest" badge

# Error path — inviting a user who is already a member
GIVEN Jamie is already a member of #project-aurora
WHEN Riley attempts to invite Jamie again
THEN a POST to /api/v4/channels/{id}/members returns HTTP 400
AND the error: "Jamie is already a member of this channel."
AND the remaining invites in a batch succeed (partial batch success)

# Error path — inviting a deactivated user
GIVEN a former employee account is deactivated
WHEN Riley searches for the deactivated user in Add Members
THEN the deactivated user does NOT appear in search results
AND if the invite is sent via direct API call with the deactivated user's ID, the API returns HTTP 400: "User is deactivated."

# Error path — inviting without guest accounts enabled
GIVEN Morgan has NOT enabled guest accounts
WHEN Riley attempts to invite Drew (who is not a team member) with a guest email
THEN the invitation fails with: "Guest accounts are not enabled. Contact your System Admin." (HTTP 400)

# Edge case — invited member is in a different time zone and offline
GIVEN Riley invites Jamie at 11pm Jamie's time
THEN the channel appears in Jamie's sidebar when Jamie next opens Mattermost
AND there is no notification to Jamie that they were added (channel appearance in sidebar IS the notification)
```

**Business Rules Applied**:
- BR-004: Guest invite is channel-scoped. Inviting Drew to one channel does not grant access to others.

**How It Looks**:
- **Layout**: "Add Members" button in channel header. Opens a search modal.
- **Components**: Multi-select search field (typeahead), selected member chips, Invite button showing count ("Invite (5)"), Guest badge on guest accounts in results
- **States**: Searching, Selected (chips), Inviting (spinner), Success (toast + modal closes), Partial Success (some invited, some already members — list the successes and failures)

**PV Walkthrough**:

```
PV-006: Riley onboards a full project team (8 people + 1 contractor) before kickoff
Context: Kickoff is in 10 minutes. Riley needs all 8 engineers and Drew (contractor) in
         #project-aurora before the meeting starts. No individual should be blocked from
         the channel during the kickoff.

Step 1: Riley opens Add Members in #project-aurora. Can the persona:
  - Search and multi-select all 8 team members without submitting multiple times?
  - See Drew's guest status clearly before adding?

Step 2: Riley invites all 9 at once. Does the persona:
  - Get a single confirmation showing all 9 were added?
  - See each invited member appear in the member list?

Step 3: Riley verifies Drew's access is scoped correctly. Does the persona:
  - See Drew marked as Guest?
  - Have a way to verify Drew cannot access other channels without logging in as Drew?

Success metric: All 9 members (including guest Drew) are in #project-aurora
and can see the channel in under 2 minutes.

RBAC verification:
  - Riley (Team Admin) CAN invite guests if guest accounts are enabled — verify success
  - Drew (Guest) is restricted to invited channels only — verify Drew cannot see #engineering (BR-004)
  - If guest accounts are disabled, Riley sees an error — verify the error message
```

**Related Stories**: US-CHN-001, US-GST-001

---

### US-CHN-003: Archive a Channel

**As a** Riley (Team Lead, Team Admin — PER-003)
**Role/Permissions**: Team Admin. Can archive any channel in the team, including Town Square (per BR-008, but must not break login).
**I want to** archive a completed project channel
**So that** the channel history is preserved for reference but the channel no longer clutters the active sidebar

**Real Why**:
> Riley manages 3–5 concurrent projects. After a project closes, its channel adds noise. But deleting would destroy the record. Archiving is the correct action — but Riley needs confidence it won't break anyone's workspace (BR-008 history).

**Current Workaround**:
> Leave channels open indefinitely, resulting in 40+ active channels that are actually dead. Makes finding active work harder.

**Success Metric**:
> Archive completes in <10 seconds. Zero members report login issues or workspace errors after the archive. Archived channel remains searchable for compliance.

**Priority**: P2 (High)

**Acceptance Criteria**:

```gherkin
# Happy path — archive a standard project channel
GIVEN Riley is Team Admin in #project-alpha (no longer active)
WHEN Riley opens Channel Settings and clicks "Archive Channel"
AND confirms the action in the confirmation dialog ("Archive #project-alpha? Members will no longer be able to post.")
THEN the channel is archived
AND #project-alpha is removed from the active sidebar for all members
AND all existing messages are preserved (read-only) per BR-009
AND Morgan (System Admin) can still search #project-alpha messages for compliance
AND Riley sees a success message: "Channel #project-alpha has been archived."

# Happy path — archived channel is read-only
GIVEN #project-alpha is archived
WHEN Jamie navigates to #project-alpha (via search or direct link)
THEN Jamie can read all messages and files
AND the message compose box is replaced with: "This channel has been archived and is read-only."
AND a POST to /api/v4/channels/{id}/posts returns HTTP 403

# Happy path — archive does not break login (BR-008)
GIVEN Town Square (the default channel) is archived by Morgan
WHEN any team member logs in
THEN they are routed to the next available active channel (or a system-generated welcome channel)
AND login succeeds without error
AND no member receives a 404 or login failure due to the archived default channel

# Error path — non-Team-Admin attempts to archive
GIVEN Jamie (Member) opens Channel Settings
THEN the "Archive Channel" option is not visible in the settings menu
AND a direct API call DELETE /api/v4/channels/{id} (soft delete = archive) returns HTTP 403

# Edge case — archiving a channel with a scheduled post pending (BR-015 + BR-009 interaction)
GIVEN #project-alpha has a scheduled post set to deliver in 2 hours
WHEN Riley archives #project-alpha
THEN the archive succeeds immediately
AND the scheduled post remains in the ScheduledPost queue
AND when delivery time arrives, delivery fails with HTTP 403 (archived channel)
AND Jamie receives a notification: "Your scheduled message to #project-alpha could not be delivered — the channel is archived."

# Edge case — hidden archived channel migration before v11+ upgrade (BR-010)
GIVEN the system is on v10.x with hidden archived channels
WHEN Morgan initiates upgrade to v11+
THEN the pre-upgrade migration tool identifies all hidden archived channels
AND provides a migration path: convert to private channels with member removal
AND the upgrade is blocked until migration is complete
AND attempting to skip migration returns: "Upgrade blocked: hidden archived channels must be migrated. Run `mattermost db migrate hidden-archived` before proceeding."
```

**Business Rules Applied**:
- BR-008: Archiving Town Square (or any channel) must not break login. System routes users to next available channel.
- BR-009: Archived channels are read-only. No new posts, no edits. POST returns HTTP 403.
- BR-010: Hidden archived channels (v10.x) must be migrated before v11+ upgrade.

**PV Walkthrough**:

```
PV-007: Riley archives 5 completed project channels during a quarterly cleanup
Context: It's end of quarter. Riley has 5 channels from completed projects.
         Wants to archive them all without breaking any teammate's workspace.

Step 1: Riley archives #project-alpha. Can the persona:
  - Complete the archive in <10 seconds including the confirmation step?
  - See immediate confirmation that the channel is archived?
  - Verify members can still read the history?

Step 2: Riley archives the remaining 4 channels in sequence. Does the persona:
  - Have the same reliable outcome for each?
  - Receive no reports of login failures from teammates?

Step 3: Riley verifies compliance searchability with Morgan. Does this lead to:
  - Morgan being able to search archived channel messages in the admin compliance export?
  - No data loss from the archive operation?

Success metric: Riley archives 5 channels in <5 minutes with zero workspace
disruption for any team member.

RBAC verification:
  - Riley (Team Admin) CAN archive channels — verify success
  - Jamie (Member) CANNOT archive — verify option is absent from UI + HTTP 403 on API
  - Archived channel remains searchable by Morgan (System Admin) for compliance — verify
```

**Related Stories**: US-CHN-001, US-ADM-002

---

## Epic: Guest Access

---

### US-GST-001: Onboard a Guest to Specific Channels

**As a** Riley (Team Lead, Team Admin — PER-003)
**Role/Permissions**: Team Admin. Can invite guests if System Admin (Morgan, PER-002) has enabled guest accounts.
**I want to** invite Drew (external contractor) to specific project channels only
**So that** Drew can collaborate on the project without seeing the rest of our workspace

**Real Why**:
> Drew needs to see project discussions but must not see #engineering, #compensation, or any other internal channel. If access is too broad, it's a security incident. If the invite is unclear about scope, Riley has to audit Drew's access manually after every invite.

**Current Workaround**:
> Email threads for contractor communication. Delayed, not searchable, and Drew cannot see the project's history without someone forwarding a chain.

**Success Metric**:
> Drew logs in within 60 seconds of accepting the invite and sees exactly the channels Riley specified — no more, no less.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — guest onboarding end-to-end
GIVEN Morgan has enabled guest accounts in Admin Console > Guest Access
AND Drew does not yet have a Mattermost account
WHEN Riley navigates to Team Settings > Invite People and enters Drew's email with "Guest" role
AND selects #project-aurora and #project-aurora-design as Drew's channels
AND clicks Send Invite
THEN Drew receives an email invite with a registration link
AND upon registration, Drew's account type is set to Guest
AND Drew sees only #project-aurora and #project-aurora-design in their sidebar
AND Drew CANNOT see #engineering, #general, or any other channel (BR-004)
AND Drew CANNOT search the team member directory (BR-004)

# Error path — guest invite with guest accounts disabled
GIVEN Morgan has NOT enabled guest accounts
WHEN Riley attempts to invite Drew with Guest role
THEN the Guest role option is not available in the invite dialog
AND if Riley sends an invite via API with role="guest", it returns HTTP 400:
  { "id": "api.team.invite_members.guest_accounts_disabled.app_error",
    "message": "Guest accounts are not enabled for this server." }

# Error path — Drew attempts to access a non-assigned channel
GIVEN Drew is logged in as a Guest in #project-aurora
WHEN Drew navigates directly to /team-name/channels/engineering (URL manipulation)
THEN the server returns HTTP 403
AND Drew sees: "You do not have permission to access this channel."
AND Drew is NOT shown any information about the channel contents or members

# Error path — Drew attempts to initiate a DM with a non-shared-channel user
GIVEN Drew is a Guest only in #project-aurora and #project-aurora-design
WHEN Drew attempts to initiate a DM with Morgan (who is not in those channels)
THEN the DM is blocked at the API level: HTTP 403
AND the UI shows: "You can only send direct messages to members of channels you belong to." (BR-004)

# Error path — Drew attempts user directory search
GIVEN Drew is logged in as a Guest
WHEN Drew opens the user search or clicks the People directory
THEN the directory search returns no results
AND the API call to /api/v4/users returns HTTP 403 for directory-style queries (BR-004)

# Happy path — Drew can DM someone in a shared channel
GIVEN Drew and Jamie are both members of #project-aurora
WHEN Drew initiates a DM with Jamie
THEN the DM is created successfully (BR-004: DMs allowed with existing channel members)

# Edge case — guest account with expired invite link
GIVEN Drew's invite link was generated 72 hours ago (expired)
WHEN Drew clicks the invite link
THEN Drew sees: "This invite link has expired. Contact your team admin for a new invitation."
AND a new invite can be sent by Riley without creating a duplicate account
```

**Business Rules Applied**:
- BR-004: Guest access is channel-scoped only. No directory search. DMs allowed only with shared-channel members.

**How It Looks**:
- **Layout**: Invite modal has Role selector (Member / Guest). Guest selection reveals "Channel access" multi-select.
- **Components**: Role dropdown, channel multi-select search, invite button
- **States**: Guest role selected (shows channel selector), Sending, Success (confirmation with channels listed), Error

**PV Walkthrough**:

```
PV-008: Riley onboards Drew to a project with exactly the right channel access
Context: Drew starts tomorrow. Riley needs Drew to have access to exactly
         #project-aurora and #project-aurora-design. Absolutely not #engineering.

Step 1: Riley sends the invite with Guest role and two channels. Can the persona:
  - Select exactly those two channels without ambiguity about what Drew will see?
  - Confirm the invite was sent with a clear summary of Drew's access?

Step 2: Riley verifies Drew's access after Drew logs in. Does the persona:
  - See a way to review Drew's channel access from Team Settings?
  - Confirm #engineering is not in Drew's channel list?

Step 3: Drew logs in. Does Drew:
  - See only the two specified channels?
  - Land on #project-aurora (or a welcome screen) — not a general workspace overview?

Success metric: Drew sees exactly two channels upon first login and cannot
access any others — confirmed without Drew or Riley experiencing any errors.

RBAC verification:
  - Drew (Guest) CANNOT access /team/channels/engineering — verify HTTP 403
  - Drew CANNOT search user directory — verify empty results + HTTP 403
  - Drew CAN DM Jamie (shared channel member) — verify DM creation succeeds
  - Drew CANNOT DM Morgan (not a shared channel member) — verify HTTP 403
```

**Related Stories**: US-CHN-002, US-ADM-001

---

## Epic: Data Retention and Compliance

---

### US-RET-001: Configure Global Data Retention Policy

**As a** Morgan (IT/Security System Admin — PER-002)
**Role/Permissions**: System Admin only. Per BR-012, per-channel retention requires Enterprise; global retention available on all editions.
**I want to** configure a global retention policy that automatically purges messages and files after a specified number of days
**So that** the company meets its regulatory data retention obligations without manual cleanup

**Real Why**:
> Morgan's company has a 7-year data retention requirement for legal communications but a 90-day requirement for general chat. Without automated retention, data accumulates indefinitely and compliance is achieved by hope. Manual cleanup at audit time is not acceptable.

**Current Workaround**:
> On Slack (SaaS): managed by Slack. On self-hosted Mattermost without retention configured: data never purges. Compliance is theoretical, not enforced.

**Success Metric**:
> Global retention policy is configured, saved, and verifiable in the admin console. First automated purge runs at the next scheduled time and removes all messages/files older than the configured threshold, except pinned posts (BR-011, v10.10+).

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — configure global retention
GIVEN Morgan is logged in as System Admin
WHEN Morgan navigates to Admin Console > Compliance > Data Retention Policy
AND sets global message retention to 365 days and file retention to 365 days
AND clicks Save
THEN the policy is saved and immediately displayed in the admin console
AND a confirmation: "Data retention policy saved. Purge will run at the next scheduled time."
AND the next scheduled purge time is displayed (e.g., "Next purge: 2026-03-29 at 02:00 UTC")

# Happy path — pinned posts are preserved (BR-011, v10.10+)
GIVEN a global retention policy of 90 days is configured
AND a post pinned 200 days ago exists in #engineering
WHEN the retention purge runs
THEN the pinned post is NOT deleted
AND other unpinned posts older than 90 days ARE deleted
AND the post count reduction is reflected in the admin console purge log

# Happy path — attempt to configure per-channel retention on Enterprise
GIVEN Morgan's deployment is on Enterprise edition (BR-012)
WHEN Morgan navigates to Admin Console > Compliance > Channel-Specific Retention
AND sets a 30-day retention policy for #sales-data channel
THEN the channel-specific policy is saved and takes precedence over the global policy for that channel

# Error path — attempt per-channel retention on Professional edition
GIVEN Morgan's deployment is on Professional edition (not Enterprise)
WHEN Morgan navigates to Admin Console > Compliance
THEN the "Channel-Specific Retention" section is absent from the UI
AND if accessed via direct URL, the page shows: "Per-channel retention policies require the Enterprise edition."
AND a POST to /api/v4/data_retention/custom_policies returns HTTP 501:
  { "id": "ent.data_retention.custom_policy.license_missing.app_error",
    "message": "Per-channel retention policies require the Enterprise edition." }

# Edge case — verifying purge actually ran
GIVEN global retention is set to 30 days and the purge has run
WHEN Morgan checks the Compliance > Data Retention Audit Log
THEN the log shows: date/time of purge, number of messages deleted, number of files deleted, and whether any errors occurred
AND pinned post count is shown separately ("N pinned posts preserved")

# Edge case — retention policy with 0 days (immediate purge)
GIVEN Morgan attempts to set retention to 0 days
THEN the input field shows: "Minimum retention period is 1 day." (BR-012)
AND the Save button is disabled until a value ≥ 1 is entered
```

**Business Rules Applied**:
- BR-011: Global retention purges messages/files after configured days. Pinned posts preserved regardless of age (v10.10+).
- BR-012: Per-channel/team retention is Enterprise only. Not available in Professional or below. → HTTP 501 on non-Enterprise.

**PV Walkthrough**:

```
PV-009: Morgan configures retention before a compliance audit
Context: Auditors arrive in 2 weeks. Morgan needs to demonstrate that the company's
         90-day general chat retention policy is actually enforced, not just documented.

Step 1: Morgan opens Admin Console > Compliance > Data Retention. Can the persona:
  - See the current retention setting (or that none is set)?
  - Set 90-day global retention and save in under 2 minutes?
  - See when the next purge will run?

Step 2: Morgan reviews what will be preserved. Does the persona:
  - See a clear distinction between purged (standard messages) and preserved (pinned posts)?
  - Access the audit log showing the last purge details?

Step 3: Auditor asks: "Show me that old messages are actually being deleted."
Does Morgan:
  - Have a purge log with timestamps and counts to show the auditor?
  - Have a clear way to trigger a manual purge or demonstrate the schedule?

Success metric: Morgan can demonstrate an enforced, logged retention policy
to an auditor in under 5 minutes.

RBAC verification:
  - Morgan (System Admin) CAN configure global retention — verify save succeeds
  - Per-channel retention on Professional returns HTTP 501 — verify error message
  - Pinned posts are excluded from purge — verify in purge audit log
```

**Related Stories**: US-ADM-002

---

## Epic: Administration

---

### US-ADM-001: Manage User Accounts in Bulk

**As a** Morgan (IT/Security System Admin — PER-002)
**Role/Permissions**: System Admin. Can create, deactivate, and modify any user account.
**I want to** deactivate multiple user accounts at once after an employee offboarding event
**So that** former employees lose access immediately and the action is auditable

**Real Why**:
> When a team of 8 contractors finishes an engagement on Friday, Morgan needs all 8 accounts deactivated by end of business. One-at-a-time deactivation is 8 separate admin console operations with risk of missing one. A missed deactivation is a security gap.

**Current Workaround**:
> Manual one-by-one deactivation in the admin console. ~15% error rate (someone missed) per Morgan's own incident review.

**Success Metric**:
> Bulk deactivate 8 users completes in <30 seconds with a clear per-user success/failure confirmation. Zero missed deactivations.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — bulk deactivate
GIVEN Morgan is in Admin Console > User Management
WHEN Morgan searches for guest accounts on #project-aurora (contractor group)
AND selects all 8 using "Select All" in filtered results
AND clicks Deactivate Selected
THEN all 8 accounts are deactivated via POST /api/v4/users/deactivate (batch)
AND the operation completes in <30 seconds
AND a summary shows: "8 users deactivated successfully"
AND each deactivated user's active sessions are terminated immediately (JWT invalidated)

# Happy path — deactivation terminates active sessions
GIVEN Drew (PER-004) is logged in when Morgan deactivates their account
WHEN Morgan deactivates Drew's account
THEN Drew's current session is terminated within 60 seconds (next API call returns HTTP 401)
AND Drew sees: "Your session has expired. Please log in." on their next action

# Error path — attempting to deactivate your own account
GIVEN Morgan is logged in as System Admin
WHEN Morgan attempts to deactivate their own account (either via UI or API)
THEN the UI disables the deactivation option for the current user
AND an API call to deactivate self returns HTTP 400: "You cannot deactivate your own account."

# Error path — bulk operation partial failure
GIVEN one of the 8 users has already been deactivated by a colleague
WHEN Morgan's bulk deactivation includes that already-deactivated user
THEN the remaining 7 are deactivated successfully
AND the summary shows: "7 users deactivated. 1 already inactive (skipped)."
AND an HTTP 400 for the already-deactivated user does NOT cause the batch to fail

# Edge case — LDAP sync re-activates a deactivated user
GIVEN Drew's account was manually deactivated by Morgan
WHEN LDAP sync runs and Drew's account is still active in LDAP
THEN system behavior depends on LDAP sync configuration:
  - If "Sync deactivations from LDAP" is enabled: Drew remains deactivated (LDAP source of truth)
  - If not enabled: LDAP sync does NOT re-activate manually deactivated accounts
AND the LDAP sync log records: "User drew@contractor.com: deactivation preserved (manual override)"
```

**Business Rules Applied**:
- BR-002: Enterprise supports 200,000+ concurrent users; bulk operations must scale accordingly
- BR-013: PostgreSQL required for v11+; bulk operations rely on database transaction integrity

**PV Walkthrough**:

```
PV-010: Morgan offboards a contractor team on their last day
Context: 8 contractors' engagement ends today at 5pm. Morgan's security policy requires
         all accounts deactivated within 1 hour of engagement end.

Step 1: Morgan filters users by guest role and project team. Can the persona:
  - See all 8 contractors in one filtered view?
  - Select all 8 with a single "Select All" action?

Step 2: Morgan deactivates all 8. Does the persona:
  - Complete the operation in <30 seconds?
  - See a success confirmation listing all 8 by name?

Step 3: Morgan verifies Drew cannot log in. Does this lead to:
  - Drew's account being inaccessible?
  - The audit log showing Morgan's deactivation action with a timestamp?

Success metric: Morgan can offboard 8 users in <2 minutes with a timestamped
audit trail and zero active sessions remaining for any of the 8.

RBAC verification:
  - Morgan (System Admin) CAN bulk deactivate — verify operation succeeds
  - Morgan CANNOT deactivate their own account — verify HTTP 400
  - Deactivated users receive HTTP 401 on next API call — verify session termination
```

**Related Stories**: US-GST-001

---

## Story Status Summary

| ID | Title | Priority | Status |
|----|-------|----------|--------|
| US-MSG-001 | Send a Message to a Channel | P1 | Not Started |
| US-MSG-002 | Search Message History | P1 | Not Started |
| US-THR-001 | Follow a Thread Without Replying | P2 | Not Started |
| US-MSG-003 | Schedule a Post for Future Delivery | P2 | Not Started |
| US-CHN-001 | Create a Channel | P1 | Not Started |
| US-CHN-002 | Invite Members to a Channel | P1 | Not Started |
| US-CHN-003 | Archive a Channel | P2 | Not Started |
| US-GST-001 | Onboard a Guest to Specific Channels | P1 | Not Started |
| US-RET-001 | Configure Global Data Retention Policy | P1 | Not Started |
| US-ADM-001 | Manage User Accounts in Bulk | P1 | Not Started |

---

## Definition of Done

A story is complete when:

- [ ] All acceptance criteria pass including error paths and edge cases
- [ ] HTTP status codes match those specified in acceptance criteria
- [ ] Business rules are enforced at the API level (not UI-only)
- [ ] RBAC verification steps in PV walkthroughs pass
- [ ] Performance SLAs met (message delivery <200ms, channel switch <500ms, search <2s per PER-001 thresholds)
- [ ] Code reviewed and merged
- [ ] Guest isolation verified at API level (not UI-only) per BR-004

---

## Related Documents

- [[personas]] — Persona definitions referenced in every story
- [[business_rules]] — BR-NNN rules applied in acceptance criteria
- [[workflows]] — Business workflows that generated these stories
- [[features]] — Detailed feature specs that implement these stories
