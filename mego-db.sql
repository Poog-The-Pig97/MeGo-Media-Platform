CREATE DATABASE IF NOT EXISTS mego
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE mego;

CREATE TABLE users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  username VARCHAR(30) NOT NULL,
  email VARCHAR(254) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  display_name VARCHAR(80) NOT NULL,
  bio TEXT NULL,
  avatar_url VARCHAR(2048) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_username (username),
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB;

CREATE TABLE content (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  creator_id BIGINT UNSIGNED NOT NULL,
  kind ENUM('video', 'game') NOT NULL,
  status ENUM('draft', 'published', 'unlisted', 'removed')
    NOT NULL DEFAULT 'draft',
  title VARCHAR(160) NOT NULL,
  slug VARCHAR(180) NOT NULL,
  description TEXT NULL,
  thumbnail_url VARCHAR(2048) NULL,
  view_count BIGINT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    ON UPDATE CURRENT_TIMESTAMP,
  published_at TIMESTAMP NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_content_slug (slug),
  KEY idx_content_feed (status, published_at, id),
  KEY idx_content_creator (creator_id, created_at),
  KEY idx_content_kind_feed (kind, status, published_at, id),
  CONSTRAINT fk_content_creator
    FOREIGN KEY (creator_id) REFERENCES users(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE videos (
  content_id BIGINT UNSIGNED NOT NULL,
  video_url VARCHAR(2048) NOT NULL,
  duration_seconds INT UNSIGNED NULL,
  PRIMARY KEY (content_id),
  CONSTRAINT fk_videos_content
    FOREIGN KEY (content_id) REFERENCES content(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE games (
  content_id BIGINT UNSIGNED NOT NULL,
  game_url VARCHAR(2048) NOT NULL,
  price_cents INT UNSIGNED NOT NULL DEFAULT 0,
  currency CHAR(3) NOT NULL DEFAULT 'USD',
  is_playable_in_browser BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (content_id),
  CONSTRAINT fk_games_content
    FOREIGN KEY (content_id) REFERENCES content(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE tags (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(40) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_tags_name (name)
) ENGINE=InnoDB;

CREATE TABLE content_tags (
  content_id BIGINT UNSIGNED NOT NULL,
  tag_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (content_id, tag_id),
  KEY idx_content_tags_tag (tag_id, content_id),
  CONSTRAINT fk_content_tags_content
    FOREIGN KEY (content_id) REFERENCES content(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_content_tags_tag
    FOREIGN KEY (tag_id) REFERENCES tags(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE likes (
  user_id BIGINT UNSIGNED NOT NULL,
  content_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, content_id),
  KEY idx_likes_content (content_id),
  CONSTRAINT fk_likes_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_likes_content
    FOREIGN KEY (content_id) REFERENCES content(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE saved_content (
  user_id BIGINT UNSIGNED NOT NULL,
  content_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, content_id),
  KEY idx_saved_content_content (content_id),
  CONSTRAINT fk_saved_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_saved_content
    FOREIGN KEY (content_id) REFERENCES content(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE comments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  content_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  parent_comment_id BIGINT UNSIGNED NULL,
  body TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_comments_content (content_id, created_at),
  KEY idx_comments_user (user_id),
  KEY idx_comments_parent (parent_comment_id),
  CONSTRAINT fk_comments_content
    FOREIGN KEY (content_id) REFERENCES content(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_comments_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_comments_parent
    FOREIGN KEY (parent_comment_id) REFERENCES comments(id)
    ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE follows (
  follower_id BIGINT UNSIGNED NOT NULL,
  creator_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (follower_id, creator_id),
  KEY idx_follows_creator (creator_id, follower_id),
  CONSTRAINT fk_follows_follower
    FOREIGN KEY (follower_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_follows_creator
    FOREIGN KEY (creator_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT chk_no_self_follow CHECK (follower_id <> creator_id)
) ENGINE=InnoDB;