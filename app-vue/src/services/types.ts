/** 前端类型定义（snake_case，镜像后端 Pydantic Read Schema，§6.9 ①） */

// ---------- 通用 ----------
export interface AgentConfig {
  model: { model_id: number | null; temperature: number; max_tokens: number }
  prompt: { prompt_id: number | null; system_prompt: string }
  rag: { enabled: boolean; knowledge_base_ids: number[]; top_k: number; score_threshold: number }
  tools: number[]
  advanced: { welcome_message: string; suggested_questions: string[]; timeout_seconds: number }
}

// ---------- Agent ----------
export interface Agent {
  id: number
  name: string
  type: string
  status: 'running' | 'stopped'
  description: string
  model_id: number | null
  config: AgentConfig
  success_rate: number
  call_count_7d: number
  version: string
  created_by: string
  created_at: string
  updated_at: string
}

export interface AgentVersion {
  id: number
  agent_id: number
  version: string
  changelog: string
  config: AgentConfig
  is_current: boolean
  published_by: string
  created_at: string
}

// ---------- 模型 ----------
export interface Model {
  id: number
  name: string
  provider_id: number
  provider_name?: string
  model_type: string
  base_url?: string
  api_key_set: boolean
  max_tokens: number
  temperature: number
  status: 'enabled' | 'disabled'
  description: string
  created_at: string
}

// ---------- 供应商 ----------
export interface Provider {
  id: number
  name: string
  api_base: string
  api_key_set: boolean
  status: 'connected' | 'unverified' | 'error'
  models_count: number
  remark: string
  created_at: string
}

// ---------- Prompt ----------
export interface Prompt {
  id: number
  name: string
  description: string
  content: string
  variables: string[]
  version: string
  status: 'published' | 'draft'
  updated_by: string
  created_at: string
  updated_at: string
}

export interface PromptVersion {
  id: number
  prompt_id: number
  version: string
  content: string
  changelog: string
  is_current: boolean
  published_by: string
  created_at: string
}

// ---------- 知识库 ----------
export interface KnowledgeBase {
  id: number
  name: string
  description: string
  doc_count: number
  segment_count: number
  chunk_size: number
  chunk_overlap: number
  retrieval_top_k: number
  score_threshold: number
  status: 'active' | 'inactive'
  created_at: string
}

export interface Document {
  id: number
  knowledge_base_id: number
  filename: string
  file_size: number
  file_type: string
  status: 'pending' | 'processing' | 'completed' | 'failed'
  segment_count: number
  minio_path: string
  error_message: string
  created_at: string
}

export interface Segment {
  id: number
  document_id: number
  content: string
  char_count: number
  index: number
  created_at: string
}

export interface RetrievalTestResult {
  segments: { segment_id: number; content: string; score: number; document_name: string }[]
  latency_ms: number
}

// ---------- 工具 ----------
export interface Tool {
  id: number
  name: string
  type: 'http_api' | 'function'
  description: string
  status: 'enabled' | 'disabled'
  call_count_7d: number
  success_rate: number
  avg_latency: number
  created_at: string
}

// ---------- 系统 ----------
export interface User {
  id: number
  username: string
  email: string
  is_active: boolean
  is_superuser: boolean
  roles: Role[]
  last_login: string
  created_at: string
}

export interface Role {
  id: number
  code: string
  name: string
  description: string
  permission_count?: number
  created_at: string
}

export interface Permission {
  id: number
  code: string
  name: string
  description: string
  created_at: string
}

// ---------- 对话日志（Mock，后端未实现） ----------
export interface Conversation {
  id: string
  title: string
  agent_name: string
  user_name: string
  channel: string
  turn_count: number
  total_tokens: number
  status: 'completed' | 'aborted' | 'error'
  started_at: string
  duration: string
}

export interface ConversationTurn {
  id: string
  role: 'user' | 'assistant'
  content: string
  timestamp: string
  latency_ms: number
  tokens: number
  trace: { step: string; detail: string; duration_ms: number }[]
  sources?: string[]
}

// ---------- 数据统计（Mock，后端未实现） ----------
export interface DashboardStats {
  total_agents: number
  running_agents: number
  total_conversations: number
  conversations_7d: number
  total_tokens: number
  tokens_7d: number
  avg_success_rate: number
  avg_latency: number
}

export interface TrendPoint {
  date: string
  calls: number
  tokens: number
  success_rate: number
}

export interface AgentRanking {
  id: number
  name: string
  calls: number
  success_rate: number
}

export interface AlertItem {
  id: number
  level: 'info' | 'warning' | 'critical'
  title: string
  detail: string
  time: string
  resolved: boolean
}
