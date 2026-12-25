-- ============================================================================
-- rongchuang（融创Agent平台）· 建库建表脚本
-- 目标库：rongchuang（库名取自 V3 §4.7 DB_NAME 配置约定）
-- 引擎/字符集：InnoDB / utf8mb4 / utf8mb4_unicode_ci
-- 适用：MySQL 5.7 与 8.0 通用语法（本机实测 MySQL 5.7.44 通过）
--
-- 设计依据（按 owner 指令：以 PRD 字段表为唯一依据）：
--   · V3 基线 15 张：docs/prd/PROJECT_SPEC_V3.md §4.6 表清单 + 各模块字段
--   · V4 新增 2 张：conversations / messages，docs/prd/PROJECT_SPEC_V4.md §4.1
--   共 17 张。字段默认值/可空性按 §4.1 标注；索引按 V4 §5.1/§5.2 的访问路径设置
--   （会话按 user_id 过滤+按时间排序、消息按 conversation_id 取最近 N 条）。
--
-- 注意：
--   1. 本脚本为「全新建库」脚本：先 DROP DATABASE 再重建，勿对存量生产库执行。
--   2. 版本表「单当前版本」：本机 MySQL 5.7.44 下 STORED 生成列与外键无法共存
--      （实测 1215/1025），故本脚本不含 ADR-0002 的 current_marker 生成列方案，
--      「每个父对象最多一条当前版本」由应用层 clear_current() 保证；实现层接入
--      Alembic 后可按 ADR-0002 在 MySQL 8.x 上补生成列约束。
-- ============================================================================

DROP DATABASE IF EXISTS rongchuang;
CREATE DATABASE rongchuang
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;
USE rongchuang;
SET NAMES utf8mb4;

-- ============================================================================
-- 一、RBAC（users / roles / permissions / 两张关联表）
-- ============================================================================

