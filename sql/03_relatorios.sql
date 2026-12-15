SELECT v.placa,
       v.marca,
       v.modelo,
       m.descricao,
       m.data_saida AS data_servico,
       m.custo
FROM manutencao m
INNER JOIN veiculo v ON v.placa = m.placa
WHERE m.descricao LIKE '%óleo%'
ORDER BY m.data_saida;

SELECT l.id_locacao,
       c.nome AS cliente,
       c.telefone,
       v.placa,
       v.modelo,
       f.nome AS atendente,
       fi.nome AS filial,
       l.data_hora_saida,
       l.data_prevista_devolucao,
       CASE WHEN l.data_prevista_devolucao < CURRENT_DATE
            THEN 'ATRASADA' ELSE 'no prazo' END AS status
FROM locacao l
INNER JOIN cliente c ON c.id_cliente = l.id_cliente
INNER JOIN veiculo v ON v.placa = l.placa
INNER JOIN funcionario f ON f.matricula = l.matricula
INNER JOIN filial fi ON fi.id_filial = f.id_filial
WHERE l.data_hora_devolucao IS NULL
ORDER BY l.data_prevista_devolucao;

SELECT l.id_locacao,
       c.nome AS cliente,
       a.nome AS acessorio,
       la.quantidade,
       a.valor_padrao,
       la.valor_cobrado,
       (a.valor_padrao - la.valor_cobrado) * la.quantidade AS desconto_total
FROM locacao l
INNER JOIN locacao_acessorio la ON la.id_locacao = l.id_locacao
INNER JOIN acessorio a ON a.id_acessorio = la.id_acessorio
INNER JOIN cliente c ON c.id_cliente = l.id_cliente
WHERE la.valor_cobrado < a.valor_padrao
ORDER BY c.nome, l.id_locacao;

SELECT c.id_cliente,
       c.nome,
       CASE WHEN pf.id_cliente IS NOT NULL THEN 'Pessoa física'
            ELSE 'Pessoa jurídica' END AS tipo,
       COUNT(l.id_locacao) AS qtd_locacoes,
       COALESCE(SUM(l.valor_final), 0) AS total_gasto
FROM cliente c
LEFT JOIN pessoa_fisica pf ON pf.id_cliente = c.id_cliente
LEFT JOIN locacao l ON l.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome, pf.id_cliente
ORDER BY qtd_locacoes DESC, total_gasto DESC;

SELECT v.placa,
       v.modelo,
       c.nome AS categoria,
       fi.nome AS filial,
       v.situacao,
       v.km_atual
FROM veiculo v
INNER JOIN categoria c ON c.id_categoria = v.id_categoria
INNER JOIN filial fi ON fi.id_filial = v.id_filial
LEFT JOIN locacao l ON l.placa = v.placa
                   AND l.data_hora_saida >= '2026-09-01'
WHERE l.id_locacao IS NULL
ORDER BY fi.nome, c.nome;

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

SELECT c.nome,
       c.telefone,
       c.email,
       COUNT(l.id_locacao) AS qtd_locacoes,
       COALESCE(SUM(l.valor_final), 0) AS total_gasto,
       MAX(l.data_hora_saida) AS ultima_locacao
FROM cliente c
INNER JOIN locacao l ON l.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome, c.telefone, c.email
HAVING COUNT(l.id_locacao) >= 3
ORDER BY qtd_locacoes DESC, total_gasto DESC;

SELECT c.nome,
       c.telefone,
       c.email,
       pf.validade_cnh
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
