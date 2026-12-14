-- =============================================================
-- Locadora de Veículos - inserção de dados de exemplo
-- Rodar depois de 01_criacao_tabelas.sql
-- Data de referência dos dados: 12/12/2026
-- =============================================================

-- Categoria Executivo fica sem veículos (RN 1: categoria pode ter nenhum veículo)
INSERT INTO categoria (id_categoria, nome, valor_diaria, descricao) VALUES
	(1, 'Econômico', 120.00, 'Carros compactos, 4 portas, motor 1.0'),
	(2, 'Intermediário', 170.00, 'Hatch e sedã médios, motor 1.0 turbo ou 1.6'),
	(3, 'SUV', 260.00, 'Utilitários esportivos, porta-malas amplo'),
	(4, 'Utilitário', 220.00, 'Picapes e furgões para carga'),
	(5, 'Executivo', 350.00, 'Sedãs de luxo - ainda sem veículos na frota');

INSERT INTO filial (id_filial, nome, endereco, cidade, telefone) VALUES
	(1, 'Filial Centro', 'Rua Coronel Joaquim Correia, 120', 'Pau dos Ferros', '8433510001'),
	(2, 'Filial Rodoviária', 'Av. Getúlio Vargas, 845', 'Pau dos Ferros', '8433510002'),
	(3, 'Filial Aeroporto', 'Rodovia BR-405, km 3', 'Pau dos Ferros', '8433510003');

-- Oficinas 8, 9 e 10 ainda não fizeram nenhuma manutenção
INSERT INTO oficina (id_oficina, nome, cnpj, telefone) VALUES
	(1, 'Auto Center Alto Oeste', '11222333000101', '8433520101'),
	(2, 'Mecânica São José', '11222333000102', '8433520102'),
	(3, 'Freios & Cia', '11222333000103', '8433520103'),
	(4, 'Radiadores Potiguar', '11222333000104', '8433520104'),
	(5, 'Oficina do Jeep Sertão', '11222333000105', '8433520105'),
	(6, 'Pneus e Serviços Nordeste', '11222333000106', '8433520106'),
	(7, 'Diesel Car Pesados', '11222333000107', '8433520107'),
	(8, 'Elétrica Automotiva Faísca', '11222333000108', '8433520108'),
	(9, 'Funilaria Martins', '11222333000109', '8433520109'),
	(10, 'Lava-Jato e Estética Brilho', '11222333000110', '8433520110');

-- valor_padrao = preço de tabela cobrado uma vez por locação
-- Acessórios 9 e 10 nunca foram contratados
INSERT INTO acessorio (id_acessorio, nome, valor_padrao) VALUES
	(1, 'Cadeirinha infantil', 15.00),
	(2, 'Bebê conforto', 15.00),
	(3, 'Assento de elevação', 10.00),
	(4, 'GPS', 20.00),
	(5, 'Seguro adicional', 45.00),
	(6, 'Proteção de vidros', 25.00),
	(7, 'Condutor adicional', 30.00),
	(8, 'Wi-Fi portátil', 18.00),
	(9, 'Rack de teto', 35.00),
	(10, 'Suporte para bicicleta', 30.00);

