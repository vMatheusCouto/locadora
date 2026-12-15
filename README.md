# Locadora de Veículos

Trabalho final da disciplina de Banco de Dados, IFRN Campus Pau dos Ferros.

Banco de dados para controlar clientes, veículos, categorias, locações, manutenções, acessórios e funcionários de uma locadora de veículos.

## Integrantes

- Almerinda Ventura
- Klebeson Rodrigues
- Matheus Couto

## Documentos

- [Minimundo](<docs/Minimundo – Locadora de Veículos.pdf>): descrição do problema e regras de negócio
- [Slides](docs/slides.pdf): apresentação do trabalho
- [Normalização](docs/normalizacao.md): da ficha não normalizada até a 3FN
- [Relatórios](docs/relatorios.md): as 9 consultas explicadas, com resultados ([versão em PDF](docs/relatorios.pdf))

## DER

![DER da locadora](docs/der.png)

## Modelo lógico

![Modelo lógico da locadora](docs/modelo_logico.png)

## Como rodar

O banco foi feito no PostgreSQL. Execute os scripts nesta ordem:

1. [`sql/01_criacao_tabelas.sql`](sql/01_criacao_tabelas.sql): cria as tabelas e restrições
2. [`sql/02_insercao_dados.sql`](sql/02_insercao_dados.sql): insere os dados de exemplo
3. [`sql/03_relatorios.sql`](sql/03_relatorios.sql): consultas dos 9 relatórios
