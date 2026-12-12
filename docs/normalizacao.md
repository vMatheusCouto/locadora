# Normalização – Locadora de Veículos

A normalização parte da ficha de locação que a locadora preenche hoje em papel e em planilhas, como descreve o minimundo, e a leva até a 3FN em três passos. O resultado são 8 tabelas, todas presentes no modelo lógico (`docs/modelo_logico.md`). As diferenças entre os dois estão explicadas no fim.

Os dados da ficha são as locações 1, 2, 4, 9, 12 e 18 do script `sql/02_insercao_dados.sql`.

---

## 1. Ficha não normalizada

Cada linha é uma locação. Os acessórios contratados ficam todos numa única célula, no formato `código - nome (quantidade × valor cobrado)`.

| id_locacao | data_saida | data_prevista | cpf_cliente | nome_cliente | telefone_cliente | placa | modelo | id_categoria | categoria | valor_diaria | matricula | nome_funcionario | id_filial | filial | acessorios |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 03/02/2026 | 06/02/2026 | 11122233301 | Maria Aparecida Silva | 84991110001 | QXA1B23 | Mobi | 1 | Econômico | 110,00 | 104 | Juliana Souza | 1 | Filial Centro | 4 - GPS (1 × 20,00); 5 - Seguro adicional (1 × 45,00) |
| 2 | 10/05/2026 | 12/05/2026 | 11122233306 | Lucas Almeida | 84991110006 | QXA1B23 | Mobi | 1 | Econômico | 110,00 | 105 | Marcos Oliveira | 1 | Filial Centro | 1 - Cadeirinha infantil (1 × 15,00) |
| 4 | 15/03/2026 | 18/03/2026 | 11122233308 | Antônio Batista | 84991110008 | QXB2C34 | Kwid | 1 | Econômico | 110,00 | 105 | Marcos Oliveira | 1 | Filial Centro | |
| 9 | 20/01/2026 | 25/01/2026 | 11122233304 | Pedro Henrique Costa | 84991110004 | RGJ4E56 | Onix | 2 | Intermediário | 170,00 | 104 | Juliana Souza | 1 | Filial Centro | 4 - GPS (1 × 20,00) |
| 12 | 02/03/2026 | 06/03/2026 | 11122233305 | Mariana Duarte Silva | 84991110005 | RKL5F67 | HB20 | 2 | Intermediário | 170,00 | 106 | Beatriz Santos | 2 | Filial Rodoviária | 2 - Bebê conforto (1 × 15,00); 5 - Seguro adicional (1 × 45,00) |
| 18 | 01/08/2026 | 04/08/2026 | 11122233306 | Lucas Almeida | 84991110006 | SAB8J90 | Compass | 3 | SUV | 260,00 | 105 | Marcos Oliveira | 1 | Filial Centro | 4 - GPS (1 × 20,00); 1 - Cadeirinha infantil (2 × 15,00) |

A ficha tem 16 colunas e 6 linhas e contém de propósito os três problemas pedidos:

| Problema | Onde está na ficha | Forma normal violada |
|---|---|---|
| Atributo com vários valores | A coluna `acessorios` guarda uma lista em cada célula | 1FN |
| Dependência parcial da chave composta | Depois de separar os acessórios, a chave vira (id_locacao, id_acessorio), e o nome do acessório depende só de `id_acessorio` | 2FN |
| Dependência transitiva | `placa → id_categoria → valor_diaria`, `cpf_cliente → nome_cliente`, `matricula → id_filial → filial` | 3FN |

### Chave escolhida

A chave da ficha é **`id_locacao`**: cada linha é uma locação, e o número da locação não se repete.

### Dependências funcionais

Cada dependência foi tirada de uma regra do minimundo.

