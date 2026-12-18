# SoundWave Music Streaming: Schema Design (MySQL 8.4)

Files: [sql/01_schema.sql](sql/01_schema.sql) (CREATE TABLE), [sql/02_seed.sql](sql/02_seed.sql) (sample data), [sql/03_queries.sql](sql/03_queries.sql) (queries a to f, output in [queries_output.txt](queries_output.txt)), [constraints_rejected_output.txt](constraints_rejected_output.txt) and [not_enforced_output.txt](not_enforced_output.txt) (constraint tests).

## 1. ERD

![ERD](diagrams/erd.png)

`1` and `N` show how many rows of that table take part in the line. Yellow tables are join tables that turn a many-to-many (`M:N`) into two one-to-many lines.

| Type | Relationship | Stored as |
|------|--------------|-----------|
| One-to-one (optional) | user – active subscription | `subscriptions.active_user_id`, UNIQUE (a user has at most one active subscription) |
| One-to-many | user – playlist; album – track; user – listening event; track – listening event; user – subscription; plan – subscription; subscription – payment | foreign key on the "many" side |
| Many-to-many | album – artist | join table `album_artists` |
| Many-to-many | track – artist | join table `track_artists` (adds `role`) |
| Many-to-many | track – genre | join table `track_genres` |
| Many-to-many | playlist – track | join table `playlist_tracks` (adds `position`) |
| Many-to-many | user – track (saved) | join table `saved_tracks` |
| Many-to-many | user – artist (follows) | join table `artist_follows` |

## 2. Data dictionary

Ids are `BIGINT UNSIGNED AUTO_INCREMENT` unless noted. Money is `DECIMAL(10,2)`, in PKR. NN = NOT NULL.

**users**: `id` PK · `email` VARCHAR(190) NN UQ · `display_name` NN · `password_hash` VARCHAR(255) NN · `created_at` NN default now · `deleted_at` nullable

**artists**: `id` PK · `name` VARCHAR(150) NN UQ · `bio` nullable · `is_active` NN default 1

**albums**: `id` PK · `title` NN · `album_type` ENUM(album, ep, single) NN · `release_date` NN · `cover_art_url` nullable · `is_active` NN default 1

**album_artists**: PK (`album_id`, `artist_id`) · `position` NN

**tracks**: `id` PK · `album_id` FK NN · `track_number` NN, UQ with `album_id` · `title` NN · `duration_seconds` NN > 0 · `release_date` NN · `is_active` NN default 1

**track_artists**: PK (`track_id`, `artist_id`) · `role` ENUM(primary, featured) NN · `position` NN

**genres**: `id` SMALLINT PK · `name` NN UQ

**track_genres**: PK (`track_id`, `genre_id`)

**playlists**: `id` PK · `user_id` FK NN · `name` NN · `description` nullable · `visibility` ENUM(public, private) NN default private · `created_at` NN default now

**playlist_tracks**: PK (`playlist_id`, `track_id`) · `position` NN > 0, UQ with `playlist_id` · `added_at` NN default now

**saved_tracks**: PK (`user_id`, `track_id`) · `saved_at` NN default now

**artist_follows**: PK (`user_id`, `artist_id`) · `followed_at` NN default now

**listening_events**: `id` PK · `user_id` FK NN · `track_id` FK NN · `started_at` DATETIME NN · `seconds_listened` NN · `source` ENUM(playlist, album, search, library) NN

**plans**: `id` TINYINT PK · `code` NN UQ · `name` NN · `monthly_price` NN ≥ 0 · `is_premium` BOOLEAN NN (a free plan must cost 0)

**subscriptions**: `id` PK · `user_id` FK NN · `plan_id` FK NN · `start_date` NN · `end_date` nullable · `status` ENUM(active, cancelled, expired) NN · `active_user_id` generated, UQ

**payments**: `id` PK · `subscription_id` FK NN · `billing_period_start`, `billing_period_end` NN, UQ with `subscription_id` on the start · `amount` NN > 0 · `method` ENUM(card, bank_transfer, wallet) NN · `status` ENUM(pending, succeeded, failed) NN · `paid_at` nullable (set exactly when status = succeeded) · `provider_reference` nullable

## 3. Key design decisions

1. **A single is an album row** with `album_type = 'single'`, so every track belongs to exactly one album. A track cannot sit on two albums.
2. **Contributors sit on both albums and tracks** (`album_artists`, `track_artists`) because the two lists can differ, for example a collaboration album with one solo track.
3. **Playlist order uses a unique `position`, with gaps allowed.** Removing a track deletes its row and leaves a gap. Nothing is renumbered, and the order stays correct (tested).
4. **Listening history is one row per play** in `listening_events`. The `source` column records where the play came from, as the brief asks.
5. **Free is a plan too.** Every user gets a free subscription row at signup. Upgrading ends it and starts a premium one, so the plan history is complete.
6. **One active subscription per user** is enforced by a unique key on a generated column that equals `user_id` only while the status is `active`.
7. **Payments point straight at a subscription**, with the billing period. A unique key stops a second charge for the same month. No card data is stored, only the gateway reference.

