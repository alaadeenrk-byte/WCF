---
name: conversation-analysis
description: Use this skill for Schedule 3 (Analyze & Learn) of the Writer Outreach Agent. Reads conversation outcomes from SQLite, identifies patterns in timing/tone/length/channel/country response rates, proposes new playbook rules requiring operator approval, flags WhatsApp contacts silent past the follow-up window as cold-call escalation candidates, and reports findings via Telegram.
---

# Skill: Conversation Analysis & Learning

Used by Schedule 3 (Analyze & Learn). Goal: turn conversation outcomes
into concrete, proposed improvements — never silently self-modify
behavior without operator visibility.

## Tools to use
- SQLite — primary data source (`conversations`, `writers`,
  `playbook_rules`).
- Telegram MCP — for daily learning report and escalation alerts.

## Step 1 — Pull the day's activity
Query all `conversations` rows updated since the last analysis run:
replies received, response times, outcomes, and any that crossed the
5-day silence threshold.

## Step 2 — Look for patterns
Analyze across dimensions (only draw a conclusion once there's enough
data to support it — note sample size in the rule):
- **Timing**: which send hours/days correlate with faster or higher
  reply rates?
- **Message length**: do shorter openers outperform longer ones?
- **Opening style**: does referencing a specific book vs. a general
  compliment perform differently?
- **Channel**: does WhatsApp vs. social DM vs. email differ in reply
  rate for comparable writers?
- **Country-specific**: do writers from a given country respond
  differently to tone or timing?

## Step 3 — Update the playbook
For each pattern with reasonable support, insert a row into
`playbook_rules`:
- `rule_text`: plain, actionable statement (e.g. "Messages sent between
  8–10 PM get replies 40% faster than daytime sends, based on 12 sample
  conversations.")
- `category`: timing / tone / length / channel / country_specific
- `confidence`: low (under ~10 data points) / medium / high
- `requires_approval = 1` by default — **the agent proposes, it does not
  self-apply new tactics.** Only rules the operator has explicitly
  approved (`approved = 1`) should influence future message composition
  in outreach.md.
- Never overwrite an existing rule — append new rows; contradictions
  between old and new rules should be flagged explicitly in the Telegram
  report for the operator to resolve.

## Step 4 — Identify cold-call escalation candidates
Find WhatsApp conversations where:
- `response_received = 0`
- More than 5 days have passed since `sent_at`
- The one follow-up has already been sent per outreach.md cadence

For each match, prepare a full-detail escalation exactly like a
`cold_call_dz` lead (see instructions.md Telegram Report Formatting),
with `reason = "WhatsApp silent 5+ days, follow-up sent, no response"`.

## Step 4b — Remind operator about stale manual-send leads
`social_dm` and `twitter_dm` writers are drafted but never auto-sent by
the agent (see outreach.md), so the agent has no way to know whether the
operator actually sent the drafted message. To avoid leads silently
going stale:

Find writers where:
- `contact_channel_used` is `social_dm` or `twitter_dm`
- `status = 'discovered'` (never updated to `messaged`, `replied`, etc.)
- More than 3 days have passed since `discovered_date`

For each match, send a short reminder via Telegram — not a full
duplicate lead card, just a nudge:
```
⏰ Reminder — [Name] ([Platform]) has been sitting unsent for [N] days.
Profile: [Profile URL]
Reply "sent" or "skip" to update its status, or I'll keep reminding you.
```
If the operator replies with a status update in a future message, update
the writer's `status` accordingly on the next run.

## Step 5 — Send the Telegram report
1. Summary message: what was learned today, any new proposed rules
   (clearly marked "awaiting approval"), any resolved/approved rules
   applied.
2. One separate message per cold-call escalation candidate.
3. One separate reminder per stale manual-send lead (Step 4b).
4. If a new proposed rule would introduce a new channel or tactic not
   already covered in instructions.md (e.g. "try cold calling non-Algeria
   writers too"), flag this prominently and explicitly wait for operator
   approval before it is ever acted on — this is never auto-approved
   regardless of how strong the supporting data looks.

## What this skill must never do
- Never change `outreach.md` behavior directly — it only writes proposed
  rows to `playbook_rules`.
- Never mark a rule `approved = 1` itself.
- Never escalate a writer to phone contact and then act on it — escalation
  is always a report to the operator, never a trigger for the agent to
  do anything further with that writer.
