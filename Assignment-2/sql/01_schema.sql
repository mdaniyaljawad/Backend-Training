DROP DATABASE IF EXISTS soundwave;
CREATE DATABASE soundwave CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE soundwave;

CREATE TABLE users (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  email         VARCHAR(190)    NOT NULL,
  display_name  VARCHAR(100)    NOT NULL,
  password_hash VARCHAR(255)    NOT NULL,
  created_at    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at    TIMESTAMP       NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB;

CREATE TABLE artists (
  id        BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name      VARCHAR(150)    NOT NULL,
  bio       TEXT            NULL,
  is_active BOOLEAN         NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id),
  UNIQUE KEY uq_artists_name (name)
) ENGINE=InnoDB;

CREATE TABLE albums (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  title        VARCHAR(200)    NOT NULL,
  album_type   ENUM('album','ep','single') NOT NULL DEFAULT 'album',
  release_date DATE            NOT NULL,
  cover_art_url VARCHAR(500)   NULL,
  is_active    BOOLEAN         NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE album_artists (
  album_id  BIGINT UNSIGNED NOT NULL,
  artist_id BIGINT UNSIGNED NOT NULL,
  position  TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (album_id, artist_id),
  KEY ix_album_artists_artist (artist_id),
  CONSTRAINT fk_album_artists_album  FOREIGN KEY (album_id)  REFERENCES albums (id)  ON DELETE CASCADE,
  CONSTRAINT fk_album_artists_artist FOREIGN KEY (artist_id) REFERENCES artists (id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE tracks (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  album_id         BIGINT UNSIGNED NOT NULL,
  track_number     SMALLINT UNSIGNED NOT NULL,
  title            VARCHAR(200)    NOT NULL,
  duration_seconds INT UNSIGNED    NOT NULL,
  release_date     DATE            NOT NULL,
  is_active        BOOLEAN         NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id),
  UNIQUE KEY uq_tracks_album_number (album_id, track_number),
  CONSTRAINT fk_tracks_album FOREIGN KEY (album_id) REFERENCES albums (id) ON DELETE RESTRICT,
  CONSTRAINT ck_tracks_duration CHECK (duration_seconds > 0),
  CONSTRAINT ck_tracks_number   CHECK (track_number > 0)
) ENGINE=InnoDB;

CREATE TABLE track_artists (
  track_id  BIGINT UNSIGNED NOT NULL,
  artist_id BIGINT UNSIGNED NOT NULL,
  role      ENUM('primary','featured') NOT NULL DEFAULT 'primary',
  position  TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (track_id, artist_id),
  KEY ix_track_artists_artist (artist_id, track_id),
  CONSTRAINT fk_track_artists_track  FOREIGN KEY (track_id)  REFERENCES tracks (id)  ON DELETE CASCADE,
  CONSTRAINT fk_track_artists_artist FOREIGN KEY (artist_id) REFERENCES artists (id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE genres (
  id   SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(60)       NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_genres_name (name)
) ENGINE=InnoDB;

CREATE TABLE track_genres (
  track_id BIGINT UNSIGNED   NOT NULL,
  genre_id SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (track_id, genre_id),
  KEY ix_track_genres_genre (genre_id),
  CONSTRAINT fk_track_genres_track FOREIGN KEY (track_id) REFERENCES tracks (id) ON DELETE CASCADE,
  CONSTRAINT fk_track_genres_genre FOREIGN KEY (genre_id) REFERENCES genres (id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE playlists (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id     BIGINT UNSIGNED NOT NULL,
  name        VARCHAR(150)    NOT NULL,
  description VARCHAR(500)    NULL,
  visibility  ENUM('public','private') NOT NULL DEFAULT 'private',
  created_at  TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_playlists_user (user_id),
  CONSTRAINT fk_playlists_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE playlist_tracks (
  playlist_id BIGINT UNSIGNED NOT NULL,
  track_id    BIGINT UNSIGNED NOT NULL,
  position    INT UNSIGNED    NOT NULL,
  added_at    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (playlist_id, track_id),
  UNIQUE KEY uq_playlist_tracks_position (playlist_id, position),
  KEY ix_playlist_tracks_track (track_id),
  CONSTRAINT fk_playlist_tracks_playlist FOREIGN KEY (playlist_id) REFERENCES playlists (id) ON DELETE CASCADE,
  CONSTRAINT fk_playlist_tracks_track    FOREIGN KEY (track_id)    REFERENCES tracks (id)    ON DELETE RESTRICT,
  CONSTRAINT ck_playlist_tracks_position CHECK (position > 0)
) ENGINE=InnoDB;

CREATE TABLE saved_tracks (
  user_id  BIGINT UNSIGNED NOT NULL,
  track_id BIGINT UNSIGNED NOT NULL,
  saved_at TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, track_id),
  KEY ix_saved_tracks_track (track_id),
  CONSTRAINT fk_saved_tracks_user  FOREIGN KEY (user_id)  REFERENCES users (id)  ON DELETE RESTRICT,
  CONSTRAINT fk_saved_tracks_track FOREIGN KEY (track_id) REFERENCES tracks (id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE artist_follows (
  user_id     BIGINT UNSIGNED NOT NULL,
  artist_id   BIGINT UNSIGNED NOT NULL,
  followed_at TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, artist_id),
  KEY ix_artist_follows_artist (artist_id, user_id),
  CONSTRAINT fk_artist_follows_user   FOREIGN KEY (user_id)   REFERENCES users (id)   ON DELETE RESTRICT,
  CONSTRAINT fk_artist_follows_artist FOREIGN KEY (artist_id) REFERENCES artists (id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE listening_events (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id          BIGINT UNSIGNED NOT NULL,
  track_id         BIGINT UNSIGNED NOT NULL,
  started_at       DATETIME        NOT NULL,
  seconds_listened INT UNSIGNED    NOT NULL,
  source           ENUM('playlist','album','search','library') NOT NULL,
  PRIMARY KEY (id),
  KEY ix_listening_user_time (user_id, started_at),
  KEY ix_listening_track_time (track_id, started_at),
  CONSTRAINT fk_listening_user  FOREIGN KEY (user_id)  REFERENCES users (id)  ON DELETE RESTRICT,
  CONSTRAINT fk_listening_track FOREIGN KEY (track_id) REFERENCES tracks (id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE plans (
  id            TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code          VARCHAR(30)      NOT NULL,
  name          VARCHAR(60)      NOT NULL,
  monthly_price DECIMAL(10,2)    NOT NULL DEFAULT 0,
  is_premium    BOOLEAN          NOT NULL DEFAULT FALSE,
  PRIMARY KEY (id),
  UNIQUE KEY uq_plans_code (code),
  CONSTRAINT ck_plans_price CHECK (monthly_price >= 0),
  CONSTRAINT ck_plans_free_price CHECK (is_premium OR monthly_price = 0)
) ENGINE=InnoDB;

CREATE TABLE subscriptions (
  id             BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
  user_id        BIGINT UNSIGNED  NOT NULL,
  plan_id        TINYINT UNSIGNED NOT NULL,
  start_date     DATE             NOT NULL,
  end_date       DATE             NULL,
  status         ENUM('active','cancelled','expired') NOT NULL DEFAULT 'active',
  active_user_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(status = 'active', user_id, NULL)) VIRTUAL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_subscriptions_one_active (active_user_id),
  KEY ix_subscriptions_user_start (user_id, start_date),
  KEY ix_subscriptions_plan_status (plan_id, status),
  CONSTRAINT fk_subscriptions_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT,
  CONSTRAINT fk_subscriptions_plan FOREIGN KEY (plan_id) REFERENCES plans (id) ON DELETE RESTRICT,
  CONSTRAINT ck_subscriptions_dates  CHECK (end_date IS NULL OR end_date >= start_date),
  CONSTRAINT ck_subscriptions_ended  CHECK (status = 'active' OR end_date IS NOT NULL)
) ENGINE=InnoDB;

CREATE TABLE payments (
  id                   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  subscription_id      BIGINT UNSIGNED NOT NULL,
  billing_period_start DATE            NOT NULL,
  billing_period_end   DATE            NOT NULL,
  amount               DECIMAL(10,2)   NOT NULL,
  method               ENUM('card','bank_transfer','wallet') NOT NULL,
  status               ENUM('pending','succeeded','failed')  NOT NULL DEFAULT 'pending',
  paid_at              DATETIME        NULL,
  provider_reference   VARCHAR(100)    NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_payments_period (subscription_id, billing_period_start),
  KEY ix_payments_status_paid (status, paid_at),
  CONSTRAINT fk_payments_subscription FOREIGN KEY (subscription_id) REFERENCES subscriptions (id) ON DELETE RESTRICT,
  CONSTRAINT ck_payments_amount CHECK (amount > 0),
  CONSTRAINT ck_payments_period CHECK (billing_period_end > billing_period_start),
  CONSTRAINT ck_payments_paid   CHECK ((status = 'succeeded') = (paid_at IS NOT NULL))
) ENGINE=InnoDB;
