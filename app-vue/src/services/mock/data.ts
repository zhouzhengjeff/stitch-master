/** Mock 中文演示数据（§6.4：mock/data 存中文演示数据；对话/统计/系统扩展页仅有 Mock 数据） */
import type {
  Agent, AgentVersion, Model, Provider, Prompt, PromptVersion,
  KnowledgeBase, Document, Segment, Tool, User, Role, Permission,
  Conversation, ConversationTurn, DashboardStats, TrendPoint, AgentRanking, AlertItem,
} from '../types'

const now = () => new Date().toISOString()
const daysAgo = (n: number) => new Date(Date.now() - n * 86400000).toISOString()

// ============ Agent ============
export const mockAgents: Agent[] = [
  {
    id: 1, name: '客服问答助手', type: '对话型', status: 'running',
    description: '面向 C 端用户的智能客服，支持知识库检索与工单转接',
    model_id: 1,
    config: {
      model: { model_id: 1, temperature: 0.7, max_tokens: 2048 },
      prompt: { prompt_id: 1, system_prompt: '你是融创平台的客服助手，请礼貌、准确地回答用户问题。' },
      rag: { enabled: true, knowledge_base_ids: [1], top_k: 5, score_threshold: 0.6 },
      tools: [1, 2],
      advanced: { welcome_message: '您好，我是客服小融，请问有什么可以帮您？', suggested_questions: ['如何重置密码？', '怎么开通账号？'], timeout_seconds: 30 },
    },
    success_rate: 96.8, call_count_7d: 12840, version: 'v2.1', created_by: 'admin',
    created_at: daysAgo(60), updated_at: daysAgo(3),
  },
  {
    id: 2, name: '合同审查助手', type: '工具调用型', status: 'running',
    description: '法务合同条款审查，输出风险点与修改建议',
    model_id: 2,
    config: {
      model: { model_id: 2, temperature: 0.3, max_tokens: 4096 },
      prompt: { prompt_id: 2, system_prompt: '你是资深法务助手，请逐条审查合同条款并给出风险提示。' },
      rag: { enabled: true, knowledge_base_ids: [2], top_k: 8, score_threshold: 0.7 },
      tools: [3],
      advanced: { welcome_message: '请上传或粘贴合同文本。', suggested_questions: [], timeout_seconds: 60 },
    },
    success_rate: 91.2, call_count_7d: 2140, version: 'v1.4', created_by: 'admin',
    created_at: daysAgo(90), updated_at: daysAgo(12),
  },
  {
    id: 3, name: '周报生成器', type: '文本生成型', status: 'stopped',
    description: '汇总团队工作记录，自动生成结构化周报',
    model_id: 1,
    config: {
      model: { model_id: 1, temperature: 0.5, max_tokens: 2048 },
      prompt: { prompt_id: 3, system_prompt: '请根据输入的工作记录生成一份结构化周报。' },
      rag: { enabled: false, knowledge_base_ids: [], top_k: 5, score_threshold: 0.6 },
      tools: [],
      advanced: { welcome_message: '', suggested_questions: [], timeout_seconds: 30 },
    },
    success_rate: 88.5, call_count_7d: 460, version: 'v1.0', created_by: 'operator',
    created_at: daysAgo(30), updated_at: daysAgo(20),
  },
  {
    id: 4, name: '数据看板问答', type: '工具调用型', status: 'running',
    description: '自然语言查询经营数据，调用 BI 工具生成图表',
    model_id: 3,
    config: {
      model: { model_id: 3, temperature: 0.2, max_tokens: 4096 },
      prompt: { prompt_id: 4, system_prompt: '你是数据分析师，将用户问题转换为 BI 查询并解读结果。' },
      rag: { enabled: false, knowledge_base_ids: [], top_k: 5, score_threshold: 0.6 },
      tools: [4],
      advanced: { welcome_message: '试试问我"上个月销售额"。', suggested_questions: ['上月销售额', '本周新增用户'], timeout_seconds: 45 },
    },
    success_rate: 93.4, call_count_7d: 5320, version: 'v3.0', created_by: 'admin',
    created_at: daysAgo(45), updated_at: daysAgo(1),
  },
]

