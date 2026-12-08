CREATE TABLE IF NOT EXISTS categoria (
	id_categoria int PRIMARY KEY,
	nome varchar(30) NOT NULL UNIQUE,
	valor_diaria decimal(10, 2) NOT NULL,
	descricao varchar(200),

	CONSTRAINT ck_categoria_diaria CHECK (valor_diaria > 0)
);

CREATE TABLE IF NOT EXISTS acessorio (
	id_acessorio int PRIMARY KEY,
	nome varchar(30) NOT NULL UNIQUE,
	valor_diaria decimal(10, 2) NOT NULL,

	CONSTRAINT ck_acessorio_diaria CHECK (valor_diaria > 0)
);

CREATE TABLE IF NOT EXISTS cliente (
	id_cliente int PRIMARY KEY,
	nome varchar(100) NOT NULL,
	cpf char(11) NOT NULL UNIQUE,
	cnh char(11) NOT NULL UNIQUE,
	validade_cnh date NOT NULL,
	telefone varchar(15) NOT NULL,
	email varchar(100)
);

CREATE TABLE IF NOT EXISTS funcionario (
	id_funcionario int PRIMARY KEY,
	nome varchar(100) NOT NULL,
	cpf char(11) NOT NULL UNIQUE,
	cargo varchar(50) NOT NULL,
	id_supervisor int,

	CONSTRAINT fk_funcionario_supervisor FOREIGN KEY (id_supervisor) REFERENCES funcionario (id_funcionario),
	CONSTRAINT ck_funcionario_supervisor CHECK (id_supervisor <> id_funcionario)
);

CREATE TABLE IF NOT EXISTS veiculo (
	id_veiculo int PRIMARY KEY,
	placa char(7) NOT NULL UNIQUE,
	marca varchar(30) NOT NULL,
	modelo varchar(50) NOT NULL,
	ano int NOT NULL,
	cor varchar(20),
	km_atual int NOT NULL,
	status varchar(15) NOT NULL DEFAULT 'disponivel',
	id_categoria int NOT NULL,

	CONSTRAINT fk_veiculo_categoria FOREIGN KEY (id_categoria) REFERENCES categoria (id_categoria),
	CONSTRAINT ck_veiculo_km CHECK (km_atual >= 0),
	CONSTRAINT ck_veiculo_status CHECK (status IN ('disponivel', 'alugado', 'manutencao'))
);

CREATE TABLE IF NOT EXISTS locacao (
	id_locacao int PRIMARY KEY,
	id_cliente int NOT NULL,
	id_veiculo int NOT NULL,
	id_funcionario int NOT NULL,
	data_retirada date NOT NULL,
	data_prevista date NOT NULL,
	data_devolucao date,
	km_saida int NOT NULL,
	km_devolucao int,
	valor_diaria decimal(10, 2) NOT NULL,

	CONSTRAINT fk_locacao_cliente FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente),
	CONSTRAINT fk_locacao_veiculo FOREIGN KEY (id_veiculo) REFERENCES veiculo (id_veiculo),
	CONSTRAINT fk_locacao_funcionario FOREIGN KEY (id_funcionario) REFERENCES funcionario (id_funcionario),
	CONSTRAINT ck_locacao_data_prevista CHECK (data_prevista >= data_retirada),
	CONSTRAINT ck_locacao_data_devolucao CHECK (data_devolucao >= data_retirada),
	CONSTRAINT ck_locacao_km_saida CHECK (km_saida >= 0),
	CONSTRAINT ck_locacao_km_devolucao CHECK (km_devolucao >= km_saida),
	CONSTRAINT ck_locacao_diaria CHECK (valor_diaria > 0)
);

CREATE TABLE IF NOT EXISTS manutencao (
	id_manutencao int PRIMARY KEY,
	id_veiculo int NOT NULL,
	tipo varchar(20) NOT NULL,
	descricao varchar(200) NOT NULL,
	data_entrada date NOT NULL,
	data_saida date,
	custo decimal(10, 2),

	CONSTRAINT fk_manutencao_veiculo FOREIGN KEY (id_veiculo) REFERENCES veiculo (id_veiculo),
	CONSTRAINT ck_manutencao_tipo CHECK (tipo IN ('preventiva', 'corretiva')),
	CONSTRAINT ck_manutencao_datas CHECK (data_saida >= data_entrada),
	CONSTRAINT ck_manutencao_custo CHECK (custo >= 0)
);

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