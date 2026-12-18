USE soundwave;
START TRANSACTION;

SELECT 'A. overlapping subscription dates: accepted by the database' AS test;
INSERT INTO subscriptions (user_id, plan_id, start_date, end_date, status) VALUES (1, 2, '2026-12-05', '2026-12-20', 'cancelled');
SELECT id, plan_id, start_date, end_date, status FROM subscriptions WHERE user_id = 1 ORDER BY start_date;

SELECT 'A. guarded insert checks for overlap first: 0 rows inserted' AS test;
INSERT INTO subscriptions (user_id, plan_id, start_date, end_date, status)
SELECT 1, 2, '2027-01-01', '2027-01-31', 'cancelled'
FROM users u
WHERE u.id = 1
  AND NOT EXISTS (SELECT 1 FROM subscriptions s
                  WHERE s.user_id = u.id
                    AND s.start_date <= '2027-01-31'
                    AND COALESCE(s.end_date, '9999-12-31') >= '2027-01-01');
SELECT ROW_COUNT() AS rows_inserted;

SELECT 'B. payment amount different from the plan price: accepted' AS test;
INSERT INTO payments (subscription_id, billing_period_start, billing_period_end, amount, method, status, paid_at)
VALUES (2, '2027-01-10', '2027-02-10', 1.00, 'card', 'succeeded', NOW());
SELECT p.amount, pl.monthly_price FROM payments p
JOIN subscriptions s ON s.id = p.subscription_id JOIN plans pl ON pl.id = s.plan_id
WHERE p.subscription_id = 2 ORDER BY p.billing_period_start;

SELECT 'C. album with no tracks and track with no artist: accepted' AS test;
INSERT INTO albums (title, release_date) VALUES ('Empty Album', '2026-12-01');
INSERT INTO tracks (album_id, track_number, title, duration_seconds, release_date) VALUES (3, 3, 'Uncredited Track', 100, '2026-12-01');
SELECT al.title, COUNT(t.id) AS tracks FROM albums al LEFT JOIN tracks t ON t.album_id = al.id WHERE al.title = 'Empty Album' GROUP BY al.id;
SELECT t.title, COUNT(ta.artist_id) AS artists FROM tracks t LEFT JOIN track_artists ta ON ta.track_id = t.id WHERE t.title = 'Uncredited Track' GROUP BY t.id;

SELECT 'D. removing a playlist track leaves a gap; order is unchanged' AS test;
DELETE FROM playlist_tracks WHERE playlist_id = 1 AND track_id = 2;
SELECT track_id, position FROM playlist_tracks WHERE playlist_id = 1 ORDER BY position;

SELECT 'D. moving a track to the freed position works' AS test;
UPDATE playlist_tracks SET position = 2 WHERE playlist_id = 1 AND track_id = 4;
SELECT track_id, position FROM playlist_tracks WHERE playlist_id = 1 ORDER BY position;

ROLLBACK;
