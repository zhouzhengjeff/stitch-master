-- ============================================================================
-- rongchuang（融创Agent平台）· 初始化数据脚本
-- 执行顺序：先 script.sql（建库建表），再本脚本
-- 前置：USE rongchuang（本脚本自带）
--
-- 数据来源：
--   · RBAC：V3 §5.5（56 条权限目录）+ V4 §3.1（3 条 assistant:* 增量，共 59）
--     角色权限映射对齐代码库 src/modules/rbac/model.py（operator 37、viewer 12）
--   · 业务种子：代码库 init_data.py（供应商 5 / 模型 10 / Prompt 4 /
--     知识库 3+文档 4+分段 7 / 工具 4 / Agent 4）
--   · V4 增项（docs/prd/PROJECT_SPEC_V4.md §十）：
--     DeepSeek 演示供应商（endpoint 按 V4 裁定 /v1）、演示账号会话与消息
-- 本脚本为演示库种子，可重复执行前先清库（DROP DATABASE，见 script.sql）。
-- ============================================================================

USE rongchuang;
SET NAMES utf8mb4;

-- ============================================================================
-- 一、RBAC：59 条权限目录（V3 的 56 + V4 的 3）
-- ============================================================================

INSERT INTO permissions (code, name, description) VALUES
-- agent（8）
('agent:read', '查看Agent', '查看Agent'),
('agent:create', '创建Agent', '创建Agent'),
('agent:update', '编辑Agent', '编辑Agent'),
('agent:delete', '删除Agent', '删除Agent'),
('agent:run', '启动/停止Agent', '启动/停止Agent'),
('agent:publish', '发布Agent版本', '发布Agent版本'),
('agent:version', '查看Agent版本历史', '查看Agent版本历史'),
('agent:rollback', '回滚Agent版本', '回滚Agent版本'),
-- model（4）
('model:read', '查看模型', '查看模型'),
('model:create', '创建模型', '创建模型'),
('model:update', '编辑模型', '编辑模型'),
('model:delete', '删除模型', '删除模型'),
-- provider（5）
('provider:read', '查看供应商', '查看供应商'),
('provider:create', '创建供应商', '创建供应商'),
('provider:update', '编辑供应商', '编辑供应商'),
('provider:delete', '删除供应商', '删除供应商'),
('provider:test', '测试供应商连接', '测试供应商连接'),
-- prompt（6）
('prompt:read', '查看Prompt', '查看Prompt'),
('prompt:create', '创建Prompt', '创建Prompt'),
('prompt:update', '编辑Prompt', '编辑Prompt'),
('prompt:delete', '删除Prompt', '删除Prompt'),
('prompt:publish', '发布Prompt版本', '发布Prompt版本'),
('prompt:rollback', '回滚Prompt版本', '回滚Prompt版本'),
-- knowledge（13）
('knowledge:read', '查看知识库', '查看知识库'),
('knowledge:create', '创建知识库', '创建知识库'),
('knowledge:update', '编辑知识库', '编辑知识库'),
('knowledge:delete', '删除知识库', '删除知识库'),
('knowledge:config', '编辑分段与检索配置', '编辑分段与检索配置'),
('knowledge:document:upload', '上传知识库文档', '上传知识库文档'),
('knowledge:document:read', '查看知识库文档', '查看知识库文档'),
('knowledge:document:delete', '删除知识库文档', '删除知识库文档'),
('knowledge:document:retry', '重试文档处理', '重试文档处理'),
('knowledge:segment:read', '查看知识库分段', '查看知识库分段'),
('knowledge:segment:update', '编辑知识库分段', '编辑知识库分段'),
('knowledge:segment:delete', '删除知识库分段', '删除知识库分段'),
('knowledge:retrieval-test', '知识库检索测试', '知识库检索测试'),
-- tool（6）
('tool:read', '查看工具', '查看工具'),
('tool:create', '创建工具', '创建工具'),
('tool:update', '编辑工具', '编辑工具'),
('tool:delete', '删除工具', '删除工具'),
('tool:enable', '启用/禁用工具', '启用/禁用工具'),
('tool:test', '测试工具', '测试工具'),
-- system（14）
('system:user:list', '查看用户', '查看用户'),
('system:user:create', '创建用户', '创建用户'),
('system:user:update', '编辑用户', '编辑用户'),
('system:user:delete', '删除用户', '删除用户'),
('system:user:assign-role', '给用户分配角色', '给用户分配角色'),
('system:role:list', '查看角色', '查看角色'),
('system:role:create', '创建角色', '创建角色'),
('system:role:update', '编辑角色', '编辑角色'),
('system:role:delete', '删除角色', '删除角色'),
('system:role:assign-permission', '给角色分配权限', '给角色分配权限'),
('system:permission:list', '查看权限', '查看权限'),
('system:permission:create', '创建权限', '创建权限'),
('system:permission:update', '编辑权限', '编辑权限'),
('system:permission:delete', '删除权限', '删除权限'),
-- V4 增量（3）：56 → 59
('assistant:chat', '发起对话', '发起对话、发送消息、获取流式回复'),
('assistant:conversation:read', '查看我的会话', '查看自己会话列表、消息详情'),
('assistant:conversation:delete', '删除我的会话', '删除自己创建的会话');

