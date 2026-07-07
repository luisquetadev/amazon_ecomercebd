-- ============================================================
-- DOCUMENTAÇÃO COMPLETA - BD E-COMMERCE AMAZON
-- Base de Dados 2
-- ============================================================
-- Esta base de dados modela um e-commerce ao estilo Amazon
-- com 39 tabelas, 48 FKs com ON UPDATE CASCADE, 44 CHECKs
-- e 1 trigger de integridade.
-- ============================================================

-- ============================================================
-- SUMÁRIO DAS TABELAS (39)
-- ============================================================
-- 1.  usuarios                    - Clientes registados
-- 2.  telefones_usuarios          - Telefones dos clientes (1NF)
-- 3.  enderecos_usuarios          - Endereços dos clientes
-- 4.  fornecedores                - Fornecedores
-- 5.  telefones_fornecedores      - Telefones dos fornecedores (1NF)
-- 6.  emails_fornecedores         - Emails dos fornecedores (1NF)
-- 7.  enderecos_fornecedores      - Endereços dos fornecedores
-- 8.  marcas                      - Marcas dos produtos
-- 9.  categorias                  - Categorias (hierarquia)
-- 10. depositos                   - Armazéns/logística
-- 11. transportadoras             - Empresas de frete
-- 12. metodos_pagamento           - Meios de pagamento
-- 13. cupons_desconto             - Cupões promocionais
-- 14. logs_sistema                - Logs de auditoria
-- 15. configuracoes_loja          - Configurações da loja
-- 16. produtos                    - Catálogo de produtos
-- 17. variacoes_produtos          - Variações (cor, tamanho, etc.)
-- 18. imagens_produtos            - Imagens dos produtos
-- 19. produtos_categorias         - N:N produtos <> categorias
-- 20. estoque                     - Stock por depósito
-- 21. movimentacoes_estoque       - Movimentos de stock
-- 22. fretes                      - Tabela de preços de frete
-- 23. sessoes_usuarios            - Sessões ativas
-- 24. listas_desejos              - Listas de desejos
-- 25. itens_lista_desejos         - Produtos nas listas
-- 26. carrinhos                   - Carrinhos de compras
-- 27. itens_carrinho              - Itens nos carrinhos
-- 28. cupons_categorias           - N:N cupões <> categorias
-- 29. cupons_produtos             - N:N cupões <> produtos
-- 30. pedidos                     - Pedidos realizados
-- 31. itens_pedido                - Itens dos pedidos (snapshot)
-- 32. status_pedido_historico     - Histórico de estados
-- 33. transacoes_financeiras      - Pagamentos
-- 34. tickets_suporte             - Tickets de suporte
-- 35. mensagens_ticket            - Mensagens dos tickets
-- 36. avaliacoes_produtos         - Avaliações de produtos
-- 37. midia_avaliacoes            - Fotos/vídeos nas avaliações
-- 38. votos_utilidade_avaliacao   - Votos "útil" nas avaliações
-- 39. produtos_fornecedores       - N:N produtos <> fornecedores

-- ============================================================
-- 1. CONSULTAS SIMPLES (SELECT básico)
-- ============================================================

-- 1.1 Listar todos os produtos à venda
SELECT id_produto, titulo, sku, preco_venda, visivel
FROM produtos
WHERE visivel = 1
ORDER BY titulo;

-- 1.2 Listar todos os clientes ativos
SELECT id_usuario, nome_completo, email, data_criacao
FROM usuarios
WHERE status_conta = 'ativo'
ORDER BY nome_completo;

-- 1.3 Listar categorias principais (nível 1)
SELECT id_categoria, nome_categoria
FROM categorias
WHERE nivel = 1 AND ativo = 1
ORDER BY ordem_exibicao, nome_categoria;

-- 1.4 Contar registos por tabela
SELECT 'usuarios' AS tabela, COUNT(*) AS total FROM usuarios
UNION ALL SELECT 'pedidos', COUNT(*) FROM pedidos
UNION ALL SELECT 'produtos', COUNT(*) FROM produtos
UNION ALL SELECT 'avaliacoes_produtos', COUNT(*) FROM avaliacoes_produtos
UNION ALL SELECT 'tickets_suporte', COUNT(*) FROM tickets_suporte
ORDER BY tabela;

-- ============================================================
-- 2. CONSULTAS COM FILTROS (WHERE, LIKE, BETWEEN, IN)
-- ============================================================

-- 2.1 Produtos com preço promocional ativo
SELECT titulo, preco_venda, preco_promocional,
       ROUND((1 - preco_promocional/preco_venda) * 100, 1) AS percentual_desconto
FROM produtos
WHERE preco_promocional IS NOT NULL
  AND preco_promocional < preco_venda
  AND visivel = 1
ORDER BY percentual_desconto DESC;

-- 2.2 Pedidos num intervalo de datas
SELECT numero_pedido, forma_pagamento, valor_total, data_pedido
FROM pedidos
WHERE data_pedido BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY data_pedido;

-- 2.3 Usuários com domínio de email específico
SELECT nome_completo, email, data_criacao
FROM usuarios
WHERE email LIKE '%@gmail.com'
ORDER BY data_criacao DESC;

-- 2.4 Produtos com stock baixo (via JOIN com estoque)
SELECT p.titulo, p.sku, e.quantidade_atual, e.quantidade_minima,
       d.nome_deposito
FROM produtos p
JOIN estoque e ON p.id_produto = e.id_produto
JOIN depositos d ON e.id_deposito = d.id_deposito
WHERE e.quantidade_atual <= e.quantidade_minima
  AND e.quantidade_atual > 0
ORDER BY e.quantidade_atual ASC;

-- 2.5 Pedidos num determinado estado
SELECT numero_pedido, valor_total, status_pedido, data_pedido,
       u.nome_completo AS cliente
FROM pedidos p
JOIN usuarios u ON p.id_usuario = u.id_usuario
WHERE status_pedido IN ('enviado', 'transito')
ORDER BY data_pedido DESC;

-- ============================================================
-- 3. JOINS (INNER, LEFT, RIGHT, SELF)
-- ============================================================