export const mockAgentVersions: AgentVersion[] = [
  { id: 1, agent_id: 1, version: 'v2.1', changelog: '优化检索策略，工单转接成功率提升 4%', config: mockAgents[0].config, is_current: true, published_by: 'admin', created_at: daysAgo(3) },
  { id: 2, agent_id: 1, version: 'v2.0', changelog: '接入新版知识库，支持多轮上下文', config: mockAgents[0].config, is_current: false, published_by: 'admin', created_at: daysAgo(25) },
  { id: 3, agent_id: 1, version: 'v1.0', changelog: '首个发布版本', config: mockAgents[0].config, is_current: false, published_by: 'admin', created_at: daysAgo(60) },
]

// ============ 模型与供应商 ============
export const mockProviders: Provider[] = [
  { id: 1, name: 'OpenAI', api_base: 'https://api.openai.com/v1', api_key_set: true, status: 'connected', models_count: 3, remark: '主力海外供应商', created_at: daysAgo(120) },
  { id: 2, name: '通义千问', api_base: 'https://dashscope.aliyuncs.com/compatible-mode/v1', api_key_set: true, status: 'connected', models_count: 2, remark: '阿里云百炼', created_at: daysAgo(100) },
  { id: 3, name: 'DeepSeek', api_base: 'https://api.deepseek.com/v1', api_key_set: true, status: 'connected', models_count: 1, remark: '高性价比推理', created_at: daysAgo(80) },
  { id: 4, name: '智谱AI', api_base: 'https://open.bigmodel.cn/api/paas/v4', api_key_set: false, status: 'unverified', models_count: 0, remark: '', created_at: daysAgo(5) },
]

export const mockModels: Model[] = [
  { id: 1, name: 'gpt-4o', provider_id: 1, provider_name: 'OpenAI', model_type: 'chat', base_url: 'https://api.openai.com/v1', api_key_set: true, max_tokens: 4096, temperature: 0.7, status: 'enabled', description: '多模态旗舰模型', created_at: daysAgo(120) },
  { id: 2, name: 'qwen-max', provider_id: 2, provider_name: '通义千问', model_type: 'chat', base_url: 'https://dashscope.aliyuncs.com/compatible-mode/v1', api_key_set: true, max_tokens: 8192, temperature: 0.7, status: 'enabled', description: '通义千问旗舰', created_at: daysAgo(100) },
  { id: 3, name: 'deepseek-chat', provider_id: 3, provider_name: 'DeepSeek', model_type: 'chat', base_url: 'https://api.deepseek.com/v1', api_key_set: true, max_tokens: 8192, temperature: 0.5, status: 'enabled', description: 'V3 通用对话', created_at: daysAgo(80) },
  { id: 4, name: 'text-embedding-3-large', provider_id: 1, provider_name: 'OpenAI', model_type: 'embedding', base_url: '', api_key_set: true, max_tokens: 8191, temperature: 0, status: 'enabled', description: '向量化模型', created_at: daysAgo(90) },
  { id: 5, name: 'gpt-3.5-turbo', provider_id: 1, provider_name: 'OpenAI', model_type: 'chat', base_url: '', api_key_set: true, max_tokens: 4096, temperature: 0.7, status: 'disabled', description: '低成本对话（已弃用）', created_at: daysAgo(150) },
]

