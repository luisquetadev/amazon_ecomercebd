# 📦 GUIA RÁPIDO — Base de Dados E-commerce Amazon

## O que é esta BD?

É uma base de dados **completa** para um sistema de e-commerce ao estilo da Amazon, com **39 tabelas**, criada para a disciplina de Base de Dados 2.

Cobre todo o ciclo:
**Cliente → Catálogo → Carrinho → Pedido → Pagamento → Entrega → Avaliação → Suporte**

---

## 👥 1. Clientes e Acessos

| Tabela | Para que serve |
|--------|---------------|
| `usuarios` | Dados principais do cliente (nome, email, CPF, status) |
| `telefones_usuarios` | Cada cliente pode ter N telefones |
| `enderecos_usuarios` | Endereços de entrega e cobrança |
| `sessoes_usuarios` | Sessões de login |
| `listas_desejos` | Listas de favoritos ("Desejos de Natal", etc.) |
| `itens_lista_desejos` | Produtos dentro de cada lista, com alerta de preço |

> 🔑 Cada cliente pode ter **vários telefones** e **vários endereços**, mas apenas **um endereço principal** (controlado por trigger).

---

## 📦 2. Catálogo de Produtos

| Tabela | Para que serve |
|--------|---------------|
| `marcas` | Marcas dos produtos |
| `categorias` | Categorias em árvore (Ex: Eletrónicos > PCs > Portáteis) |
| `produtos` | Tabela principal do catálogo |
| `variacoes_produtos` | Cor, tamanho, voltagem (SKU próprio) |
| `imagens_produtos` | Fotos (principal, galeria, zoom, 360º) |
| `produtos_categorias` | Associação: qual produto está em qual categoria |
| `produtos_fornecedores` | Qual fornecedor vende cada produto e a que preço |

> ⭐ Os produtos têm **FULLTEXT INDEX** para pesquisa textual no título e descrição.
> ⭐ As **especificações técnicas** são guardadas em **JSON** validado.

---

## 🚚 3. Logística e Stock

| Tabela | Para que serve |
|--------|---------------|
| `fornecedores` | Fornecedores (com CNPJ, prazos, contacto) |
| `telefones_fornecedores` | Telefones dos fornecedores |
| `emails_fornecedores` | Emails dos fornecedores |
| `enderecos_fornecedores` | Endereços dos fornecedores |
| `depositos` | Armazéns (próprios, terceirizados, virtuais) |
| `estoque` | Stock por produto + depósito + variação |
| `movimentacoes_estoque` | Histórico de entradas, saídas, ajustes |
| `transportadoras` | Empresas de entrega |
| `fretes` | Tabela de preços de frete por CEP e peso |

> 📦 O campo `quantidade_disponivel` é **calculado automaticamente** como `quantidade_atual - quantidade_reservada`.

---

## 🛒 4. Carrinho e Pedidos

| Tabela | Para que serve |
|--------|---------------|
| `carrinhos` | Carrinho de compras (ativo, abandonado, convertido) |
| `itens_carrinho` | Produtos no carrinho com preço do momento |
| `pedidos` | **Tabela central** — a compra finalizada |
| `itens_pedido` | Snapshot dos itens no momento da venda |
| `status_pedido_historico` | Auditoria de todas as mudanças de estado |

> 🛒 O carrinho pode ser **anónimo** (com token de sessão) para clientes não registados.
> 📋 Os itens do pedido guardam **cópia dos dados** (SKU, título, preço) para que o histórico não se perca mesmo que o catálogo mude.

---

## 💰 5. Pagamentos e Cupons

| Tabela | Para que serve |
|--------|---------------|
| `metodos_pagamento` | Cartão, boleto, PIX, PayPal (com taxas e parcelamento) |
| `transacoes_financeiras` | Pagamento de cada pedido (NSU, autorização, bandeira) |
| `cupons_desconto` | Cupons promocionais (% , valor fixo, frete grátis) |
| `cupons_categorias` | Categorias onde o cupom se aplica |
| `cupons_produtos` | Produtos onde o cupom se aplica |

---

## ⭐ 6. Avaliações e Suporte

