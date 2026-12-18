USE soundwave;

-- a)
SELECT p.name AS playlist, p.visibility, pt.position, t.title AS track,
       (SELECT GROUP_CONCAT(a.name ORDER BY ta.position SEPARATOR ', ')
          FROM track_artists ta JOIN artists a ON a.id = ta.artist_id WHERE ta.track_id = t.id) AS artists,
       t.duration_seconds
FROM users u
JOIN playlists p       ON p.user_id = u.id
JOIN playlist_tracks pt ON pt.playlist_id = p.id
JOIN tracks t          ON t.id = pt.track_id
WHERE u.email = 'ali@example.com'
ORDER BY p.id, pt.position;

-- b)
SELECT al.title AS album, al.album_type, t.track_number, t.title AS track,
       (SELECT ta.role FROM track_artists ta WHERE ta.track_id = t.id AND ta.artist_id = ar.id) AS artist_role
FROM artists ar
JOIN albums al ON al.id IN (SELECT album_id FROM album_artists WHERE artist_id = ar.id)
               OR al.id IN (SELECT t2.album_id FROM tracks t2 JOIN track_artists ta2 ON ta2.track_id = t2.id
                            WHERE ta2.artist_id = ar.id)
LEFT JOIN tracks t ON t.album_id = al.id
WHERE ar.name = 'Nova Rae'
ORDER BY al.release_date, al.id, t.track_number;

-- c)
SELECT le.started_at, t.title AS track,
       (SELECT GROUP_CONCAT(a.name ORDER BY ta.position SEPARATOR ', ')
          FROM track_artists ta JOIN artists a ON a.id = ta.artist_id WHERE ta.track_id = t.id) AS artists,
       al.title AS album, le.source, le.seconds_listened
FROM users u
JOIN listening_events le ON le.user_id = u.id
JOIN tracks t            ON t.id = le.track_id
JOIN albums al           ON al.id = t.album_id
WHERE u.email = 'ali@example.com'
ORDER BY le.started_at DESC;

-- d)
SELECT t.id AS track_id, t.title AS track,
       (SELECT GROUP_CONCAT(a.name ORDER BY ta.position SEPARATOR ', ')
          FROM track_artists ta JOIN artists a ON a.id = ta.artist_id WHERE ta.track_id = t.id) AS artists,
       COUNT(*) AS plays
FROM listening_events le
JOIN tracks t ON t.id = le.track_id
WHERE le.started_at >= '2026-12-01' AND le.started_at < '2026-12-08'
GROUP BY t.id, t.title
ORDER BY plays DESC, t.title
LIMIT 5;

-- e)
SELECT u.id, u.display_name, u.email, af.followed_at
FROM artists ar
JOIN artist_follows af ON af.artist_id = ar.id
JOIN users u           ON u.id = af.user_id
WHERE ar.name = 'Nova Rae' AND u.deleted_at IS NULL
ORDER BY af.followed_at;

-- f)
SELECT u.id, u.display_name, u.email, p.name AS plan, s.start_date
FROM subscriptions s
JOIN users u ON u.id = s.user_id
JOIN plans p ON p.id = s.plan_id
WHERE s.status = 'active' AND p.is_premium AND u.deleted_at IS NULL
ORDER BY s.start_date;
