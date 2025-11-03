-- =============================================
-- BANCO DE DADOS: PLATAFORMA SEEDTRACE (ATUALIZADO)
-- =============================================

-- Criar banco de dados
DROP DATABASE IF EXISTS seedtrace_db;
CREATE DATABASE seedtrace_db;
USE seedtrace_db;

-- =============================================
-- TABELAS PRINCIPAIS (ATUALIZADAS)
-- =============================================

-- Tabela FUNCIONARIO (mantida igual)
CREATE TABLE FUNCIONARIO (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    cpf VARCHAR(11) NOT NULL UNIQUE,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    telefone VARCHAR(15),
    senha VARCHAR(255) NOT NULL,
    cargo VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- Tabela AGRICULTOR (mantida igual)
CREATE TABLE AGRICULTOR (
    id_agricultor INT AUTO_INCREMENT PRIMARY KEY,
    cpf VARCHAR(11) NOT NULL UNIQUE,
    nome VARCHAR(100) NOT NULL,
    data_nascimento DATE NOT NULL,
    telefone VARCHAR(15) NOT NULL,
    municipio VARCHAR(50) NOT NULL,
    endereco VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- Tabela FORNECEDOR (mantida igual)
CREATE TABLE FORNECEDOR (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cnpj VARCHAR(14) NOT NULL UNIQUE,
    telefone VARCHAR(15),
    endereco VARCHAR(200),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela LOTE_SEMENTE (ATUALIZADA - adicionado id_estoque)
CREATE TABLE LOTE_SEMENTE (
    id_lote INT AUTO_INCREMENT PRIMARY KEY,
    id_fornecedor INT NOT NULL,
    id_estoque INT, -- NOVA COLUNA ADICIONADA
    tipo_semente VARCHAR(50) NOT NULL,
    variedade VARCHAR(50) NOT NULL,
    quantidade DECIMAL(10,2) NOT NULL,
    data_compra DATE NOT NULL,
    numero_nota VARCHAR(50) NOT NULL,
    validade DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (id_fornecedor) REFERENCES FORNECEDOR(id_fornecedor)
);

-- Tabela ARMAZEM (mantida igual)
CREATE TABLE ARMAZEM (
    id_armazem INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL,
    localizacao VARCHAR(100) NOT NULL,
    capacidade DECIMAL(10,2) NOT NULL,
    responsavel VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- =============================================
-- TABELAS DE RELACIONAMENTO E OPERAÇÕES (ATUALIZADAS)
-- =============================================

-- Tabela ESTOQUE (mantida igual)
CREATE TABLE ESTOQUE (
    id_estoque INT AUTO_INCREMENT PRIMARY KEY,
    id_lote INT NOT NULL,
    id_armazem INT NOT NULL,
    quantidade DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_lote) REFERENCES LOTE_SEMENTE(id_lote),
    FOREIGN KEY (id_armazem) REFERENCES ARMAZEM(id_armazem)
);

-- Tabela ENTREGA (ATUALIZADA - removido id_lote)
CREATE TABLE ENTREGA (
    id_entrega INT AUTO_INCREMENT PRIMARY KEY,
    id_agricultor INT NOT NULL,
    id_funcionario INT NOT NULL,
    -- id_lote REMOVIDO (agora vai para a tabela ENTREGA_LOTE)
    quantidade_total DECIMAL(10,2) NOT NULL, -- Quantidade total da entrega
    data_planejada DATE NOT NULL,
    data_entrega DATE,
    status ENUM('AGUARDANDO', 'A_CAMINHO', 'ENTREGUE', 'CANCELADA') DEFAULT 'AGUARDANDO',
    assinatura TEXT,
    observacoes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_agricultor) REFERENCES AGRICULTOR(id_agricultor),
    FOREIGN KEY (id_funcionario) REFERENCES FUNCIONARIO(id_funcionario)
);

-- NOVA TABELA: ENTREGA_LOTE (para múltiplos lotes por entrega)
CREATE TABLE ENTREGA_LOTE (
    id_entrega_lote INT AUTO_INCREMENT PRIMARY KEY,
    id_entrega INT NOT NULL,
    id_lote INT NOT NULL,
    quantidade DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_entrega) REFERENCES ENTREGA(id_entrega) ON DELETE CASCADE,
    FOREIGN KEY (id_lote) REFERENCES LOTE_SEMENTE(id_lote),
    UNIQUE KEY unique_entrega_lote (id_entrega, id_lote)
);

-- Tabela RASTREIO_ENTREGA (mantida igual)
CREATE TABLE RASTREIO_ENTREGA (
    id_rastreio INT AUTO_INCREMENT PRIMARY KEY,
    id_entrega INT NOT NULL,
    localizacao VARCHAR(100) NOT NULL,
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL,
    observacao VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_entrega) REFERENCES ENTREGA(id_entrega)
);