-- Clientes 9, 10, 15, 19 e 20 estão só cadastrados, sem locações (RN 4)
INSERT INTO cliente (id_cliente, nome, telefone, email, endereco) VALUES
	(1, 'Maria Aparecida Silva', '84991110001', 'maria.silva@email.com', 'Rua das Flores, 10'),
	(2, 'José Carlos Nogueira', '84991110002', 'jose.nogueira@email.com', 'Rua São Benedito, 45'),
	(3, 'Ana Beatriz Fernandes', '84991110003', 'ana.fernandes@email.com', 'Av. Independência, 300'),
	(4, 'Pedro Henrique Costa', '84991110004', NULL, 'Rua Projetada, 12'),
	(5, 'Mariana Duarte Silva', '84991110005', 'mariana.duarte@email.com', 'Rua do Comércio, 88'),
	(6, 'Lucas Almeida', '84991110006', 'lucas.almeida@email.com', NULL),
	(7, 'Francisca Maria Oliveira', '84991110007', NULL, 'Sítio Lagoa Nova, s/n'),
	(8, 'Antônio Batista', '84991110008', NULL, 'Rua Padre Cícero, 7'),
	(9, 'Gabriela Moura', '84991110009', 'gabriela.moura@email.com', 'Rua Sete de Setembro, 150'),
	(10, 'Rodrigo Teixeira', '84991110010', 'rodrigo.t@email.com', NULL),
	(11, 'Construtora Alto Oeste', '8433530011', 'contato@altooeste.com.br', 'Av. Dom Pedro II, 1500'),
	(12, 'Agropecuária Serra Verde', '8433530012', 'financeiro@serraverde.com.br', 'Zona Rural, km 12'),
	(13, 'Distribuidora Nordeste Bebidas', '8433530013', 'frota@nebebidas.com.br', 'Distrito Industrial, lote 4'),
	(14, 'Clínica Vida & Saúde', '8433530014', 'adm@vidaesaude.com.br', 'Rua Dr. Pedro Diógenes, 60'),
	(15, 'Escritório Contábil Ferreira', '8433530015', 'contato@contabilferreira.com.br', 'Rua do Rosário, 22'),
	(16, 'Cerâmica Vale do Apodi', '8433530016', 'compras@ceramicaapodi.com.br', 'Rodovia RN-117, km 5'),
	(17, 'Supermercado Bom Preço Sertão', '8433530017', 'logistica@bompreco.com.br', 'Av. Joaquim Correia, 900'),
	(18, 'Instituto de Educação Saber', '8433530018', 'secretaria@institutosaber.edu.br', 'Rua Manoel Borges, 300'),
	(19, 'Farmácia Popular Pau dos Ferros', '8433530019', NULL, 'Praça da Matriz, 5'),
	(20, 'Eventos & Festas Oeste', '8433530020', 'contato@eventosoeste.com.br', 'Rua São Sebastião, 77');

-- Antônio Batista (8) está com a CNH vencida desde 30/06/2026 (RN 7):
-- a única locação dele é de março, quando a CNH ainda valia
INSERT INTO pessoa_fisica (id_cliente, cpf, num_cnh, validade_cnh, data_nascimento) VALUES
	(1, '11122233301', '50010020001', '2029-05-10', '1985-03-12'),
	(2, '11122233302', '50010020002', '2028-11-20', '1978-07-30'),
	(3, '11122233303', '50010020003', '2030-01-15', '1995-10-05'),
	(4, '11122233304', '50010020004', '2027-08-01', '1990-12-22'),
	(5, '11122233305', '50010020005', '2031-02-28', '1988-04-17'),
	(6, '11122233306', '50010020006', '2029-09-09', '2000-06-01'),
	(7, '11122233307', '50010020007', '2028-03-03', '1972-01-25'),
	(8, '11122233308', '50010020008', '2026-06-30', '1965-09-14'),
	(9, '11122233309', '50010020009', '2032-07-07', '2002-11-11'),
	(10, '11122233310', '50010020010', '2030-10-10', '1993-08-08');

INSERT INTO pessoa_juridica (id_cliente, cnpj, razao_social, inscricao_estadual) VALUES
	(11, '22333444000111', 'Construtora Alto Oeste Ltda', '200111111'),
	(12, '22333444000112', 'Agropecuária Serra Verde Ltda', '200111112'),
	(13, '22333444000113', 'Distribuidora Nordeste Bebidas Ltda', '200111113'),
	(14, '22333444000114', 'Clínica Vida & Saúde Ltda', NULL),
	(15, '22333444000115', 'Escritório Contábil Ferreira ME', '200111115'),
	(16, '22333444000116', 'Cerâmica Vale do Apodi Ltda', '200111116'),
	(17, '22333444000117', 'Supermercado Bom Preço Sertão Ltda', '200111117'),
	(18, '22333444000118', 'Instituto de Educação Saber Ltda', NULL),
	(19, '22333444000119', 'Farmácia Popular Pau dos Ferros ME', '200111119'),
	(20, '22333444000120', 'Eventos & Festas Oeste Ltda', '200111120');