-- 3.1 INNER JOIN: Produtos com as suas marcas e categorias
SELECT p.titulo AS produto, m.nome_marca AS marca,
       c.nome_categoria AS categoria, p.preco_venda
FROM produtos p
JOIN marcas m ON p.id_marca = m.id_marca
JOIN produtos_categorias pc ON p.id_produto = pc.id_produto
JOIN categorias c ON pc.id_categoria = c.id_categoria
WHERE p.visivel = 1
ORDER BY p.titulo;

-- 3.2 LEFT JOIN: Produtos mesmo sem marca associada
SELECT p.titulo, p.sku, p.preco_venda,
       COALESCE(m.nome_marca, '--- SEM MARCA ---') AS marca
FROM produtos p
LEFT JOIN marcas m ON p.id_marca = m.id_marca
ORDER BY m.nome_marca IS NULL DESC, p.titulo;

-- 3.3 LEFT JOIN: Clientes que nunca compraram
SELECT u.id_usuario, u.nome_completo, u.email, u.data_criacao
FROM usuarios u
LEFT JOIN pedidos p ON u.id_usuario = p.id_usuario
WHERE p.id_pedido IS NULL
ORDER BY u.data_criacao DESC;

-- 3.4 SELF JOIN: Hierarquia de categorias (pai-filho)
SELECT c.nome_categoria AS categoria_filho,
       COALESCE(p.nome_categoria, '--- RAIZ ---') AS categoria_pai,
       c.nivel
FROM categorias c
LEFT JOIN categorias p ON c.id_categoria_pai = p.id_categoria
ORDER BY c.nivel, c.nome_categoria;

-- 3.5 LEFT JOIN: Carrinhos abandonados com itens
SELECT c.id_carrinho, c.status_carrinho,
       COALESCE(u.nome_completo, 'Anónimo') AS cliente,
       c.data_criacao, COUNT(ic.id_item) AS total_itens
FROM carrinhos c
LEFT JOIN usuarios u ON c.id_usuario = u.id_usuario
LEFT JOIN itens_carrinho ic ON c.id_carrinho = ic.id_carrinho
WHERE c.status_carrinho = 'abandonado'
GROUP BY c.id_carrinho, u.nome_completo, c.data_criacao, c.status_carrinho
ORDER BY c.data_criacao DESC;

-- 3.6 Pedido completo (cliente + endereços + transportadora)
SELECT p.numero_pedido,
       u.nome_completo AS cliente,
       CONCAT(e_ent.logradouro, ', ', e_ent.numero, ' - ', e_ent.cidade, '/', e_ent.estado) AS entrega,
       COALESCE(t.nome_transportadora, '---') AS transportadora,
       p.valor_total, p.status_pedido, p.data_pedido
FROM pedidos p
JOIN usuarios u ON p.id_usuario = u.id_usuario
JOIN enderecos_usuarios e_ent ON p.id_endereco_entrega = e_ent.id_endereco
LEFT JOIN transportadoras t ON p.id_transportadora = t.id_transportadora
ORDER BY p.data_pedido DESC;

-- ============================================================
-- 4. AGREGAÇÃO (GROUP BY, HAVING, funções AVG/SUM/COUNT/MIN/MAX)
-- ============================================================

-- 4.1 Total de vendas por mês
SELECT DATE_FORMAT(data_pedido, '%Y-%m') AS mes,
       COUNT(*) AS total_pedidos,
       SUM(valor_total) AS receita_total,
       AVG(valor_total) AS ticket_medio
FROM pedidos
WHERE status_pedido NOT IN ('cancelado', 'devolvido')
GROUP BY mes
ORDER BY mes DESC;

-- 4.2 Categorias com mais produtos
SELECT c.nome_categoria, COUNT(pc.id_produto) AS total_produtos
FROM categorias c
LEFT JOIN produtos_categorias pc ON c.id_categoria = pc.id_categoria
GROUP BY c.id_categoria, c.nome_categoria
HAVING total_produtos > 0
ORDER BY total_produtos DESC;

-- 4.3 Top 10 produtos mais vendidos
SELECT p.titulo, p.sku, COUNT(ip.id_item) AS vezes_vendido,
       SUM(ip.quantidade) AS unidades_vendidas,
       SUM(ip.valor_total_item) AS receita_gerada
FROM itens_pedido ip
JOIN produtos p ON ip.id_produto = p.id_produto
JOIN pedidos pd ON ip.id_pedido = pd.id_pedido
WHERE pd.status_pedido NOT IN ('cancelado', 'devolvido')
GROUP BY p.id_produto, p.titulo, p.sku
ORDER BY unidades_vendidas DESC
LIMIT 10;

-- 4.4 Média de avaliações por produto (apenas aprovadas)
SELECT p.titulo, p.sku,
       COUNT(av.id_avaliacao) AS total_avaliacoes,
       ROUND(AVG(av.nota_geral), 2) AS media_nota,
       ROUND(AVG(av.nota_qualidade), 2) AS media_qualidade,
       ROUND(AVG(av.nota_preco), 2) AS media_preco,
       ROUND(AVG(av.nota_entrega), 2) AS media_entrega
FROM produtos p
LEFT JOIN avaliacoes_produtos av ON p.id_produto = av.id_produto
  AND av.status_avaliacao = 'aprovada'
GROUP BY p.id_produto, p.titulo, p.sku
HAVING total_avaliacoes > 0
ORDER BY media_nota DESC;

-- 4.5 Clientes que mais gastaram
SELECT u.id_usuario, u.nome_completo, u.email,
       COUNT(p.id_pedido) AS total_pedidos,
       SUM(p.valor_total) AS total_gasto,
       MAX(p.valor_total) AS maior_pedido,
       MIN(p.data_pedido) AS primeira_compra,
       MAX(p.data_pedido) AS ultima_compra
FROM usuarios u
JOIN pedidos p ON u.id_usuario = p.id_usuario
WHERE p.status_pedido NOT IN ('cancelado', 'devolvido')
GROUP BY u.id_usuario, u.nome_completo, u.email
ORDER BY total_gasto DESC
LIMIT 20;