// ============ Prompt ============
export const mockPrompts: Prompt[] = [
  { id: 1, name: '客服助手系统提示词', description: '客服场景的通用系统提示词，含转人工规则', content: '你是融创平台的客服助手…（正文略，共 486 字）', variables: ['user_name', 'channel'], version: 'v3.2', status: 'published', updated_by: 'admin', created_at: daysAgo(90), updated_at: daysAgo(2) },
  { id: 2, name: '合同审查提示词', description: '法务条款审查，输出风险等级与修改建议', content: '你是资深法务助手，请按以下维度审查…', variables: ['contract_type'], version: 'v1.4', status: 'published', updated_by: 'admin', created_at: daysAgo(80), updated_at: daysAgo(12) },
  { id: 3, name: '周报生成提示词', description: '工作记录 → 结构化周报', content: '请将以下工作记录整理为周报，包含…', variables: ['team_name'], version: 'v1.0', status: 'draft', updated_by: 'operator', created_at: daysAgo(30), updated_at: daysAgo(20) },
  { id: 4, name: '数据解读提示词', description: 'BI 查询结果解读与归因分析', content: '你是数据分析师，请解读以下查询结果…', variables: ['metric', 'period'], version: 'v2.0', status: 'published', updated_by: 'admin', created_at: daysAgo(50), updated_at: daysAgo(6) },
]

export const mockPromptVersions: PromptVersion[] = [
  { id: 1, prompt_id: 1, version: 'v3.2', content: '当前版本内容…', changelog: '新增工单转接规则', is_current: true, published_by: 'admin', created_at: daysAgo(2) },
  { id: 2, prompt_id: 1, version: 'v3.1', content: '历史版本内容…', changelog: '补充多轮对话指引', is_current: false, published_by: 'admin', created_at: daysAgo(18) },
  { id: 3, prompt_id: 1, version: 'v3.0', content: '历史版本内容…', changelog: '适配新版知识库', is_current: false, published_by: 'admin', created_at: daysAgo(40) },
]

// ============ 知识库 ============
export const mockKnowledgeBases: KnowledgeBase[] = [
  { id: 1, name: '产品使用手册', description: '平台全模块操作说明与常见问题', doc_count: 12, segment_count: 486, chunk_size: 500, chunk_overlap: 50, retrieval_top_k: 5, score_threshold: 0.6, status: 'active', created_at: daysAgo(70) },
  { id: 2, name: '法务知识库', description: '标准合同模板、法规条款与审查要点', doc_count: 8, segment_count: 1240, chunk_size: 800, chunk_overlap: 100, retrieval_top_k: 8, score_threshold: 0.7, status: 'active', created_at: daysAgo(60) },
  { id: 3, name: '销售话术库', description: '一线销售标准话术与异议应对', doc_count: 5, segment_count: 320, chunk_size: 400, chunk_overlap: 40, retrieval_top_k: 5, score_threshold: 0.6, status: 'inactive', created_at: daysAgo(20) },
]

export const mockDocuments: Document[] = [
  { id: 1, knowledge_base_id: 1, filename: '平台快速上手指南.pdf', file_size: 2_400_000, file_type: 'pdf', status: 'completed', segment_count: 86, minio_path: 'knowledge-docs/kb1/quick-start.pdf', error_message: '', created_at: daysAgo(60) },
  { id: 2, knowledge_base_id: 1, filename: '系统管理操作手册.docx', file_size: 1_100_000, file_type: 'docx', status: 'completed', segment_count: 124, minio_path: 'knowledge-docs/kb1/system-manual.docx', error_message: '', created_at: daysAgo(55) },
  { id: 3, knowledge_base_id: 1, filename: '常见问题FAQ.md', file_size: 60_000, file_type: 'md', status: 'processing', segment_count: 0, minio_path: 'knowledge-docs/kb1/faq.md', error_message: '', created_at: daysAgo(0.02) },
  { id: 4, knowledge_base_id: 1, filename: '权限设计说明.pdf', file_size: 900_000, file_type: 'pdf', status: 'failed', segment_count: 0, minio_path: 'knowledge-docs/kb1/rbac.pdf', error_message: '解析超时：文件加密无法读取', created_at: daysAgo(2) },
]

