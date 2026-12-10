CREATE TABLE password_resets (
 id BIGSERIAL PRIMARY KEY,
 user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 token_hash CHAR(64) NOT NULL UNIQUE,
 expires_at TIMESTAMPTZ NOT NULL,
 used_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX password_resets_user_idx ON password_resets(user_id);
GRANT SELECT, INSERT, UPDATE, DELETE ON password_resets TO task_rec_app;
GRANT USAGE, SELECT ON SEQUENCE password_resets_id_seq TO task_rec_app;