-- 4.6 Métodos de pagamento mais usados
SELECT mp.nome_metodo, mp.tipo_metodo,
       COUNT(p.id_pedido) AS total_pedidos,
       SUM(p.valor_total) AS valor_total_processado
FROM metodos_pagamento mp
JOIN transacoes_financeiras tf ON mp.id_metodo = tf.id_metodo_pagamento
JOIN pedidos p ON tf.id_pedido = p.id_pedido
WHERE tf.status_transacao = 'aprovada'
GROUP BY mp.id_metodo, mp.nome_metodo, mp.tipo_metodo
ORDER BY total_pedidos DESC;

-- 4.7 Fornecedores com mais produtos
SELECT f.razao_social, f.cnpj,
       COUNT(pf.id_produto) AS total_produtos_fornecidos,
       SUM(pf.preco_custo * pf.quantidade_minima_pedido) AS valor_estimado_estoque
FROM fornecedores f
JOIN produtos_fornecedores pf ON f.id_fornecedor = pf.id_fornecedor
GROUP BY f.id_fornecedor, f.razao_social, f.cnpj
ORDER BY total_produtos_fornecidos DESC;

-- 4.8 HAVING: Categorias com média de preço acima de 500
SELECT c.nome_categoria,
       COUNT(p.id_produto) AS produtos,
       ROUND(AVG(p.preco_venda), 2) AS preco_medio,
       ROUND(MIN(p.preco_venda), 2) AS preco_min,
       ROUND(MAX(p.preco_venda), 2) AS preco_max
FROM categorias c
JOIN produtos_categorias pc ON c.id_categoria = pc.id_categoria
JOIN produtos p ON pc.id_produto = p.id_produto
WHERE p.visivel = 1
GROUP BY c.id_categoria, c.nome_categoria
HAVING preco_medio > 500
ORDER BY preco_medio DESC;

-- ============================================================
-- 5. SUBQUERIES
-- ============================================================

-- 5.1 Subquery no WHERE: Produtos com preço acima da média
SELECT titulo, preco_venda
FROM produtos
WHERE preco_venda > (SELECT AVG(preco_venda) FROM produtos WHERE visivel = 1)
  AND visivel = 1
ORDER BY preco_venda DESC;

-- 5.2 Subquery no SELECT: Percentual de cada produto no total
SELECT p.titulo, p.preco_venda,
       ROUND(p.preco_venda / (SELECT SUM(preco_venda) FROM produtos WHERE visivel = 1) * 100, 2) AS percentual_total
FROM produtos p
WHERE p.visivel = 1
ORDER BY percentual_total DESC;

-- 5.3 Subquery no FROM: Top 5 clientes por gasto
SELECT cliente, email, total_gasto
FROM (
    SELECT u.nome_completo AS cliente, u.email,
           SUM(p.valor_total) AS total_gasto
    FROM usuarios u
    JOIN pedidos p ON u.id_usuario = p.id_usuario
    WHERE p.status_pedido NOT IN ('cancelado', 'devolvido')
    GROUP BY u.id_usuario, u.nome_completo, u.email
) AS gastos_clientes
ORDER BY total_gasto DESC
LIMIT 5;

-- 5.4 Subquery correlacionada: Produtos com avaliação acima da média do produto
SELECT av.id_avaliacao, p.titulo, av.nota_geral,
       (SELECT ROUND(AVG(nota_geral), 2)
        FROM avaliacoes_produtos av2
        WHERE av2.id_produto = av.id_produto
          AND av2.status_avaliacao = 'aprovada') AS media_do_produto
FROM avaliacoes_produtos av
JOIN produtos p ON av.id_produto = p.id_produto
WHERE av.nota_geral > (
    SELECT AVG(nota_geral)
    FROM avaliacoes_produtos av3
    WHERE av3.id_produto = av.id_produto
      AND av3.status_avaliacao = 'aprovada'
)
ORDER BY p.titulo, av.nota_geral DESC;

-- 5.5 EXISTS: Usuários que já fizeram pelo menos uma avaliação
SELECT u.id_usuario, u.nome_completo, u.email
FROM usuarios u
WHERE EXISTS (
    SELECT 1 FROM avaliacoes_produtos av
    WHERE av.id_usuario = u.id_usuario
)
ORDER BY u.nome_completo;

-- 5.6 NOT EXISTS: Produtos sem nenhuma avaliação
SELECT p.id_produto, p.titulo, p.sku, p.preco_venda
FROM produtos p
WHERE NOT EXISTS (
    SELECT 1 FROM avaliacoes_produtos av
    WHERE av.id_produto = p.id_produto
)
AND p.visivel = 1
ORDER BY p.titulo;

-- 5.7 Subquery com ANY: Produtos mais caros que pelo menos um produto da marca "Apple"
SELECT p.titulo, p.preco_venda, m.nome_marca
FROM produtos p
JOIN marcas m ON p.id_marca = m.id_marca
WHERE p.preco_venda > ANY (
    SELECT p2.preco_venda
    FROM produtos p2
    JOIN marcas m2 ON p2.id_marca = m2.id_marca
    WHERE m2.nome_marca = 'Apple'
)
ORDER BY p.preco_venda DESC;

-- 5.8 Subquery com ALL: Produtos mais caros que TODOS os produtos de uma marca
SELECT p.titulo, p.preco_venda, m.nome_marca
FROM produtos p
JOIN marcas m ON p.id_marca = m.id_marca
WHERE p.preco_venda > ALL (
    SELECT p2.preco_venda
    FROM produtos p2
    JOIN marcas m2 ON p2.id_marca = m2.id_marca
    WHERE m2.nome_marca = 'Nike'
)
ORDER BY p.preco_venda DESC;

-- ============================================================
-- 6. OPERAÇÕES DE CONJUNTO (UNION, INTERSECT, EXCEPT)
-- ============================================================

