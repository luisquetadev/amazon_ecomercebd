-- ============================================================
-- FIX: Normalização da Base ecommerce_amazon
-- ============================================================
-- Backup feito em: backup_ecommerce_amazon.sql
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS votos_utilidade_avaliacao;
DROP TABLE IF EXISTS midia_avaliacoes;
DROP TABLE IF EXISTS avaliacoes_produtos;
DROP TABLE IF EXISTS mensagens_ticket;
DROP TABLE IF EXISTS tickets_suporte;
DROP TABLE IF EXISTS produtos_fornecedores;
DROP TABLE IF EXISTS itens_pedido;
DROP TABLE IF EXISTS transacoes_financeiras;
DROP TABLE IF EXISTS status_pedido_historico;
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS itens_carrinho;
DROP TABLE IF EXISTS itens_lista_desejos;
DROP TABLE IF EXISTS carrinhos;
DROP TABLE IF EXISTS listas_desejos;
DROP TABLE IF EXISTS sessoes_usuarios;
DROP TABLE IF EXISTS fretes;
DROP TABLE IF EXISTS cupons_categorias;
DROP TABLE IF EXISTS cupons_produtos;
DROP TABLE IF EXISTS telefones_usuarios;
DROP TABLE IF EXISTS telefones_fornecedores;
DROP TABLE IF EXISTS emails_fornecedores;
DROP TABLE IF EXISTS enderecos_fornecedores;
DROP TABLE IF EXISTS enderecos_usuarios;
DROP TABLE IF EXISTS fornecedores;
DROP TABLE IF EXISTS usuarios;
DROP TABLE IF EXISTS movimentacoes_estoque;
DROP TABLE IF EXISTS estoque;
DROP TABLE IF EXISTS imagens_produtos;
DROP TABLE IF EXISTS produtos_categorias;
DROP TABLE IF EXISTS variacoes_produtos;
DROP TABLE IF EXISTS produtos;
DROP TABLE IF EXISTS marcas;
DROP TABLE IF EXISTS cupons_desconto;
DROP TABLE IF EXISTS categorias;
DROP TABLE IF EXISTS depositos;
DROP TABLE IF EXISTS transportadoras;
DROP TABLE IF EXISTS metodos_pagamento;
DROP TABLE IF EXISTS logs_sistema;
DROP TABLE IF EXISTS configuracoes_loja;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- TABELAS SEM FK (criadas primeiro)
-- ============================================================

