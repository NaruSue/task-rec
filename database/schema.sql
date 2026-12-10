CREATE TABLE users (
 id BIGSERIAL PRIMARY KEY,
 email TEXT NOT NULL UNIQUE CHECK(email=lower(email)),
 password_hash TEXT,
 email_verified_at TIMESTAMPTZ,
 nickname TEXT,
 avatar_key TEXT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE email_verifications (
 id BIGSERIAL PRIMARY KEY,
 user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 token_hash CHAR(64) NOT NULL UNIQUE,
 expires_at TIMESTAMPTZ NOT NULL,
 used_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX email_verifications_user_idx ON email_verifications(user_id);
CREATE TABLE password_resets (
 id BIGSERIAL PRIMARY KEY,
 user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 token_hash CHAR(64) NOT NULL UNIQUE,
 expires_at TIMESTAMPTZ NOT NULL,
 used_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX password_resets_user_idx ON password_resets(user_id);
CREATE TABLE photos (
 id BIGSERIAL PRIMARY KEY,
 user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 storage_key TEXT NOT NULL UNIQUE,
 original_name TEXT NOT NULL,
 mime_type TEXT NOT NULL,
 size_bytes BIGINT NOT NULL CHECK(size_bytes>0),
 uploaded_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 captured_at_raw TEXT,
 captured_at TIMESTAMP,
 camera_captured_at TIMESTAMPTZ,
 comment TEXT,
 latitude DOUBLE PRECISION CHECK(latitude BETWEEN -90 AND 90),
 longitude DOUBLE PRECISION CHECK(longitude BETWEEN -180 AND 180),
 location_source TEXT CHECK(location_source IN ('exif','device','unknown')),
 location_accuracy_m DOUBLE PRECISION CHECK(location_accuracy_m IS NULL OR location_accuracy_m>=0)
);
CREATE INDEX photos_user_date_idx ON photos(user_id,uploaded_at DESC);