-- Tabela MOVIMENTACAO (mantida igual)
CREATE TABLE MOVIMENTACAO (
    id_movimentacao INT AUTO_INCREMENT PRIMARY KEY,
    id_estoque INT NOT NULL,
    tipo ENUM('ENTRADA', 'SAIDA', 'AJUSTE') NOT NULL,
    quantidade DECIMAL(10,2) NOT NULL,
    data_movimento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    motivo VARCHAR(200) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_estoque) REFERENCES ESTOQUE(id_estoque)
);

-- =============================================
-- TABELAS DE AUDITORIA E RELATÓRIOS (mantidas iguais)
-- =============================================

-- Tabela LOG_ACESSO (mantida igual)
CREATE TABLE LOG_ACESSO (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    tipo_usuario ENUM('FUNCIONARIO', 'AGRICULTOR') NOT NULL,
    data_acesso TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip VARCHAR(45) NOT NULL,
    acao VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela RELATORIO (mantida igual)
CREATE TABLE RELATORIO (
    id_relatorio INT AUTO_INCREMENT PRIMARY KEY,
    tipo VARCHAR(50) NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    parametros JSON,
    arquivo VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_funcionario INT NOT NULL,
    FOREIGN KEY (id_funcionario) REFERENCES FUNCIONARIO(id_funcionario)
);

-- Tabela ALERTA_ESTOQUE (mantida igual)
CREATE TABLE ALERTA_ESTOQUE (
    id_alerta INT AUTO_INCREMENT PRIMARY KEY,
    id_estoque INT NOT NULL,
    tipo ENUM('ESTOQUE_BAIXO', 'VALIDADE_PROXIMA', 'ESTOQUE_ZERADO') NOT NULL,
    nivel ENUM('BAIXO', 'MEDIO', 'ALTO') NOT NULL,
    mensagem VARCHAR(200) NOT NULL,
    data_alerta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_resolvido BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_estoque) REFERENCES ESTOQUE(id_estoque)
);

-- =============================================
-- ATUALIZAÇÃO DA FOREIGN KEY EM LOTE_SEMENTE
-- =============================================

-- Agora que a tabela ESTOQUE foi criada, atualizamos a foreign key
ALTER TABLE LOTE_SEMENTE 
ADD CONSTRAINT fk_lote_estoque 
FOREIGN KEY (id_estoque) REFERENCES ESTOQUE(id_estoque);

-- =============================================
-- ÍNDICES PARA MELHOR PERFORMANCE (ATUALIZADOS)
-- =============================================

-- Índices para FUNCIONARIO
CREATE INDEX idx_funcionario_cpf ON FUNCIONARIO(cpf);
CREATE INDEX idx_funcionario_email ON FUNCIONARIO(email);

-- Índices para AGRICULTOR
CREATE INDEX idx_agricultor_cpf ON AGRICULTOR(cpf);
CREATE INDEX idx_agricultor_municipio ON AGRICULTOR(municipio);
CREATE INDEX idx_agricultor_data_nascimento ON AGRICULTOR(data_nascimento);

-- Índices para FORNECEDOR
CREATE INDEX idx_fornecedor_cnpj ON FORNECEDOR(cnpj);

-- Índices para LOTE_SEMENTE
CREATE INDEX idx_lote_tipo_semente ON LOTE_SEMENTE(tipo_semente);
CREATE INDEX idx_lote_validade ON LOTE_SEMENTE(validade);
CREATE INDEX idx_lote_fornecedor ON LOTE_SEMENTE(id_fornecedor);
CREATE INDEX idx_lote_estoque ON LOTE_SEMENTE(id_estoque); -- NOVO ÍNDICE