## 4. Normalization (up to 3NF)

- **1NF:** every column is a single value. Artists on a track, tracks on a playlist and plays by a user are rows, not lists.
- **2NF:** in the join tables, `role`, `position` and `added_at` depend on the whole key (this artist on this track, this track in this playlist).
- **3NF:** each fact lives in one place: plan price in `plans`, artist name in `artists`, album details in `albums`. Nothing is derived and stored twice.

Deliberate choice: `payments.amount` is stored even though `plans.monthly_price` exists, because the amount actually charged can differ from the current price later.

## 5. Indexes

Primary, unique and foreign keys are indexed automatically. Added for the main lookups:

| Index | For |
|-------|-----|
| `users (email)` UNIQUE | login by email |
| `playlist_tracks (playlist_id, position)` UNIQUE | reading a playlist in order (query a) |
| `track_artists (artist_id, track_id)`, `album_artists (artist_id)` | an artist's tracks and albums (query b) |
| `listening_events (user_id, started_at)` | a user's history (query c) |
| `listening_events (track_id, started_at)` | most played in a date range (query d) |
| `artist_follows (artist_id, user_id)` | followers of an artist (query e) |
| `subscriptions (plan_id, status)` | active premium subscribers (query f) |
| `subscriptions (user_id, start_date)` | a user's subscription history |

Query (d) uses a date range, not `DATE()`, so the index can be used. I did not measure speed-ups: with this few rows MySQL scans the tables whatever indexes exist.

## 6. Delete strategy

History is never erased.

- **Users** are never hard-deleted. They are marked with `deleted_at` and their email is anonymised, so listening and payment history stay.
- **Artists, albums and tracks** are retired with `is_active = 0`.
- Foreign keys into history (`listening_events`, `subscriptions`, `payments`, `saved_tracks`, `artist_follows`) are `RESTRICT`. Deleting a track, artist or user with history fails (tested).
- `playlist_tracks` cascades from `playlists`; `track_artists`, `track_genres` and `album_artists` cascade from the track or album.
- Unsaving a track or unfollowing an artist deletes only that join row.

## 7. Rules the database enforces, and rules it does not

**Enforced:** unique email; unique artist profile; positive durations and payments; a track only once per playlist and unique positions; one save and one follow per user and item; one active subscription per user; end date not before start date; a free plan costs 0; a succeeded payment has a payment date; one payment per billing period; history cannot be deleted. I ran 28 invalid statements and all 28 were rejected ([constraints_rejected_output.txt](constraints_rejected_output.txt)).

**Not enforced: needs application or transaction logic.** A `CHECK` sees only one row, so the database accepted these in testing ([not_enforced_output.txt](not_enforced_output.txt)):

| Rule | What the application must do |
|------|------------------------------|
| No overlapping subscription date ranges | In one transaction: lock the user row, check for an overlapping range, then insert. Tested: the guarded insert adds 0 rows when a range overlaps. |
| Payment amount equals the plan price | Compute the amount from the plan when creating the payment. |
| An album has at least one track; a track has at least one artist | Create them together in one transaction. |
| Private playlists are visible only to their owner | Check `visibility` and the owner on every read. |

Also application-side: allowed status changes, creating the free subscription at signup, and hiding rows where `is_active = 0`.

## 8. Sample data

3 users, 4 artists, 3 albums (one single), 6 tracks, 4 genres, 2 playlists, 9 listening events, 2 plans, 5 subscriptions, 3 payments.

| Scenario | Data |
|----------|------|
| Example workflow | Ali registers as ali@example.com on the free plan, follows Nova Rae and Mira Sol, and makes the public playlist Workout Mix with 3 tracks. "Run It Up" features two artists and is on the album City Pulse. He plays it from the playlist, then again from the album: two separate events. On 10 December he upgrades to Premium Monthly and pays 599 by card. |
| User with no premium | Sara: free plan only. |
| Track with several artists | "Run It Up" (Nova Rae, featuring Zain Kareem); "Lantern Streets" (The Lahore Lights, featuring Nova Rae). |
| Repeated listening events | Ali plays "Run It Up" twice. Sara plays "Golden Hour" twice. |
| Extra | Usman: premium, one payment succeeded and the next one pending. |

## 9. Queries

| | Query | Result |
|--|-------|--------|
| (a) | Ali's playlists and ordered tracks | Workout Mix: Run It Up, Sunrise Sprint, Night Drive |
| (b) | Nova Rae's albums and tracks | City Pulse (3 tracks) and Golden Hour (2 tracks), with her role on each |
| (c) | Ali's listening history | 3 events, newest first, with artists, album and source |
| (d) | Most played, 1 to 7 December | Run It Up 4, Golden Hour 2, Lantern Streets 1, Sunrise Sprint 1 |
| (e) | Followers of Nova Rae | Ali and Sara |
| (f) | Active premium subscribers | Usman and Ali |

(a), (c) and (d) build the artist list with a subquery, because joining the artists directly would repeat each track once per artist. (b) also finds tracks credited to the artist on albums that are not hers.