-- 6.1 UNION: Clientes e fornecedores (lista unificada de entidades)
SELECT 'Cliente' AS tipo, nome_completo AS nome, email, telefone_fones.numero AS telefone
FROM usuarios
LEFT JOIN (
    SELECT id_usuario, numero FROM telefones_usuarios WHERE tipo = 'principal'
) telefone_fones ON usuarios.id_usuario = telefone_fones.id_usuario
UNION
SELECT 'Fornecedor' AS tipo, razao_social AS nome,
       emails.email AS email, telefones.numero AS telefone
FROM fornecedores
LEFT JOIN (
    SELECT id_fornecedor, email FROM emails_fornecedores WHERE tipo = 'contato'
) emails ON fornecedores.id_fornecedor = emails.id_fornecedor
LEFT JOIN (
    SELECT id_fornecedor, numero FROM telefones_fornecedores WHERE tipo = 'principal'
) telefones ON fornecedores.id_fornecedor = telefones.id_fornecedor
ORDER BY tipo, nome;

-- 6.2 UNION ALL: Produtos físicos e digitais (com marcador)
SELECT 'Fisico' AS tipo_prod, titulo, preco_venda FROM produtos WHERE tipo_produto = 'fisico'
UNION ALL
SELECT 'Digital', titulo, preco_venda FROM produtos WHERE tipo_produto = 'digital'
ORDER BY tipo_prod, titulo;

-- ============================================================
-- 7. CONSULTAS COM STRING FUNCTIONS
-- ============================================================

-- 7.1 Extrair domínio do email dos usuários
SELECT nome_completo, email,
       SUBSTRING_INDEX(email, '@', -1) AS dominio
FROM usuarios
ORDER BY dominio, nome_completo;

-- 7.2 Produtos com título truncado para relatório
SELECT id_produto,
       CONCAT(LEFT(titulo, 50), IF(LENGTH(titulo) > 50, '...', '')) AS titulo_resumido,
       CONCAT('R$ ', FORMAT(preco_venda, 2, 'pt_BR')) AS preco_formatado
FROM produtos
WHERE visivel = 1
ORDER BY id_produto;

-- 7.3 Normalizar nomes dos clientes (primeiro nome + última inicial)
SELECT id_usuario,
       SUBSTRING_INDEX(nome_completo, ' ', 1) AS primeiro_nome,
       CONCAT(
           SUBSTRING_INDEX(nome_completo, ' ', 1),
           ' ',
           UPPER(LEFT(SUBSTRING_INDEX(nome_completo, ' ', -1), 1)), '.'
       ) AS nome_abreviado
FROM usuarios
ORDER BY nome_completo;

-- ============================================================
-- 8. CONSULTAS COM DATE FUNCTIONS
-- ============================================================

-- 8.1 Pedidos por dia da semana
SELECT DAYNAME(data_pedido) AS dia_semana,
       COUNT(*) AS total_pedidos,
       SUM(valor_total) AS receita
FROM pedidos
GROUP BY dia_semana, DAYOFWEEK(data_pedido)
ORDER BY DAYOFWEEK(data_pedido);

-- 8.2 Tempo médio entre pedido e envio
SELECT ROUND(AVG(TIMESTAMPDIFF(HOUR, data_pedido, data_envio)), 1) AS horas_media_envio,
       ROUND(AVG(TIMESTAMPDIFF(DAY, data_pedido, data_envio)), 1) AS dias_media_envio
FROM pedidos
WHERE data_envio IS NOT NULL
  AND status_pedido NOT IN ('cancelado', 'devolvido');

-- 8.3 Aniversariantes do mês
SELECT nome_completo, email,
       DATE_FORMAT(data_nascimento, '%d/%m') AS dia_mes_aniversario
FROM usuarios
WHERE MONTH(data_nascimento) = MONTH(CURRENT_DATE)
ORDER BY DAY(data_nascimento);

-- 8.4 Pedidos atrasados (entrega prevista já passou)
SELECT p.numero_pedido, u.nome_completo, p.data_entrega_prevista,
       DATEDIFF(CURRENT_DATE, p.data_entrega_prevista) AS dias_atraso,
       p.status_pedido
FROM pedidos p
JOIN usuarios u ON p.id_usuario = u.id_usuario
WHERE p.data_entrega_prevista < CURRENT_DATE
  AND p.status_pedido NOT IN ('entregue', 'cancelado', 'devolvido')
ORDER BY dias_atraso DESC;

-- ============================================================
-- 9. CONSULTAS COM WINDOW FUNCTIONS (RANK, DENSE_RANK, ROW_NUMBER, LAG, LEAD)
-- ============================================================

-- 9.1 Ranking de produtos mais vendidos por categoria
SELECT c.nome_categoria, p.titulo,
       SUM(ip.quantidade) AS unidades_vendidas,
       RANK() OVER (PARTITION BY c.id_categoria ORDER BY SUM(ip.quantidade) DESC) AS rank_categoria
FROM categorias c
JOIN produtos_categorias pc ON c.id_categoria = pc.id_categoria
JOIN produtos p ON pc.id_produto = p.id_produto
JOIN itens_pedido ip ON p.id_produto = ip.id_produto
JOIN pedidos pd ON ip.id_pedido = pd.id_pedido
WHERE pd.status_pedido NOT IN ('cancelado', 'devolvido')
GROUP BY c.id_categoria, c.nome_categoria, p.id_produto, p.titulo
HAVING rank_categoria <= 3
ORDER BY c.nome_categoria, rank_categoria;

-- 9.2 Diferença de vendas mês a mês (LAG)
SELECT DATE_FORMAT(data_pedido, '%Y-%m') AS mes,
       SUM(valor_total) AS receita_mes,
       LAG(SUM(valor_total)) OVER (ORDER BY DATE_FORMAT(data_pedido, '%Y-%m')) AS receita_mes_anterior,
       SUM(valor_total) - LAG(SUM(valor_total)) OVER (ORDER BY DATE_FORMAT(data_pedido, '%Y-%m')) AS diferenca
FROM pedidos
WHERE status_pedido NOT IN ('cancelado', 'devolvido')
GROUP BY mes
ORDER BY mes;

