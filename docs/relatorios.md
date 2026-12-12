# Relatórios – Locadora de Veículos

Os 9 relatórios respondem a perguntas reais dos três perfis do sistema: atendentes, equipe de frota e gerência. O SQL completo está em `sql/03_relatorios.sql` e roda sobre o banco criado por `01_criacao_tabelas.sql` e populado por `02_insercao_dados.sql`.

Os resultados abaixo foram obtidos no PostgreSQL em 12/12/2026. O Relatório 2 e o Relatório 8 usam `CURRENT_DATE`, então o resultado deles muda conforme a data em que forem executados.

> **Captura de tela:** para a entrega, rodem cada consulta no SGBD do grupo (pgAdmin, DBeaver, MySQL Workbench etc.) e coloquem o print no lugar da tabela de resultado.

| Nº | Recurso exigido | Pergunta | Quem usa |
|---|---|---|---|
| 1 | INNER JOIN entre 2 tabelas com LIKE | Quais carros já fizeram troca de óleo? | Equipe de frota |
| 2 | JOIN entre 3 ou mais tabelas | Quais carros estão na rua e quais estão atrasados? | Atendentes |
| 3 | JOIN pela tabela associativa do N:N | Onde demos desconto em acessórios? | Gerência |
| 4 | LEFT JOIN mantendo quem não tem correspondência | Quanto cada cliente alugou, incluindo quem nunca alugou? | Gerência |
| 5 | LEFT JOIN com IS NULL | Quais carros ficaram parados no último trimestre? | Gerência e frota |
| 6 | JOIN com agregação e GROUP BY | Quanto cada filial faturou? | Gerência |
| 7 | JOIN com GROUP BY e HAVING | Quem são os clientes frequentes? | Gerência |
| 8 | Subconsulta no WHERE com IN e NOT IN | Quem pode receber a promoção de SUV? | Gerência e atendentes |
| 9 | Subconsulta no FROM | Qual categoria dá mais lucro? | Gerência |

---

## Relatório 1 – Veículos que já fizeram troca de óleo

**Recurso:** INNER JOIN entre 2 tabelas, com LIKE.

**Situação real:** a equipe de frota está montando o calendário de revisões do próximo semestre. Para isso, precisa saber quais carros já trocaram o óleo, quando foi a última troca e quanto custou. Hoje essa informação fica em fichas de papel em cada filial.

**Pergunta:** quais veículos já fizeram troca de óleo, quando e por quanto?

**O que a consulta faz:**
1. Parte da tabela `manutencao`, onde cada linha é um serviço feito em um carro.
2. Faz `INNER JOIN` com `veiculo` pela placa, para mostrar marca e modelo ao lado do serviço. Só entram manutenções que têm um veículo correspondente.
3. Filtra com `LIKE '%óleo%'` as manutenções cuja descrição contém a palavra "óleo" em qualquer posição. Assim pega tanto "Troca de óleo" quanto "Troca de óleo e filtros".
4. Ordena pela data em que o serviço terminou, da mais antiga para a mais recente.

```sql
SELECT v.placa, v.marca, v.modelo, m.descricao,
       m.data_saida AS data_servico, m.custo
FROM manutencao m
INNER JOIN veiculo v ON v.placa = m.placa
WHERE m.descricao LIKE '%óleo%'
ORDER BY m.data_saida;
```

**Resultado:**

| placa | marca | modelo | descricao | data_servico | custo |
|---|---|---|---|---|---|
| QXA1B23 | Fiat | Mobi | Troca de óleo e filtros | 2026-04-11 | 280.00 |
| RGH3D45 | Volkswagen | Gol | Troca de óleo | 2026-06-15 | 260.00 |
| SEF0L12 | Volkswagen | T-Cross | Troca de óleo e filtros | 2026-09-02 | 340.00 |

**Decisão que apoia:** só 3 dos 15 carros têm troca de óleo registrada. O Mobi está há 8 meses sem trocar, então a frota deve priorizá-lo e agendar os carros que não aparecem na lista.

---

## Relatório 2 – Locações em aberto e atrasos

**Recurso:** JOIN entre 3 ou mais tabelas (5 tabelas).

**Situação real:** toda manhã, o atendente precisa saber quais carros estão com clientes, quando cada um deve voltar e quem já está atrasado. Com o cliente atrasado, ele liga para cobrar a devolução. Antes do sistema, um carro chegou a ser reservado para dois clientes porque ninguém sabia que ele ainda não tinha voltado.