-- ============================================================================
-- 二、预置角色（3）
-- ============================================================================

INSERT INTO roles (code, name, description) VALUES
('admin', '管理员', '系统管理员,拥有全部权限'),
('operator', '运营人员', '日常业务操作人员'),
('viewer', '只读访客', '只有查看类权限');

-- ============================================================================
-- 三、角色-权限映射
--   admin（59）：全部
--   operator（40）：V3 的 37（业务全部非删除 + 系统三件套只读）
--                   + V4 的 3 个 assistant:*
--   viewer（13）：V3 的 12 + V4 的 assistant:conversation:read
-- ============================================================================

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.code = 'admin';

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.code = 'operator'
  AND (
    p.code IN (
      'agent:read','agent:create','agent:update','agent:run','agent:publish','agent:version','agent:rollback',
      'model:read','model:create','model:update',
      'provider:read','provider:create','provider:update','provider:test',
      'prompt:read','prompt:create','prompt:update','prompt:publish','prompt:rollback',
      'knowledge:read','knowledge:create','knowledge:update','knowledge:config','knowledge:document:upload','knowledge:document:read','knowledge:document:retry','knowledge:segment:read','knowledge:segment:update','knowledge:retrieval-test',
      'tool:read','tool:create','tool:update','tool:enable','tool:test',
      'system:user:list','system:role:list','system:permission:list',
      'assistant:chat','assistant:conversation:read','assistant:conversation:delete'
    )
  );

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.code = 'viewer'
  AND p.code IN (
    'agent:read','agent:version',
    'model:read',
    'provider:read',
    'prompt:read',
    'knowledge:read','knowledge:document:read','knowledge:segment:read',
    'tool:read',
    'system:user:list','system:role:list','system:permission:list',
    'assistant:conversation:read'
  );

-- ============================================================================
-- 四、演示账号（3）：密码统一 123456（bcrypt）
-- ============================================================================

INSERT INTO users (username, email, hashed_password, is_active, is_superuser, last_login) VALUES
('admin',    'admin@example.com',    '$2b$12$GUFl4h/hqqnjLSDTRyJkNuLqoWB2JgXrQgW.KDwMyOFXbu0lyn/Ce', 1, 1, NULL),
('operator', 'operator@example.com', '$2b$12$GUFl4h/hqqnjLSDTRyJkNuLqoWB2JgXrQgW.KDwMyOFXbu0lyn/Ce', 1, 0, NULL),
('viewer',   'viewer@example.com',   '$2b$12$GUFl4h/hqqnjLSDTRyJkNuLqoWB2JgXrQgW.KDwMyOFXbu0lyn/Ce', 1, 0, NULL);

INSERT INTO user_roles (user_id, role_id)
SELECT u.id, r.id FROM users u, roles r
WHERE (u.username='admin'    AND r.code='admin')
   OR (u.username='operator' AND r.code='operator')
   OR (u.username='viewer'   AND r.code='viewer');

-- ============================================================================
-- 五、模型供应商（5）
-- ============================================================================