| Dependência funcional | De onde vem |
|---|---|
| id_locacao → data_saida, data_prevista, cpf_cliente, placa, matricula | RN 4 e RN 6: cada locação tem um único cliente, um único veículo e um único funcionário |
| cpf_cliente → nome_cliente, telefone_cliente | O CPF identifica a pessoa física |
| placa → modelo, id_categoria | O veículo é identificado pela placa; RN 1: cada veículo tem uma única categoria |
| id_categoria → categoria, valor_diaria | A categoria define o valor da diária |
| matricula → nome_funcionario, id_filial | RN 6: o funcionário trabalha em uma única filial |
| id_filial → filial | Cada código de filial tem um nome |
| id_acessorio → nome_acessorio | Cada código de acessório tem um nome |
| (id_locacao, id_acessorio) → quantidade, valor_cobrado | RN 8: quantidade e valor são registrados por acessório em cada locação |

---

## 2. Anomalias

As anomalias aparecem porque a ficha guarda o mesmo fato em várias linhas.

### Anomalia de inserção

A locadora comprou um **Rack de teto** e quer cadastrá-lo com o preço de R$ 35,00. Na ficha, cada linha é uma locação e o acessório só aparece dentro da célula `acessorios` de alguma locação. Como ninguém alugou o rack ainda, não há onde registrá-lo sem inventar uma locação falsa. O mesmo vale para um carro novo, como o Onix Plus, ou para um cliente que só fez o cadastro.

### Anomalia de atualização

A diária do Econômico vai subir de R$ 110,00 para R$ 120,00. O valor 110,00 aparece nas linhas das locações 1, 2 e 4, e precisaria ser alterado em todas. Se alguém corrigir só a linha 1, a ficha passa a dizer que o Econômico custa 120,00 e 110,00 ao mesmo tempo.

O mesmo acontece com o telefone do Lucas Almeida, repetido nas locações 2 e 18: se ele trocar de número e só uma linha for corrigida, a ficha fica com dois telefones para o mesmo cliente.

### Anomalia de exclusão

A locação 12 precisa ser apagada porque foi lançada por engano. Ela é a única linha da ficha que menciona a **Filial Rodoviária**, a funcionária **Beatriz Santos**, o **HB20** e o **Bebê conforto**. Ao apagar a locação, a empresa perde também o registro de que essa filial, essa funcionária, esse carro e esse acessório existem.

---

## 3. Aplicação das formas normais

### 1FN – um valor por célula

**Problema:** a coluna `acessorios` tem vários valores numa célula. A locação 1, por exemplo, guarda GPS e Seguro adicional juntos, e não dá para contar quantas vezes o GPS foi alugado sem separar o texto na mão.

**Dependência que causa o problema:** um grupo repetido. Uma locação tem vários acessórios, cada um com `id_acessorio`, `nome_acessorio`, `quantidade` e `valor_cobrado`.

**Correção:** o grupo repetido sai para uma tabela própria, com uma linha por acessório de cada locação. A chave dessa nova tabela precisa juntar a locação e o acessório: **(id_locacao, id_acessorio)**.

Outra opção seria repetir a linha inteira da locação para cada acessório. Ela foi descartada porque a locação 4 não tem nenhum acessório e ficaria com `id_acessorio` nulo, e uma chave primária não pode ter parte nula.

**Tabelas resultantes:**