**Pergunta:** quais carros estão na rua agora, com quem, quem registrou a retirada e quais já passaram da data de devolução?

**O que a consulta faz:**
1. Parte de `locacao` e mantém só as locações em aberto, ou seja, com `data_hora_devolucao IS NULL`.
2. Junta 4 tabelas: `cliente` (nome e telefone para contato), `veiculo` (placa e modelo), `funcionario` (atendente que registrou a retirada) e `filial` (onde a retirada foi feita, pela filial do funcionário).
3. Cria a coluna `status` com `CASE`: se a data prevista de devolução já passou (`< CURRENT_DATE`), marca "ATRASADA"; senão, "no prazo".
4. Ordena pela data prevista, para que os atrasos apareçam primeiro.

```sql
SELECT l.id_locacao, c.nome AS cliente, c.telefone, v.placa, v.modelo,
       f.nome AS atendente, fi.nome AS filial,
       l.data_hora_saida, l.data_prevista_devolucao,
       CASE WHEN l.data_prevista_devolucao < CURRENT_DATE
            THEN 'ATRASADA' ELSE 'no prazo' END AS status
FROM locacao l
INNER JOIN cliente c ON c.id_cliente = l.id_cliente
INNER JOIN veiculo v ON v.placa = l.placa
INNER JOIN funcionario f ON f.matricula = l.matricula
INNER JOIN filial fi ON fi.id_filial = f.id_filial
WHERE l.data_hora_devolucao IS NULL
ORDER BY l.data_prevista_devolucao;
```

**Resultado (executado em 12/12/2026):**

| id_locacao | cliente | telefone | placa | modelo | atendente | filial | data_hora_saida | data_prevista_devolucao | status |
|---|---|---|---|---|---|---|---|---|---|
| 24 | Distribuidora Nordeste Bebidas | 8433530013 | SGH1M23 | Strada | Juliana Souza | Filial Centro | 2026-12-01 08:00 | 2026-12-10 | ATRASADA |
| 11 | Maria Aparecida Silva | 84991110001 | RGJ4E56 | Onix | Juliana Souza | Filial Centro | 2026-12-09 10:00 | 2026-12-14 | no prazo |
| 20 | Mariana Duarte Silva | 84991110005 | SCD9K01 | Creta | Thiago Pereira | Filial Rodoviária | 2026-12-10 08:30 | 2026-12-15 | no prazo |

**Decisão que apoia:** a Filial Centro deve ligar hoje para a Distribuidora Nordeste Bebidas, 2 dias atrasada com a Strada, e avisar que a multa (RN 11) já está correndo. O Onix e o Creta não podem ser oferecidos antes de 14 e 15/12.

---

## Relatório 3 – Descontos dados em acessórios

**Recurso:** JOIN passando pela tabela associativa do N:N (`locacao_acessorio`).

**Situação real:** o preço de tabela de cada acessório fica em `acessorio.valor_padrao`, mas o atendente pode cobrar menos na hora da locação. A gerência quer saber se esses descontos seguem alguma regra ou se cada atendente está fazendo o que quer.

**Pergunta:** em quais locações os acessórios foram cobrados abaixo do preço de tabela, para quem e de quanto foi o desconto?

**O que a consulta faz:**
1. Parte de `locacao` e passa pela tabela associativa `locacao_acessorio`, que liga cada locação aos acessórios contratados nela, com quantidade e valor cobrado.
2. Da associativa vai para `acessorio`, que tem o preço de tabela (`valor_padrao`), e volta para `cliente`, para saber quem recebeu o desconto.
3. Mantém só as linhas em que o valor cobrado foi menor que o de tabela.
4. Calcula o desconto total de cada linha: (preço de tabela − preço cobrado) × quantidade.

```sql
SELECT l.id_locacao, c.nome AS cliente, a.nome AS acessorio, la.quantidade,
       a.valor_padrao, la.valor_cobrado,
       (a.valor_padrao - la.valor_cobrado) * la.quantidade AS desconto_total
FROM locacao l
INNER JOIN locacao_acessorio la ON la.id_locacao = l.id_locacao
INNER JOIN acessorio a ON a.id_acessorio = la.id_acessorio
INNER JOIN cliente c ON c.id_cliente = l.id_cliente
WHERE la.valor_cobrado < a.valor_padrao
ORDER BY c.nome, l.id_locacao;
```

**Resultado:**