export const mockSegments: Segment[] = [
  { id: 1, document_id: 1, content: '3.2 登录与验证码：登录页支持账号密码 + 图形验证码，验证码 5 分钟内有效，输错可点击刷新…', char_count: 480, index: 0, created_at: daysAgo(60) },
  { id: 2, document_id: 1, content: '3.3 工作台：数据大盘展示 Agent 总数、运行中数量、近 7 日调用与 Token 消耗…', char_count: 396, index: 1, created_at: daysAgo(60) },
  { id: 3, document_id: 2, content: '用户管理支持分页搜索，新建用户默认未激活，需在角色分配后启用…', char_count: 312, index: 0, created_at: daysAgo(55) },
]

// ============ 工具 ============
export const mockTools: Tool[] = [
  { id: 1, name: '工单创建', type: 'http_api', description: '调用客服系统接口创建工单', status: 'enabled', call_count_7d: 1240, success_rate: 99.2, avg_latency: 320, created_at: daysAgo(80) },
  { id: 2, name: '用户信息查询', type: 'http_api', description: '按手机号/邮箱查询用户档案', status: 'enabled', call_count_7d: 5600, success_rate: 98.7, avg_latency: 180, created_at: daysAgo(80) },
  { id: 3, name: '合同条款比对', type: 'function', description: '本地实现的条款差异比对函数', status: 'enabled', call_count_7d: 210, success_rate: 95.1, avg_latency: 1200, created_at: daysAgo(70) },
  { id: 4, name: 'BI 查询', type: 'http_api', description: '自然语言转 SQL 查询经营数据', status: 'disabled', call_count_7d: 0, success_rate: 0, avg_latency: 0, created_at: daysAgo(40) },
]

// ============ 系统 ============
export const mockRoles: Role[] = [
  { id: 1, code: 'admin', name: '管理员', description: '全部 56 个权限', permission_count: 56, created_at: daysAgo(120) },
  { id: 2, code: 'operator', name: '运营人员', description: '全部业务权限（无 agent:delete）+ 系统三件套只读', permission_count: 44, created_at: daysAgo(120) },
  { id: 3, code: 'viewer', name: '只读访客', description: '各模块只读 + 系统三件套只读', permission_count: 12, created_at: daysAgo(120) },
]

export const mockUsers: User[] = [
  { id: 1, username: 'admin', email: 'admin@rongchuang.local', is_active: true, is_superuser: true, roles: [mockRoles[0]], last_login: daysAgo(0.1), created_at: daysAgo(120) },
  { id: 2, username: 'operator', email: 'operator@rongchuang.local', is_active: true, is_superuser: false, roles: [mockRoles[1]], last_login: daysAgo(1), created_at: daysAgo(90) },
  { id: 3, username: 'viewer', email: 'viewer@rongchuang.local', is_active: true, is_superuser: false, roles: [mockRoles[2]], last_login: daysAgo(3), created_at: daysAgo(90) },
  { id: 4, username: 'zhangsan', email: 'zhangsan@rongchuang.local', is_active: false, is_superuser: false, roles: [mockRoles[2]], last_login: daysAgo(15), created_at: daysAgo(30) },
]

export const mockPermissions: Permission[] = [
  { id: 1, code: 'agent:read', name: '查看 Agent', description: '查看 Agent 列表与详情', created_at: daysAgo(120) },
  { id: 2, code: 'agent:create', name: '创建 Agent', description: '新建 Agent', created_at: daysAgo(120) },
  { id: 3, code: 'system:user:list', name: '查看用户', description: '查看用户列表', created_at: daysAgo(120) },
]

