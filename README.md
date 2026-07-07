# Base de Dados - E-Commerce Amazon

## 📊 Sumário

| Métrica | Valor |
|---------|-------|
| Tabelas | 39 |
| Foreign Keys | 48 (todas com `ON UPDATE CASCADE`) |
| CHECK Constraints | 44 |
| Triggers | 1 (`trg_endereco_principal_unique`) |
| Views | 3 (`vw_produtos_disponiveis`, `vw_vendas_diarias`, `vw_clientes_vip`) |
| Stored Procedures | 3 (`sp_registar_pedido`, `sp_atualizar_status_pedido`, `sp_relatorio_vendas`) |
| Functions | 2 (`fn_total_gasto_cliente`, `fn_stock_disponivel`) |

## 🗂️ Estrutura (39 tabelas)

### Clientes & Autenticação
| Tabela | Descrição |
|--------|-----------|
| `usuarios` | Clientes registados (sem telefones — normalizado) |
| `telefones_usuarios` | Telefones dos clientes (1NF) |
| `enderecos_usuarios` | Endereços com trigger de unicidade do principal |
| `sessoes_usuarios` | Sessões ativas |

### Catálogo
| Tabela | Descrição |
|--------|-----------|
| `produtos` | Produtos (sem campos derivados — normalizado) |
| `variacoes_produtos` | Variações (cor, tamanho, etc.) |
| `imagens_produtos` | Imagens (principal, galeria, zoom, 360) |
| `marcas` | Marcas dos produtos |
| `categorias` | Categorias hierárquicas (auto-FK) |
| `produtos_categorias` | N:N produtos ↔ categorias |

### Fornecedores & Logística
| Tabela | Descrição |
|--------|-----------|
| `fornecedores` | Fornecedores (sem telefones/emails — normalizado) |
| `telefones_fornecedores` | Telefones dos fornecedores (1NF) |
| `emails_fornecedores` | Emails dos fornecedores (1NF) |
| `enderecos_fornecedores` | Endereços dos fornecedores |
| `produtos_fornecedores` | N:N produtos ↔ fornecedores |
| `depositos` | Armazéns |
| `estoque` | Stock por produto/depósito/variante |
| `movimentacoes_estoque` | Movimentos de stock (com FK para usuário responsável) |
| `transportadoras` | Empresas de transporte |
| `fretes` | Tabela de preços por CEP/peso |

### Carrinho & Compras
| Tabela | Descrição |
|--------|-----------|
| `carrinhos` | Carrinhos (sem campos derivados; `id_cupom` FK) |
| `itens_carrinho` | Itens no carrinho |
| `listas_desejos` | Listas de desejos |
| `itens_lista_desejos` | Produtos nas listas (com alerta de preço) |

### Pedidos & Pagamentos
| Tabela | Descrição |
|--------|-----------|
| `pedidos` | Pedidos (com FK para transportadora e cupom) |
| `itens_pedido` | Snapshot dos itens no momento da compra |
| `status_pedido_historico` | Auditoria de mudanças de estado (com FK usuário) |
| `metodos_pagamento` | Meios de pagamento |
| `transacoes_financeiras` | Transações com gateway |

### Cupões
| Tabela | Descrição |
|--------|-----------|
| `cupons_desconto` | Cupões (sem `quantidade_usada` — normalizado) |
| `cupons_categorias` | N:N cupões ↔ categorias |
| `cupons_produtos` | N:N cupões ↔ produtos |

### Avaliações
| Tabela | Descrição |
|--------|-----------|
| `avaliacoes_produtos` | Avaliações com critérios (qualidade, preço, entrega) |
| `midia_avaliacoes` | Fotos e vídeos nas avaliações |
| `votos_utilidade_avaliacao` | Votos "útil" / "não útil" |

### Suporte
| Tabela | Descrição |
|--------|-----------|
| `tickets_suporte` | Tickets de suporte |
| `mensagens_ticket` | Mensagens dos tickets |