| id_locacao | cliente | acessorio | quantidade | valor_padrao | valor_cobrado | desconto_total |
|---|---|---|---|---|---|---|
| 10 | Agropecuária Serra Verde | Seguro adicional | 1 | 45.00 | 40.00 | 5.00 |
| 27 | Agropecuária Serra Verde | Seguro adicional | 1 | 45.00 | 40.00 | 5.00 |
| 15 | Clínica Vida & Saúde | Seguro adicional | 1 | 45.00 | 40.00 | 5.00 |
| 6 | Construtora Alto Oeste | Seguro adicional | 1 | 45.00 | 40.00 | 5.00 |
| 17 | Construtora Alto Oeste | Seguro adicional | 1 | 45.00 | 40.00 | 5.00 |
| 23 | Construtora Alto Oeste | Seguro adicional | 1 | 45.00 | 40.00 | 5.00 |
| 13 | Distribuidora Nordeste Bebidas | Seguro adicional | 1 | 45.00 | 40.00 | 5.00 |

**Decisão que apoia:** todos os descontos são de R$ 5,00 no seguro adicional e só para empresas. Isso mostra uma prática informal que a gerência pode oficializar como "seguro empresarial a R$ 40,00" ou suspender.

---

## Relatório 4 – Locações e gasto por cliente, incluindo quem nunca alugou

**Recurso:** LEFT JOIN mantendo quem não tem correspondência.

**Situação real:** a gerência quer uma visão completa da carteira de clientes: quem aluga muito, quem aluga pouco e quem fez cadastro mas nunca alugou. Com um `INNER JOIN`, os clientes sem locação sumiriam do relatório, e são justamente eles o público de uma campanha de primeira locação.

**Pergunta:** quantas locações cada cliente fez e quanto gastou, incluindo quem se cadastrou e nunca alugou?

**O que a consulta faz:**
1. Parte de `cliente`, que tem todos os 20 cadastrados.
2. Faz `LEFT JOIN` com `pessoa_fisica` só para descobrir o tipo: se encontrou correspondência, é pessoa física; senão, é jurídica (a especialização é total).
3. Faz `LEFT JOIN` com `locacao`. O cliente sem locação continua no resultado, com as colunas da locação em branco (NULL).
4. Agrupa por cliente e conta as locações com `COUNT(l.id_locacao)`. Ele não conta os NULL, então quem nunca alugou fica com 0.
5. Soma o valor gasto e usa `COALESCE` para trocar o NULL por 0 em quem nunca alugou.

```sql
SELECT c.id_cliente, c.nome,
       CASE WHEN pf.id_cliente IS NOT NULL THEN 'Pessoa física'
            ELSE 'Pessoa jurídica' END AS tipo,
       COUNT(l.id_locacao) AS qtd_locacoes,
       COALESCE(SUM(l.valor_final), 0) AS total_gasto
FROM cliente c
LEFT JOIN pessoa_fisica pf ON pf.id_cliente = c.id_cliente
LEFT JOIN locacao l ON l.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome, pf.id_cliente
ORDER BY qtd_locacoes DESC, total_gasto DESC;
```

**Resultado:**

| id_cliente | nome | tipo | qtd_locacoes | total_gasto |
|---|---|---|---|---|
| 11 | Construtora Alto Oeste | Pessoa jurídica | 3 | 5280.00 |
| 2 | José Carlos Nogueira | Pessoa física | 3 | 1585.00 |
| 1 | Maria Aparecida Silva | Pessoa física | 3 | 1330.00 |
| 12 | Agropecuária Serra Verde | Pessoa jurídica | 2 | 3525.00 |
| 6 | Lucas Almeida | Pessoa física | 2 | 1805.00 |
| 4 | Pedro Henrique Costa | Pessoa física | 2 | 1390.00 |
| 5 | Mariana Duarte Silva | Pessoa física | 2 | 1250.00 |
| 13 | Distribuidora Nordeste Bebidas | Pessoa jurídica | 2 | 1230.00 |
| 7 | Francisca Maria Oliveira | Pessoa física | 2 | 800.00 |
| 3 | Ana Beatriz Fernandes | Pessoa física | 2 | 670.00 |
| 18 | Instituto de Educação Saber | Pessoa jurídica | 1 | 1845.00 |
| 16 | Cerâmica Vale do Apodi | Pessoa jurídica | 1 | 1838.00 |
| 17 | Supermercado Bom Preço Sertão | Pessoa jurídica | 1 | 1540.00 |
| 14 | Clínica Vida & Saúde | Pessoa jurídica | 1 | 1248.00 |
| 8 | Antônio Batista | Pessoa física | 1 | 330.00 |
| 10 | Rodrigo Teixeira | Pessoa física | 0 | 0 |
| 19 | Farmácia Popular Pau dos Ferros | Pessoa jurídica | 0 | 0 |
| 20 | Eventos & Festas Oeste | Pessoa jurídica | 0 | 0 |
| 9 | Gabriela Moura | Pessoa física | 0 | 0 |
| 15 | Escritório Contábil Ferreira | Pessoa jurídica | 0 | 0 |