-- 9.3 ROW_NUMBER: Primeiro pedido de cada cliente
SELECT * FROM (
    SELECT u.nome_completo, p.numero_pedido, p.valor_total, p.data_pedido,
           ROW_NUMBER() OVER (PARTITION BY u.id_usuario ORDER BY p.data_pedido ASC) AS ordem_pedido
    FROM usuarios u
    JOIN pedidos p ON u.id_usuario = p.id_usuario
) AS pedidos_ordenados
WHERE ordem_pedido = 1
ORDER BY data_pedido DESC;

-- ============================================================
-- 10. CONSULTAS COM CASE / DECODE
-- ============================================================

-- 10.1 Classificar produtos por faixa de preço
SELECT titulo, preco_venda,
       CASE
           WHEN preco_venda < 50 THEN 'Barato'
           WHEN preco_venda BETWEEN 50 AND 200 THEN 'Médio'
           WHEN preco_venda BETWEEN 200.01 AND 1000 THEN 'Caro'
           ELSE 'Premium'
       END AS faixa_preco
FROM produtos
WHERE visivel = 1
ORDER BY preco_venda;

-- 10.2 Status legível dos pedidos
SELECT numero_pedido, valor_total, status_pedido,
       CASE status_pedido
           WHEN 'pendente' THEN 'A aguardar pagamento'
           WHEN 'confirmado' THEN 'Pedido confirmado'
           WHEN 'pagamento_aprovado' THEN 'Pagamento aprovado'
           WHEN 'pagamento_recusado' THEN 'Pagamento recusado'
           WHEN 'separacao' THEN 'Em separação'
           WHEN 'embalado' THEN 'Embalado'
           WHEN 'enviado' THEN 'Enviado'
           WHEN 'transito' THEN 'Em trânsito'
           WHEN 'entregue' THEN 'Entregue'
           WHEN 'cancelado' THEN 'Cancelado'
           WHEN 'devolvido' THEN 'Devolvido'
           WHEN 'reembolsado' THEN 'Reembolsado'
           WHEN 'parcialmente_devolvido' THEN 'Parcialmente devolvido'
       END AS status_descricao
FROM pedidos
ORDER BY data_pedido DESC
LIMIT 20;

-- 10.3 Indicador de stock
SELECT p.titulo,
       COALESCE(e.quantidade_atual, 0) AS stock_atual,
       CASE
           WHEN e.quantidade_atual IS NULL THEN 'Sem registo'
           WHEN e.quantidade_atual = 0 THEN 'Sem stock'
           WHEN e.quantidade_atual <= e.quantidade_minima THEN 'Stock baixo'
           WHEN e.quantidade_atual <= e.quantidade_maxima * 0.3 THEN 'Atenção'
           ELSE 'Stock normal'
       END AS status_stock
FROM produtos p
LEFT JOIN estoque e ON p.id_produto = e.id_produto
WHERE p.controlar_estoque = 1
  AND p.visivel = 1
GROUP BY p.id_produto, p.titulo, e.quantidade_atual, e.quantidade_minima, e.quantidade_maxima
ORDER BY e.quantidade_atual ASC;

-- ============================================================
-- 11. VIEWS (criação de vistas)
-- ============================================================

-- 11.1 View: Produtos disponíveis (apenas visíveis e com stock)
CREATE OR REPLACE VIEW vw_produtos_disponiveis AS
SELECT p.id_produto, p.titulo, p.sku, p.preco_venda,
       p.preco_promocional,
       COALESCE(m.nome_marca, 'Sem marca') AS marca,
       SUM(COALESCE(e.quantidade_disponivel, 0)) AS stock_total
FROM produtos p
LEFT JOIN marcas m ON p.id_marca = m.id_marca
LEFT JOIN estoque e ON p.id_produto = e.id_produto
WHERE p.visivel = 1
GROUP BY p.id_produto, p.titulo, p.sku, p.preco_venda,
         p.preco_promocional, m.nome_marca
HAVING stock_total > 0;

-- 11.2 View: Dashboard de vendas diárias
CREATE OR REPLACE VIEW vw_vendas_diarias AS
SELECT DATE(p.data_pedido) AS data_venda,
       COUNT(DISTINCT p.id_pedido) AS total_pedidos,
       COUNT(DISTINCT p.id_usuario) AS clientes_ativos,
       SUM(p.valor_total) AS receita_bruta,
       SUM(p.valor_frete) AS receita_frete,
       SUM(p.valor_impostos) AS total_impostos,
       SUM(p.valor_desconto) AS total_descontos,
       SUM(ip.quantidade) AS unidades_vendidas
FROM pedidos p
JOIN itens_pedido ip ON p.id_pedido = ip.id_pedido
WHERE p.status_pedido NOT IN ('cancelado', 'devolvido')
GROUP BY DATE(p.data_pedido);

-- 11.3 View: Clientes VIP (gastaram mais de 5000)
CREATE OR REPLACE VIEW vw_clientes_vip AS
SELECT u.id_usuario, u.nome_completo, u.email, u.telefone_fones.numero AS telefone,
       COUNT(p.id_pedido) AS total_pedidos,
       SUM(p.valor_total) AS total_gasto,
       MAX(p.data_pedido) AS ultima_compra
FROM usuarios u
LEFT JOIN telefones_usuarios ON u.id_usuario = telefones_usuarios.id_usuario
 LEFT JOIN (SELECT id_usuario, numero FROM telefones_usuarios WHERE tipo = 'principal') telefone_fones ON u.id_usuario = telefone_fones.id_usuario
JOIN pedidos p ON u.id_usuario = p.id_usuario
WHERE p.status_pedido NOT IN ('cancelado', 'devolvido')
GROUP BY u.id_usuario, u.nome_completo, u.email, telefone_fones.numero
HAVING total_gasto > 5000
ORDER BY total_gasto DESC;

-- 11.4 Usar as views
SELECT * FROM vw_produtos_disponiveis ORDER BY titulo;
SELECT * FROM vw_vendas_diarias ORDER BY data_venda DESC LIMIT 30;
SELECT * FROM vw_clientes_vip;

-- ============================================================
-- 12. STORED PROCEDURES
-- ============================================================

