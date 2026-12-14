# Locadora de Veículos

Trabalho final da disciplina de Banco de Dados — IFRN Campus Pau dos Ferros.

Banco de dados para controlar clientes, veículos, categorias, locações, manutenções, acessórios e funcionários de uma locadora de veículos.

## Integrantes

- Almerinda Ventura
- Kellyson Raphael
- Klebeson Rodrigues
- Matheus Couto

## Schema

![Schema do banco](docs/schema.png)

## Estrutura

```
docs/
  schema.png                # diagrama do schema
  DER_Locadora.drawio       # DER conceitual editável (draw.io)
  modelo_logico.drawio      # modelo lógico editável (draw.io)
  modelo_logico.md          # tabelas, tipos, PK, FK e campos obrigatórios
  normalizacao.md           # ficha não normalizada até a 3FN
  relatorios.md             # os 9 relatórios explicados, com resultado e decisão
sql/
  01_criacao_tabelas.sql    # criação das tabelas e restrições
  02_insercao_dados.sql     # dados de exemplo (rodar depois do 01)
  03_relatorios.sql         # as 9 consultas dos relatórios
```
