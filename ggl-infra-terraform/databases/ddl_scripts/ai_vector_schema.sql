-- Enable pgvector extension for Vector Embeddings & Similarity Search
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Table 1: Document Vector Embeddings (RAG Store)
CREATE TABLE IF NOT EXISTS document_embeddings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    document_id VARCHAR(255) NOT NULL,
    chunk_index INT NOT NULL,
    content TEXT NOT NULL,
    metadata JSONB DEFAULT '{}'::jsonb,
    embedding vector(1536), -- 1536 dimensions for OpenAI / Vertex AI embeddings
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create HNSW Vector Index for fast Approximate Nearest Neighbor (ANN) search
CREATE INDEX IF NOT EXISTS idx_document_embeddings_hnsw 
ON document_embeddings USING hnsw (embedding vector_cosine_ops)
WITH (m = 16, ef_construction = 64);

-- Table 2: Agentic Workflow Execution Audit Log
CREATE TABLE IF NOT EXISTS agent_executions (
    execution_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    agent_name VARCHAR(100) NOT NULL,
    user_prompt TEXT NOT NULL,
    agent_response TEXT,
    tool_calls JSONB,
    total_tokens_used INT DEFAULT 0,
    latency_ms INT DEFAULT 0,
    status VARCHAR(50) DEFAULT 'SUCCESS',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Table 3: Guardrail Security Violation Logs
CREATE TABLE IF NOT EXISTS guardrail_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    service_name VARCHAR(100) NOT NULL,
    violation_type VARCHAR(100) NOT NULL, -- e.g., 'PROMPT_INJECTION', 'PII_LEAK', 'HALLUCINATION'
    blocked_input TEXT,
    severity VARCHAR(20) DEFAULT 'HIGH',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
