-- =====================================================================
-- schema.sql: a "planta" do banco de dados do bar
-- Recria todas as tabelas do zero. Ordem importa: uma tabela só pode
-- apontar (REFERENCES) para outra que já foi criada antes dela.
-- =====================================================================

-- Cardápio: tudo o que o bar vende
CREATE TABLE produto (
    id        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome      TEXT          NOT NULL,
    preco     NUMERIC(10,2) NOT NULL CHECK (preco >= 0),   -- dinheiro: nunca FLOAT
    categoria TEXT          NOT NULL,
    setor     TEXT          NOT NULL CHECK (setor IN ('cozinha', 'churrasqueira', 'drinks')),
    ativo     BOOLEAN       NOT NULL DEFAULT true,         -- false = saiu do cardápio, mas fica no histórico
    -- Campos fiscais da NFC-e (acrescentados depois, com ALTER TABLE). Texto, porque código pode começar com zero.
    ncm       TEXT CHECK (ncm   ~ '^[0-9]{8}$'),           -- tipo da mercadoria (8 dígitos)
    cfop      TEXT CHECK (cfop  ~ '^[0-9]{4}$'),           -- tipo de operação (4 dígitos)
    csosn     TEXT CHECK (csosn ~ '^[0-9]{3}$'),           -- tributação no Simples Nacional (3 dígitos)
    cest      TEXT CHECK (cest  ~ '^[0-9]{7}$')            -- só para alguns produtos, ex.: bebidas (7 dígitos)
);

-- Mesas físicas do bar
CREATE TABLE mesa (
    id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    numero INTEGER NOT NULL UNIQUE CHECK (numero > 0)
);

-- Comanda: por mesa (mesa_id) ou individual (nome_cliente, sem mesa)
CREATE TABLE comanda (
    id            INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mesa_id       INTEGER REFERENCES mesa(id),               -- NULL = comanda individual
    nome_cliente  TEXT,
    status        TEXT NOT NULL DEFAULT 'aberta' CHECK (status IN ('aberta', 'fechada')),
    cobrar_taxa   BOOLEAN NOT NULL DEFAULT true,              -- o cliente aceitou os 10%?
    aberta_em     TIMESTAMPTZ NOT NULL DEFAULT now(),
    fechada_em    TIMESTAMPTZ                                 -- NULL = ainda aberta
);

-- Quem usa o sistema: caixa e dono
CREATE TABLE funcionario (
    id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome       TEXT    NOT NULL,
    funcao     TEXT    NOT NULL CHECK (funcao IN ('caixa', 'dono')),
    senha_hash TEXT    NOT NULL,                -- nunca a senha pura, só o hash (bcrypt)
    ativo      BOOLEAN NOT NULL DEFAULT true    -- false = saiu do bar, mas fica no histórico
);

-- Item da comanda: cada coisa pedida. Liga comanda <-> produto (relação N:N)
CREATE TABLE item_comanda (
    id             INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    comanda_id     INTEGER       NOT NULL REFERENCES comanda(id),
    produto_id     INTEGER       NOT NULL REFERENCES produto(id),
    quantidade     INTEGER       NOT NULL CHECK (quantidade > 0),
    preco_unitario NUMERIC(10,2) NOT NULL CHECK (preco_unitario >= 0), -- preço CONGELADO no momento do pedido
    observacao     TEXT,                                               -- "sem cebola", opcional
    criado_em      TIMESTAMPTZ   NOT NULL DEFAULT now(),
    cancelado_por  INTEGER       REFERENCES funcionario(id),           -- NULL = item válido
    cancelado_em   TIMESTAMPTZ,                                        -- NULL = item válido
    -- as duas colunas de cancelamento andam juntas: ou as duas vazias, ou as duas preenchidas
    CHECK ( (cancelado_por IS NULL     AND cancelado_em IS NULL)
         OR (cancelado_por IS NOT NULL AND cancelado_em IS NOT NULL) )
);

-- Cliente do fiado: só os amigos do dono. Só nome, e único
-- (a tela confirma "já existe João com R$ X em aberto, é o mesmo?")
-- Vem ANTES de pagamento, porque pagamento aponta para cliente.
CREATE TABLE cliente (
    id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome TEXT NOT NULL UNIQUE
);

-- Pagamento: uma comanda pode ser paga em partes (Pix + dinheiro + cartão + fiado...)
-- (No psql, o cliente_id e a regra do fiado foram acrescentados depois, com ALTER TABLE, na Aula 12)
CREATE TABLE pagamento (
    id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    comanda_id INTEGER       NOT NULL REFERENCES comanda(id),
    forma      TEXT          NOT NULL CHECK (forma IN ('dinheiro', 'pix', 'cartao', 'fiado')), -- sem acento: console do Windows
    valor      NUMERIC(10,2) NOT NULL CHECK (valor > 0),   -- quanto ABATEU da conta (sem o troco)
    troco      NUMERIC(10,2) CHECK (troco > 0),            -- NULL = sem troco
    pago_em    TIMESTAMPTZ   NOT NULL DEFAULT now(),
    cliente_id INTEGER       REFERENCES cliente(id),       -- só no fiado: quem ficou devendo
    -- "se não é dinheiro, então não tem troco" = (não A) OU B
    CHECK (forma = 'dinheiro' OR troco IS NULL),
    -- "fiado se e somente se tem cliente": as duas coisas andam juntas
    CHECK ( (forma =  'fiado' AND cliente_id IS NOT NULL)
         OR (forma <> 'fiado' AND cliente_id IS NULL) )
);

-- Notas fiscais (NFC-e). Uma comanda pode ter várias notas (conta dividida).
CREATE TABLE nota_fiscal (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    comanda_id INTEGER NOT NULL REFERENCES comanda(id),
    numero INTEGER NOT NULL CHECK (numero > 0),
    serie INTEGER NOT NULL CHECK (serie  >= 0),
    chave_acesso TEXT NOT NULL UNIQUE CHECK (chave_acesso   ~ '^[0-9]{44}$'),
    valor NUMERIC(10,2) NOT NULL CHECK (valor > 0),
    situacao TEXT NOT NULL DEFAULT 'autorizada' CHECK (situacao IN ('autorizada', 'cancelada', 'rejeitada', 'contingencia')),
    emitida_em TIMESTAMPTZ NOT NULL DEFAULT now(),
    cpf_consumidor TEXT CHECK (cpf_consumidor   ~ '^[0-9]{11}$'),
    UNIQUE (serie, numero)
);