(O total gasto soma só as locações já encerradas. As que estão em aberto ainda não têm valor final.)

**Decisão que apoia:** 5 dos 20 clientes nunca alugaram e devem receber uma oferta de primeira locação. Já a Construtora Alto Oeste sozinha gastou R$ 5.280,00, o que justifica um contrato corporativo.

---

## Relatório 5 – Veículos parados no último trimestre

**Recurso:** LEFT JOIN com IS NULL.

**Situação real:** o minimundo diz que a gerência não sabe "quais carros passam mais tempo parados". Carro parado é dinheiro imobilizado. Ele pode ser remanejado para outra filial, entrar em promoção ou até ser vendido.

**Pergunta:** quais veículos ficaram parados, sem nenhuma locação desde 01/09/2026?

**O que a consulta faz:**
1. Parte de `veiculo` e faz `INNER JOIN` com `categoria` e `filial` para mostrar o nome de cada uma.
2. Faz `LEFT JOIN` com `locacao`, mas só com as locações que saíram a partir de 01/09/2026. Esse filtro de data fica dentro do `ON`. Se ficasse no `WHERE`, eliminaria os carros sem locação.
3. Com `WHERE l.id_locacao IS NULL`, mantém só os carros que não encontraram nenhuma locação no período, ou seja, os parados.
4. Mostra a situação atual, para separar o carro parado por estar na oficina do carro parado por falta de procura.

```sql
SELECT v.placa, v.modelo, c.nome AS categoria, fi.nome AS filial,
       v.situacao, v.km_atual
FROM veiculo v
INNER JOIN categoria c ON c.id_categoria = v.id_categoria
INNER JOIN filial fi ON fi.id_filial = v.id_filial
LEFT JOIN locacao l ON l.placa = v.placa
                   AND l.data_hora_saida >= '2026-09-01'
WHERE l.id_locacao IS NULL
ORDER BY fi.nome, c.nome;
```

**Resultado:**

| placa | modelo | categoria | filial | situacao | km_atual |
|---|---|---|---|---|---|
| RPQ7H89 | Virtus | Intermediário | Filial Aeroporto | disponivel | 15260 |
| SLM3P45 | Master | Utilitário | Filial Aeroporto | disponivel | 86900 |
| SAB8J90 | Compass | SUV | Filial Centro | disponivel | 14740 |
| SRS5R67 | Kicks | SUV | Filial Centro | manutencao | 4350 |
| RGH3D45 | Gol | Econômico | Filial Rodoviária | manutencao | 51800 |
| SNP4Q56 | Onix Plus | Intermediário | Filial Rodoviária | disponivel | 50 |

**Decisão que apoia:** 4 carros estão disponíveis e mesmo assim não saíram em 3 meses. O Onix Plus, com 50 km, nunca foi alugado. Eles são candidatos a promoção ou a remanejamento para a filial com mais procura (Relatório 6). O Kicks e o Gol estão parados por manutenção.

---

## Relatório 6 – Faturamento por filial

**Recurso:** JOIN com função de agregação e GROUP BY.

**Situação real:** a empresa tem 3 filiais e a gerência precisa comparar o desempenho delas para decidir onde colocar mais carros e mais atendentes. Antes, cada filial tinha a própria planilha e os números não eram comparáveis.

**Pergunta:** quanto cada filial faturou com locações já encerradas, quantas locações fez e qual o valor médio por locação?

**O que a consulta faz:**
1. Liga `filial` → `veiculo` (os carros lotados em cada filial) → `locacao` (as locações desses carros).
2. Mantém só as locações encerradas, que já têm `valor_final`.
3. Agrupa por filial com `GROUP BY` e, para cada uma, calcula com funções de agregação:
   - `COUNT`: quantidade de locações;
   - `SUM(valor_final)`: faturamento total;
   - `AVG(valor_final)`: ticket médio, arredondado para 2 casas;
   - `SUM(valor_multa)`: quanto entrou de multa por atraso.
4. Ordena do maior para o menor faturamento.