-- 1. usuarios (removido telefone_principal/telefone_secundario)
CREATE TABLE usuarios (
  id_usuario       INT(11)       NOT NULL AUTO_INCREMENT,
  nome_completo    VARCHAR(200)  NOT NULL,
  email            VARCHAR(150)  NOT NULL,
  senha_hash       VARCHAR(255)  NOT NULL,
  cpf              VARCHAR(14)   DEFAULT NULL,
  data_nascimento  DATE          DEFAULT NULL,
  status_conta     ENUM('ativo','inativo','suspenso','bloqueado') DEFAULT 'ativo',
  verificado_email TINYINT(1)    DEFAULT 0,
  dois_fatores_ativo TINYINT(1)  DEFAULT 0,
  data_criacao     TIMESTAMP     NOT NULL DEFAULT current_timestamp(),
  data_atualizacao TIMESTAMP     NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  ultimo_login     TIMESTAMP     NULL DEFAULT NULL,
  aceita_marketing TINYINT(1)    DEFAULT 1,
  PRIMARY KEY (id_usuario),
  UNIQUE KEY email (email),
  UNIQUE KEY cpf (cpf),
  KEY idx_email (email),
  KEY idx_cpf (cpf),
  KEY idx_status (status_conta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. fornecedores (removido telefones/emails)
CREATE TABLE fornecedores (
  id_fornecedor        INT(11)       NOT NULL AUTO_INCREMENT,
  razao_social         VARCHAR(200)  NOT NULL,
  nome_fantasia        VARCHAR(200)  DEFAULT NULL,
  cnpj                 VARCHAR(18)   NOT NULL,
  inscricao_estadual   VARCHAR(20)   DEFAULT NULL,
  inscricao_municipal  VARCHAR(20)   DEFAULT NULL,
  site                 VARCHAR(300)  DEFAULT NULL,
  prazo_pagamento_dias INT(11)       DEFAULT 30,
  prazo_entrega_dias   INT(11)       DEFAULT 0,
  valor_minimo_pedido  DECIMAL(10,2) DEFAULT 0.00,
  ativo                TINYINT(1)    DEFAULT 1,
  data_cadastro        TIMESTAMP     NOT NULL DEFAULT current_timestamp(),
  observacoes          TEXT          DEFAULT NULL,
  PRIMARY KEY (id_fornecedor),
  UNIQUE KEY cnpj (cnpj),
  KEY idx_cnpj (cnpj),
  KEY idx_ativo (ativo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. marcas
CREATE TABLE marcas (
  id_marca      INT(11)       NOT NULL AUTO_INCREMENT,
  nome_marca    VARCHAR(150)  NOT NULL,
  slug          VARCHAR(150)  NOT NULL,
  descricao     TEXT          DEFAULT NULL,
  logo_url      VARCHAR(500)  DEFAULT NULL,
  site_oficial  VARCHAR(300)  DEFAULT NULL,
  pais_origem   VARCHAR(50)   DEFAULT NULL,
  ativo         TINYINT(1)    DEFAULT 1,
  PRIMARY KEY (id_marca),
  UNIQUE KEY slug (slug),
  KEY idx_slug (slug),
  KEY idx_ativo (ativo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. categorias (auto-referencia)
CREATE TABLE categorias (
  id_categoria    INT(11)       NOT NULL AUTO_INCREMENT,
  id_categoria_pai INT(11)      DEFAULT NULL,
  nome_categoria  VARCHAR(150)  NOT NULL,
  slug            VARCHAR(150)  NOT NULL,
  descricao       TEXT          DEFAULT NULL,
  imagem_url      VARCHAR(500)  DEFAULT NULL,
  nivel           INT(11)       DEFAULT 0,
  ativo           TINYINT(1)    DEFAULT 1,
  ordem_exibicao  INT(11)       DEFAULT 0,
  palavras_chave  VARCHAR(500)  DEFAULT NULL,
  meta_titulo     VARCHAR(200)  DEFAULT NULL,
  meta_descricao  VARCHAR(500)  DEFAULT NULL,
  PRIMARY KEY (id_categoria),
  UNIQUE KEY slug (slug),
  KEY idx_categoria_pai (id_categoria_pai),
  KEY idx_slug (slug),
  KEY idx_ativo_ordem (ativo, ordem_exibicao),
  CONSTRAINT fk_categoria_pai FOREIGN KEY (id_categoria_pai) REFERENCES categorias (id_categoria) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. depositos
CREATE TABLE depositos (
  id_deposito         INT(11)       NOT NULL AUTO_INCREMENT,
  nome_deposito       VARCHAR(150)  NOT NULL,
  codigo              VARCHAR(20)   NOT NULL,
  tipo_deposito       ENUM('proprio','terceirizado','virtual','loja_fisica') DEFAULT NULL,
  cep                 VARCHAR(10)   DEFAULT NULL,
  logradouro          VARCHAR(200)  DEFAULT NULL,
  numero              VARCHAR(20)   DEFAULT NULL,
  complemento         VARCHAR(100)  DEFAULT NULL,
  bairro              VARCHAR(100)  DEFAULT NULL,
  cidade              VARCHAR(100)  DEFAULT NULL,
  estado              CHAR(2)       DEFAULT NULL,
  capacidade_total    INT(11)       DEFAULT 0,
  capacidade_utilizada INT(11)      DEFAULT 0,
  ativo               TINYINT(1)    DEFAULT 1,
  PRIMARY KEY (id_deposito),
  UNIQUE KEY codigo (codigo),
  KEY idx_ativo (ativo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. transportadoras
CREATE TABLE transportadoras (
  id_transportadora          INT(11)      NOT NULL AUTO_INCREMENT,
  nome_transportadora        VARCHAR(150) NOT NULL,
  codigo                     VARCHAR(20)  NOT NULL,
  cnpj                       VARCHAR(18)  DEFAULT NULL,
  site_rastreamento          VARCHAR(300) DEFAULT NULL,
  telefone_contato           VARCHAR(20)  DEFAULT NULL,
  email_contato              VARCHAR(150) DEFAULT NULL,
  prazo_entrega_minimo_dias  INT(11)      DEFAULT 0,
  prazo_entrega_maximo_dias  INT(11)      DEFAULT 0,
  ativo                      TINYINT(1)   DEFAULT 1,
  PRIMARY KEY (id_transportadora),
  UNIQUE KEY codigo (codigo),
  KEY idx_ativo (ativo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. metodos_pagamento
CREATE TABLE metodos_pagamento (
  id_metodo            INT(11)        NOT NULL AUTO_INCREMENT,
  nome_metodo          VARCHAR(100)   NOT NULL,
  codigo               VARCHAR(30)    NOT NULL,
  tipo_metodo          ENUM('cartao_credito','cartao_debito','boleto','pix','transferencia','carteira_digital','vale_presente') NOT NULL,
  gateway_pagamento    VARCHAR(50)    DEFAULT NULL,
  taxa_fixa            DECIMAL(10,2)  DEFAULT 0.00,
  taxa_percentual      DECIMAL(5,2)   DEFAULT 0.00,
  parcelas_maximas     INT(11)        DEFAULT 1,
  parcelas_sem_juros   INT(11)        DEFAULT 0,
  juros_parcelamento   DECIMAL(5,2)   DEFAULT 0.00,
  ativo                TINYINT(1)     DEFAULT 1,
  ordem_exibicao       INT(11)        DEFAULT 0,
  PRIMARY KEY (id_metodo),
  UNIQUE KEY codigo (codigo),
  KEY idx_ativo_ordem (ativo, ordem_exibicao),
  CONSTRAINT chk_metodo_taxa_fixa CHECK (taxa_fixa >= 0),
  CONSTRAINT chk_metodo_taxa_percentual CHECK (taxa_percentual >= 0),
  CONSTRAINT chk_metodo_parcelas CHECK (parcelas_maximas >= 1),
  CONSTRAINT chk_metodo_juros CHECK (juros_parcelamento >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. cupons_desconto (removido quantidade_usada)
CREATE TABLE cupons_desconto (
  id_cupom                    INT(11)       NOT NULL AUTO_INCREMENT,
  codigo_cupom                VARCHAR(50)   NOT NULL,
  tipo_desconto               ENUM('percentual','valor_fixo','frete_gratis') NOT NULL,
  valor_desconto              DECIMAL(10,2) NOT NULL,
  valor_minimo_pedido         DECIMAL(10,2) DEFAULT 0.00,
  quantidade_maxima_usos      INT(11)       DEFAULT NULL,
  quantidade_maxima_por_usuario INT(11)     DEFAULT 1,
  data_inicio                 DATETIME      NOT NULL,
  data_expiracao              DATETIME      NOT NULL,
  aplica_categoria_especifica TINYINT(1)    DEFAULT 0,
  aplica_produto_especifico   TINYINT(1)    DEFAULT 0,
  primeira_compra_apenas      TINYINT(1)    DEFAULT 0,
  ativo                       TINYINT(1)    DEFAULT 1,
  data_criacao                TIMESTAMP     NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_cupom),
  UNIQUE KEY codigo_cupom (codigo_cupom),
  KEY idx_codigo (codigo_cupom),
  KEY idx_validade (data_inicio, data_expiracao),
  KEY idx_ativo (ativo),
  CONSTRAINT chk_cupom_valor CHECK (valor_desconto > 0),
  CONSTRAINT chk_cupom_validade CHECK (data_expiracao > data_inicio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. logs_sistema
CREATE TABLE logs_sistema (
  id_log       BIGINT(20)   NOT NULL AUTO_INCREMENT,
  tipo_log     ENUM('erro','alerta','informacao','debug','seguranca','auditoria') DEFAULT NULL,
  modulo       VARCHAR(100) DEFAULT NULL,
  acao         VARCHAR(200) DEFAULT NULL,
  mensagem     TEXT         DEFAULT NULL,
  dados_json   LONGTEXT     DEFAULT NULL,
  id_usuario   INT(11)      DEFAULT NULL,
  ip_address   VARCHAR(45)  DEFAULT NULL,
  user_agent   TEXT         DEFAULT NULL,
  data_log     TIMESTAMP    NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_log),
  KEY idx_tipo (tipo_log),
  KEY idx_modulo (modulo),
  KEY idx_data (data_log),
  KEY idx_usuario (id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. configuracoes_loja
CREATE TABLE configuracoes_loja (
  id_configuracao INT(11)       NOT NULL AUTO_INCREMENT,
  chave           VARCHAR(100)  NOT NULL,
  valor           TEXT          DEFAULT NULL,
  tipo_valor      ENUM('texto','numero','booleano','json','html') DEFAULT 'texto',
  descricao       VARCHAR(500)  DEFAULT NULL,
  editavel        TINYINT(1)    DEFAULT 1,
  data_atualizacao TIMESTAMP    NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (id_configuracao),
  UNIQUE KEY chave (chave),
  KEY idx_chave (chave)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- TABELAS COM FK (ordem respeitando dependencias)
-- ============================================================

-- 11. produtos → marcas
CREATE TABLE produtos (
  id_produto         INT(11)            NOT NULL AUTO_INCREMENT,
  id_marca           INT(11)            DEFAULT NULL,
  sku                VARCHAR(50)        NOT NULL,
  codigo_barras_ean  VARCHAR(13)        DEFAULT NULL,
  codigo_barras_upc  VARCHAR(12)        DEFAULT NULL,
  titulo             VARCHAR(500)       NOT NULL,
  slug               VARCHAR(500)       NOT NULL,
  descricao_curta    TEXT               DEFAULT NULL,
  descricao_completa LONGTEXT           DEFAULT NULL,
  especificacoes_tecnicas LONGTEXT      CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(especificacoes_tecnicas)),
  preco_custo        DECIMAL(10,2)      DEFAULT NULL,
  preco_venda        DECIMAL(10,2)      NOT NULL,
  preco_promocional  DECIMAL(10,2)      DEFAULT NULL,
  peso_gramas        INT(11)            DEFAULT 0,
  comprimento_cm     DECIMAL(8,2)       DEFAULT 0.00,
  largura_cm         DECIMAL(8,2)       DEFAULT 0.00,
  altura_cm          DECIMAL(8,2)       DEFAULT 0.00,
  tipo_produto       ENUM('fisico','digital','servico','assinatura') DEFAULT 'fisico',
  condicao           ENUM('novo','usado','recondicionado','colecionavel') DEFAULT 'novo',
  controlar_estoque  TINYINT(1)         DEFAULT 1,
  permite_reserva    TINYINT(1)         DEFAULT 0,
  visivel            TINYINT(1)         DEFAULT 1,
  data_lancamento    DATE               DEFAULT NULL,
  data_validade      DATE               DEFAULT NULL,
  garantia_meses     INT(11)            DEFAULT 0,
  ncm                VARCHAR(10)        DEFAULT NULL,
  origem_produto     ENUM('nacional','importado') DEFAULT 'nacional',
  porcentagem_ipi    DECIMAL(5,2)       DEFAULT 0.00,
  porcentagem_icms   DECIMAL(5,2)       DEFAULT 0.00,
  ranking_busca      INT(11)            DEFAULT 0,
  data_criacao       TIMESTAMP          NOT NULL DEFAULT current_timestamp(),
  data_atualizacao   TIMESTAMP          NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (id_produto),
  UNIQUE KEY sku (sku),
  UNIQUE KEY slug (slug),
  UNIQUE KEY codigo_barras_ean (codigo_barras_ean),
  KEY idx_sku (sku),
  KEY idx_slug (slug),
  KEY idx_preco (preco_venda),
  KEY idx_visivel (visivel),
  KEY idx_marca (id_marca),
  KEY idx_produto_busca (visivel, preco_venda),
  FULLTEXT KEY ft_titulo_descricao (titulo, descricao_curta, descricao_completa),
  CONSTRAINT fk_produto_marca FOREIGN KEY (id_marca) REFERENCES marcas (id_marca) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_produto_preco_venda CHECK (preco_venda > 0),
  CONSTRAINT chk_produto_preco_custo CHECK (preco_custo IS NULL OR preco_custo >= 0),
  CONSTRAINT chk_produto_preco_promocional CHECK (preco_promocional IS NULL OR preco_promocional < preco_venda),
  CONSTRAINT chk_produto_peso CHECK (peso_gramas >= 0),
  CONSTRAINT chk_produto_dimensoes CHECK (comprimento_cm >= 0 AND largura_cm >= 0 AND altura_cm >= 0),
  CONSTRAINT chk_produto_garantia CHECK (garantia_meses >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. variacoes_produtos → produtos (removido estoque_quantidade)
CREATE TABLE variacoes_produtos (
  id_variacao          INT(11)       NOT NULL AUTO_INCREMENT,
  id_produto           INT(11)       NOT NULL,
  sku_variacao         VARCHAR(50)   NOT NULL,
  tipo_variacao        ENUM('cor','tamanho','material','modelo','sabor','voltagem','outro') NOT NULL,
  valor_variacao       VARCHAR(100)  NOT NULL,
  preco_adicional      DECIMAL(10,2) DEFAULT 0.00,
  peso_adicional_gramas INT(11)      DEFAULT 0,
  codigo_barras        VARCHAR(13)   DEFAULT NULL,
  imagem_url           VARCHAR(500)  DEFAULT NULL,
  ativo                TINYINT(1)    DEFAULT 1,
  PRIMARY KEY (id_variacao),
  UNIQUE KEY sku_variacao (sku_variacao),
  UNIQUE KEY uk_produto_tipo_valor (id_produto, tipo_variacao, valor_variacao),
  KEY idx_produto (id_produto),
  KEY idx_sku (sku_variacao),
  CONSTRAINT fk_variacao_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_variacao_preco CHECK (preco_adicional >= 0),
  CONSTRAINT chk_variacao_peso CHECK (peso_adicional_gramas >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 13. enderecos_usuarios → usuarios
CREATE TABLE enderecos_usuarios (
  id_endereco      INT(11)            NOT NULL AUTO_INCREMENT,
  id_usuario       INT(11)            NOT NULL,
  apelido_endereco VARCHAR(50)        DEFAULT NULL,
  tipo_endereco    ENUM('residencial','comercial','cobranca','outro') DEFAULT 'residencial',
  destinatario     VARCHAR(200)       NOT NULL,
  cep              VARCHAR(10)        NOT NULL,
  logradouro       VARCHAR(200)       NOT NULL,
  numero           VARCHAR(20)        NOT NULL,
  complemento      VARCHAR(100)       DEFAULT NULL,
  bairro           VARCHAR(100)       NOT NULL,
  cidade           VARCHAR(100)       NOT NULL,
  estado           CHAR(2)            NOT NULL,
  pais             VARCHAR(50)        DEFAULT 'Brasil',
  referencia       VARCHAR(200)       DEFAULT NULL,
  principal        TINYINT(1)         DEFAULT 0,
  endereco_cobranca TINYINT(1)        DEFAULT 0,
  latitude         DECIMAL(10,8)      DEFAULT NULL,
  longitude        DECIMAL(11,8)      DEFAULT NULL,
  data_cadastro    TIMESTAMP          NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_endereco),
  KEY idx_usuario (id_usuario),
  CONSTRAINT fk_endereco_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Trigger: apenas 1 endereco principal por usuario
DELIMITER //
CREATE TRIGGER trg_endereco_principal_unique
BEFORE INSERT ON enderecos_usuarios
FOR EACH ROW
BEGIN
  IF NEW.principal = 1 THEN
    UPDATE enderecos_usuarios SET principal = 0 WHERE id_usuario = NEW.id_usuario AND principal = 1;
  END IF;
END//
DELIMITER ;

-- 14. enderecos_fornecedores → fornecedores
CREATE TABLE enderecos_fornecedores (
  id_endereco    INT(11)      NOT NULL AUTO_INCREMENT,
  id_fornecedor  INT(11)      NOT NULL,
  tipo_endereco  ENUM('matriz','filial','deposito','escritorio') DEFAULT NULL,
  cep            VARCHAR(10)  NOT NULL,
  logradouro     VARCHAR(200) NOT NULL,
  numero         VARCHAR(20)  NOT NULL,
  complemento    VARCHAR(100) DEFAULT NULL,
  bairro         VARCHAR(100) NOT NULL,
  cidade         VARCHAR(100) NOT NULL,
  estado         CHAR(2)      NOT NULL,
  pais           VARCHAR(50)  DEFAULT NULL,
  principal      TINYINT(1)   DEFAULT 0,
  PRIMARY KEY (id_endereco),
  KEY idx_fornecedor (id_fornecedor),
  CONSTRAINT fk_endereco_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedores (id_fornecedor) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 15. estoque → produtos, depositos, variacoes_produtos
CREATE TABLE estoque (
  id_estoque              INT(11)   NOT NULL AUTO_INCREMENT,
  id_produto              INT(11)   NOT NULL,
  id_deposito             INT(11)   NOT NULL,
  id_variacao             INT(11)   DEFAULT NULL,
  quantidade_atual        INT(11)   DEFAULT 0,
  quantidade_reservada    INT(11)   DEFAULT 0,
  quantidade_disponivel   INT(11)   GENERATED ALWAYS AS (quantidade_atual - quantidade_reservada) STORED,
  quantidade_minima       INT(11)   DEFAULT 0,
  quantidade_maxima       INT(11)   DEFAULT 999,
  corredor                VARCHAR(10) DEFAULT NULL,
  prateleira              VARCHAR(10) DEFAULT NULL,
  posicao                 VARCHAR(20) DEFAULT NULL,
  data_ultima_contagem    DATE      DEFAULT NULL,
  data_ultima_movimentacao TIMESTAMP NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_estoque),
  UNIQUE KEY uk_produto_deposito_variacao (id_produto, id_deposito, id_variacao),
  KEY idx_disponivel (quantidade_disponivel),
  KEY idx_deposito (id_deposito),
  KEY idx_variacao (id_variacao),
  CONSTRAINT fk_estoque_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_estoque_deposito FOREIGN KEY (id_deposito) REFERENCES depositos (id_deposito) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_estoque_variacao FOREIGN KEY (id_variacao) REFERENCES variacoes_produtos (id_variacao) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_estoque_quantidade_atual CHECK (quantidade_atual >= 0),
  CONSTRAINT chk_estoque_reservada CHECK (quantidade_reservada >= 0),
  CONSTRAINT chk_estoque_minima CHECK (quantidade_minima >= 0),
  CONSTRAINT chk_estoque_maxima CHECK (quantidade_maxima >= quantidade_minima)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 16. imagens_produtos → produtos
CREATE TABLE imagens_produtos (
  id_imagem      INT(11)       NOT NULL AUTO_INCREMENT,
  id_produto     INT(11)       NOT NULL,
  url_imagem     VARCHAR(500)  NOT NULL,
  url_thumbnail  VARCHAR(500)  DEFAULT NULL,
  nome_arquivo   VARCHAR(255)  DEFAULT NULL,
  tipo_imagem    ENUM('principal','galeria','miniatura','zoom','360') DEFAULT 'galeria',
  ordem_exibicao INT(11)       DEFAULT 0,
  largura_px     INT(11)       DEFAULT NULL,
  altura_px      INT(11)       DEFAULT NULL,
  tamanho_bytes  INT(11)       DEFAULT NULL,
  legenda        VARCHAR(300)  DEFAULT NULL,
  alt_text       VARCHAR(300)  DEFAULT NULL,
  PRIMARY KEY (id_imagem),
  KEY idx_produto (id_produto),
  KEY idx_ordem (id_produto, ordem_exibicao),
  CONSTRAINT fk_imagem_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 17. produtos_categorias → produtos, categorias
CREATE TABLE produtos_categorias (
  id_produto         INT(11) NOT NULL,
  id_categoria       INT(11) NOT NULL,
  categoria_principal TINYINT(1) DEFAULT 0,
  ordem              INT(11) DEFAULT 0,
  PRIMARY KEY (id_produto, id_categoria),
  KEY idx_categoria (id_categoria),
  KEY idx_produto (id_produto),
  CONSTRAINT fk_pc_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pc_categoria FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 18. telefones_usuarios → usuarios
CREATE TABLE telefones_usuarios (
  id_telefone  INT(11)      NOT NULL AUTO_INCREMENT,
  id_usuario   INT(11)      NOT NULL,
  numero       VARCHAR(20)  NOT NULL,
  tipo         ENUM('principal','secundario','comercial','recado','whatsapp') DEFAULT 'principal',
  PRIMARY KEY (id_telefone),
  KEY idx_telefone_usuario (id_usuario),
  CONSTRAINT fk_telefone_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 19. telefones_fornecedores → fornecedores
CREATE TABLE telefones_fornecedores (
  id_telefone     INT(11)      NOT NULL AUTO_INCREMENT,
  id_fornecedor   INT(11)      NOT NULL,
  numero          VARCHAR(20)  NOT NULL,
  tipo            ENUM('principal','whatsapp','financeiro','comercial','sac') DEFAULT 'principal',
  PRIMARY KEY (id_telefone),
  KEY idx_telefone_fornecedor (id_fornecedor),
  CONSTRAINT fk_telefone_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedores (id_fornecedor) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 20. emails_fornecedores → fornecedores
CREATE TABLE emails_fornecedores (
  id_email       INT(11)      NOT NULL AUTO_INCREMENT,
  id_fornecedor  INT(11)      NOT NULL,
  email          VARCHAR(150) NOT NULL,
  tipo           ENUM('contato','financeiro','comercial','sac') DEFAULT 'contato',
  PRIMARY KEY (id_email),
  KEY idx_email_fornecedor (id_fornecedor),
  CONSTRAINT fk_email_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedores (id_fornecedor) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 21. sessoes_usuarios → usuarios
CREATE TABLE sessoes_usuarios (
  id_sessao      VARCHAR(128) NOT NULL,
  id_usuario     INT(11)      NOT NULL,
  ip_address     VARCHAR(45)  DEFAULT NULL,
  user_agent     TEXT         DEFAULT NULL,
  data_criacao   TIMESTAMP    NOT NULL DEFAULT current_timestamp(),
  data_expiracao TIMESTAMP    NOT NULL DEFAULT current_timestamp(),
  dados_sessao   LONGTEXT     DEFAULT NULL,
  PRIMARY KEY (id_sessao),
  KEY idx_usuario (id_usuario),
  KEY idx_expiracao (data_expiracao),
  CONSTRAINT fk_sessao_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 22. listas_desejos → usuarios
CREATE TABLE listas_desejos (
  id_lista      INT(11)      NOT NULL AUTO_INCREMENT,
  id_usuario    INT(11)      NOT NULL,
  nome_lista    VARCHAR(150) NOT NULL,
  lista_publica TINYINT(1)   DEFAULT 0,
  data_criacao  TIMESTAMP    NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_lista),
  KEY idx_usuario (id_usuario),
  CONSTRAINT fk_lista_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 23. fretes → transportadoras
CREATE TABLE fretes (
  id_frete              INT(11)       NOT NULL AUTO_INCREMENT,
  id_transportadora     INT(11)       NOT NULL,
  cep_origem            VARCHAR(10)   NOT NULL,
  cep_destino_inicio    VARCHAR(10)   NOT NULL,
  cep_destino_fim       VARCHAR(10)   NOT NULL,
  peso_inicial_gramas   INT(11)       NOT NULL,
  peso_final_gramas     INT(11)       NOT NULL,
  valor_frete           DECIMAL(10,2) NOT NULL,
  prazo_entrega_dias    INT(11)       NOT NULL,
  altura_maxima_cm      DECIMAL(8,2)  DEFAULT NULL,
  largura_maxima_cm     DECIMAL(8,2)  DEFAULT NULL,
  comprimento_maximo_cm DECIMAL(8,2)  DEFAULT NULL,
  PRIMARY KEY (id_frete),
  KEY idx_transportadora (id_transportadora),
  KEY idx_cep (cep_origem, cep_destino_inicio, cep_destino_fim),
  CONSTRAINT fk_frete_transportadora FOREIGN KEY (id_transportadora) REFERENCES transportadoras (id_transportadora) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_frete_peso CHECK (peso_inicial_gramas >= 0 AND peso_final_gramas > peso_inicial_gramas),
  CONSTRAINT chk_frete_valor CHECK (valor_frete >= 0),
  CONSTRAINT chk_frete_prazo CHECK (prazo_entrega_dias >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 24. movimentacoes_estoque → produtos, depositos, variacoes_produtos, usuarios
CREATE TABLE movimentacoes_estoque (
  id_movimentacao      INT(11)      NOT NULL AUTO_INCREMENT,
  id_produto           INT(11)      NOT NULL,
  id_deposito          INT(11)      NOT NULL,
  id_variacao          INT(11)      DEFAULT NULL,
  tipo_movimentacao    ENUM('entrada','saida','transferencia','ajuste','devolucao','perda','reserva') NOT NULL,
  quantidade           INT(11)      NOT NULL,
  quantidade_anterior  INT(11)      DEFAULT NULL,
  quantidade_posterior INT(11)      DEFAULT NULL,
  id_pedido_compra     INT(11)      DEFAULT NULL,
  id_pedido_venda      INT(11)      DEFAULT NULL,
  motivo               VARCHAR(300) DEFAULT NULL,
  id_usuario_responsavel INT(11)    DEFAULT NULL,
  data_movimentacao    TIMESTAMP    NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_movimentacao),
  KEY idx_produto (id_produto),
  KEY idx_deposito (id_deposito),
  KEY idx_variacao (id_variacao),
  KEY idx_tipo (tipo_movimentacao),
  KEY idx_data (data_movimentacao),
  KEY idx_usuario_responsavel (id_usuario_responsavel),
  CONSTRAINT fk_mov_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_mov_deposito FOREIGN KEY (id_deposito) REFERENCES depositos (id_deposito) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_mov_variacao FOREIGN KEY (id_variacao) REFERENCES variacoes_produtos (id_variacao) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_mov_usuario FOREIGN KEY (id_usuario_responsavel) REFERENCES usuarios (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_mov_quantidade CHECK (quantidade != 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 25. cupons_categorias → cupons_desconto, categorias
CREATE TABLE cupons_categorias (
  id_cupom     INT(11) NOT NULL,
  id_categoria INT(11) NOT NULL,
  PRIMARY KEY (id_cupom, id_categoria),
  KEY idx_categoria (id_categoria),
  CONSTRAINT fk_cc_cupom FOREIGN KEY (id_cupom) REFERENCES cupons_desconto (id_cupom) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_cc_categoria FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 26. cupons_produtos → cupons_desconto, produtos
CREATE TABLE cupons_produtos (
  id_cupom   INT(11) NOT NULL,
  id_produto INT(11) NOT NULL,
  PRIMARY KEY (id_cupom, id_produto),
  KEY idx_produto (id_produto),
  CONSTRAINT fk_cp_cupom FOREIGN KEY (id_cupom) REFERENCES cupons_desconto (id_cupom) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_cp_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 27. carrinhos → usuarios, cupons_desconto (removido valor_total, valor_desconto; cupom_aplicado → id_cupom)
CREATE TABLE carrinhos (
  id_carrinho      INT(11)       NOT NULL AUTO_INCREMENT,
  id_usuario       INT(11)       DEFAULT NULL,
  token_sessao     VARCHAR(100)  DEFAULT NULL,
  id_cupom         INT(11)       DEFAULT NULL,
  status_carrinho  ENUM('ativo','abandonado','convertido','expirado') DEFAULT 'ativo',
  data_criacao     TIMESTAMP     NOT NULL DEFAULT current_timestamp(),
  data_atualizacao TIMESTAMP     NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  data_expiracao   TIMESTAMP     NULL DEFAULT NULL,
  PRIMARY KEY (id_carrinho),
  UNIQUE KEY token_sessao (token_sessao),
  KEY idx_usuario (id_usuario),
  KEY idx_sessao (token_sessao),
  KEY idx_abandonado (status_carrinho, data_atualizacao),
  KEY idx_cupom (id_cupom),
  CONSTRAINT fk_carrinho_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_carrinho_cupom FOREIGN KEY (id_cupom) REFERENCES cupons_desconto (id_cupom) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 28. itens_lista_desejos → listas_desejos, produtos
CREATE TABLE itens_lista_desejos (
  id_lista                INT(11)       NOT NULL,
  id_produto              INT(11)       NOT NULL,
  data_adicionado         TIMESTAMP     NOT NULL DEFAULT current_timestamp(),
  preco_quando_adicionado DECIMAL(10,2) DEFAULT NULL,
  alerta_preco            TINYINT(1)    DEFAULT 0,
  preco_alerta            DECIMAL(10,2) DEFAULT NULL,
  PRIMARY KEY (id_lista, id_produto),
  KEY idx_produto (id_produto),
  CONSTRAINT fk_ild_lista FOREIGN KEY (id_lista) REFERENCES listas_desejos (id_lista) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_ild_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 29. itens_carrinho → carrinhos, produtos, variacoes_produtos
CREATE TABLE itens_carrinho (
  id_item          INT(11)       NOT NULL AUTO_INCREMENT,
  id_carrinho      INT(11)       NOT NULL,
  id_produto       INT(11)       NOT NULL,
  id_variacao      INT(11)       DEFAULT NULL,
  quantidade       INT(11)       NOT NULL,
  preco_unitario   DECIMAL(10,2) NOT NULL,
  desconto_unitario DECIMAL(10,2) DEFAULT 0.00,
  data_adicionado  TIMESTAMP     NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_item),
  UNIQUE KEY uk_carrinho_produto_variacao (id_carrinho, id_produto, id_variacao),
  KEY idx_produto (id_produto),
  KEY idx_variacao (id_variacao),
  CONSTRAINT fk_item_carrinho FOREIGN KEY (id_carrinho) REFERENCES carrinhos (id_carrinho) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_item_variacao FOREIGN KEY (id_variacao) REFERENCES variacoes_produtos (id_variacao) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_item_quantidade CHECK (quantidade > 0),
  CONSTRAINT chk_item_preco CHECK (preco_unitario > 0),
  CONSTRAINT chk_item_desconto CHECK (desconto_unitario >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 30. pedidos → usuarios, enderecos_usuarios, cupons_desconto, transportadoras (transportadora → id_transportadora)
CREATE TABLE pedidos (
  id_pedido              INT(11)        NOT NULL AUTO_INCREMENT,
  numero_pedido          VARCHAR(20)    NOT NULL,
  id_usuario             INT(11)        NOT NULL,
  id_endereco_entrega    INT(11)        NOT NULL,
  id_endereco_cobranca   INT(11)        NOT NULL,
  status_pedido          ENUM('pendente','confirmado','pagamento_aprovado','pagamento_recusado','separacao','embalado','enviado','transito','entregue','cancelado','devolvido','reembolsado','parcialmente_devolvido') DEFAULT 'pendente',
  valor_subtotal         DECIMAL(10,2)  NOT NULL,
  valor_frete            DECIMAL(10,2)  DEFAULT 0.00,
  valor_desconto         DECIMAL(10,2)  DEFAULT 0.00,
  valor_impostos         DECIMAL(10,2)  DEFAULT 0.00,
  valor_total            DECIMAL(10,2)  NOT NULL,
  cupom_codigo           VARCHAR(50)    DEFAULT NULL,
  id_cupom               INT(11)        DEFAULT NULL,
  forma_pagamento        ENUM('cartao_credito','cartao_debito','boleto','pix','transferencia','paypal','vale_presente','credito_loja') NOT NULL,
  parcelas               INT(11)        DEFAULT 1,
  valor_parcela          DECIMAL(10,2)  DEFAULT NULL,
  id_transacao_pagamento VARCHAR(200)   DEFAULT NULL,
  status_pagamento       ENUM('pendente','aprovado','recusado','estornado','reembolsado') DEFAULT 'pendente',
  tracking_codigo        VARCHAR(100)   DEFAULT NULL,
  id_transportadora      INT(11)        DEFAULT NULL,
  data_pedido            TIMESTAMP      NOT NULL DEFAULT current_timestamp(),
  data_aprovacao_pagamento TIMESTAMP    NULL DEFAULT NULL,
  data_envio             TIMESTAMP      NULL DEFAULT NULL,
  data_entrega_prevista  DATE           DEFAULT NULL,
  data_entrega_realizada TIMESTAMP      NULL DEFAULT NULL,
  data_cancelamento      TIMESTAMP      NULL DEFAULT NULL,
  ip_cliente             VARCHAR(45)    DEFAULT NULL,
  user_agent             TEXT           DEFAULT NULL,
  observacoes_cliente    TEXT           DEFAULT NULL,
  observacoes_internas   TEXT           DEFAULT NULL,
  PRIMARY KEY (id_pedido),
  UNIQUE KEY numero_pedido (numero_pedido),
  KEY idx_usuario (id_usuario),
  KEY idx_numero (numero_pedido),
  KEY idx_status (status_pedido),
  KEY idx_data (data_pedido),
  KEY idx_pagamento (status_pagamento),
  KEY idx_endereco_entrega (id_endereco_entrega),
  KEY idx_endereco_cobranca (id_endereco_cobranca),
  KEY idx_cupom (id_cupom),
  KEY idx_transportadora (id_transportadora),
  KEY idx_pedido_relatorio (status_pedido, data_pedido, valor_total),
  CONSTRAINT fk_pedido_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pedido_endereco_entrega FOREIGN KEY (id_endereco_entrega) REFERENCES enderecos_usuarios (id_endereco) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pedido_endereco_cobranca FOREIGN KEY (id_endereco_cobranca) REFERENCES enderecos_usuarios (id_endereco) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pedido_cupom FOREIGN KEY (id_cupom) REFERENCES cupons_desconto (id_cupom) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_pedido_transportadora FOREIGN KEY (id_transportadora) REFERENCES transportadoras (id_transportadora) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_pedido_parcelas CHECK (parcelas >= 1),
  CONSTRAINT chk_pedido_valores CHECK (valor_subtotal >= 0 AND valor_frete >= 0 AND valor_desconto >= 0 AND valor_impostos >= 0 AND valor_total >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 31. itens_pedido → pedidos, produtos, variacoes_produtos
CREATE TABLE itens_pedido (
  id_item                  INT(11)        NOT NULL AUTO_INCREMENT,
  id_pedido                INT(11)        NOT NULL,
  id_produto               INT(11)        NOT NULL,
  id_variacao              INT(11)        DEFAULT NULL,
  sku_produto              VARCHAR(50)    NOT NULL,
  titulo_produto           VARCHAR(500)   NOT NULL,
  quantidade               INT(11)        NOT NULL,
  preco_unitario_original  DECIMAL(10,2)  NOT NULL,
  preco_unitario_venda     DECIMAL(10,2)  NOT NULL,
  desconto_aplicado        DECIMAL(10,2)  DEFAULT 0.00,
  valor_total_item         DECIMAL(10,2)  NOT NULL,
  peso_unitario_gramas     INT(11)        DEFAULT 0,
  devolvido                TINYINT(1)     DEFAULT 0,
  quantidade_devolvida     INT(11)        DEFAULT 0,
  motivo_devolucao         TEXT           DEFAULT NULL,
  PRIMARY KEY (id_item),
  KEY idx_pedido (id_pedido),
  KEY idx_produto (id_produto),
  KEY idx_variacao (id_variacao),
  CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_ip_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_ip_variacao FOREIGN KEY (id_variacao) REFERENCES variacoes_produtos (id_variacao) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_item_pedido_quantidade CHECK (quantidade > 0),
  CONSTRAINT chk_item_pedido_preco_original CHECK (preco_unitario_original > 0),
  CONSTRAINT chk_item_pedido_preco_venda CHECK (preco_unitario_venda > 0),
  CONSTRAINT chk_item_pedido_desconto CHECK (desconto_aplicado >= 0),
  CONSTRAINT chk_item_pedido_valor_total CHECK (valor_total_item >= 0),
  CONSTRAINT chk_item_pedido_devolucao CHECK (quantidade_devolvida >= 0 AND quantidade_devolvida <= quantidade)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 32. status_pedido_historico → pedidos, usuarios
CREATE TABLE status_pedido_historico (
  id_historico          INT(11)      NOT NULL AUTO_INCREMENT,
  id_pedido             INT(11)      NOT NULL,
  status_anterior       VARCHAR(50)  DEFAULT NULL,
  status_novo           VARCHAR(50)  NOT NULL,
  observacao            TEXT         DEFAULT NULL,
  id_usuario_responsavel INT(11)     DEFAULT NULL,
  data_alteracao        TIMESTAMP    NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_historico),
  KEY idx_pedido (id_pedido),
  KEY idx_data (data_alteracao),
  KEY idx_usuario_responsavel (id_usuario_responsavel),
  CONSTRAINT fk_historico_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_historico_usuario FOREIGN KEY (id_usuario_responsavel) REFERENCES usuarios (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 33. transacoes_financeiras → pedidos, metodos_pagamento
CREATE TABLE transacoes_financeiras (
  id_transacao             INT(11)        NOT NULL AUTO_INCREMENT,
  id_pedido                INT(11)        NOT NULL,
  id_metodo_pagamento       INT(11)       NOT NULL,
  codigo_transacao_gateway VARCHAR(200)   DEFAULT NULL,
  valor_total              DECIMAL(10,2)  NOT NULL,
  valor_taxa               DECIMAL(10,2)  DEFAULT 0.00,
  valor_liquido            DECIMAL(10,2)  NOT NULL,
  parcelas                 INT(11)        DEFAULT 1,
  bandeira_cartao          VARCHAR(50)    DEFAULT NULL,
  status_transacao         ENUM('pendente','processando','aprovada','recusada','estornada','cancelada','reembolsada','chargeback') DEFAULT 'pendente',
  data_transacao           TIMESTAMP      NOT NULL DEFAULT current_timestamp(),
  data_processamento       TIMESTAMP      NULL DEFAULT NULL,
  data_estorno             TIMESTAMP      NULL DEFAULT NULL,
  motivo_recusa            TEXT           DEFAULT NULL,
  nsu                      VARCHAR(50)    DEFAULT NULL,
  autorizacao              VARCHAR(50)    DEFAULT NULL,
  PRIMARY KEY (id_transacao),
  KEY idx_pedido (id_pedido),
  KEY idx_metodo (id_metodo_pagamento),
  KEY idx_status (status_transacao),
  KEY idx_data (data_transacao),
  CONSTRAINT fk_transacao_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_transacao_metodo FOREIGN KEY (id_metodo_pagamento) REFERENCES metodos_pagamento (id_metodo) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_transacao_valor CHECK (valor_total > 0),
  CONSTRAINT chk_transacao_taxa CHECK (valor_taxa >= 0),
  CONSTRAINT chk_transacao_liquido CHECK (valor_liquido >= 0),
  CONSTRAINT chk_transacao_parcelas CHECK (parcelas >= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 34. tickets_suporte → usuarios, pedidos, produtos
CREATE TABLE tickets_suporte (
  id_ticket              INT(11)       NOT NULL AUTO_INCREMENT,
  id_usuario             INT(11)       NOT NULL,
  id_pedido              INT(11)       DEFAULT NULL,
  id_produto             INT(11)       DEFAULT NULL,
  tipo_ticket            ENUM('duvida','reclamacao','sugestao','troca','devolucao','garantia','cancelamento','outro') DEFAULT NULL,
  prioridade             ENUM('baixa','media','alta','urgente') DEFAULT 'media',
  assunto                VARCHAR(300)  NOT NULL,
  status_ticket          ENUM('aberto','em_andamento','aguardando_cliente','resolvido','fechado','cancelado') DEFAULT 'aberto',
  canal_abertura         ENUM('site','email','telefone','chat','whatsapp','redes_sociais') DEFAULT 'site',
  data_abertura          TIMESTAMP     NOT NULL DEFAULT current_timestamp(),
  data_fechamento        TIMESTAMP     NULL DEFAULT NULL,
  id_atendente_responsavel INT(11)     DEFAULT NULL,
  PRIMARY KEY (id_ticket),
  KEY idx_usuario (id_usuario),
  KEY idx_pedido (id_pedido),
  KEY idx_produto (id_produto),
  KEY idx_status (status_ticket),
  KEY idx_atendente (id_atendente_responsavel),
  CONSTRAINT fk_ticket_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_ticket_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_ticket_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_ticket_atendente FOREIGN KEY (id_atendente_responsavel) REFERENCES usuarios (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 35. avaliacoes_produtos → produtos, usuarios, pedidos, variacoes_produtos
CREATE TABLE avaliacoes_produtos (
  id_avaliacao     INT(11)       NOT NULL AUTO_INCREMENT,
  id_produto       INT(11)       NOT NULL,
  id_usuario       INT(11)       NOT NULL,
  id_pedido        INT(11)       DEFAULT NULL,
  id_variacao      INT(11)       DEFAULT NULL,
  nota_geral       TINYINT(4)    NOT NULL,
  nota_qualidade   TINYINT(4)    DEFAULT NULL,
  nota_preco       TINYINT(4)    DEFAULT NULL,
  nota_entrega     TINYINT(4)    DEFAULT NULL,
  titulo_avaliacao VARCHAR(200)  DEFAULT NULL,
  texto_avaliacao  TEXT          DEFAULT NULL,
  pontos_positivos TEXT          DEFAULT NULL,
  pontos_negativos TEXT          DEFAULT NULL,
  compra_verificada TINYINT(1)   DEFAULT 0,
  recomendaria     TINYINT(1)    DEFAULT 1,
  util_votos       INT(11)       DEFAULT 0,
  nao_util_votos   INT(11)       DEFAULT 0,
  status_avaliacao ENUM('pendente','aprovada','rejeitada','sinalizada') DEFAULT 'pendente',
  data_avaliacao   TIMESTAMP     NOT NULL DEFAULT current_timestamp(),
  data_atualizacao TIMESTAMP     NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (id_avaliacao),
  UNIQUE KEY uk_usuario_produto_pedido (id_usuario, id_produto, id_pedido),
  KEY idx_produto (id_produto),
  KEY idx_nota (nota_geral),
  KEY idx_usuario (id_usuario),
  KEY idx_pedido (id_pedido),
  KEY idx_variacao (id_variacao),
  KEY idx_avaliacao_recomendacao (id_produto, nota_geral, compra_verificada),
  CONSTRAINT fk_av_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_av_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_av_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_av_variacao FOREIGN KEY (id_variacao) REFERENCES variacoes_produtos (id_variacao) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_av_nota_geral CHECK (nota_geral BETWEEN 1 AND 5),
  CONSTRAINT chk_av_nota_qualidade CHECK (nota_qualidade IS NULL OR (nota_qualidade BETWEEN 1 AND 5)),
  CONSTRAINT chk_av_nota_preco CHECK (nota_preco IS NULL OR (nota_preco BETWEEN 1 AND 5)),
  CONSTRAINT chk_av_nota_entrega CHECK (nota_entrega IS NULL OR (nota_entrega BETWEEN 1 AND 5))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 36. mensagens_ticket → tickets_suporte, usuarios
CREATE TABLE mensagens_ticket (
  id_mensagem           INT(11)      NOT NULL AUTO_INCREMENT,
  id_ticket             INT(11)      NOT NULL,
  id_usuario_remetente  INT(11)      NOT NULL,
  tipo_remetente        ENUM('cliente','atendente','sistema') DEFAULT 'cliente',
  mensagem              TEXT         NOT NULL,
  anexo_url             VARCHAR(500) DEFAULT NULL,
  data_envio            TIMESTAMP    NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_mensagem),
  KEY idx_ticket (id_ticket),
  KEY idx_remetente (id_usuario_remetente),
  CONSTRAINT fk_msg_ticket FOREIGN KEY (id_ticket) REFERENCES tickets_suporte (id_ticket) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_msg_remetente FOREIGN KEY (id_usuario_remetente) REFERENCES usuarios (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 37. midia_avaliacoes → avaliacoes_produtos
CREATE TABLE midia_avaliacoes (
  id_midia      INT(11)       NOT NULL AUTO_INCREMENT,
  id_avaliacao  INT(11)       NOT NULL,
  tipo_midia    ENUM('imagem','video') NOT NULL,
  url_midia     VARCHAR(500)  NOT NULL,
  ordem         INT(11)       DEFAULT 0,
  PRIMARY KEY (id_midia),
  KEY idx_avaliacao (id_avaliacao),
  CONSTRAINT fk_midia_avaliacao FOREIGN KEY (id_avaliacao) REFERENCES avaliacoes_produtos (id_avaliacao) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 38. votos_utilidade_avaliacao → avaliacoes_produtos, usuarios
CREATE TABLE votos_utilidade_avaliacao (
  id_voto       INT(11)   NOT NULL AUTO_INCREMENT,
  id_avaliacao  INT(11)   NOT NULL,
  id_usuario    INT(11)   NOT NULL,
  voto_util     TINYINT(1) NOT NULL,
  data_voto     TIMESTAMP NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id_voto),
  UNIQUE KEY uk_usuario_avaliacao (id_usuario, id_avaliacao),
  KEY idx_avaliacao (id_avaliacao),
  CONSTRAINT fk_voto_avaliacao FOREIGN KEY (id_avaliacao) REFERENCES avaliacoes_produtos (id_avaliacao) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_voto_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 39. produtos_fornecedores → produtos, fornecedores
CREATE TABLE produtos_fornecedores (
  id_produto              INT(11)       NOT NULL,
  id_fornecedor           INT(11)       NOT NULL,
  codigo_produto_fornecedor VARCHAR(100) DEFAULT NULL,
  preco_custo             DECIMAL(10,2) NOT NULL,
  quantidade_minima_pedido INT(11)      DEFAULT 0,
  prazo_entrega_dias      INT(11)       DEFAULT 0,
  fornecedor_principal    TINYINT(1)    DEFAULT 0,
  data_ultima_compra      DATE          DEFAULT NULL,
  ultimo_preco_pago       DECIMAL(10,2) DEFAULT NULL,
  PRIMARY KEY (id_produto, id_fornecedor),
  KEY idx_fornecedor (id_fornecedor),
  CONSTRAINT fk_pf_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pf_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedores (id_fornecedor) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_pf_preco_custo CHECK (preco_custo >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