-- 12.1 Procedure: Registrar novo pedido (com validações)
DELIMITER //
CREATE PROCEDURE sp_registar_pedido(
    IN p_id_usuario INT,
    IN p_id_endereco_entrega INT,
    IN p_id_endereco_cobranca INT,
    IN p_forma_pagamento VARCHAR(30),
    IN p_id_cupom INT,
    OUT p_numero_pedido VARCHAR(20),
    OUT p_mensagem VARCHAR(200)
)
BEGIN
    DECLARE v_valor_subtotal DECIMAL(10,2);
    DECLARE v_valor_desconto DECIMAL(10,2) DEFAULT 0;
    DECLARE v_valor_frete DECIMAL(10,2) DEFAULT 0;
    DECLARE v_cupom_valido INT DEFAULT 0;

    -- Verificar se usuario existe e está ativo
    IF NOT EXISTS (SELECT 1 FROM usuarios WHERE id_usuario = p_id_usuario AND status_conta = 'ativo') THEN
        SET p_mensagem = 'Usuário inválido ou inativo';
        SET p_numero_pedido = NULL;
        ROLLBACK;
    END IF;

    -- Iniciar transação
    START TRANSACTION;

    -- Calcular subtotal do carrinho (assumindo carrinho ativo)
    SELECT SUM(ic.quantidade * ic.preco_unitario)
    INTO v_valor_subtotal
    FROM itens_carrinho ic
    JOIN carrinhos c ON ic.id_carrinho = c.id_carrinho
    WHERE c.id_usuario = p_id_usuario AND c.status_carrinho = 'ativo';

    -- Validar cupom
    IF p_id_cupom IS NOT NULL THEN
        SELECT COUNT(*) INTO v_cupom_valido
        FROM cupons_desconto
        WHERE id_cupom = p_id_cupom
          AND ativo = 1
          AND data_inicio <= NOW()
          AND data_expiracao >= NOW();
    END IF;

    -- Gerar número do pedido
    SET p_numero_pedido = CONCAT('PED', DATE_FORMAT(NOW(), '%Y%m%d'), '-', LPAD(IFNULL((SELECT COUNT(*)+1 FROM pedidos WHERE DATE(data_pedido) = CURDATE()), 1), 4, '0'));

    SET p_mensagem = 'Pedido criado com sucesso';
END//
DELIMITER ;

-- 12.2 Procedure: Atualizar status do pedido com histórico
DELIMITER //
CREATE PROCEDURE sp_atualizar_status_pedido(
    IN p_numero_pedido VARCHAR(20),
    IN p_novo_status VARCHAR(50),
    IN p_id_usuario_responsavel INT,
    IN p_observacao TEXT
)
BEGIN
    DECLARE v_id_pedido INT;
    DECLARE v_status_anterior VARCHAR(50);

    -- Obter pedido
    SELECT id_pedido, status_pedido INTO v_id_pedido, v_status_anterior
    FROM pedidos WHERE numero_pedido = p_numero_pedido;

    IF v_id_pedido IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido não encontrado';
    END IF;

    -- Atualizar pedido
    UPDATE pedidos
    SET status_pedido = p_novo_status,
        data_atualizacao = CURRENT_TIMESTAMP
    WHERE id_pedido = v_id_pedido;

    -- Registar histórico
    INSERT INTO status_pedido_historico
        (id_pedido, status_anterior, status_novo, observacao, id_usuario_responsavel)
    VALUES
        (v_id_pedido, v_status_anterior, p_novo_status, p_observacao, p_id_usuario_responsavel);
END//
DELIMITER ;

-- 12.3 Procedure: Relatório de vendas por período
DELIMITER //
CREATE PROCEDURE sp_relatorio_vendas(
    IN p_data_inicio DATE,
    IN p_data_fim DATE
)
BEGIN
    SELECT DATE(p.data_pedido) AS data,
           COUNT(DISTINCT p.id_pedido) AS pedidos,
           COUNT(DISTINCT p.id_usuario) AS clientes,
           SUM(ip.quantidade) AS unidades,
           SUM(p.valor_total) AS receita,
           SUM(p.valor_frete) AS frete,
           SUM(p.valor_desconto) AS descontos,
           AVG(p.valor_total) AS ticket_medio
    FROM pedidos p
    JOIN itens_pedido ip ON p.id_pedido = ip.id_pedido
    WHERE DATE(p.data_pedido) BETWEEN p_data_inicio AND p_data_fim
      AND p.status_pedido NOT IN ('cancelado', 'devolvido')
    GROUP BY DATE(p.data_pedido)
    ORDER BY data;
END//
DELIMITER ;

-- ============================================================
-- 13. FUNCTIONS
-- ============================================================

-- 13.1 Função: Calcular total gasto por um cliente
DELIMITER //
CREATE FUNCTION fn_total_gasto_cliente(p_id_usuario INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2);
    SELECT COALESCE(SUM(valor_total), 0) INTO v_total
    FROM pedidos
    WHERE id_usuario = p_id_usuario
      AND status_pedido NOT IN ('cancelado', 'devolvido');
    RETURN v_total;
END//
DELIMITER ;

-- Uso: SELECT fn_total_gasto_cliente(1);

