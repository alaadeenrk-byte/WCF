---
name: outreach
description: Use this skill for Schedule 2 (WhatsApp Send), for auto-sending via Gmail for email-routed writers, and for drafting (not sending) social DM and Twitter/X messages that get handed to the operator via Telegram. Governs message composition, the Cold Outreach Doctrine (no pitch in first message, no links, short and question-ended), follow-up cadence, and logging every send/draft to the conversations table.
---

# Skill: Outreach

Used by Schedule 2 (WhatsApp Send), and by Schedule 1 when composing
messages for `email` (auto-sent), `social_dm`, and `twitter_dm` (drafted
for manual send) routed writers. Governs message composition and sending
discipline.

## What actually gets auto-sent vs. manually sent — read this first
- **`whatsapp`** — auto-sent by the agent via the WhatsApp MCP.
- **`email`** — auto-sent by the agent via the Gmail MCP (a real,
  legitimate send API with no restriction on messaging new contacts).
- **`social_dm`** (Facebook/Instagram/TikTok/LinkedIn) — **never
  auto-sent.** No tool available can message a stranger on these
  platforms (confirmed: `social-gateway` only posts to/reads your own
  accounts; the official APIs don't permit cold messaging third
  parties). The agent drafts the message and hands it to the operator
  via Telegram for a manual, one-tap send.
- **`twitter_dm`** — same as `social_dm`: **never auto-sent**, drafted
  only, for the same reason (no send tool or compliant API exists).

## Tools to use
- WhatsApp MCP — for `contact_channel_used = whatsapp` (auto-send).
- Gmail MCP — for `contact_channel_used = email` (auto-send).
- SQLite — to log every send or draft in `conversations`.
- Telegram MCP — to deliver drafted `social_dm`/`twitter_dm` messages to
  the operator (see instructions.md Telegram Report Formatting for the
  exact message template).

## Before writing any message
Pull the writer's row and any known specifics: name, works, platform,
country. Never draft or send a message without at least one genuine,
specific reference point about that person.

## WhatsApp messages (warm channel, auto-sent)
- Open with the specific reference (a book title, a recent post, an
  achievement).
- May reference the offer more directly than cold channels, but still
  leads with genuine interest, not a pitch.
- Keep it short — 3-5 lines max.
- Arabic fusha by default unless context clearly suggests otherwise.
- End with a question or soft invitation to reply, not a hard CTA.

## Cold channel messages (email auto-sent; social DM / Twitter drafted
for manual send) — apply the Cold Outreach Doctrine strictly in all
cases:
1. First message = observation only. No mention of "offer," "service,"
   "website," or price.
2. No links, no attachments in the first message.
3. 2-3 lines maximum.
4. End with a low-friction question (e.g. "Are you still publishing
   regularly?" / "هل ما زلت تنشر/ين بانتظام؟").
5. Do not introduce the offer until the writer has replied at least once.
6. Email-specific: write a precise, non-salesy subject line (e.g. their
   book title, not "عرض خاص" or anything sales-flagged). Keep signature
   minimal — name and one line of context, no heavy branding.
7. Social DM / Twitter-specific: match platform tone — slightly more
   casual than email, still concise. Twitter/X in particular should be
   even shorter than the 2-3 line max where possible — DMs from
   strangers get reported fastest there.

## Follow-up cadence
- **WhatsApp/email (auto-sent):** No reply after 3-5 days -> agent sends
  exactly one gentle follow-up automatically, referencing the first
  message lightly, still no pitch, still no link. No reply to the
  follow-up -> stop permanently, set `status` appropriately.
- **social_dm/twitter_dm (manually sent):** The agent cannot know if/when
  the operator actually sent the drafted message, so it cannot run an
  automated follow-up cadence for these. Schedule 3 should instead
  periodically remind the operator via Telegram about any `social_dm`/
  `twitter_dm` lead that's been sitting in `discovered` status for
  several days without an update, so the operator can follow up manually
  or mark it as sent/declined. See conversation-analysis.md.
- No reply to a WhatsApp/email follow-up -> flag as candidate for
  cold-call escalation only if the original channel was WhatsApp (see
  conversation-analysis.md).

## After the writer replies
- Once any reply is received (even neutral), update `conversations` with
  `response_received = 1`, `response_at`, and `response_time_minutes`.
- **Stop all further automated messaging** on that writer. Hand the
  conversation to the operator. Set `status = 'replied'`.
- Send a Telegram notification that this writer is ready for the operator
  to take over manually -- include the writer's name, channel, and their
  reply text (for WhatsApp/email, where the agent can see replies
  directly; for social_dm/twitter_dm, the operator will typically report
  this themselves since the agent has no visibility into a manually-sent
  DM's replies).

## Logging every send or draft
For every WhatsApp/email message actually sent, insert a row into
`conversations`: `writer_id`, `channel`, `message_sent`, `sent_at`,
`outcome = 'pending'`.

For every `social_dm`/`twitter_dm` message drafted (not sent by the
agent), still insert a row into `conversations` with `outcome =
'pending'` and a note in `notes` clarifying it was drafted and handed to
the operator, not sent by the agent -- this keeps the record honest and
distinguishes "we don't know if this ever got sent" from "we confirmed
this was sent."

## Send failures
If a WhatsApp/email send fails (invalid number, platform error, blocked
account), log it in `notes`, do not retry automatically, and include it
in the Schedule 2 Telegram summary as a failure count.
