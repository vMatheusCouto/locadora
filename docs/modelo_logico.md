# Modelo lógico – Locadora de Veículos

O modelo lógico tem 12 tabelas, todas na 3FN com duas exceções justificadas em `docs/normalizacao.md` (`valor_multa` e `valor_final` em LOCACAO), e foi implementado no PostgreSQL pelo script `sql/01_criacao_tabelas.sql`. O diagrama editável está em `docs/modelo_logico.drawio`; o modelo conceitual que deu origem a ele está em `docs/DER_Locadora.drawio`.

## Como o DER virou tabelas

| Elemento do DER | Regra de transformação | Onde aparece |
|---|---|---|
| Entidade | Vira tabela; o identificador vira PK | As 12 tabelas |
| Relacionamento 1:N | A PK do lado 1 vira FK no lado N; mínimo 1 no lado N vira NOT NULL | `veiculo.id_categoria`, `veiculo.id_filial`, `funcionario.id_filial`, `locacao.id_cliente`, `locacao.placa`, `locacao.matricula`, `manutencao.placa`, `manutencao.id_oficina` |
| Relacionamento N:N | Vira tabela associativa, com PK composta pelas duas FKs e os atributos do relacionamento | `locacao_acessorio` |
| Autorrelacionamento (0,1) | FK para a própria tabela, aceitando NULL | `funcionario.matricula_supervisor` |
| Especialização total e exclusiva | Uma tabela para a superclasse e uma para cada subclasse; a PK da subclasse é também FK para a superclasse | `cliente`, `pessoa_fisica`, `pessoa_juridica` |

## Notação resumida

PK sublinhada, FK com `#`.