-- Carlos Mendes (100) não tem supervisor (RN 12)
-- Rafael Gomes (109), recém-contratado, ainda não registrou locações
INSERT INTO funcionario (matricula, nome, cpf, cargo, telefone, id_filial, matricula_supervisor) VALUES
	(100, 'Carlos Mendes', '33344455501', 'Gerente geral', '84992220100', 1, NULL),
	(101, 'Patrícia Lima', '33344455502', 'Gerente de filial', '84992220101', 1, 100),
	(102, 'Ricardo Alves', '33344455503', 'Gerente de filial', '84992220102', 2, 100),
	(103, 'Fernanda Rocha', '33344455504', 'Gerente de filial', '84992220103', 3, 100),
	(104, 'Juliana Souza', '33344455505', 'Atendente', '84992220104', 1, 101),
	(105, 'Marcos Oliveira', '33344455506', 'Atendente', '84992220105', 1, 101),
	(106, 'Beatriz Santos', '33344455507', 'Atendente', '84992220106', 2, 102),
	(107, 'Thiago Pereira', '33344455508', 'Atendente', '84992220107', 2, 102),
	(108, 'Larissa Costa', '33344455509', 'Atendente', '84992220108', 3, 103),
	(109, 'Rafael Gomes', '33344455510', 'Atendente', NULL, 3, 103),
	(110, 'Diego Martins', '33344455511', 'Equipe de frota', '84992220110', 1, 101),
	(111, 'Camila Ferreira', '33344455512', 'Equipe de frota', '84992220111', 2, 102);

-- situacao: alugado = tem locação em aberto; manutencao = tem manutenção em aberto
-- Onix Plus (SNP4Q56) nunca foi alugado; km_atual = última km registrada
INSERT INTO veiculo (placa, chassi, marca, modelo, ano, cor, km_atual, situacao, id_categoria, id_filial) VALUES
	('QXA1B23', '9BD341A5XPY000001', 'Fiat', 'Mobi', 2023, 'Branco', 19510, 'disponivel', 1, 1),
	('QXB2C34', '93YRBB00XNJ000002', 'Renault', 'Kwid', 2022, 'Prata', 34300, 'disponivel', 1, 1),
	('RGH3D45', '9BWAG45U0MT000003', 'Volkswagen', 'Gol', 2021, 'Vermelho', 51800, 'manutencao', 1, 2),
	('RGJ4E56', '9BGEB48A0RG000004', 'Chevrolet', 'Onix', 2024, 'Preto', 11200, 'alugado', 2, 1),
	('RKL5F67', '9BHBG51CAPP000005', 'Hyundai', 'HB20', 2023, 'Cinza', 23120, 'disponivel', 2, 2),
	('RMN6G78', '9BRBC3F30RA000006', 'Toyota', 'Yaris', 2024, 'Branco', 8390, 'disponivel', 2, 3),
	('RPQ7H89', '9BWDL45U0PT000007', 'Volkswagen', 'Virtus', 2023, 'Prata', 15260, 'disponivel', 2, 3),
	('SAB8J90', '98861115XRK000008', 'Jeep', 'Compass', 2024, 'Preto', 14740, 'disponivel', 3, 1),
	('SCD9K01', '9BHGC81CAPP000009', 'Hyundai', 'Creta', 2023, 'Branco', 27700, 'alugado', 3, 2),
	('SEF0L12', '9BWBH6BF0RT000010', 'Volkswagen', 'T-Cross', 2024, 'Azul', 9530, 'disponivel', 3, 3),
	('SGH1M23', '9BD281A2XPY000011', 'Fiat', 'Strada', 2023, 'Branco', 30950, 'alugado', 4, 1),
	('SJK2N34', '9BD255049N8000012', 'Fiat', 'Fiorino', 2022, 'Branco', 61620, 'disponivel', 4, 2),
	('SLM3P45', '93ZM2ACH0M8000013', 'Renault', 'Master', 2021, 'Branco', 86900, 'disponivel', 4, 3),
	('SNP4Q56', '9BGEP69K0SG000014', 'Chevrolet', 'Onix Plus', 2025, 'Vermelho', 50, 'disponivel', 2, 2),
	('SRS5R67', '94DFAAP16SB000015', 'Nissan', 'Kicks', 2025, 'Cinza', 4350, 'manutencao', 3, 1);

