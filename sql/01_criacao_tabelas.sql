-- =============================================================
-- Locadora de Veículos - criação das tabelas
-- Coerente com o minimundo e com o DER (docs/DER_Locadora.drawio)
-- =============================================================

-- ---------- Tabelas de domínio / independentes ----------

CREATE TABLE IF NOT EXISTS categoria (
	id_categoria int PRIMARY KEY,
	nome varchar(30) NOT NULL UNIQUE,
	valor_diaria decimal(10, 2) NOT NULL,
	descricao varchar(200),

	CONSTRAINT ck_categoria_diaria CHECK (valor_diaria > 0)
);

CREATE TABLE IF NOT EXISTS filial (
	id_filial int PRIMARY KEY,
	nome varchar(50) NOT NULL UNIQUE,
	endereco varchar(150) NOT NULL,
	cidade varchar(50) NOT NULL,
	telefone varchar(15) NOT NULL
);

CREATE TABLE IF NOT EXISTS oficina (
	id_oficina int PRIMARY KEY,
	nome varchar(100) NOT NULL,
	cnpj char(14) NOT NULL UNIQUE,
	telefone varchar(15) NOT NULL
);

CREATE TABLE IF NOT EXISTS acessorio (
	id_acessorio int PRIMARY KEY,
	nome varchar(30) NOT NULL UNIQUE,
	valor_padrao decimal(10, 2) NOT NULL,

	CONSTRAINT ck_acessorio_valor CHECK (valor_padrao > 0)
);

-- ---------- Cliente (especialização total e exclusiva) ----------

CREATE TABLE IF NOT EXISTS cliente (
	id_cliente int PRIMARY KEY,
	nome varchar(100) NOT NULL,
	telefone varchar(15) NOT NULL,
	email varchar(100),
	endereco varchar(150)
);

CREATE TABLE IF NOT EXISTS pessoa_fisica (
	id_cliente int PRIMARY KEY,
	cpf char(11) NOT NULL UNIQUE,
	num_cnh char(11) NOT NULL UNIQUE,
	validade_cnh date NOT NULL,
	data_nascimento date NOT NULL,

	CONSTRAINT fk_pessoa_fisica_cliente FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente)
);

CREATE TABLE IF NOT EXISTS pessoa_juridica (
	id_cliente int PRIMARY KEY,
	cnpj char(14) NOT NULL UNIQUE,
	razao_social varchar(150) NOT NULL,
	inscricao_estadual varchar(20),

	CONSTRAINT fk_pessoa_juridica_cliente FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente)
);

-- ---------- Funcionário (RN 6 e RN 12) ----------

CREATE TABLE IF NOT EXISTS funcionario (
	matricula int PRIMARY KEY,
	nome varchar(100) NOT NULL,
	cpf char(11) NOT NULL UNIQUE,
	cargo varchar(50) NOT NULL,
	telefone varchar(15),
	id_filial int NOT NULL,
	matricula_supervisor int,

	CONSTRAINT fk_funcionario_filial FOREIGN KEY (id_filial) REFERENCES filial (id_filial),
	CONSTRAINT fk_funcionario_supervisor FOREIGN KEY (matricula_supervisor) REFERENCES funcionario (matricula),
	CONSTRAINT ck_funcionario_supervisor CHECK (matricula_supervisor <> matricula)
);

-- ---------- Veículo (RN 1 e RN 2) ----------

CREATE TABLE IF NOT EXISTS veiculo (
	placa char(7) PRIMARY KEY,
	chassi char(17) NOT NULL UNIQUE,
	marca varchar(30) NOT NULL,
	modelo varchar(50) NOT NULL,
	ano int NOT NULL,
	cor varchar(20),
	km_atual int NOT NULL,
	situacao varchar(15) NOT NULL DEFAULT 'disponivel',
	id_categoria int NOT NULL,
	id_filial int NOT NULL,

	CONSTRAINT fk_veiculo_categoria FOREIGN KEY (id_categoria) REFERENCES categoria (id_categoria),
	CONSTRAINT fk_veiculo_filial FOREIGN KEY (id_filial) REFERENCES filial (id_filial),
	CONSTRAINT ck_veiculo_km CHECK (km_atual >= 0),
	CONSTRAINT ck_veiculo_situacao CHECK (situacao IN ('disponivel', 'alugado', 'manutencao'))
);

