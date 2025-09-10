-- ===========================================
-- 2) CORE: Users / Roles và Security System
-- ===========================================

-- Tạo extension citext (cần thực hiện trước khi sử dụng kiểu dữ liệu citext)
CREATE EXTENSION IF NOT EXISTS citext;

-- Tạo schema cho bảo mật
CREATE SCHEMA IF NOT EXISTS security;

-- Bảng người dùng nâng cao
CREATE TABLE security.users (
  id                       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email                    CITEXT UNIQUE NOT NULL,
  username                 CITEXT UNIQUE,
  password_hash            TEXT NOT NULL,
  salt                     TEXT NOT NULL,
  full_name                TEXT NOT NULL,
  phone                    TEXT,
  is_active                BOOLEAN NOT NULL DEFAULT TRUE,
  email_verified           BOOLEAN DEFAULT FALSE,
  email_verification_token TEXT,
  email_verification_sent_at TIMESTAMPTZ,
  last_login               TIMESTAMPTZ,
  password_reset_token     TEXT,
  password_reset_expires   TIMESTAMPTZ,
  account_locked           BOOLEAN DEFAULT FALSE,
  lock_reason              TEXT,
  failed_login_attempts    INTEGER DEFAULT 0,
  created_at               TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at               TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Vai trò người dùng
CREATE TABLE security.roles (
  id          SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name        TEXT UNIQUE NOT NULL,  -- admin, staff, customer
  description TEXT,
  is_system_role BOOLEAN DEFAULT FALSE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Liên kết người dùng với vai trò
CREATE TABLE security.user_roles (
  user_id     BIGINT NOT NULL REFERENCES security.users(id) ON DELETE CASCADE,
  role_id     SMALLINT NOT NULL REFERENCES security.roles(id) ON DELETE RESTRICT,
  granted_at  TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  granted_by  BIGINT,
  PRIMARY KEY (user_id, role_id)
);

-- Quyền hạn
CREATE TABLE security.permissions (
  id          SERIAL PRIMARY KEY,
  name        TEXT UNIQUE NOT NULL,
  description TEXT,
  resource    TEXT,      -- database table or module
  action      TEXT,      -- CRUD operation
  is_active   BOOLEAN DEFAULT TRUE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Liên kết vai trò với quyền hạn
CREATE TABLE security.role_permissions (
  role_id        SMALLINT NOT NULL REFERENCES security.roles(id) ON DELETE CASCADE,
  permission_id  INTEGER NOT NULL REFERENCES security.permissions(id) ON DELETE CASCADE,
  granted_at     TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (role_id, permission_id)
);

-- Token xác thực
CREATE TABLE security.access_tokens (
  id              SERIAL PRIMARY KEY,
  user_id         BIGINT NOT NULL REFERENCES security.users(id) ON DELETE CASCADE,
  token           TEXT UNIQUE NOT NULL,
  refresh_token   TEXT UNIQUE,
  expires_at      TIMESTAMPTZ NOT NULL,
  created_at      TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  revoked         BOOLEAN DEFAULT FALSE,
  revoked_at      TIMESTAMPTZ,
  device_info     TEXT,
  ip_address      TEXT
);

-- Nhật ký bảo mật
CREATE TABLE security.audit_log (
  id              BIGSERIAL PRIMARY KEY,
  user_id         BIGINT,
  action          TEXT NOT NULL,
  entity          TEXT,
  entity_id       BIGINT,
  old_values      JSONB,
  new_values      JSONB,
  ip_address      TEXT,
  user_agent      TEXT,
  timestamp       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Tạo indexes để tối ưu hiệu suất
CREATE INDEX idx_user_roles_user ON security.user_roles(user_id);
CREATE INDEX idx_user_roles_role ON security.user_roles(role_id);
CREATE INDEX idx_role_permissions_role ON security.role_permissions(role_id);
CREATE INDEX idx_role_permissions_permission ON security.role_permissions(permission_id);
CREATE INDEX idx_access_tokens_user ON security.access_tokens(user_id);
CREATE INDEX idx_audit_log_user ON security.audit_log(user_id);
CREATE INDEX idx_audit_log_timestamp ON security.audit_log(timestamp);