-- Regras usadas nos valores:
--   valor_diaria = diária da categoria na data da retirada (RN 9:
--                  o Econômico custava 110,00 até 30/06/2026 e hoje custa 120,00)
--   valor_multa  = dias de atraso x valor_diaria (RN 11)
--   valor_final  = dias previstos x valor_diaria + valor_multa + acessórios
-- Locações 11, 20 e 24 estão em aberto; a 24 já passou da data prevista
INSERT INTO locacao (id_locacao, id_cliente, placa, matricula, data_hora_saida, data_prevista_devolucao, km_saida, data_hora_devolucao, km_devolucao, valor_diaria, valor_multa, valor_final) VALUES
	(1, 1, 'QXA1B23', 104, '2026-02-03 09:00', '2026-02-06', 18000, '2026-02-06 10:00', 18380, 110.00, 0.00, 395.00),
	(2, 6, 'QXA1B23', 105, '2026-05-10 08:30', '2026-05-12', 18380, '2026-05-14 17:00', 18900, 110.00, 220.00, 455.00),
	(3, 2, 'QXA1B23', 104, '2026-09-01 14:00', '2026-09-05', 18900, '2026-09-05 12:00', 19510, 120.00, 0.00, 555.00),
	(4, 8, 'QXB2C34', 105, '2026-03-15 10:00', '2026-03-18', 32000, '2026-03-18 09:30', 32300, 110.00, 0.00, 330.00),
	(5, 1, 'QXB2C34', 104, '2026-07-20 07:45', '2026-07-27', 32300, '2026-07-27 18:00', 33200, 120.00, 0.00, 935.00),
	(6, 11, 'QXB2C34', 105, '2026-10-02 08:00', '2026-10-09', 33200, '2026-10-10 11:00', 34300, 120.00, 120.00, 1000.00),
	(7, 3, 'RGH3D45', 106, '2026-04-01 09:00', '2026-04-04', 51000, '2026-04-04 16:00', 51450, 110.00, 0.00, 330.00),
	(8, 7, 'RGH3D45', 107, '2026-08-12 13:00', '2026-08-15', 51450, '2026-08-15 13:30', 51800, 120.00, 0.00, 360.00),
	(9, 4, 'RGJ4E56', 104, '2026-01-20 10:00', '2026-01-25', 9000, '2026-01-25 09:00', 9700, 170.00, 0.00, 870.00),
	(10, 12, 'RGJ4E56', 105, '2026-06-05 08:00', '2026-06-12', 9700, '2026-06-12 17:30', 11200, 170.00, 0.00, 1255.00),
	(11, 1, 'RGJ4E56', 104, '2026-12-09 10:00', '2026-12-14', 11200, NULL, NULL, 170.00, 0.00, NULL),
	(12, 5, 'RKL5F67', 106, '2026-03-02 11:00', '2026-03-06', 21000, '2026-03-09 10:00', 21820, 170.00, 510.00, 1250.00),
	(13, 13, 'RKL5F67', 107, '2026-09-15 07:30', '2026-09-22', 21820, '2026-09-22 16:00', 23120, 170.00, 0.00, 1230.00),
	(14, 2, 'RMN6G78', 108, '2026-05-02 09:00', '2026-05-05', 7000, '2026-05-05 08:45', 7410, 170.00, 0.00, 510.00),
	(15, 14, 'RMN6G78', 108, '2026-11-03 08:00', '2026-11-10', 7410, '2026-11-10 17:00', 8390, 170.00, 0.00, 1248.00),
	(16, 3, 'RPQ7H89', 108, '2026-07-01 15:00', '2026-07-03', 15000, '2026-07-03 14:00', 15260, 170.00, 0.00, 340.00),
	(17, 11, 'SAB8J90', 104, '2026-02-10 08:00', '2026-02-20', 12000, '2026-02-20 18:00', 14100, 260.00, 0.00, 2700.00),
	(18, 6, 'SAB8J90', 105, '2026-08-01 09:30', '2026-08-04', 14100, '2026-08-06 10:00', 14740, 260.00, 520.00, 1350.00),
	(19, 16, 'SCD9K01', 106, '2026-04-18 07:00', '2026-04-25', 26000, '2026-04-25 19:00', 27700, 260.00, 0.00, 1838.00),
	(20, 5, 'SCD9K01', 107, '2026-12-10 08:30', '2026-12-15', 27700, NULL, NULL, 260.00, 0.00, NULL),
	(21, 18, 'SEF0L12', 108, '2026-06-20 10:00', '2026-06-27', 8000, '2026-06-27 10:00', 9200, 260.00, 0.00, 1845.00),
	(22, 4, 'SEF0L12', 108, '2026-10-11 09:00', '2026-10-13', 9200, '2026-10-13 18:30', 9530, 260.00, 0.00, 520.00),
	(23, 11, 'SGH1M23', 105, '2026-03-05 07:00', '2026-03-12', 30000, '2026-03-12 17:00', 30950, 220.00, 0.00, 1580.00),
	(24, 13, 'SGH1M23', 104, '2026-12-01 08:00', '2026-12-10', 30950, NULL, NULL, 220.00, 0.00, NULL),
	(25, 17, 'SJK2N34', 106, '2026-05-20 08:00', '2026-05-27', 60000, '2026-05-27 16:30', 61400, 220.00, 0.00, 1540.00),
	(26, 7, 'SJK2N34', 107, '2026-11-18 10:00', '2026-11-20', 61400, '2026-11-20 11:00', 61620, 220.00, 0.00, 440.00),
	(27, 12, 'SLM3P45', 108, '2026-08-20 06:30', '2026-08-30', 85000, '2026-08-30 20:00', 86900, 220.00, 0.00, 2270.00),
	(28, 2, 'SRS5R67', 104, '2026-01-08 09:00', '2026-01-10', 4000, '2026-01-10 09:00', 4350, 260.00, 0.00, 520.00);

