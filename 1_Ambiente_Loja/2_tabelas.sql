-- TABELAS DE UM AMBIENTE DE VENDAS ONLINE -- EXERCÍCIOS DE 1 A 60 -- 


CREATE TABLE clientes (
    id_cliente      NUMBER PRIMARY KEY,
    nome            VARCHAR2(100) NOT NULL,
    email           VARCHAR2(100) UNIQUE NOT NULL,
    cidade          VARCHAR2(60),
    data_cadastro   DATE DEFAULT SYSDATE
);

CREATE TABLE produtos (
    id_produto      NUMBER PRIMARY KEY,
    nome            VARCHAR2(100) NOT NULL,
    categoria       VARCHAR2(50),
    preco           NUMBER(10,2) NOT NULL,
    ativo           CHAR(1) DEFAULT 'S' CHECK (ativo IN ('S','N'))
);

CREATE TABLE pedidos (
    id_pedido       NUMBER PRIMARY KEY,
    id_cliente      NUMBER NOT NULL,
    data_pedido     DATE DEFAULT SYSDATE,
    status          VARCHAR2(20),

    CONSTRAINT fk_pedidos_cliente
        FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

CREATE TABLE itens_pedido (
    id_item         NUMBER PRIMARY KEY,
    id_pedido       NUMBER NOT NULL,
    id_produto      NUMBER NOT NULL,
    quantidade      NUMBER NOT NULL,
    preco_unitario  NUMBER(10,2) NOT NULL,

    CONSTRAINT fk_itens_pedido_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),

    CONSTRAINT fk_itens_pedido_produto
        FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);