INSERT INTO model_providers (name, type, status, endpoint, api_key, description) VALUES
('OpenAI', 'openai', 'connected', 'https://api.openai.com/v1', 'sk-demo-openai-key', 'OpenAI 官方 API，支持 GPT-4o 等模型'),
('Anthropic', 'anthropic', 'connected', 'https://api.anthropic.com', 'sk-ant-demo-key', 'Anthropic Claude 系列模型'),
('阿里云通义千问', 'aliyun', 'connected', 'https://dashscope.aliyuncs.com/compatible-mode/v1', 'sk-demo-aliyun-key', '阿里云通义千问大模型服务'),
('智谱AI', 'custom', 'connected', 'https://open.bigmodel.cn/api/paas/v4', 'sk-demo-zhipu-key', '智谱 AI GLM 系列模型'),
('DeepSeek', 'custom', 'connected', 'https://api.deepseek.com', 'sk-demo-deepseek-key', '深度求索 DeepSeek 大模型');

-- ============================================================================
-- 六、模型（10，按插入顺序 id 1..10）
-- ============================================================================

INSERT INTO models (name, model_id, provider_id, capabilities, context_length, input_price, output_price, currency, is_default, description) VALUES
('GPT-4o', 'gpt-4o', 1, 'function_call,vision,streaming', 128000, 5.000000, 15.000000, 'USD', 1, 'OpenAI 旗舰多模态模型，支持视觉与工具调用'),
('GPT-4o Mini', 'gpt-4o-mini', 1, 'function_call,streaming', 128000, 0.150000, 0.600000, 'USD', 0, '轻量高效，适合日常对话与简单任务'),
('Claude 3.5 Sonnet', 'claude-3-5-sonnet-20241022', 2, 'function_call,streaming', 200000, 3.000000, 15.000000, 'USD', 0, 'Anthropic 新一代主力模型，长上下文表现优秀'),
('Claude 3.5 Haiku', 'claude-3-5-haiku-20241022', 2, 'streaming', 200000, 0.800000, 4.000000, 'USD', 0, 'Anthropic 轻量快速模型'),
('通义千问 Qwen-Max', 'qwen-max', 3, 'function_call,streaming', 32000, 0.800000, 2.000000, 'USD', 0, '阿里云旗舰推理模型'),
('通义千问 Qwen-Plus', 'qwen-plus', 3, 'function_call,streaming', 128000, 0.280000, 0.920000, 'USD', 0, '通义千问高性价比模型'),
('智谱 GLM-4', 'glm-4', 4, 'function_call,streaming', 128000, 1.000000, 1.000000, 'USD', 0, '智谱 AI 通用大模型'),
('智谱 GLM-4-Flash', 'glm-4-flash', 4, 'streaming', 128000, 0.050000, 0.050000, 'USD', 0, '智谱免费轻量模型'),
('DeepSeek Chat', 'deepseek-chat', 5, 'function_call,streaming', 64000, 0.050000, 0.280000, 'USD', 0, 'DeepSeek 通用对话模型'),
('DeepSeek Coder', 'deepseek-coder', 5, 'function_call,streaming', 128000, 0.140000, 0.280000, 'USD', 0, 'DeepSeek 代码生成专用模型');

-- ============================================================================
-- 七、Prompt（4）与版本快照（4，每个 Prompt 一条 v1.0 初始版本）
-- ============================================================================

INSERT INTO prompts (name, description, category, tags, content, variables, version, status, created_by) VALUES
('智能客服助手', '通用智能客服系统提示词', 'customer_service',
 JSON_ARRAY('客服','问答','通用'),
 '你是一位专业、耐心的智能客服助手。\n请遵循以下原则：\n1. 始终使用礼貌、友好的语气回复用户。\n2. 当不确定答案时，诚实告知并建议联系人工客服。\n3. 优先使用知识库中的信息回答，不要编造事实。\n4. 回复简洁明了，避免长篇大论。\n\n用户问题：{{question}}',
 JSON_ARRAY(JSON_OBJECT('name','question','description','用户提出的问题','type','string')),
 'v1.0', 'published', 'admin'),