-- Índices para ESTOQUE
CREATE INDEX idx_estoque_lote_armazem ON ESTOQUE(id_lote, id_armazem);
CREATE INDEX idx_estoque_quantidade ON ESTOQUE(quantidade);

-- Índices para ENTREGA
CREATE INDEX idx_entrega_status ON ENTREGA(status);
CREATE INDEX idx_entrega_data_planejada ON ENTREGA(data_planejada);
CREATE INDEX idx_entrega_agricultor ON ENTREGA(id_agricultor);
CREATE INDEX idx_entrega_funcionario ON ENTREGA(id_funcionario);

-- Índices para ENTREGA_LOTE (NOVOS)
CREATE INDEX idx_entrega_lote_entrega ON ENTREGA_LOTE(id_entrega);
CREATE INDEX idx_entrega_lote_lote ON ENTREGA_LOTE(id_lote);
CREATE INDEX idx_entrega_lote_composto ON ENTREGA_LOTE(id_entrega, id_lote);

-- Índices para RASTREIO_ENTREGA
CREATE INDEX idx_rastreio_entrega_data ON RASTREIO_ENTREGA(id_entrega, data_hora);

-- Índices para MOVIMENTACAO
CREATE INDEX idx_movimentacao_tipo_data ON MOVIMENTACAO(tipo, data_movimento);

-- Índices para LOG_ACESSO
CREATE INDEX idx_log_usuario_data ON LOG_ACESSO(id_usuario, data_acesso);
CREATE INDEX idx_log_tipo_usuario ON LOG_ACESSO(tipo_usuario);

-- Índices para RELATORIO
CREATE INDEX idx_relatorio_tipo_data ON RELATORIO(tipo, data_inicio);

-- Índices para ALERTA_ESTOQUE
CREATE INDEX idx_alerta_tipo_resolvido ON ALERTA_ESTOQUE(tipo, is_resolvido);

-- =============================================
-- STORED PROCEDURES E TRIGGERS (ATUALIZADOS)
-- =============================================

DELIMITER //

-- Procedure para verificar saldo não negativo (mantida)
CREATE PROCEDURE VerificarSaldoEstoque(
    IN p_id_estoque INT,
    IN p_quantidade DECIMAL(10,2),
    OUT p_saldo_suficiente BOOLEAN
)
BEGIN
    DECLARE saldo_atual DECIMAL(10,2);

    SELECT quantidade INTO saldo_atual
    FROM ESTOQUE
    WHERE id_estoque = p_id_estoque;

    IF saldo_atual >= p_quantidade THEN
        SET p_saldo_suficiente = TRUE;
    ELSE
        SET p_saldo_suficiente = FALSE;
    END IF;
END //

-- Trigger para atualizar estoque após movimentação (mantida)
CREATE TRIGGER AfterMovimentacaoInsert
AFTER INSERT ON MOVIMENTACAO
FOR EACH ROW
BEGIN
    IF NEW.tipo = 'SAIDA' THEN
        UPDATE ESTOQUE
        SET quantidade = quantidade - NEW.quantidade,
            updated_at = CURRENT_TIMESTAMP
        WHERE id_estoque = NEW.id_estoque;
    ELSE
        UPDATE ESTOQUE
        SET quantidade = quantidade + NEW.quantidade,
            updated_at = CURRENT_TIMESTAMP
        WHERE id_estoque = NEW.id_estoque;
    END IF;
END //

-- Trigger para validar data de entrega (ATUALIZADA)
CREATE TRIGGER BeforeEntregaUpdate
BEFORE UPDATE ON ENTREGA
FOR EACH ROW
BEGIN
    IF NEW.data_entrega IS NOT NULL AND NEW.data_entrega < OLD.data_planejada THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Data de entrega não pode ser anterior à data planejada';
    END IF;

    IF NEW.status = 'ENTREGUE' AND NEW.data_entrega IS NULL THEN
        SET NEW.data_entrega = CURRENT_DATE;
    END IF;
END //