// ============ 对话日志（Mock） ============
export const mockConversations: Conversation[] = [
  { id: 'c-1024', title: '如何开通子账号？', agent_name: '客服问答助手', user_name: 'zhangsan', channel: '网页', turn_count: 6, total_tokens: 3480, status: 'completed', started_at: daysAgo(0.2), duration: '3分12秒' },
  { id: 'c-1023', title: '采购合同付款条款审查', agent_name: '合同审查助手', user_name: 'lisi', channel: 'API', turn_count: 3, total_tokens: 8920, status: 'completed', started_at: daysAgo(0.5), duration: '1分48秒' },
  { id: 'c-1022', title: '生成研发部本周周报', agent_name: '周报生成器', user_name: 'wangwu', channel: '网页', turn_count: 2, total_tokens: 2100, status: 'aborted', started_at: daysAgo(1.1), duration: '26秒' },
  { id: 'c-1021', title: '上月华南区销售额', agent_name: '数据看板问答', user_name: 'zhaoliu', channel: '网页', turn_count: 4, total_tokens: 5300, status: 'error', started_at: daysAgo(2.3), duration: '58秒' },
]

export const mockConversationTurns: ConversationTurn[] = [
  {
    id: 't1', role: 'user', content: '如何开通子账号？', timestamp: daysAgo(0.2), latency_ms: 0, tokens: 12,
    trace: [{ step: '接收消息', detail: 'channel=网页, session=c-1024', duration_ms: 2 }],
  },
  {
    id: 't2', role: 'assistant', content: '开通子账号请按以下步骤：1) 管理员登录后进入「系统管理 › 用户管理」；2) 点击「新建用户」填写账号信息；3) 在角色分配中授予对应角色…',
    timestamp: daysAgo(0.2), latency_ms: 1840, tokens: 486,
    trace: [
      { step: 'Prompt 组装', detail: 'system=客服助手系统提示词 v3.2, history=2 轮', duration_ms: 35 },
      { step: 'RAG 检索', detail: '知识库「产品使用手册」命中 3 段，最高分 0.87', duration_ms: 420 },
      { step: 'LLM 调用', detail: 'gpt-4o, temperature=0.7, stream=true', duration_ms: 1320 },
    ],
    sources: ['系统管理操作手册.docx › 段落 #12', '常见问题FAQ.md › 段落 #3'],
  },
]

// ============ 数据统计（Mock） ============
export const mockDashboardStats: DashboardStats = {
  total_agents: 4, running_agents: 3,
  total_conversations: 86240, conversations_7d: 20760,
  total_tokens: 128_400_000, tokens_7d: 18_600_000,
  avg_success_rate: 93.6, avg_latency: 1420,
}

export const mockTrend: TrendPoint[] = Array.from({ length: 7 }, (_, i) => {
  const d = new Date(Date.now() - (6 - i) * 86400000)
  return {
    date: `${d.getMonth() + 1}/${d.getDate()}`,
    calls: 2400 + Math.round(Math.sin(i * 1.3) * 600) + i * 180,
    tokens: 2_100_000 + i * 240_000,
    success_rate: 92 + (i % 3) * 1.4,
  }
})

export const mockRanking: AgentRanking[] = [
  { id: 1, name: '客服问答助手', calls: 12840, success_rate: 96.8 },
  { id: 4, name: '数据看板问答', calls: 5320, success_rate: 93.4 },
  { id: 2, name: '合同审查助手', calls: 2140, success_rate: 91.2 },
  { id: 3, name: '周报生成器', calls: 460, success_rate: 88.5 },
]

export const mockAlerts: AlertItem[] = [
  { id: 1, level: 'critical', title: 'Agent「数据看板问答」错误率突增', detail: '近 1 小时错误率 12.4%（阈值 5%），疑似 BI 接口超时', time: daysAgo(0.05), resolved: false },
  { id: 2, level: 'warning', title: '知识库文档解析失败', detail: '「权限设计说明.pdf」解析超时，已重试 2 次', time: daysAgo(2), resolved: false },
  { id: 3, level: 'info', title: '周报任务完成', detail: '上周用量统计报表已生成', time: daysAgo(3), resolved: true },
]

export const mockNow = now