```sql
SELECT fi.nome AS filial,
       COUNT(l.id_locacao) AS locacoes_encerradas,
       SUM(l.valor_final) AS faturamento,
       ROUND(AVG(l.valor_final), 2) AS ticket_medio,
       SUM(l.valor_multa) AS total_multas
FROM filial fi
INNER JOIN veiculo v ON v.id_filial = fi.id_filial
INNER JOIN locacao l ON l.placa = v.placa
WHERE l.data_hora_devolucao IS NOT NULL
GROUP BY fi.nome
ORDER BY faturamento DESC;
```

**Resultado:**

| filial | locacoes_encerradas | faturamento | ticket_medio | total_multas |
|---|---|---|---|---|
| Filial Centro | 12 | 11945.00 | 995.42 | 860.00 |
| Filial Rodoviária | 7 | 6988.00 | 998.29 | 510.00 |
| Filial Aeroporto | 6 | 6733.00 | 1122.17 | 0.00 |

**Decisão que apoia:** a Filial Centro faturou quase o dobro das outras e deve receber os carros parados do Relatório 5. A Filial Aeroporto tem o maior ticket médio e nenhum atraso, então vale manter nela os carros de categoria mais alta.

---

## Relatório 7 – Clientes frequentes

**Recurso:** JOIN com GROUP BY e HAVING.

**Situação real:** a gerência quer criar um programa de fidelidade e, para isso, precisa saber quem são os clientes mais frequentes, segundo o próprio minimundo. Ficou definido que é frequente quem alugou 3 vezes ou mais.

**Pergunta:** quais clientes alugaram 3 vezes ou mais?

**O que a consulta faz:**
1. Junta `cliente` e `locacao`. O `INNER JOIN` já descarta quem nunca alugou.
2. Agrupa por cliente e conta as locações de cada um.
3. Usa `HAVING COUNT(...) >= 3` para manter só os grupos com 3 ou mais locações. O `HAVING` filtra depois do agrupamento; o `WHERE` não conseguiria, porque age antes da contagem.
4. Mostra também telefone e e-mail para o contato, o total gasto e a data da última locação.

```sql
SELECT c.nome, c.telefone, c.email,
       COUNT(l.id_locacao) AS qtd_locacoes,
       COALESCE(SUM(l.valor_final), 0) AS total_gasto,
       MAX(l.data_hora_saida) AS ultima_locacao
FROM cliente c
INNER JOIN locacao l ON l.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome, c.telefone, c.email
HAVING COUNT(l.id_locacao) >= 3
ORDER BY qtd_locacoes DESC, total_gasto DESC;
```

**Resultado:**

| nome | telefone | email | qtd_locacoes | total_gasto | ultima_locacao |
|---|---|---|---|---|---|
| Construtora Alto Oeste | 8433530011 | contato@altooeste.com.br | 3 | 5280.00 | 2026-10-02 08:00 |
| José Carlos Nogueira | 84991110002 | jose.nogueira@email.com | 3 | 1585.00 | 2026-09-01 14:00 |
| Maria Aparecida Silva | 84991110001 | maria.silva@email.com | 3 | 1330.00 | 2026-12-09 10:00 |

(O total gasto da Maria não inclui a locação 11, que ainda está em aberto.)

**Decisão que apoia:** esses 3 clientes formam a primeira turma do programa de fidelidade, por exemplo com uma diária grátis a cada 3 locações. O José Carlos não aluga desde setembro e merece um contato de reativação.

---

## Relatório 8 – Público para a promoção de SUV

**Recurso:** subconsulta no WHERE com IN e NOT IN.

**Situação real:** a categoria SUV é a que mais dá lucro (Relatório 9), e a gerência quer lançar uma promoção "experimente um SUV" para pessoas físicas. Não adianta mandar a oferta para quem já aluga SUV, para quem nunca alugou nada ou para quem está com a CNH vencida e não pode retirar o carro (RN 7).

**Pergunta:** quais clientes pessoa física já alugaram conosco, estão com a CNH em dia e nunca alugaram um SUV?

**O que a consulta faz:**
1. Junta `cliente` e `pessoa_fisica`, o que já restringe a pessoas físicas e traz a validade da CNH.
2. `pf.validade_cnh >= CURRENT_DATE`: descarta quem está com a CNH vencida hoje.
3. `id_cliente IN (SELECT ... FROM locacao)`: a subconsulta lista quem tem pelo menos uma locação, e o `IN` mantém só esses clientes.
4. `id_cliente NOT IN (SELECT ...)`: a segunda subconsulta junta locação, veículo e categoria e lista quem já alugou um SUV. O `NOT IN` exclui esses clientes.