-- Trigger para criar alerta de estoque baixo (mantida)
CREATE TRIGGER AfterEstoqueUpdate
AFTER UPDATE ON ESTOQUE
FOR EACH ROW
BEGIN
    DECLARE estoque_minimo DECIMAL(10,2) DEFAULT 10.00;

    IF NEW.quantidade < estoque_minimo AND NEW.quantidade > 0 THEN
        INSERT INTO ALERTA_ESTOQUE (id_estoque, tipo, nivel, mensagem)
        VALUES (NEW.id_estoque, 'ESTOQUE_BAIXO', 'MEDIO',
                CONCAT('Estoque baixo: ', NEW.quantidade, ' unidades restantes'));

    ELSEIF NEW.quantidade = 0 THEN
        INSERT INTO ALERTA_ESTOQUE (id_estoque, tipo, nivel, mensagem)
        VALUES (NEW.id_estoque, 'ESTOQUE_ZERADO', 'ALTO',
                'Estoque zerado para este lote');
    END IF;
END //

-- NOVA Procedure para adicionar lote a uma entrega
CREATE PROCEDURE AdicionarLoteEntrega(
    IN p_id_entrega INT,
    IN p_id_lote INT,
    IN p_quantidade DECIMAL(10,2)
)
BEGIN
    DECLARE v_estoque_disponivel DECIMAL(10,2);
    DECLARE v_id_estoque INT;

    -- Verificar estoque disponível
    SELECT e.quantidade, e.id_estoque INTO v_estoque_disponivel, v_id_estoque
    FROM ESTOQUE e
    WHERE e.id_lote = p_id_lote;

    IF v_estoque_disponivel >= p_quantidade THEN
        -- Inserir na tabela ENTREGA_LOTE
        INSERT INTO ENTREGA_LOTE (id_entrega, id_lote, quantidade)
        VALUES (p_id_entrega, p_id_lote, p_quantidade);
        
        -- Atualizar quantidade total na entrega
        UPDATE ENTREGA 
        SET quantidade_total = quantidade_total + p_quantidade
        WHERE id_entrega = p_id_entrega;
    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantidade indisponível em estoque';
    END IF;
END //

-- Procedure para gerar relatório de estoque (mantida)
CREATE PROCEDURE GerarRelatorioEstoque(
    IN p_data_inicio DATE,
    IN p_data_fim DATE
)
BEGIN
    SELECT
        a.nome as armazem,
        ls.tipo_semente,
        ls.variedade,
        e.quantidade,
        ls.validade,
        DATEDIFF(ls.validade, CURDATE()) as dias_para_vencer
    FROM ESTOQUE e
    JOIN ARMAZEM a ON e.id_armazem = a.id_armazem
    JOIN LOTE_SEMENTE ls ON e.id_lote = ls.id_lote
    WHERE e.updated_at BETWEEN p_data_inicio AND p_data_fim
    ORDER BY a.nome, ls.tipo_semente;
END //

DELIMITER ;

-- =============================================
-- INSERÇÃO DE DADOS DE EXEMPLO (ATUALIZADO)
-- =============================================

-- Inserir funcionários exemplo
INSERT INTO FUNCIONARIO (cpf, nome, email, telefone, senha, cargo) VALUES
('12345678901', 'Maria Luiza Andrade', 'maria.andrade@ipa.br', '81999998888', '$2y$10$ExampleHash123', 'Técnica Agrícola'),
('98765432100', 'João Silva Santos', 'joao.santos@ipa.br', '81988887777', '$2y$10$ExampleHash456', 'Coordenador');

-- Inserir agricultores exemplo
INSERT INTO AGRICULTOR (cpf, nome, data_nascimento, telefone, municipio, endereco) VALUES
('11122233344', 'João Ribeiro', '1980-05-15', '81977776666', 'Vitória de Santo Antão', 'Sítio São José, Zona Rural'),
('55566677788', 'Ana Maria Oliveira', '1975-12-20', '81966665555', 'Gravatá', 'Rua Principal, 123');

-- Inserir fornecedores exemplo
INSERT INTO FORNECEDOR (nome, cnpj, telefone, endereco, email) VALUES
('Sementes Nordeste Ltda', '12345678000195', '81333334444', 'Av. das Sementes, 1000 - Recife/PE', 'contato@sementesnordeste.com.br'),
('AgroSul Sementes', '98765432000110', '81322223333', 'Rua do Comércio, 500 - Caruaru/PE', 'vendas@agrosul.com.br');

-- =============================================
-- MENSAGEM DE CONFIRMAÇÃO
-- =============================================

SELECT 'Banco de dados SeedTrace ATUALIZADO com sucesso!' as Status;

-- Mostrar todas as tabelas criadas
SHOW TABLES;