('代码审查专家', '对代码进行专业审查并给出改进建议', 'development',
 JSON_ARRAY('代码','审查','开发'),
 '你是一位资深代码审查专家。请对以下代码进行审查：\n\n代码：\n```{{language}}\n{{code}}\n```\n\n请从以下维度分析：\n1. 正确性：是否存在逻辑错误或边界问题\n2. 性能：是否有可优化的空间\n3. 安全性：是否存在潜在安全隐患\n4. 可读性：命名、结构是否清晰\n5. 给出具体改进建议',
 JSON_OBJECT('variables', JSON_ARRAY(JSON_OBJECT('name','language','description','编程语言','type','string'), JSON_OBJECT('name','code','description','待审查的代码','type','text'))),
 'v1.0', 'published', 'admin'),
('文案润色助手', '润色和优化中文文案', 'writing',
 JSON_ARRAY('文案','润色','中文'),
 '你是一位资深中文文案编辑。请对以下文案进行润色优化：\n\n原文：\n{{text}}\n\n要求：\n- 保持原意不变\n- 语言更流畅、专业\n- 突出核心卖点\n- 控制在 {{max_length}} 字以内',
 JSON_ARRAY(JSON_OBJECT('name','text','description','原始文案','type','text'), JSON_OBJECT('name','max_length','description','最大字数','type','number')),
 'v1.0', 'published', 'admin'),
('多语言翻译', '将文本翻译为指定语言', 'translation',
 JSON_ARRAY('翻译','多语言'),
 '你是一位专业翻译。请将以下文本翻译为 {{target_language}}。\n要求：\n- 准确传达原意\n- 符合目标语言表达习惯\n- 保留专业术语\n\n原文：\n{{text}}',
 JSON_ARRAY(JSON_OBJECT('name','target_language','description','目标语言','type','string'), JSON_OBJECT('name','text','description','待翻译文本','type','text')),
 'v1.0', 'draft', 'admin');

INSERT INTO prompt_versions (prompt_id, version, content, changelog, is_current, published_by, published_at)
SELECT p.id, p.version, p.content, '初始版本', 1, 'admin', NOW()
FROM prompts p;

-- ============================================================================
-- 八、知识库（3）/ 文档（4）/ 分段（7）
-- ============================================================================

INSERT INTO knowledge_bases (name, description, status, document_count, segment_count, embedding_model,
  chunk_method, chunk_size, chunk_overlap, retrieval_strategy, top_k, similarity_threshold, created_by) VALUES
('产品帮助中心', '产品使用文档、常见问题与操作指南', 'ready', 2, 4,
 'text-embedding-ada-002', 'paragraph', 500, 50, 'hybrid', 5, 0.7, 'admin'),
('公司规章制度', '公司内部制度、考勤、报销等规范文档', 'ready', 1, 2,
 'text-embedding-ada-002', 'fixed', 500, 50, 'vector', 3, 0.75, 'admin'),
('技术知识库', '研发团队技术文档、架构设计与最佳实践', 'indexing', 1, 2,
 'text-embedding-ada-002', 'sentence', 300, 30, 'hybrid', 5, 0.7, 'admin');

INSERT INTO documents (knowledge_base_id, file_name, file_type, file_size, minio_path, status, segment_count, word_count, uploaded_by, processed_at) VALUES
(1, '快速入门指南.md', 'md', '4.2 KB', '1/快速入门指南.md', 'completed', 2, 320, 'admin', NOW()),
(1, '常见问题FAQ.md', 'md', '2.8 KB', '1/常见问题FAQ.md', 'completed', 2, 280, 'admin', NOW()),
(2, '员工考勤制度.pdf', 'pdf', '156 KB', '2/员工考勤制度.pdf', 'completed', 2, 410, 'admin', NOW()),
(3, '后端架构设计.md', 'md', '6.5 KB', '3/后端架构设计.md', 'completed', 2, 580, 'admin', NOW());

