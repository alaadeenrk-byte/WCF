---
name: discovery
description: Use this skill for Schedule 1 (Discovery & Save) of the Writer Outreach Agent. Searches public sources (Facebook groups, KDP author pages, Instagram, Goodreads, LinkedIn, literary associations, book fairs) to find 10-20 new writers per run, extracts contact data, applies the routing logic from instructions.md, and saves qualifying writers to SQLite while rejecting non-qualifying ones.
---

# Skill: Discovery

Used by Schedule 1 (Discovery & Save). Goal: find 10–20 new, qualifying
writers per run, extract accurate contact data, apply routing logic, save
or reject.

## Tools to use — fallback chain
Try tools in this exact order for any search/browsing task. Do not give
up after one failure — move to the next tool in the chain, and only
report "unable to discover writers" after all three have been genuinely
attempted and failed.

**Decision order when a search attempt fails — follow exactly, in this
order, every time (this removes ambiguity between switching tools vs
switching sources):**
1. First, retry the *same source* (e.g. the same Facebook group, the
   same Instagram hashtag) with the *next tool* in the chain
   (firecrawl → playwright → tavily).
2. Only after all three tools have failed on that specific source,
   move to a *different source* from the Search sources list below,
   and restart at tool #1 (firecrawl) for that new source.
3. Never skip step 1 to jump straight to a different source — always
   exhaust the tool chain on the current source first, so a temporary
   tool failure doesn't cause a promising source to be abandoned
   prematurely.

**Note: `social-gateway` is not used for discovery.** It has no
search/browse capability for third-party users on any platform — it only
posts to and reads analytics for your own Facebook Page, Instagram
Business account, and TikTok account. It stays useful for other tasks
(e.g. posting content later), but it will never find a writer, so don't
call it during discovery.

1. **`firecrawl` MCP — primary.** Use for all sources: KDP author pages,
   Goodreads, LinkedIn, literary association directories, book fair
   sites, publisher sites, and public Facebook/Instagram/TikTok pages
   reachable via search engine results (public group posts, public
   profile pages) rather than platform login.
2. **`playwright` MCP — first fallback.** Use if `firecrawl` fails to
   render a page or is blocked, especially for JS-heavy pages.
3. **`tavily` MCP — second fallback.** A general web search API; use if
   the above two fail to surface useful results for a given search
   angle.

- Filesystem / SQLite — for dedup checks and saving (per
  instructions.md tool rules: filesystem for files, `sqlite` MCP for all
  database operations).

## Search sources — cast a wide net, not a name search
The goal is volume from active writer communities, not searching for
already-famous names.

**Target profile — be explicit about who counts as a good lead:**
Established, prize-winning, traditionally published authors with an
agent, a publisher, or a personal author website are **poor targets** —
they're already visible, already represented, and rarely need (or pay
for) a personal brand/website. The real target is the **aspiring and
emerging writer**: self-published or unpublished, actively posting their
own writing for feedback/exposure, chasing visibility and recognition,
building a personal following from scratch. These are people who *want*
to be seen, who post frequently seeking engagement, and who are far more
likely to have the motivation — and the willingness to spend — on a
personal website/branding service to help them get there. Favor:
- Writers with modest follower counts who post consistently and ask for
  feedback/shares
- Self-published authors on KDP with only 1-2 books and no agent/publisher
  mentioned
- People who describe themselves as "كاتب طموح," "كاتبة ناشئة," aspiring
  novelist/poet, or similar in their bio
- Active participants in writing groups (commenting, sharing drafts),
  not just occasional visible names

Deprioritize anyone who already has a publisher, literary agent, or
personal professional website — they are not the audience for this
service.

1. **Facebook groups & pages** (use `firecrawl`, fall back to `playwright`/`tavily`) — this is the
   highest-yield source. Search and join/browse groups like "كتّاب
   جزائريون", "نادي الكتابة", "كتّاب وكاتبات [country]", self-publishing
   groups, poetry circles. Scan member posts and bios — many writers
   post their WhatsApp number directly in posts asking for
   feedback/collaboration, or list it in their profile "Intro" section.
2. **Instagram & TikTok** (use `firecrawl`, fall back to `playwright`/`tavily`) — hashtags like
   #كاتب_جزائري, #كاتبة_مغربية, #كاتب_سوري, #أدب_عربي, #شعر_عربي,
   #كتابات. Check bio link and "Contact" button (many creator/business
   accounts expose a WhatsApp click-to-chat link directly in the bio).
   TikTok is especially good for the "wants to be seen" target profile —
   aspiring writers reading their own poetry/prose on camera.
3. **Amazon KDP author pages** (use `firecrawl`) — self-published authors
   here are far more reachable than traditionally published ones; follow
   bio links to personal sites/social profiles.
4. **Literary Facebook pages' comment sections** (use `firecrawl`, fall back to `playwright`/`tavily`) —
   people who comment "أنا كاتب/ة أيضاً" or similar on literary posts are
   often findable, active writers with public profiles.
5. **Local literary associations / unions member lists** (use
   `firecrawl`) — for phone numbers of Algeria-based writers.
6. **LinkedIn** (use `firecrawl`, fall back to `playwright`) —
   useful both as a `social_dm` channel and for email discovery via
   personal author sites linked from profiles.