| Tabela | Para que serve |
|--------|---------------|
| `avaliacoes_produtos` | Notas e comentários dos clientes |
| `midia_avaliacoes` | Fotos/vídeos anexados às avaliações |
| `votos_utilidade_avaliacao` | Votos "útil" / "não útil" |
| `tickets_suporte` | Chamados de suporte ao cliente |
| `mensagens_ticket` | Mensagens dentro de cada ticket |

> ✅ Só pode haver **1 avaliação por cliente + produto + pedido** (Unique Key).

---

## 🔁 Fluxo Completo do Negócio

```
CLIENTE se regista → Navega no CATÁLOGO → Adiciona ao CARRINHO
→ CHECKOUT (aplica cupom, calcula frete)
→ PEDIDO criado (status: pendente)
→ PAGAMENTO processado → PEDIDO aprovado
→ STOCK é baixado → SEPARAÇÃO → ENVIO → TRANSPORTE
→ ENTREGA → AVALIAÇÃO do produto
```

### Estados possíveis de um pedido:
`pendente → confirmado → pagamento_aprovado → separação → embalado → enviado → trânsito → entregue`

**Exceções:** `pagamento_recusado`, `cancelado`, `devolvido`, `reembolsado`

---

## 📐 Regras Importantes (Resumo)

- **39 tabelas**, motor **InnoDB**, charset **utf8mb4**
- **48 chaves estrangeiras** — todas com `ON UPDATE CASCADE`
- **44 constraints CHECK** — validam os dados ao nível da BD
- **1 trigger** — garante apenas 1 endereço principal por cliente
- Normalizada até **3NF / BCNF**
- `ON DELETE RESTRICT` nas tabelas críticas (pedidos, movimentos) para nunca perder dados
- Campos derivados foram removidos — calculam-se apenas nas consultas

---

## 🔍 Exemplos de Consultas Úteis

**Listar produtos com stock baixo:**
```sql
SELECT p.titulo, e.quantidade_disponivel, d.nome_deposito
FROM produtos p
JOIN estoque e ON p.id_produto = e.id_produto
JOIN depositos d ON e.id_deposito = d.id_deposito
WHERE e.quantidade_disponivel < e.quantidade_minima;
```

**Total de vendas por mês:**
```sql
SELECT DATE_FORMAT(data_pedido, '%Y-%m') AS mes,
       COUNT(*) AS total_pedidos,
       SUM(valor_total) AS receita_total
FROM pedidos
WHERE status_pedido NOT IN ('cancelado', 'reembolsado')
GROUP BY mes
ORDER BY mes;
```

**Clientes que mais compraram:**
```sql
SELECT u.nome_completo, COUNT(p.id_pedido) AS pedidos,
       SUM(p.valor_total) AS total_gasto
FROM usuarios u
JOIN pedidos p ON u.id_usuario = p.id_usuario
WHERE p.status_pedido = 'entregue'
GROUP BY u.id_usuario
ORDER BY total_gasto DESC
LIMIT 10;
```

**Produtos mais avaliados (com média):**
```sql
SELECT p.titulo, COUNT(a.id_avaliacao) AS total_avaliacoes,
       ROUND(AVG(a.nota_geral), 2) AS media_nota
FROM produtos p
JOIN avaliacoes_produtos a ON p.id_produto = a.id_produto
WHERE a.status_avaliacao = 'aprovada'
GROUP BY p.id_produto
HAVING total_avaliacoes >= 3
ORDER BY media_nota DESC;
```

**Carrinhos abandonados há mais de 7 dias:**
```sql
SELECT c.id_carrinho, u.nome_completo, u.email,
       c.data_atualizacao
FROM carrinhos c
LEFT JOIN usuarios u ON c.id_usuario = u.id_usuario
WHERE c.status_carrinho = 'ativo'
  AND c.data_atualizacao < NOW() - INTERVAL 7 DAY;
```

---

## 📁 Ficheiros do Projeto

| Ficheiro | Conteúdo |
|----------|----------|
| `fix_schema.sql` | Script completo com as 39 tabelas e constraints |
| `documentacao_ecommerce_amazon.sql` | Documentação completa com todas as consultas e explicações |
| `backup_ecommerce_amazon.sql` | Backup da BD original |
| `README.md` | Apresentação inicial do projeto |
| `GUIA_Ecommerce_Amazon.md` | **Este guia** — resumo para partilha rápida |

---

Criado para a disciplina de Base de Dados 2