- LOCACAO_1FN(<u>id_locacao</u>, data_saida, data_prevista, cpf_cliente, nome_cliente, telefone_cliente, placa, modelo, id_categoria, categoria, valor_diaria, matricula, nome_funcionario, id_filial, filial)
- ITEM_LOCACAO(<u>#id_locacao</u>, <u>id_acessorio</u>, nome_acessorio, quantidade, valor_cobrado)

ITEM_LOCACAO com os dados da ficha:

| id_locacao | id_acessorio | nome_acessorio | quantidade | valor_cobrado |
|---|---|---|---|---|
| 1 | 4 | GPS | 1 | 20,00 |
| 1 | 5 | Seguro adicional | 1 | 45,00 |
| 2 | 1 | Cadeirinha infantil | 1 | 15,00 |
| 9 | 4 | GPS | 1 | 20,00 |
| 12 | 2 | Bebê conforto | 1 | 15,00 |
| 12 | 5 | Seguro adicional | 1 | 45,00 |
| 18 | 1 | Cadeirinha infantil | 2 | 15,00 |
| 18 | 4 | GPS | 1 | 20,00 |

Agora toda célula tem um único valor. Mas "GPS" já aparece 3 vezes, e é isso que a 2FN corrige.

### 2FN – tudo depende da chave inteira

**Problema:** em ITEM_LOCACAO, a chave é composta, (id_locacao, id_acessorio). O `nome_acessorio` não depende da chave inteira: o código 4 é sempre "GPS", em qualquer locação. Por isso ele se repete nas locações 1, 9 e 18.

**Dependência que causa o problema:** `id_acessorio → nome_acessorio`, uma dependência parcial, porque depende só de uma parte da chave.

**Correção:** o atributo que depende só de `id_acessorio` vai para uma tabela em que `id_acessorio` é a chave inteira. Na tabela original ficam só os atributos que dependem do par: `quantidade` e `valor_cobrado`.

LOCACAO_1FN já está na 2FN: a chave dela é simples (`id_locacao`), e não existe "parte" de uma chave simples.

**Tabelas resultantes:**

- LOCACAO_2FN(<u>id_locacao</u>, data_saida, data_prevista, cpf_cliente, nome_cliente, telefone_cliente, placa, modelo, id_categoria, categoria, valor_diaria, matricula, nome_funcionario, id_filial, filial)
- ACESSORIO(<u>id_acessorio</u>, nome)
- LOCACAO_ACESSORIO(<u>#id_locacao</u>, <u>#id_acessorio</u>, quantidade, valor_cobrado)

Isso resolve a anomalia de inserção do Rack de teto: ele entra em ACESSORIO sem precisar de nenhuma locação.

### 3FN – nada depende de um atributo que não é chave

**Problema:** em LOCACAO_2FN, vários atributos dependem de outro atributo comum, e não da chave `id_locacao`. Por isso "Mobi, Econômico, 110,00" se repete em toda locação do carro QXA1B23.

**Dependências que causam o problema (transitivas):**

| Cadeia | Atributos que dependem de um não chave |
|---|---|
| id_locacao → cpf_cliente → nome_cliente, telefone_cliente | dados do cliente |
| id_locacao → placa → modelo, id_categoria | dados do veículo |
| placa → id_categoria → categoria, valor_diaria | dados da categoria |
| id_locacao → matricula → nome_funcionario, id_filial | dados do funcionário |
| matricula → id_filial → filial | dados da filial |

**Correção:** cada determinante (cpf_cliente, placa, id_categoria, matricula, id_filial) vira a chave da própria tabela, com os atributos que ele determina. Na tabela de origem fica só a chave estrangeira.

**Tabelas resultantes:**

- CLIENTE(<u>cpf_cliente</u>, nome, telefone)
- CATEGORIA(<u>id_categoria</u>, nome, valor_diaria)
- VEICULO(<u>placa</u>, modelo, #id_categoria)
- FILIAL(<u>id_filial</u>, nome)
- FUNCIONARIO(<u>matricula</u>, nome, #id_filial)
- LOCACAO(<u>id_locacao</u>, data_saida, data_prevista, #cpf_cliente, #placa, #matricula)

Exemplo de como os dados ficam sem repetição:

| CATEGORIA: id_categoria | nome | valor_diaria |
|---|---|---|
| 1 | Econômico | 110,00 |
| 2 | Intermediário | 170,00 |
| 3 | SUV | 260,00 |

| VEICULO: placa | modelo | id_categoria |
|---|---|---|
| QXA1B23 | Mobi | 1 |
| QXB2C34 | Kwid | 1 |
| RGJ4E56 | Onix | 2 |
| RKL5F67 | HB20 | 2 |
| SAB8J90 | Compass | 3 |

Agora "o Econômico custa 110,00" está numa única linha, e a anomalia de atualização desaparece. A de exclusão também: apagar a locação 12 não apaga a Filial Rodoviária, a Beatriz, o HB20 nem o Bebê conforto, que continuam nas próprias tabelas.

### Conjunto final em 3FN

1. CLIENTE(<u>cpf_cliente</u>, nome, telefone)
2. CATEGORIA(<u>id_categoria</u>, nome, valor_diaria)
3. VEICULO(<u>placa</u>, modelo, #id_categoria)
4. FILIAL(<u>id_filial</u>, nome)
5. FUNCIONARIO(<u>matricula</u>, nome, #id_filial)
6. LOCACAO(<u>id_locacao</u>, data_saida, data_prevista, #cpf_cliente, #placa, #matricula)
7. ACESSORIO(<u>id_acessorio</u>, nome)
8. LOCACAO_ACESSORIO(<u>#id_locacao</u>, <u>#id_acessorio</u>, quantidade, valor_cobrado)

---

## 4. Comparação com o modelo lógico

As 8 tabelas da 3FN existem no modelo lógico, com as mesmas chaves e os mesmos relacionamentos. A tabela associativa LOCACAO_ACESSORIO saiu idêntica, com PK composta, `quantidade` e `valor_cobrado`. Isso confirma que o DER não tinha redundância nessa parte. Nenhuma correção no modelo foi necessária.

As diferenças se explicam assim:

| Diferença | Explicação |
|---|---|
| O modelo tem MANUTENCAO, OFICINA, PESSOA_FISICA e PESSOA_JURIDICA, que a normalização não gerou | A ficha só cobre a locação. Manutenções, oficinas e os dados específicos de cada tipo de cliente não aparecem nela. Essas tabelas também estão na 3FN: cada atributo depende só da chave da própria tabela |
| Na 3FN o cliente é identificado pelo CPF; no modelo, por `id_cliente` | A ficha só tinha pessoas físicas. O minimundo também aceita empresas, que têm CNPJ e não CPF. Por isso o modelo usa um código próprio em CLIENTE, e CPF e CNPJ ficam nas subclasses, como chaves candidatas (UNIQUE) |
| O modelo tem mais atributos (chassi, marca, km, situação, cargo, supervisor etc.) | São dados do minimundo que não cabiam na ficha. Todos dependem só da chave da tabela em que estão |
| ACESSORIO tem `valor_padrao` no modelo | A ficha só registrava o valor cobrado. O preço de tabela depende só do acessório, então fica em ACESSORIO |
| No modelo, a filial da locação não é uma coluna de LOCACAO | Igual à 3FN: a filial é obtida pelo funcionário que registrou (`matricula → id_filial`). Guardá-la também na locação seria uma dependência transitiva |

### O que fica fora da 3FN de propósito

**`locacao.valor_diaria` (RN 9).** Parece repetir `categoria.valor_diaria`, mas é outro dado: a diária **contratada no dia da retirada**, e não a diária vigente hoje. Ela depende de `id_locacao`, e não de `id_categoria`, então não há dependência transitiva. O banco mostra isso: na ficha, o Econômico custava 110,00; hoje CATEGORIA diz 120,00, e as locações 1, 2 e 4 continuam com 110,00, que foi o que o cliente pagou. Sem essa coluna, mudar o preço da categoria alteraria o valor de locações antigas.

**`locacao.valor_multa` e `locacao.valor_final`.** Esses dois são realmente calculados a partir de outras colunas: a multa vem dos dias de atraso × `valor_diaria` (RN 11), e o valor final vem das diárias, da multa e dos acessórios. Guardá-los é uma redundância controlada, mantida por dois motivos:

- **Registro do que foi cobrado:** o minimundo pede que a devolução registre o valor final. Ele funciona como o valor da nota: não pode mudar se alguém corrigir depois um preço ou um acessório.
- **Desempenho:** os relatórios de faturamento (relatórios 4, 6, 7 e 9) somam esse valor direto, sem recalcular cada locação.

Para evitar inconsistência, os dois valores são gravados uma única vez, no momento da devolução, e não são editados depois.