- CATEGORIA(<u>id_categoria</u>, nome, valor_diaria, descricao)
- FILIAL(<u>id_filial</u>, nome, endereco, cidade, telefone)
- OFICINA(<u>id_oficina</u>, nome, cnpj, telefone)
- ACESSORIO(<u>id_acessorio</u>, nome, valor_padrao)
- CLIENTE(<u>id_cliente</u>, nome, telefone, email, endereco)
- PESSOA_FISICA(<u>#id_cliente</u>, cpf, num_cnh, validade_cnh, data_nascimento)
- PESSOA_JURIDICA(<u>#id_cliente</u>, cnpj, razao_social, inscricao_estadual)
- FUNCIONARIO(<u>matricula</u>, nome, cpf, cargo, telefone, #id_filial, #matricula_supervisor)
- VEICULO(<u>placa</u>, chassi, marca, modelo, ano, cor, km_atual, situacao, #id_categoria, #id_filial)
- LOCACAO(<u>id_locacao</u>, #id_cliente, #placa, #matricula, data_hora_saida, data_prevista_devolucao, km_saida, data_hora_devolucao, km_devolucao, valor_diaria, valor_multa, valor_final)
- MANUTENCAO(<u>id_manutencao</u>, #placa, #id_oficina, tipo, descricao, data_entrada, data_saida, custo)
- LOCACAO_ACESSORIO(<u>#id_locacao</u>, <u>#id_acessorio</u>, quantidade, valor_cobrado)

## Tabelas, tipos e restrições

Legenda das colunas: **PK** chave primária, **FK** chave estrangeira, **NN** obrigatório (NOT NULL), **UQ** valor único.

### CATEGORIA

Entidade do DER. Define a diária vigente de cada grupo de veículos.

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_categoria | int | PK | sim |  |
| nome | varchar(30) |  | sim | UQ |
| valor_diaria | decimal(10, 2) |  | sim |  |
| descricao | varchar(200) |  | não |  |

### FILIAL

Entidade do DER. Onde ficam lotados veículos e funcionários.

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_filial | int | PK | sim |  |
| nome | varchar(50) |  | sim | UQ |
| endereco | varchar(150) |  | sim |  |
| cidade | varchar(50) |  | sim |  |
| telefone | varchar(15) |  | sim |  |

### OFICINA

Entidade do DER. Separada de MANUTENCAO para não repetir os dados da oficina (3FN).

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_oficina | int | PK | sim |  |
| nome | varchar(100) |  | sim |  |
| cnpj | char(14) |  | sim | UQ |
| telefone | varchar(15) |  | sim |  |

### ACESSORIO

Entidade do DER. `valor_padrao` é o preço de tabela atual.

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_acessorio | int | PK | sim |  |
| nome | varchar(30) |  | sim | UQ |
| valor_padrao | decimal(10, 2) |  | sim |  |

### CLIENTE

Superclasse da especialização: guarda o que é comum a pessoa física e jurídica.

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_cliente | int | PK | sim |  |
| nome | varchar(100) |  | sim |  |
| telefone | varchar(15) |  | sim |  |
| email | varchar(100) |  | não |  |
| endereco | varchar(150) |  | não |  |

### PESSOA_FISICA

Subclasse de CLIENTE. A PK também é FK para `cliente` (relação 1:1). `validade_cnh` permite verificar a RN 7.

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_cliente | int | PK FK | sim | referencia `cliente.id_cliente` |
| cpf | char(11) |  | sim | UQ |
| num_cnh | char(11) |  | sim | UQ |
| validade_cnh | date |  | sim |  |
| data_nascimento | date |  | sim |  |

### PESSOA_JURIDICA

Subclasse de CLIENTE. A PK também é FK para `cliente` (relação 1:1).

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_cliente | int | PK FK | sim | referencia `cliente.id_cliente` |
| cnpj | char(14) |  | sim | UQ |
| razao_social | varchar(150) |  | sim |  |
| inscricao_estadual | varchar(20) |  | não |  |

### FUNCIONARIO

Recebe a FK de FILIAL (1:N *trabalha em*, RN 6) e a FK opcional para ele mesmo (autorrelacionamento *supervisiona*, RN 12).

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| matricula | int | PK | sim |  |
| nome | varchar(100) |  | sim |  |
| cpf | char(11) |  | sim | UQ |
| cargo | varchar(50) |  | sim |  |
| telefone | varchar(15) |  | não |  |
| id_filial | int | FK | sim | referencia `filial.id_filial` |
| matricula_supervisor | int | FK | não | referencia `funcionario.matricula` |

### VEICULO

Recebe as FKs dos relacionamentos 1:N *pertence* (CATEGORIA, RN 1) e *lotado em* (FILIAL). CHECK limita `situacao` a disponivel, alugado ou manutencao (RN 2).

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| placa | char(7) | PK | sim |  |
| chassi | char(17) |  | sim | UQ |
| marca | varchar(30) |  | sim |  |
| modelo | varchar(50) |  | sim |  |
| ano | int |  | sim |  |
| cor | varchar(20) |  | não |  |
| km_atual | int |  | sim |  |
| situacao | varchar(15) |  | sim | padrão 'disponivel' |
| id_categoria | int | FK | sim | referencia `categoria.id_categoria` |
| id_filial | int | FK | sim | referencia `filial.id_filial` |

### LOCACAO

Entidade do DER. Recebe as FKs de CLIENTE, VEICULO e FUNCIONARIO (RN 4 e 6). CHECK garante km_devolucao >= km_saida (RN 3). `valor_diaria` é copiado da categoria na retirada (RN 9).

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_locacao | int | PK | sim |  |
| id_cliente | int | FK | sim | referencia `cliente.id_cliente` |
| placa | char(7) | FK | sim | referencia `veiculo.placa` |
| matricula | int | FK | sim | referencia `funcionario.matricula` |
| data_hora_saida | timestamp |  | sim |  |
| data_prevista_devolucao | date |  | sim |  |
| km_saida | int |  | sim |  |
| data_hora_devolucao | timestamp |  | não |  |
| km_devolucao | int |  | não |  |
| valor_diaria | decimal(10, 2) |  | sim |  |
| valor_multa | decimal(10, 2) |  | sim | padrão 0 |
| valor_final | decimal(10, 2) |  | não |  |

### MANUTENCAO

Recebe as FKs de VEICULO (*passa por*, RN 10) e OFICINA (*executa*). CHECK limita `tipo` a preventiva ou corretiva.

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_manutencao | int | PK | sim |  |
| placa | char(7) | FK | sim | referencia `veiculo.placa` |
| id_oficina | int | FK | sim | referencia `oficina.id_oficina` |
| tipo | varchar(20) |  | sim |  |
| descricao | varchar(200) |  | sim |  |
| data_entrada | date |  | sim |  |
| data_saida | date |  | não |  |
| custo | decimal(10, 2) |  | não |  |

### LOCACAO_ACESSORIO

Tabela associativa do N:N *inclui* (RN 8). PK composta pelas duas FKs; `quantidade` e `valor_cobrado` são os atributos do relacionamento.

| Coluna | Tipo | Chave | NN | Observação |
|---|---|---|---|---|
| id_locacao | int | PK FK | sim | referencia `locacao.id_locacao` |
| id_acessorio | int | PK FK | sim | referencia `acessorio.id_acessorio` |
| quantidade | int |  | sim |  |
| valor_cobrado | decimal(10, 2) |  | sim |  |

## Regras garantidas fora das restrições

Algumas regras dependem de outras linhas ou de outras tabelas e não cabem em CHECK ou FK. Elas devem ser verificadas pela aplicação ou por trigger no PostgreSQL:

- **RN 2:** não abrir locação para veículo com `situacao = 'manutencao'`.
- **RN 5:** não abrir locação para veículo que já tem locação com `data_hora_devolucao` nula.
- **RN 7:** não abrir locação para pessoa física com `validade_cnh` anterior à data da retirada.
- **Especialização exclusiva:** um `id_cliente` não pode estar em `pessoa_fisica` e em `pessoa_juridica` ao mesmo tempo.