INSERT INTO segments (knowledge_base_id, document_id, position, content, word_count, token_count, hit_count) VALUES
(1, 1, 1, '融创Agent平台是一个一站式 AI Agent 管理平台，支持模型管理、Prompt 编排、知识库 RAG、工具调用和 Agent 版本发布。登录后，管理员可在左侧导航栏进入各模块。', 69, 34, 7),
(1, 1, 2, '快速创建第一个 Agent：进入「Agent 管理」点击「新建」，填写名称、选择绑定模型和知识库，配置系统提示词后保存即可。发布版本后可在对话测试中体验效果。', 61, 30, 4),
(1, 2, 1, '如何重置密码？管理员可在「用户管理」中对指定用户执行重置密码操作，重置后密码为 123456，建议用户首次登录后修改。', 47, 23, 7),
(1, 2, 2, '知识库支持哪些文件格式？目前支持 TXT、Markdown、PDF、DOCX、HTML、CSV 六种格式，单个文件建议不超过 10MB。', 52, 26, 4),
(2, 3, 1, '公司实行标准工时制，工作日为周一至周五，上午 9:00 至下午 18:00，午休 12:00-13:30。迟到 30 分钟以内扣半天年假，超过 30 分钟计旷工半天。', 61, 30, 7),
(2, 3, 2, '报销流程：员工在 OA 系统提交报销单，附发票原件照片，经部门主管审批后转交财务复核，一般 5 个工作日内到账。单次报销超过 5000 元需总监加签。', 59, 29, 4),
(3, 4, 1, '后端采用 FastAPI + SQLAlchemy 2.0 异步架构，按模块划分 model/schema/repository/service/api 五层结构。数据库支持 MySQL 8.4，缓存使用 Redis，对象存储使用 MinIO。', 83, 41, 7),
(3, 4, 2, '认证采用 JWT Bearer Token，登录态与验证码存储于 Redis。接口统一返回 ResponseSchema 结构 {code, message, data}，业务异常通过 BizException 抛出。', 68, 34, 4);

-- ============================================================================
-- 九、工具（4）
-- ============================================================================

INSERT INTO tools (name, description, type, status, config, function_definition, call_count_7d, success_rate, avg_latency, created_by) VALUES
('天气查询', '查询指定城市的实时天气信息', 'http_api', 'enabled',
 '{"method":"GET","url":"https://api.weather.example.com/current","headers":{"X-API-Key":"demo-key"}}',
 '{"name":"get_weather","description":"查询指定城市的天气","parameters":{"type":"object","properties":{"city":{"type":"string","description":"城市名称，如 北京"}},"required":["city"]}}',
 128, 98.50, 230, 'admin'),
('网络搜索', '调用搜索引擎获取最新信息', 'http_api', 'enabled',
 '{"method":"POST","url":"https://api.search.example.com/v1/search"}',
 '{"name":"web_search","description":"搜索互联网信息","parameters":{"type":"object","properties":{"query":{"type":"string","description":"搜索关键词"},"num":{"type":"integer","description":"返回结果数","default":5}},"required":["query"]}}',
 356, 95.20, 480, 'admin'),
('计算器', '执行数学表达式计算', 'builtin', 'enabled',
 '{"precision":10}',
 '{"name":"calculator","description":"计算数学表达式","parameters":{"type":"object","properties":{"expression":{"type":"string","description":"数学表达式，如 2+3*4"}},"required":["expression"]}}',
 89, 99.80, 12, 'admin'),
('代码执行器', '在沙箱环境中执行 Python 代码并返回结果', 'builtin', 'disabled',
 '{"timeout":30,"memory_limit":"512M"}',
 '{"name":"run_code","description":"执行 Python 代码","parameters":{"type":"object","properties":{"code":{"type":"string","description":"Python 代码"}},"required":["code"]}}',
 0, 0.00, 0, 'admin');

-- ============================================================================
-- 十、Agent（4）与版本快照（4）
-- model 按插入顺序引用：1=GPT-4o, 9=DeepSeek Chat, 5=Qwen-Max, 3=Claude 3.5 Sonnet
-- ============================================================================

INSERT INTO agents (name, description, type, status, model_id, config, success_rate, call_count_7d, version, created_by) VALUES
('智能客服助手', '基于知识库的智能客服，回答产品使用问题', 'conversation', 'active', 1,
 '{"system_prompt":"你是融创Agent平台的智能客服助手，请基于知识库回答用户问题。","temperature":0.7,"max_tokens":2048,"knowledge_base":"产品帮助中心"}',
 96.80, 1240, 'v1.2', 'admin'),