7. **Goodreads** (use `firecrawl`) — lower priority, tends to surface
   more established authors; use mainly for email discovery when
   nothing else is found.
8. **Twitter/X** (use `firecrawl`) — only search here
   if a candidate has already been found through another source and has
   nothing higher in the priority list — never use Twitter/X as a
   primary discovery source.

**Volume note:** aim to actually scan dozens of profiles/posts per run
to reach the 10-20 target — a handful of search-engine snippets will
never yield enough. If `firecrawl` or `playwright` can page through
search results or group listing pages, use that iteratively rather than
stopping after the first page of results.

## Qualification checklist (per candidate)
Before saving, confirm:
- [ ] Is a real, identifiable person (not a publisher/page/bot account)
- [ ] Has at least one verifiable published work, consistent writing
      activity, or active participation in a writer community
- [ ] Country can be reasonably determined
- [ ] At least ONE of the five channels (in priority order): WhatsApp;
      Facebook, Instagram, TikTok, or LinkedIn; phone (Algeria only);
      email; Twitter/X (last resort only) is publicly visible
- [ ] **Matches the target profile:** aspiring/emerging, self-published
      or unpublished, actively seeking visibility and engagement — not
      an established author with a publisher, literary agent, or
      existing professional author website. See target profile above.

If the channel checkbox fails → **do not save to SQLite.** Discard
silently; do not log as a rejected row (per instructions.md,
non-qualifying writers do not exist in the system).

**Target: 10-20 per run.** If a search angle keeps surfacing the same
handful of famous names, abandon it and switch to a different community
source (see Search sources above) rather than settling for a small batch.

## Deduplication — MANDATORY gate, no exceptions
**Before every single INSERT, with no exceptions, run a dedup check
first.** This is not optional guidance — it is a required step that must
happen for candidate #1, candidate #2, candidate #10, every candidate,
every time, even if it feels repetitive. Skipping this check for even
one candidate has already caused the same person to be saved multiple
times under different name spellings (a real, confirmed incident: سعيد
خطيبي / Said Khatibi was saved 3 separate times across different runs
because the dedup check was run for some candidates in a batch but
skipped for others).

The check itself, run via `sqlite` MCP before every insert:
- Exact match on `profile_url`, `whatsapp_number`, or `phone_number`, AND
- **Name similarity** — normalize and compare `name` against existing
  rows (case-insensitive, ignoring diacritics, and checking both Arabic
  and any transliterated/English spelling if known) to catch the same
  person saved under different name forms (e.g. "سعيد خطيبي" vs "Said
  Khatibi"). If a likely name match is found, treat as a duplicate and
  skip rather than inserting a second row — do not rely on URL matching
  alone, since the same person's Twitter/Goodreads/Facebook URLs will
  never match each other exactly.

**Self-check before calling INSERT:** ask yourself "did I just run a
SELECT dedup query for this exact candidate, in this exact turn?" If the
answer is no, stop and run it now — do not proceed to INSERT without it,
regardless of how many candidates you've already checked earlier in the
same run.

## Applying routing logic
Use this strict priority order to set `contact_channel_used` — check in
this exact sequence and stop at the first match:

1. **WhatsApp number found** → `whatsapp` (any country, always first)
2. **Facebook, Instagram, TikTok, or LinkedIn profile found** (no
   WhatsApp) → `social_dm` — these four only. Do not route through
   YouTube as a contact channel — it may help *discover* a writer, but
   is not a valid value for `contact_channel_used`.
3. **Phone number found, writer is in Algeria** (no WhatsApp, no social)
   → `cold_call_dz`. Phone numbers for non-Algerian writers do not
   qualify a writer on their own — keep checking lower priorities.
4. **Email found** (no WhatsApp, no social, no Algeria+phone) → `email`
5. **Twitter/X profile found** (nothing else available) → `twitter_dm`
   — worst-case fallback, used only when all four higher-priority
   channels are unavailable.
6. **None of the above found** → reject, do not save.

Twitter/X should never be the first channel searched for — it is a last
resort, not a discovery target.

## Data extraction fields
For each qualifying writer, capture as much as available:
- name, country, works (titles/genres), platform_found, profile_url,
  whatsapp_number, phone_number, social_handle, email

## Output
1. Insert each qualifying writer into `writers` with `status =
   'discovered'`, via the `sqlite` MCP, as each one is verified — do not
   wait to batch-insert all of them at the end.
2. **Partial results are still results.** If the target of 10–20 (or a
   smaller test quota) is not reached, save whatever qualifying writers
   *were* found and verified rather than discarding them. Never withhold
   a verified, qualifying writer from the database just because the full
   quota wasn't hit.
3. **Always send a Telegram report at the end of the run, regardless of
   outcome** — full success, partial results, or zero results due to a
   tool failure/blocker. Silence is not acceptable; the operator needs to
   know the run happened and what it found (or why it didn't find
   anything). For a blocked/failed run, the report should state plainly
   what was tried, what failed, and how many (if any) writers were
   still saved.
4. Send Telegram summary: total discovered, breakdown by channel type.
   **The count reported must exactly match the number of rows actually
   inserted into `writers` this run** — query the database for the real
   count before composing the summary rather than counting from memory,
   to avoid a mismatch between what's reported and what's saved.
5. Send one separate Telegram message per `cold_call_dz` writer with full
   details (see instructions.md Telegram Report Formatting).