-- ---------- Locação (RN 3, 4, 5, 6, 9 e 11) ----------

CREATE TABLE IF NOT EXISTS locacao (
	id_locacao int PRIMARY KEY,
	id_cliente int NOT NULL,
	placa char(7) NOT NULL,
	matricula int NOT NULL,
	data_hora_saida timestamp NOT NULL,
	data_prevista_devolucao date NOT NULL,
	km_saida int NOT NULL,
	data_hora_devolucao timestamp,
	km_devolucao int,
	valor_diaria decimal(10, 2) NOT NULL,   -- copiado da categoria na retirada (RN 9)
	valor_multa decimal(10, 2) NOT NULL DEFAULT 0,  -- 1 diária por dia de atraso (RN 11)
	valor_final decimal(10, 2),

	CONSTRAINT fk_locacao_cliente FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente),
	CONSTRAINT fk_locacao_veiculo FOREIGN KEY (placa) REFERENCES veiculo (placa),
	CONSTRAINT fk_locacao_funcionario FOREIGN KEY (matricula) REFERENCES funcionario (matricula),
	CONSTRAINT ck_locacao_data_prevista CHECK (data_prevista_devolucao >= CAST(data_hora_saida AS date)),
	CONSTRAINT ck_locacao_data_devolucao CHECK (data_hora_devolucao >= data_hora_saida),
	CONSTRAINT ck_locacao_km_saida CHECK (km_saida >= 0),
	CONSTRAINT ck_locacao_km_devolucao CHECK (km_devolucao >= km_saida),  -- RN 3
	CONSTRAINT ck_locacao_diaria CHECK (valor_diaria > 0),
	CONSTRAINT ck_locacao_multa CHECK (valor_multa >= 0),
	CONSTRAINT ck_locacao_valor_final CHECK (valor_final >= 0)
);

-- ---------- Manutenção (RN 10) ----------

CREATE TABLE IF NOT EXISTS manutencao (
	id_manutencao int PRIMARY KEY,
	placa char(7) NOT NULL,
	id_oficina int NOT NULL,
	tipo varchar(20) NOT NULL,
	descricao varchar(200) NOT NULL,
	data_entrada date NOT NULL,
	data_saida date,
	custo decimal(10, 2),

	CONSTRAINT fk_manutencao_veiculo FOREIGN KEY (placa) REFERENCES veiculo (placa),
	CONSTRAINT fk_manutencao_oficina FOREIGN KEY (id_oficina) REFERENCES oficina (id_oficina),
	CONSTRAINT ck_manutencao_tipo CHECK (tipo IN ('preventiva', 'corretiva')),
	CONSTRAINT ck_manutencao_datas CHECK (data_saida >= data_entrada),
	CONSTRAINT ck_manutencao_custo CHECK (custo >= 0)
);

-- ---------- Associativa N:N locação x acessório (RN 8) ----------

CREATE TABLE IF NOT EXISTS locacao_acessorio (
	id_locacao int NOT NULL,
	id_acessorio int NOT NULL,
	quantidade int NOT NULL,
	valor_cobrado decimal(10, 2) NOT NULL,

	CONSTRAINT pk_locacao_acessorio PRIMARY KEY (id_locacao, id_acessorio),
	CONSTRAINT fk_locacao_acessorio_locacao FOREIGN KEY (id_locacao) REFERENCES locacao (id_locacao),
	CONSTRAINT fk_locacao_acessorio_acessorio FOREIGN KEY (id_acessorio) REFERENCES acessorio (id_acessorio),
	CONSTRAINT ck_locacao_acessorio_qtd CHECK (quantidade > 0),
	CONSTRAINT ck_locacao_acessorio_valor CHECK (valor_cobrado >= 0)
);

-- -------------------------------------------------------------
-- Regras que não cabem em CHECK/FK e devem ser garantidas por
-- trigger ou pela aplicação:
--   RN 2  - veículo com situacao = 'manutencao' não pode ser alugado
--   RN 5  - um veículo não pode ter duas locações com data_hora_devolucao nula
--   RN 7  - pessoa física só aluga se validade_cnh >= data da retirada
--   Especialização exclusiva: um id_cliente não pode estar em
--   pessoa_fisica e pessoa_juridica ao mesmo tempo
-- -------------------------------------------------------------
