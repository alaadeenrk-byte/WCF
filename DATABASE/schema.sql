-- Writer Outreach Agent — SQLite Schema
-- Run once to initialize the database: sqlite3 writers.db < schema.sql

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS writers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    country TEXT,
    works TEXT,                        -- known books/publications, free text
    platform_found TEXT,               -- where discovered (facebook, kdp, instagram, etc.)
    profile_url TEXT,
    whatsapp_number TEXT,
    phone_number TEXT,
    social_handle TEXT,
    email TEXT,
    contact_channel_used TEXT CHECK (contact_channel_used IN
        ('whatsapp','social_dm','cold_call_dz','email','twitter_dm')),
    status TEXT DEFAULT 'discovered' CHECK (status IN
        ('discovered','messaged','replied','closed','dead')),
    discovered_date TEXT DEFAULT (date('now')),
    notes TEXT
);

CREATE TABLE IF NOT EXISTS conversations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    writer_id INTEGER NOT NULL REFERENCES writers(id) ON DELETE CASCADE,
    channel TEXT CHECK (channel IN ('whatsapp','social_dm','email','twitter_dm')),
    message_sent TEXT,
    sent_at TEXT,
    response_received INTEGER DEFAULT 0,
    response_at TEXT,
    response_time_minutes INTEGER,
    outcome TEXT DEFAULT 'pending' CHECK (outcome IN
        ('pending','replied_positive','replied_neutral','replied_negative',
         'no_response','deal_closed')),
    notes TEXT
);

CREATE TABLE IF NOT EXISTS playbook_rules (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    rule_text TEXT NOT NULL,
    category TEXT CHECK (category IN
        ('timing','tone','length','channel','country_specific')),
    date_learned TEXT DEFAULT (date('now')),
    confidence TEXT CHECK (confidence IN ('low','medium','high')),
    requires_approval INTEGER DEFAULT 1,
    approved INTEGER DEFAULT 0,
    source_note TEXT
);

-- Helpful indexes for daily schedule queries
CREATE INDEX IF NOT EXISTS idx_writers_status ON writers(status);
CREATE INDEX IF NOT EXISTS idx_writers_channel ON writers(contact_channel_used);
CREATE INDEX IF NOT EXISTS idx_writers_country ON writers(country);
CREATE INDEX IF NOT EXISTS idx_conversations_writer ON conversations(writer_id);
CREATE INDEX IF NOT EXISTS idx_conversations_outcome ON conversations(outcome);

-- ─────────────────────────────────────────────
-- Common queries each schedule will run
-- ─────────────────────────────────────────────

-- Schedule 2 (WhatsApp Send): writers ready to message
-- SELECT * FROM writers
-- WHERE status = 'discovered' AND contact_channel_used = 'whatsapp';

-- Schedule 3 (Analyze): conversations awaiting outcome update
-- SELECT c.*, w.name, w.country FROM conversations c
-- JOIN writers w ON w.id = c.writer_id
-- WHERE c.outcome = 'pending';

-- Schedule 3 (Analyze): WhatsApp contacts silent past follow-up window (5 days)
-- SELECT w.* FROM writers w
-- JOIN conversations c ON c.writer_id = w.id
-- WHERE c.channel = 'whatsapp' AND c.response_received = 0
--   AND julianday('now') - julianday(c.sent_at) > 5;

-- Duplicate check before inserting a newly discovered writer
-- SELECT id FROM writers WHERE profile_url = ? OR whatsapp_number = ? OR phone_number = ?;