-- Manutenções 5 e 13 estão em aberto (sem data de saída e custo ainda não fechado)
-- Veículos 'RPQ7H89', 'SCD9K01', 'SGH1M23', 'SNP4Q56' nunca passaram por manutenção
INSERT INTO manutencao (id_manutencao, placa, id_oficina, tipo, descricao, data_entrada, data_saida, custo) VALUES
	(1, 'QXA1B23', 1, 'preventiva', 'Troca de óleo e filtros', '2026-04-10', '2026-04-11', 280.00),
	(2, 'QXA1B23', 3, 'corretiva', 'Substituição das pastilhas de freio', '2026-10-15', '2026-10-17', 450.00),
	(3, 'QXB2C34', 1, 'preventiva', 'Revisão de 10.000 km', '2026-06-01', '2026-06-02', 520.00),
	(4, 'RGH3D45', 2, 'preventiva', 'Troca de óleo', '2026-06-15', '2026-06-15', 260.00),
	(5, 'RGH3D45', 4, 'corretiva', 'Reparo no sistema de arrefecimento', '2026-12-08', NULL, NULL),
	(6, 'RGJ4E56', 1, 'preventiva', 'Alinhamento e balanceamento', '2026-03-01', '2026-03-01', 180.00),
	(7, 'RKL5F67', 2, 'corretiva', 'Troca da bateria', '2026-05-05', '2026-05-05', 650.00),
	(8, 'SAB8J90', 5, 'preventiva', 'Revisão de 20.000 km', '2026-05-12', '2026-05-14', 980.00),
	(9, 'SAB8J90', 5, 'corretiva', 'Reparo na suspensão dianteira', '2026-10-20', '2026-10-25', 1850.00),
	(10, 'SEF0L12', 6, 'preventiva', 'Troca de óleo e filtros', '2026-09-01', '2026-09-02', 340.00),
	(11, 'SJK2N34', 2, 'corretiva', 'Troca de embreagem', '2026-07-10', '2026-07-15', 1600.00),
	(12, 'SLM3P45', 7, 'preventiva', 'Revisão geral', '2026-05-03', '2026-05-06', 1200.00),
	(13, 'SRS5R67', 1, 'corretiva', 'Funilaria após colisão leve', '2026-12-05', NULL, NULL),
	(14, 'RMN6G78', 6, 'preventiva', 'Troca dos quatro pneus', '2026-08-10', '2026-08-10', 1600.00);

-- Valor cobrado abaixo do padrão = desconto negociado com cliente empresa (RN 8)
INSERT INTO locacao_acessorio (id_locacao, id_acessorio, quantidade, valor_cobrado) VALUES
	(1, 4, 1, 20.00),
	(1, 5, 1, 45.00),
	(2, 1, 1, 15.00),
	(3, 5, 1, 45.00),
	(3, 7, 1, 30.00),
	(5, 1, 2, 15.00),
	(5, 4, 1, 20.00),
	(5, 5, 1, 45.00),
	(6, 5, 1, 40.00),
	(9, 4, 1, 20.00),
	(10, 5, 1, 40.00),
	(10, 6, 1, 25.00),
	(11, 3, 1, 10.00),
	(12, 2, 1, 15.00),
	(12, 5, 1, 45.00),
	(13, 5, 1, 40.00),
	(15, 5, 1, 40.00),
	(15, 8, 1, 18.00),
	(17, 5, 1, 40.00),
	(17, 7, 2, 30.00),
	(18, 4, 1, 20.00),
	(18, 1, 2, 15.00),
	(19, 8, 1, 18.00),
	(20, 5, 1, 45.00),
	(21, 6, 1, 25.00),
	(23, 5, 1, 40.00),
	(27, 5, 1, 40.00),
	(27, 7, 1, 30.00);