### Configuração & Logs
| Tabela | Descrição |
|--------|-----------|
| `configuracoes_loja` | Configurações chave-valor |
| `logs_sistema` | Logs de auditoria e erros |

## ✅ Normalização

| Forma | Estado | Observações |
|-------|--------|-------------|
| **1NF** | ✅ | Atributos multivalorados (`telefones_usuarios`, `telefones_fornecedores`, `emails_fornecedores`) |
| **2NF** | ✅ | Todas as tabelas N:N com PK composta têm apenas colunas que dependem da PK inteira |
| **3NF** | ✅ | Nenhuma coluna não-chave depende transitivamente de outra coluna não-chave |
| **BCNF** | ✅ | Toda dependência funcional X → Y tem X como superchave |

### O que foi removido (denormalização → normalização)
- `produtos.media_avaliacoes` → `AVG(avaliacoes_produtos.nota_geral)`
- `produtos.total_avaliacoes` → `COUNT(avaliacoes_produtos.*)`
- `produtos.total_vendas` → `COUNT(itens_pedido.*)`
- `produtos.margem_lucro` → `(preco_venda - preco_custo) / preco_custo`
- `produtos.estoque_quantidade` → `SUM(estoque.quantidade_atual)`
- `cupons_desconto.quantidade_usada` → `COUNT(pedidos WHERE id_cupom = ...)`
- `carrinhos.valor_total` → `SUM(itens_carrinho.quantidade * preco_unitario)`
- `carrinhos.valor_desconto` → calculado via cupom aplicado

## 🔐 Integridade Referencial

- **48 Foreign Keys** com `ON UPDATE CASCADE` (consistência garantida ao alterar PKs)
- Regras `ON DELETE`: CASCADE (remoção em cascata), SET NULL (preservação histórica), RESTRICT (proteção de dados críticos)
- **44 CHECK constraints** para validade dos dados no motor (preços > 0, quantidades ≥ 0, notas entre 1-5, etc.)
- **1 Trigger** para garantir apenas 1 endereço principal por utilizador

## 📁 Ficheiros

| Ficheiro | Conteúdo |
|----------|----------|
| `backup_ecommerce_amazon.sql` | Backup completo da BD original |
| `fix_schema.sql` | Script SQL com toda a estrutura corrigida |
| `documentacao_ecommerce_amazon.sql` | Ficheiro SQL com 80+ consultas organizadas por categoria |
| `README.md` | Este documento |

## 📋 Tipos de Consultas Disponíveis

O ficheiro `documentacao_ecommerce_amazon.sql` contém consultas organizadas em 20 categorias:

| # | Categoria | Quantidade |
|---|-----------|------------|
| 1 | SELECT simples | 4 |
| 2 | Filtros (WHERE, LIKE, BETWEEN, IN) | 5 |
| 3 | JOINs (INNER, LEFT, SELF) | 6 |
| 4 | Agregação (GROUP BY, HAVING) | 8 |
| 5 | Subqueries (WHERE, FROM, SELECT, correlacionadas, EXISTS, ANY, ALL) | 8 |
| 6 | Operações de conjunto (UNION) | 2 |
| 7 | String functions | 3 |
| 8 | Date functions | 4 |
| 9 | Window functions (RANK, LAG, ROW_NUMBER) | 3 |
| 10 | CASE / expressões condicionais | 3 |
| 11 | Views (criação e uso) | 4 |
| 12 | Stored Procedures | 3 |
| 13 | Functions | 2 |
| 14 | Triggers | 2 |
| 15 | Transações | 1 (completa) |
| 16 | Otimização (EXPLAIN, INDEX) | 3 |
| 17 | Manutenção (CHECK, OPTIMIZE) | 4 |
| 18 | Consultas de negócio avançadas | 7 |
| 19 | Backup & Restore | 3 comandos |
| 20 | Dicionário de dados (metadata) | 4 |