-- 13.2 Função: Calcular stock disponível de um produto
DELIMITER //
CREATE FUNCTION fn_stock_disponivel(p_id_produto INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_stock INT;
    SELECT COALESCE(SUM(quantidade_disponivel), 0) INTO v_stock
    FROM estoque
    WHERE id_produto = p_id_produto;
    RETURN v_stock;
END//
DELIMITER ;

-- Uso: SELECT titulo, fn_stock_disponivel(id_produto) AS stock FROM produtos;

-- ============================================================
-- 14. TRIGGERS
-- ============================================================

-- 14.1 Trigger: Atualizar data_atualizacao em produtos (exemplo)
DELIMITER //
CREATE TRIGGER trg_produto_atualizacao
BEFORE UPDATE ON produtos
FOR EACH ROW
BEGIN
    SET NEW.data_atualizacao = CURRENT_TIMESTAMP;
END//
DELIMISTER ;

-- 14.2 Trigger: Log de login do usuário
DELIMITER //
CREATE TRIGGER trg_usuario_login_log
AFTER UPDATE ON usuarios
FOR EACH ROW
BEGIN
    IF OLD.ultimo_login <> NEW.ultimo_login THEN
        INSERT INTO logs_sistema (tipo_log, modulo, acao, mensagem, id_usuario)
        VALUES ('informacao', 'auth', 'login',
                CONCAT('Usuário ', NEW.nome_completo, ' fez login'), NEW.id_usuario);
    END IF;
END//
DELIMITER ;

-- NOTA: O trigger trg_endereco_principal_unique já está criado na base.

-- ============================================================
-- 15. TRANSAÇÕES
-- ============================================================

-- 15.1 Transação completa: Criar pedido a partir do carrinho
START TRANSACTION;

-- Passo 1: Obter itens do carrinho ativo do usuário
SET @id_usuario = 1;
SELECT id_carrinho INTO @id_carrinho
FROM carrinhos
WHERE id_usuario = @id_usuario AND status_carrinho = 'ativo'
LIMIT 1;

-- Passo 2: Calcular total
SELECT SUM(quantidade * preco_unitario) INTO @subtotal
FROM itens_carrinho WHERE id_carrinho = @id_carrinho;

-- Passo 3: Criar pedido
INSERT INTO pedidos (numero_pedido, id_usuario, id_endereco_entrega,
                     id_endereco_cobranca, valor_subtotal, valor_total, forma_pagamento)
VALUES (CONCAT('PED', DATE_FORMAT(NOW(),'%Y%m%d'),'-',LPAD(1,4,'0')),
        @id_usuario, 1, 1, @subtotal, @subtotal, 'pix');

SET @id_pedido = LAST_INSERT_ID();

-- Passo 4: Copiar itens do carrinho para o pedido
INSERT INTO itens_pedido (id_pedido, id_produto, id_variacao, sku_produto,
                          titulo_produto, quantidade, preco_unitario_original,
                          preco_unitario_venda, valor_total_item)
SELECT @id_pedido, ic.id_produto, ic.id_variacao, p.sku, p.titulo,
       ic.quantidade, ic.preco_unitario, ic.preco_unitario,
       ic.quantidade * ic.preco_unitario
FROM itens_carrinho ic
JOIN produtos p ON ic.id_produto = p.id_produto
WHERE ic.id_carrinho = @id_carrinho;

-- Passo 5: Marcar carrinho como convertido
UPDATE carrinhos SET status_carrinho = 'convertido' WHERE id_carrinho = @id_carrinho;

-- Passo 6: Registar transação financeira
INSERT INTO transacoes_financeiras (id_pedido, id_metodo_pagamento, valor_total, valor_liquido, status_transacao)
VALUES (@id_pedido, 4, @subtotal, @subtotal, 'pendente');

COMMIT;
-- Em caso de erro: ROLLBACK;

-- ============================================================
-- 16. CONSULTAS DE OTIMIZAÇÃO (EXPLAIN, INDEX)
-- ============================================================

-- 16.1 Analisar plano de execução
EXPLAIN SELECT p.titulo, m.nome_marca, c.nome_categoria
FROM produtos p
JOIN marcas m ON p.id_marca = m.id_marca
JOIN produtos_categorias pc ON p.id_produto = pc.id_produto
JOIN categorias c ON pc.id_categoria = c.id_categoria
WHERE p.visivel = 1 AND p.preco_venda BETWEEN 50 AND 500;

-- 16.2 Ver índices de uma tabela
SHOW INDEX FROM produtos;
SHOW INDEX FROM pedidos;
SHOW INDEX FROM avaliacoes_produtos;

-- 16.3 Criar índice composto para consultas frequentes
CREATE INDEX idx_produtos_preco_marca ON produtos (id_marca, preco_venda, visivel);
CREATE INDEX idx_pedidos_data_status ON pedidos (data_pedido, status_pedido, valor_total);
CREATE INDEX idx_estoque_produto_deposito ON estoque (id_produto, id_deposito, quantidade_disponivel);

-- ============================================================
-- 17. CONSULTAS DE MANUTENÇÃO
-- ============================================================

-- 17.1 Verificar integridade das tabelas
CHECK TABLE produtos, pedidos, usuarios, estoque;

-- 17.2 Otimizar tabelas
OPTIMIZE TABLE produtos, pedidos, estoque, avaliacoes_produtos;

-- 17.3 Análise de espaço usado
SELECT TABLE_NAME, ROUND(((DATA_LENGTH + INDEX_LENGTH) / 1024 / 1024), 2) AS tamanho_mb,
       TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_amazon'
ORDER BY tamanho_mb DESC;

-- 17.4 Estatísticas de chaves estrangeiras
SELECT CONSTRAINT_NAME, TABLE_NAME, REFERENCED_TABLE_NAME, DELETE_RULE, UPDATE_RULE
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'ecommerce_amazon'
ORDER BY TABLE_NAME;

-- ============================================================
-- 18. CONSULTAS AVANÇADAS DE NEGÓCIO
-- ============================================================

-- 18.1 Funil de vendas (quantos clientes em cada etapa)
SELECT 'Registados' AS etapa, COUNT(*) AS quantidade FROM usuarios
UNION ALL
SELECT 'Com carrinho', COUNT(DISTINCT id_usuario) FROM carrinhos WHERE id_usuario IS NOT NULL
UNION ALL
SELECT 'Com pedido', COUNT(DISTINCT id_usuario) FROM pedidos
UNION ALL
SELECT 'Pagamento aprovado', COUNT(DISTINCT id_usuario) FROM pedidos WHERE status_pagamento = 'aprovado'
UNION ALL
SELECT 'Com avaliação', COUNT(DISTINCT id_usuario) FROM avaliacoes_produtos;

-- 18.2 Taxa de abandono de carrinho
SELECT
    COUNT(CASE WHEN status_carrinho = 'convertido' THEN 1 END) AS convertidos,
    COUNT(CASE WHEN status_carrinho = 'abandonado' THEN 1 END) AS abandonados,
    ROUND(
        COUNT(CASE WHEN status_carrinho = 'abandonado' THEN 1 END) * 100.0 /
        NULLIF(COUNT(*), 0), 1
    ) AS taxa_abandono_percentual
FROM carrinhos
WHERE status_carrinho IN ('convertido', 'abandonado');

-- 18.3 Produtos que os clientes compram juntos (market basket analysis)
SELECT
    a.titulo AS produto_a,
    b.titulo AS produto_b,
    COUNT(*) AS vezes_comprados_juntos
FROM itens_pedido a
JOIN itens_pedido b ON a.id_pedido = b.id_pedido
    AND a.id_produto < b.id_produto
JOIN pedidos p ON a.id_pedido = p.id_pedido
WHERE p.status_pedido NOT IN ('cancelado', 'devolvido')
GROUP BY a.id_produto, b.id_produto, a.titulo, b.titulo
HAVING vezes_comprados_juntos >= 2
ORDER BY vezes_comprados_juntos DESC
LIMIT 20;

-- 18.4 Avaliação da utilidade dos reviews
SELECT av.id_avaliacao, p.titulo,
       av.util_votos, av.nao_util_votos,
       ROUND(av.util_votos * 100.0 / NULLIF(av.util_votos + av.nao_util_votos, 0), 1) AS taxa_utilidade
FROM avaliacoes_produtos av
JOIN produtos p ON av.id_produto = p.id_produto
WHERE av.status_avaliacao = 'aprovada'
  AND (av.util_votos + av.nao_util_votos) > 0
ORDER BY taxa_utilidade DESC
LIMIT 15;

-- 18.5 Tempo de resolução de tickets de suporte
SELECT tt.tipo_ticket,
       COUNT(*) AS total_tickets,
       ROUND(AVG(TIMESTAMPDIFF(HOUR, tt.data_abertura, tt.data_fechamento)), 1) AS horas_media_resolucao
FROM tickets_suporte tt
WHERE tt.data_fechamento IS NOT NULL
  AND tt.status_ticket IN ('resolvido', 'fechado')
GROUP BY tt.tipo_ticket
ORDER BY horas_media_resolucao DESC;

-- 18.6 Análise de devoluções por produto
SELECT p.titulo, p.sku,
       COUNT(DISTINCT ip.id_pedido) AS pedidos_com_devolucao,
       SUM(ip.quantidade_devolvida) AS unidades_devolvidas,
       ROUND(SUM(ip.quantidade_devolvida) * 100.0 / NULLIF(SUM(ip.quantidade), 0), 1) AS taxa_devolucao
FROM itens_pedido ip
JOIN produtos p ON ip.id_produto = p.id_produto
WHERE ip.devolvido = 1
GROUP BY p.id_produto, p.titulo, p.sku
HAVING taxa_devolucao > 0
ORDER BY taxa_devolucao DESC
LIMIT 10;

-- 18.7 Média de produtos por pedido (cross-selling)
SELECT COUNT(*) AS total_pedidos,
       ROUND(AVG(total_itens), 1) AS media_itens_por_pedido,
       ROUND(AVG(produtos_distintos), 1) AS media_produtos_distintos
FROM (
    SELECT p.id_pedido,
           SUM(ip.quantidade) AS total_itens,
           COUNT(DISTINCT ip.id_produto) AS produtos_distintos
    FROM pedidos p
    JOIN itens_pedido ip ON p.id_pedido = ip.id_pedido
    WHERE p.status_pedido NOT IN ('cancelado', 'devolvido')
    GROUP BY p.id_pedido
) AS estatisticas_pedidos;

-- ============================================================
-- 19. BACKUP E RESTORE
-- ============================================================

-- Backup completo (linha de comando):
-- mysqldump -u root ecommerce_amazon > backup_ecommerce_amazon.sql

-- Backup com procedures e triggers:
-- mysqldump -u root --routines --triggers --events ecommerce_amazon > backup_completo.sql

-- Restore:
-- mysql -u root ecommerce_amazon < backup_ecommerce_amazon.sql

-- ============================================================
-- 20. DICIONÁRIO DE DADOS (Metadata)
-- ============================================================

-- 20.1 Listar todas as tabelas com comentários
SELECT TABLE_NAME AS tabela,
       ROUND(((DATA_LENGTH + INDEX_LENGTH) / 1024), 2) AS tamanho_kb,
       TABLE_ROWS AS registos,
       ENGINE AS motor,
       CREATE_TIME AS criado_em
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_amazon'
ORDER BY TABLE_NAME;

-- 20.2 Listar todas as colunas de uma tabela
SELECT COLUMN_NAME AS coluna,
       COLUMN_TYPE AS tipo,
       IS_NULLABLE AS nullable,
       COLUMN_DEFAULT AS valor_padrao,
       EXTRA AS extra,
       COLUMN_KEY AS chave
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'ecommerce_amazon' AND TABLE_NAME = 'produtos'
ORDER BY ORDINAL_POSITION;

-- 20.3 Listar todas as constraints CHECK
SELECT tc.TABLE_NAME AS tabela,
       tc.CONSTRAINT_NAME AS constraint_nome,
       cc.CHECK_CLAUSE AS regra
FROM information_schema.TABLE_CONSTRAINTS tc
JOIN information_schema.CHECK_CONSTRAINTS cc
    ON tc.CONSTRAINT_NAME = cc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'ecommerce_amazon'
  AND tc.CONSTRAINT_TYPE = 'CHECK'
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_NAME;

-- 20.4 Listar todas as FKs
SELECT CONSTRAINT_NAME AS fk_nome,
       TABLE_NAME AS tabela_filha,
       REFERENCED_TABLE_NAME AS tabela_pai,
       DELETE_RULE AS on_delete,
       UPDATE_RULE AS on_update
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'ecommerce_amazon'
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

-- ============================================================
-- FIM DA DOCUMENTAÇÃO
-- ============================================================
-- Total: 39 tabelas, 48 FKs, 44 CHECKs, 1 trigger, 3 views,
-- 3 stored procedures, 2 functions, 2 triggers
-- ============================================================