CREATE TABLE users (
  id              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  username        VARCHAR(50)  NOT NULL COMMENT '用户名',
  email           VARCHAR(100) NOT NULL COMMENT '邮箱',
  hashed_password VARCHAR(255) NOT NULL COMMENT '密码哈希（bcrypt）',
  is_active       TINYINT(1)   NOT NULL DEFAULT 1 COMMENT '是否启用',
  is_superuser    TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '是否超级管理员',
  last_login      DATETIME     NULL COMMENT '最后登录时间',
  created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  CONSTRAINT uq_users_username UNIQUE (username),
  CONSTRAINT uq_users_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

CREATE TABLE roles (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  code        VARCHAR(100) NOT NULL COMMENT '角色编码',
  name        VARCHAR(100) NOT NULL COMMENT '角色名称',
  description VARCHAR(200) NULL COMMENT '角色描述',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  CONSTRAINT uq_roles_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色表';

CREATE TABLE permissions (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  code        VARCHAR(100) NOT NULL COMMENT '权限编码（模块:操作）',
  name        VARCHAR(100) NOT NULL COMMENT '权限名称',
  description VARCHAR(200) NULL COMMENT '权限描述',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  CONSTRAINT uq_permissions_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='权限表（V4 后共 59 条编码）';

CREATE TABLE user_roles (
  user_id   BIGINT NOT NULL COMMENT '用户ID（FK users.id，级联删除）',
  role_id   BIGINT NOT NULL COMMENT '角色ID（FK roles.id，级联删除）',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (user_id, role_id),
  CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id) REFERENCES roles (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户-角色关联表（复合主键天然防重复）';

CREATE TABLE role_permissions (
  role_id        BIGINT NOT NULL COMMENT '角色ID（FK roles.id，级联删除）',
  permission_id  BIGINT NOT NULL COMMENT '权限ID（FK permissions.id，级联删除）',
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (role_id, permission_id),
  CONSTRAINT fk_role_permissions_role FOREIGN KEY (role_id) REFERENCES roles (id) ON DELETE CASCADE,
  CONSTRAINT fk_role_permissions_permission FOREIGN KEY (permission_id) REFERENCES permissions (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色-权限关联表（复合主键天然防重复）';

-- ============================================================================
-- 二、模型与供应商
-- ============================================================================

CREATE TABLE model_providers (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  name        VARCHAR(100) NOT NULL COMMENT '供应商名称',
  type        VARCHAR(50)  NOT NULL COMMENT '供应商类型: openai/anthropic/aliyun/azure/local/custom',
  status      VARCHAR(50)  NOT NULL DEFAULT 'disconnected' COMMENT '连接状态: connected/disconnected/error',
  endpoint    VARCHAR(500) NOT NULL COMMENT 'API端点地址（V4 用于构造 OpenAI 兼容客户端的 base_url）',
  api_key     TEXT         NULL COMMENT 'API密钥（加密存储；V4 调用时读取）',
  description VARCHAR(500) NULL COMMENT '供应商描述',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY ix_model_providers_type (type),
  KEY ix_model_providers_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='模型供应商表';

CREATE TABLE models (
  id              BIGINT         NOT NULL AUTO_INCREMENT COMMENT '主键',
  name            VARCHAR(100)   NOT NULL COMMENT '模型显示名称',
  model_id        VARCHAR(100)   NOT NULL COMMENT '模型标识符，如 deepseek-chat',
  provider_id     BIGINT         NOT NULL COMMENT '所属供应商ID（FK，删除受限）',
  capabilities    VARCHAR(500)   NULL COMMENT '能力标签，逗号分隔: function_call,vision,streaming',
  context_length  INT            NOT NULL DEFAULT 4096 COMMENT '上下文窗口大小',
  status          VARCHAR(50)    NOT NULL DEFAULT 'available' COMMENT '状态: available/unavailable/rate_limited（V4 用 available 过滤可对话模型）',
  input_price     DECIMAL(10, 6) NOT NULL DEFAULT 0 COMMENT '输入价格（每1K tokens）',
  output_price    DECIMAL(10, 6) NOT NULL DEFAULT 0 COMMENT '输出价格（每1K tokens）',
  currency        VARCHAR(10)    NOT NULL DEFAULT 'USD' COMMENT '货币单位',
  is_default      TINYINT(1)     NOT NULL DEFAULT 0 COMMENT '是否为默认模型',
  description     TEXT           NULL COMMENT '模型描述',
  created_at      DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at      DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  CONSTRAINT uq_models_model_id UNIQUE (model_id),
  KEY ix_models_provider_id (provider_id),
  KEY ix_models_status (status),
  CONSTRAINT fk_models_provider FOREIGN KEY (provider_id) REFERENCES model_providers (id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='大语言模型表';

-- ============================================================================
-- 三、Prompt 与版本快照
-- ============================================================================

CREATE TABLE prompts (
  id           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  name         VARCHAR(200) NOT NULL COMMENT 'Prompt 名称',
  description  VARCHAR(500) NULL COMMENT '描述',
  category     VARCHAR(50)  NOT NULL DEFAULT 'general' COMMENT '分类',
  tags         JSON         NULL COMMENT '标签列表，JSON 数组',
  content      TEXT         NOT NULL COMMENT 'Prompt 正文内容',
  variables    JSON         NULL COMMENT '变量定义，JSON 数组',
  version      VARCHAR(50)  NOT NULL DEFAULT 'v0.1' COMMENT '当前版本号',
  status       VARCHAR(50)  NOT NULL DEFAULT 'draft' COMMENT '状态: draft/published',
  created_by   VARCHAR(100) NULL COMMENT '创建者',
  created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY ix_prompts_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Prompt 模板表';

CREATE TABLE prompt_versions (
  id            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  prompt_id     BIGINT       NOT NULL COMMENT '所属 Prompt ID（FK，级联删除）',
  version       VARCHAR(50)  NOT NULL COMMENT '版本号',
  content       TEXT         NOT NULL COMMENT '该版本的内容快照',
  changelog     VARCHAR(500) NULL COMMENT '变更说明',
  is_current    TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '是否为当前版本',
  published_by  VARCHAR(100) NULL COMMENT '发布者',
  published_at  DATETIME     NULL COMMENT '发布时间',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  CONSTRAINT uq_prompt_version UNIQUE (prompt_id, version),
  KEY ix_prompt_versions_prompt_id (prompt_id),
  CONSTRAINT fk_prompt_versions_prompt FOREIGN KEY (prompt_id) REFERENCES prompts (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Prompt 版本快照表';

-- ============================================================================
-- 四、知识库（知识库 / 文档 / 分段）
-- ============================================================================

CREATE TABLE knowledge_bases (
  id                   BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  name                 VARCHAR(200) NOT NULL COMMENT '知识库名称',
  description          VARCHAR(500) NULL COMMENT '描述',
  status               VARCHAR(50)  NOT NULL DEFAULT 'empty' COMMENT '状态: ready/indexing/error/empty',
  document_count       INT          NOT NULL DEFAULT 0 COMMENT '文档数量',
  segment_count        INT          NOT NULL DEFAULT 0 COMMENT '分段数量',
  embedding_model      VARCHAR(100) NOT NULL DEFAULT 'text-embedding-ada-002' COMMENT '向量化模型',
  chunk_method         VARCHAR(20)  NOT NULL DEFAULT 'fixed' COMMENT '分段方式: fixed/sentence/paragraph',
  chunk_size           INT          NOT NULL DEFAULT 500 COMMENT '分段大小（tokens）',
  chunk_overlap        INT          NOT NULL DEFAULT 50 COMMENT '重叠大小（tokens）',
  retrieval_strategy   VARCHAR(20)  NOT NULL DEFAULT 'hybrid' COMMENT '检索策略: vector/fulltext/hybrid',
  top_k                INT          NOT NULL DEFAULT 5 COMMENT '返回结果数',
  similarity_threshold FLOAT        NOT NULL DEFAULT 0.7 COMMENT '相似度阈值',
  created_by           VARCHAR(100) NULL COMMENT '创建者',
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY ix_knowledge_bases_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='知识库表';

CREATE TABLE documents (
  id                BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  knowledge_base_id BIGINT        NOT NULL COMMENT '所属知识库ID（FK，级联删除）',
  file_name         VARCHAR(500)  NOT NULL COMMENT '文件名',
  file_type         VARCHAR(50)   NOT NULL COMMENT '文件类型: pdf/docx/md/txt/html/csv',
  file_size         VARCHAR(50)   NULL COMMENT '文件大小',
  minio_path        VARCHAR(1000) NULL COMMENT 'MinIO 存储路径',
  status            VARCHAR(50)   NOT NULL DEFAULT 'pending' COMMENT '处理状态: pending/processing/completed/failed',
  segment_count     INT           NOT NULL DEFAULT 0 COMMENT '分段数量',
  word_count        INT           NOT NULL DEFAULT 0 COMMENT '字数',
  error_message     TEXT          NULL COMMENT '错误信息',
  uploaded_by       VARCHAR(100)  NULL COMMENT '上传者',
  processed_at      DATETIME      NULL COMMENT '处理完成时间',
  created_at        DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at        DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY ix_documents_knowledge_base_id (knowledge_base_id),
  KEY ix_documents_status (status),
  CONSTRAINT fk_documents_knowledge_base FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_bases (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='知识库文档表';

CREATE TABLE segments (
  id                BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',
  knowledge_base_id BIGINT      NOT NULL COMMENT '所属知识库ID（FK，级联删除）',
  document_id       BIGINT      NOT NULL COMMENT '所属文档ID（FK，级联删除）',
  position          INT         NOT NULL COMMENT '在文档中的位置序号',
  content           TEXT        NOT NULL COMMENT '分段内容',
  word_count        INT         NOT NULL DEFAULT 0 COMMENT '字数',
  token_count       INT         NOT NULL DEFAULT 0 COMMENT 'Token 数',
  hit_count         INT         NOT NULL DEFAULT 0 COMMENT '检索命中次数',
  created_at        DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at        DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY ix_segments_kb_id (knowledge_base_id),
  KEY ix_segments_document_id_position (document_id, position),
  CONSTRAINT fk_segments_knowledge_base FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_bases (id) ON DELETE CASCADE,
  CONSTRAINT fk_segments_document FOREIGN KEY (document_id) REFERENCES documents (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='文档分段表';

-- ============================================================================
-- 五、工具
-- ============================================================================

CREATE TABLE tools (
  id                  BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  name                VARCHAR(200)  NOT NULL COMMENT '工具名称',
  description         TEXT          NULL COMMENT '工具描述',
  type                VARCHAR(50)   NOT NULL COMMENT '工具类型: builtin/http_api/custom_function',
  status              VARCHAR(50)   NOT NULL DEFAULT 'disabled' COMMENT '状态: enabled/disabled/error',
  config              JSON          NULL COMMENT '工具配置（因类型而异）',
  function_definition JSON          NULL COMMENT 'Function Calling 定义（OpenAI 格式）',
  call_count_7d       INT           NOT NULL DEFAULT 0 COMMENT '近7天调用次数',
  success_rate        DECIMAL(5, 2) NOT NULL DEFAULT 0 COMMENT '成功率 %',
  avg_latency          INT           NOT NULL DEFAULT 0 COMMENT '平均延迟 ms',
  created_by          VARCHAR(100)  NULL COMMENT '创建者',
  created_at          DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at          DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  CONSTRAINT uq_tools_name UNIQUE (name),
  KEY ix_tools_type (type),
  KEY ix_tools_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='工具表';

-- ============================================================================
-- 六、Agent 与版本快照
-- ============================================================================

CREATE TABLE agents (
  id             BIGINT         NOT NULL AUTO_INCREMENT COMMENT '主键',
  name           VARCHAR(200)   NOT NULL COMMENT 'Agent 名称',
  description    TEXT           NULL COMMENT '描述',
  type           VARCHAR(50)    NOT NULL COMMENT '类型: conversation/tool/analysis/creative/workflow',
  status         VARCHAR(50)    NOT NULL DEFAULT 'draft' COMMENT '状态: active/inactive/error/draft',
  model_id       BIGINT         NULL COMMENT '关联的模型ID（FK，删除置空）',
  config         JSON           NULL COMMENT 'Agent 完整配置',
  success_rate   DECIMAL(5, 2)  NOT NULL DEFAULT 0 COMMENT '成功率 %',
  call_count_7d  INT            NOT NULL DEFAULT 0 COMMENT '近7天调用次数',
  version        VARCHAR(50)    NOT NULL DEFAULT 'v0.1' COMMENT '当前版本号',
  created_by     VARCHAR(100)   NULL COMMENT '创建者',
  created_at     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY ix_agents_model_id (model_id),
  KEY ix_agents_status (status),
  KEY ix_agents_type (type),
  CONSTRAINT fk_agents_model FOREIGN KEY (model_id) REFERENCES models (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Agent 表';

CREATE TABLE agent_versions (
  id            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  agent_id      BIGINT       NOT NULL COMMENT '所属 Agent ID（FK，级联删除）',
  version       VARCHAR(50)  NOT NULL COMMENT '版本号',
  config        JSON         NULL COMMENT '该版本的配置快照',
  changelog     VARCHAR(500) NULL COMMENT '变更说明',
  is_current    TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '是否为当前版本',
  published_by  VARCHAR(100) NULL COMMENT '发布者',
  published_at  DATETIME     NULL COMMENT '发布时间',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  CONSTRAINT uq_agent_version UNIQUE (agent_id, version),
  KEY ix_agent_versions_agent_id (agent_id),
  CONSTRAINT fk_agent_versions_agent FOREIGN KEY (agent_id) REFERENCES agents (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Agent 版本快照表';

-- ============================================================================
-- 七、V4 智能助手（conversations / messages，V4 §4.1 字段定义）
-- ============================================================================

CREATE TABLE conversations (
  id             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  user_id        BIGINT       NOT NULL COMMENT '所属用户（FK users.id，级联删除；会话仅本人可见）',
  model_id       BIGINT       NOT NULL COMMENT '所用模型（FK models.id，会话级绑定，会话内不可换模型）',
  title          VARCHAR(200) NOT NULL DEFAULT '' COMMENT '会话标题，缺省取首条用户消息前 30 字符，可改名',
  system_prompt  TEXT         NULL COMMENT '该会话专属系统提示词，作为首条 system 消息（nullable）',
  created_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间（自动维护）',
  updated_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间（自动维护）',
  PRIMARY KEY (id),
  -- 列表页「按 user_id 过滤、取最近 10 条」的访问路径（V4 §7.3）
  KEY ix_conversations_user_id_created_at (user_id, created_at),
  KEY ix_conversations_model_id (model_id),
  CONSTRAINT fk_conversations_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_conversations_model FOREIGN KEY (model_id) REFERENCES models (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='V4 智能助手会话表';

CREATE TABLE messages (
  id                BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',
  conversation_id   BIGINT      NOT NULL COMMENT '所属会话（FK conversations.id，级联删除）',
  role              VARCHAR(20) NOT NULL COMMENT '角色: user/assistant',
  content           TEXT        NOT NULL COMMENT '消息正文',
  status            VARCHAR(20) NOT NULL DEFAULT 'completed' COMMENT '状态: streaming/completed/failed/partial（仅 assistant 消息使用流式状态）',
  prompt_tokens     INT         NULL COMMENT '上游 usage.prompt_tokens（供应商未返回时为空，nullable）',
  completion_tokens INT        NULL COMMENT '上游 usage.completion_tokens（nullable）',
  created_at        DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间（自动维护）',
  updated_at        DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间（自动维护）',
  PRIMARY KEY (id),
  -- 「取会话最近 N 条消息」ORDER BY id DESC（V4 §5.2 上下文组装）：复合索引覆盖过滤+排序
  KEY ix_messages_conversation_id_id (conversation_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='V4 智能助手消息表';

-- messages.conversation_id 外键：级联删除（V4 §4.1 裁定：删会话消息一并消失）
ALTER TABLE messages
  ADD CONSTRAINT fk_messages_conversation FOREIGN KEY (conversation_id) REFERENCES conversations (id) ON DELETE CASCADE;