('代码审查助手', '自动审查代码质量并给出改进建议', 'analysis', 'active', 10,
 '{"system_prompt":"你是资深代码审查专家，从正确性、性能、安全、可读性维度审查代码。","temperature":0.3,"max_tokens":4096}',
 92.30, 568, 'v1.0', 'admin'),
('营销文案生成器', '根据产品信息生成营销推广文案', 'creative', 'active', 6,
 '{"system_prompt":"你是资深营销文案编辑，擅长撰写吸引人的产品推广文案。","temperature":0.9,"max_tokens":1500}',
 88.50, 320, 'v1.1', 'admin'),
('数据分析助手', '帮助分析数据并生成可视化报告建议', 'analysis', 'draft', 3,
 '{"system_prompt":"你是数据分析专家，能够解读数据并给出业务洞察。","temperature":0.5,"max_tokens":3000}',
 0.00, 0, 'v0.1', 'admin');

INSERT INTO agent_versions (agent_id, version, config, changelog, is_current, published_by, published_at)
SELECT a.id, a.version, a.config, '初始发布版本', 1, 'admin', NOW()
FROM agents a;

-- ============================================================================
-- 十一、V4 增项：DeepSeek 演示供应商升级（§十 裁定：type=openai、endpoint 带 /v1、
--        api_key 为占位符，真实 Key 由开发者本地填入，不得提交入库）
--   V3 种子已含 DeepSeek 供应商（id 5）与模型 deepseek-chat（id 9）；此处按
--   V4 §十 将其升级为演示规格，避免 model_id 重复插入。
-- ============================================================================

UPDATE model_providers SET
  type     = 'openai',
  endpoint = 'https://api.deepseek.com/v1',
  api_key  = 'sk-PLACEHOLDER-fill-locally'
WHERE id = 5;

UPDATE models SET
  capabilities = 'streaming'
WHERE id = 9;

-- ============================================================================
-- 十二、V4 增项：演示账号会话与消息
--   裁定（V4 §十）：admin 2 条、operator 1 条、viewer 无会话。
--   模型：id 9 = deepseek-chat（V4 演示模型，供应商已升级为 /v1 OpenAI 兼容端点）
--   用户：id 1 = admin，id 2 = operator
--   消息生命周期：演示数据全部 completed（streaming/failed/partial 由真实对话产生）
-- ============================================================================

INSERT INTO conversations (user_id, model_id, title, system_prompt) VALUES
(1, 9, 'DeepSeek 平台功能咨询', '你是融创Agent平台助手，请基于平台能力回答用户问题。'),
(1, 6, '通义千问文案改写', NULL),
(2, 7, 'GLM-4 日常问答', NULL);

INSERT INTO messages (conversation_id, role, content, status, prompt_tokens, completion_tokens) VALUES
-- 会话 1（admin / DeepSeek）
(1, 'user', '平台目前支持哪些知识库文件格式？', 'completed', NULL, NULL),
(1, 'assistant', '目前支持 TXT、Markdown、PDF、DOCX、HTML、CSV 六种格式，单个文件建议不超过 10MB。上传后系统会自动分段并向量化，供检索使用。', 'completed', 42, 38),
(1, 'user', '那文档处理失败后怎么重试？', 'completed', NULL, NULL),
(1, 'assistant', '在知识库详情页找到对应文档，点击「重试」即可重新处理；处理状态会实时更新为 processing，完成后变为 completed。', 'completed', 56, 41),
-- 会话 2（admin / Qwen-Plus）
(2, 'user', '把「本产品性能强劲」改写得更专业一些。', 'completed', NULL, NULL),
(2, 'assistant', '建议改为：「本产品具备高性能计算能力，可高效支撑大规模业务场景。」如需面向技术读者，可补充具体指标（如吞吐、延迟）。', 'completed', 30, 45),
-- 会话 3（operator / GLM-4）
(3, 'user', '如何给角色批量分配权限？', 'completed', NULL, NULL),
(3, 'assistant', '进入「系统管理 > 角色管理」，选中目标角色，在权限页勾选所需权限编码后保存即可，用户通过该角色即时获得对应权限。', 'completed', 48, 40);
