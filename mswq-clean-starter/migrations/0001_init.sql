CREATE TABLE IF NOT EXISTS entries (
 id TEXT PRIMARY KEY,
 kind TEXT NOT NULL CHECK(kind IN ('note','link','file')),
 title TEXT NOT NULL,
 category TEXT NOT NULL DEFAULT '',
 body TEXT NOT NULL DEFAULT '',
 url TEXT NOT NULL DEFAULT '',
 object_key TEXT NOT NULL DEFAULT '',
 filename TEXT NOT NULL DEFAULT '',
 published INTEGER NOT NULL DEFAULT 0 CHECK(published IN (0,1)),
 created_at INTEGER NOT NULL,
 updated_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS entries_public ON entries(published,kind,updated_at);
CREATE TABLE IF NOT EXISTS sessions (hash TEXT PRIMARY KEY, expires INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS login_limits (window INTEGER PRIMARY KEY, attempts INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS used_codes (counter INTEGER PRIMARY KEY);
