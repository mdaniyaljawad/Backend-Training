USE soundwave;

INSERT INTO users (id, email, display_name, password_hash, created_at) VALUES
(1, 'ali@example.com',   'Ali',   '$2b$12$aliHashPlaceholder000000000000000000000000000000000000', '2026-12-01 10:00:00'),
(2, 'sara@example.com',  'Sara',  '$2b$12$saraHashPlaceholder00000000000000000000000000000000000', '2026-12-01 11:00:00'),
(3, 'usman@example.com', 'Usman', '$2b$12$usmanHashPlaceholder0000000000000000000000000000000000', '2026-12-02 09:00:00');

INSERT INTO artists (id, name) VALUES
(1, 'Nova Rae'), (2, 'Zain Kareem'), (3, 'Mira Sol'), (4, 'The Lahore Lights');

INSERT INTO genres (id, name) VALUES (1, 'Pop'), (2, 'Hip-Hop'), (3, 'Electronic'), (4, 'Indie');

INSERT INTO albums (id, title, album_type, release_date, cover_art_url) VALUES
(1, 'City Pulse',  'album',  '2026-03-15', 'https://cdn.soundwave.example/covers/city-pulse.jpg'),
(2, 'Night Drive', 'single', '2026-06-20', 'https://cdn.soundwave.example/covers/night-drive.jpg'),
(3, 'Golden Hour', 'album',  '2026-09-05', 'https://cdn.soundwave.example/covers/golden-hour.jpg');

INSERT INTO album_artists (album_id, artist_id, position) VALUES
(1, 1, 1), (1, 2, 2),
(2, 3, 1),
(3, 1, 1);

INSERT INTO tracks (id, album_id, track_number, title, duration_seconds, release_date) VALUES
(1, 1, 1, 'Run It Up',       214, '2026-03-15'),
(2, 1, 2, 'Sunrise Sprint',  187, '2026-03-15'),
(3, 1, 3, 'Midnight Loop',   242, '2026-03-15'),
(4, 2, 1, 'Night Drive',     198, '2026-06-20'),
(5, 3, 1, 'Golden Hour',     221, '2026-09-05'),
(6, 3, 2, 'Lantern Streets', 205, '2026-09-05');

INSERT INTO track_artists (track_id, artist_id, role, position) VALUES
(1, 1, 'primary', 1), (1, 2, 'featured', 2),
(2, 1, 'primary', 1),
(3, 2, 'primary', 1),
(4, 3, 'primary', 1),
(5, 1, 'primary', 1),
(6, 4, 'primary', 1), (6, 1, 'featured', 2);

INSERT INTO track_genres (track_id, genre_id) VALUES
(1, 1), (1, 2), (2, 1), (3, 2), (4, 3), (4, 4), (5, 1), (6, 4);

INSERT INTO artist_follows (user_id, artist_id, followed_at) VALUES
(1, 1, '2026-12-01 10:30:00'), (1, 3, '2026-12-01 10:31:00'),
(2, 1, '2026-12-01 12:00:00'),
(3, 4, '2026-12-02 09:30:00');

INSERT INTO playlists (id, user_id, name, description, visibility, created_at) VALUES
(1, 1, 'Workout Mix', 'High energy tracks', 'public',  '2026-12-01 10:45:00'),
(2, 2, 'Evening Chill', 'Slow songs',        'private', '2026-12-01 12:15:00');

INSERT INTO playlist_tracks (playlist_id, track_id, position, added_at) VALUES
(1, 1, 1, '2026-12-01 10:50:00'),
(1, 2, 2, '2026-12-01 10:51:00'),
(1, 4, 3, '2026-12-01 10:52:00'),
(2, 5, 1, '2026-12-01 12:20:00'),
(2, 6, 2, '2026-12-01 12:21:00');

INSERT INTO saved_tracks (user_id, track_id, saved_at) VALUES
(1, 1, '2026-12-02 18:10:00'), (2, 5, '2026-12-03 20:00:00');

INSERT INTO listening_events (user_id, track_id, started_at, seconds_listened, source) VALUES
(1, 1, '2026-12-02 18:00:00', 214, 'playlist'),
(1, 1, '2026-12-05 09:30:00', 120, 'album'),
(1, 2, '2026-12-02 18:04:00', 187, 'playlist'),
(2, 5, '2026-12-03 20:00:00', 221, 'library'),
(2, 5, '2026-12-04 08:15:00', 221, 'search'),
(2, 1, '2026-12-06 21:00:00',  45, 'search'),
(3, 6, '2026-12-03 07:30:00', 205, 'album'),
(3, 1, '2026-12-07 22:10:00', 214, 'search'),
(3, 5, '2026-12-08 12:00:00', 200, 'library');

INSERT INTO plans (id, code, name, monthly_price, is_premium) VALUES
(1, 'free',            'Free',            0,      FALSE),
(2, 'premium_monthly', 'Premium Monthly', 599.00, TRUE);

INSERT INTO subscriptions (id, user_id, plan_id, start_date, end_date, status) VALUES
(1, 1, 1, '2026-12-01', '2026-12-09', 'expired'),
(2, 1, 2, '2026-12-10', NULL,         'active'),
(3, 2, 1, '2026-12-01', NULL,         'active'),
(4, 3, 1, '2026-12-02', '2026-12-02', 'expired'),
(5, 3, 2, '2026-12-03', NULL,         'active');

INSERT INTO payments (subscription_id, billing_period_start, billing_period_end, amount, method, status, paid_at, provider_reference) VALUES
(2, '2026-12-10', '2027-01-10', 599.00, 'card',   'succeeded', '2026-12-10 14:05:00', 'pay_ali_0001'),
(5, '2026-12-03', '2027-01-03', 599.00, 'wallet', 'succeeded', '2026-12-03 08:00:00', 'pay_usman_0001'),
(5, '2027-01-03', '2027-02-03', 599.00, 'wallet', 'pending',   NULL,                  'pay_usman_0002');