```sql
SELECT c.nome, c.telefone, c.email, pf.validade_cnh
FROM cliente c
INNER JOIN pessoa_fisica pf ON pf.id_cliente = c.id_cliente
WHERE pf.validade_cnh >= CURRENT_DATE
  AND c.id_cliente IN (SELECT l.id_cliente FROM locacao l)
  AND c.id_cliente NOT IN (
        SELECT l.id_cliente
        FROM locacao l
        INNER JOIN veiculo v ON v.placa = l.placa
        INNER JOIN categoria cat ON cat.id_categoria = v.id_categoria
        WHERE cat.nome = 'SUV')
ORDER BY c.nome;
```

**Resultado (executado em 12/12/2026):**

| nome | telefone | email | validade_cnh |
|---|---|---|---|
| Ana Beatriz Fernandes | 84991110003 | ana.fernandes@email.com | 2030-01-15 |
| Francisca Maria Oliveira | 84991110007 | | 2028-03-03 |
| Maria Aparecida Silva | 84991110001 | maria.silva@email.com | 2029-05-10 |

(O Antônio Batista também já alugou e nunca pegou SUV, mas ficou de fora porque a CNH dele venceu em 30/06/2026.)

**Decisão que apoia:** a promoção vai para estas 3 clientes. A Francisca não tem e-mail, então o contato com ela precisa ser por telefone.

---

## Relatório 9 – Lucro por categoria

**Recurso:** subconsulta no FROM.

**Situação real:** é a pergunta central do minimundo: a gerência "não consegue saber quais categorias dão mais lucro". Olhar só o faturamento engana, porque uma categoria pode faturar muito e gastar muito com oficina. É preciso descontar o custo das manutenções.

**Pergunta:** qual categoria dá mais lucro, comparando o faturamento das locações com o custo de manutenção dos carros dela?

**O que a consulta faz:**
1. A primeira subconsulta no `FROM` (`fat`) soma o faturamento das locações encerradas, agrupado por categoria do veículo.
2. A segunda subconsulta no `FROM` (`man`) soma o custo das manutenções, também agrupado por categoria.
3. As duas precisam ser calculadas separadamente. Juntar locações e manutenções direto num JOIN só multiplicaria as linhas (cada locação se repetiria para cada manutenção do mesmo carro) e inflaria as somas.
4. A consulta principal parte de `categoria` e faz `LEFT JOIN` com as duas subconsultas, como se fossem tabelas. Assim até a categoria sem carros aparece.
5. Calcula o lucro como faturamento − custo de manutenção, usando `COALESCE` para tratar como 0 o que não tiver valor.

```sql
SELECT c.nome AS categoria,
       COALESCE(fat.faturamento, 0) AS faturamento,
       COALESCE(man.custo_manutencao, 0) AS custo_manutencao,
       COALESCE(fat.faturamento, 0) - COALESCE(man.custo_manutencao, 0) AS lucro
FROM categoria c
LEFT JOIN (SELECT v.id_categoria, SUM(l.valor_final) AS faturamento
           FROM locacao l
           INNER JOIN veiculo v ON v.placa = l.placa
           WHERE l.data_hora_devolucao IS NOT NULL
           GROUP BY v.id_categoria) fat ON fat.id_categoria = c.id_categoria
LEFT JOIN (SELECT v.id_categoria, SUM(m.custo) AS custo_manutencao
           FROM manutencao m
           INNER JOIN veiculo v ON v.placa = m.placa
           GROUP BY v.id_categoria) man ON man.id_categoria = c.id_categoria
ORDER BY lucro DESC;
```

**Resultado:**

| categoria | faturamento | custo_manutencao | lucro |
|---|---|---|---|
| SUV | 8773.00 | 3170.00 | 5603.00 |
| Intermediário | 6703.00 | 2430.00 | 4273.00 |
| Utilitário | 5830.00 | 2800.00 | 3030.00 |
| Econômico | 4360.00 | 1510.00 | 2850.00 |
| Executivo | 0 | 0 | 0 |

(As manutenções em aberto ainda não têm custo e não entram na soma.)

**Decisão que apoia:** o SUV é a categoria mais lucrativa, com R$ 5.603,00, e deve ter prioridade na próxima compra de carros. O Utilitário tem o maior custo de oficina em proporção ao que fatura, então é o primeiro a ter o preço revisto. A categoria Executivo ainda não tem carros, e o resultado não justifica comprá-los por enquanto.
