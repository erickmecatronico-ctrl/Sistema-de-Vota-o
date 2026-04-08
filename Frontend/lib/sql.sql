CREATE DATABASE sistema_votacao;

CREATE TABLE administradores (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    login VARCHAR(50) NOT NULL UNIQUE,
    senha_hash VARCHAR(255) NOT NULL,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE candidatos (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    numero INTEGER,
    foto_url TEXT,
    ativo BOOLEAN DEFAULT TRUE,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS eleitores (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    codigo_verificacao VARCHAR(10) NOT NULL UNIQUE,
    status BOOLEAN NOT NULL DEFAULT FALSE,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE votos (
    id SERIAL PRIMARY KEY,
    eleitor_id INTEGER NOT NULL UNIQUE REFERENCES eleitores(id) ON DELETE CASCADE,
    candidato_id INTEGER NOT NULL REFERENCES candidatos(id),
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_eleitores_cpf ON eleitores(cpf);
CREATE INDEX idx_eleitores_codigo ON eleitores(codigo_verificacao);
CREATE INDEX idx_votos_candidato ON votos(candidato_id);

INSERT INTO administradores (nome, login, senha_hash)
VALUES (
    'Administrador',
    'admin',
    '$2y$10$CdM5wrDAKvYWy3/iPyLhQeJ5NDekiCFJZFAVdMwx1Po0SnikWlJEa'
);

//criar eleitores
INSERT INTO eleitores (codigo_verificacao, status, nome, cpf) VALUES
('XKQZP', false, 'ADEMARIO MENDES DA SILVA', '222.222.222-33'),
