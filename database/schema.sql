-- =============================================
-- Projeto: Delivery Express
-- Descrição: Banco de dados relacional para app de delivery de comida
-- Autores: Seu Nome Aqui
-- Data: 2025-12-03
-- =============================================

CREATE DATABASE IF NOT EXISTS delivery_express
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE delivery_express;

CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    -- Em produção, usar: senha_hash = SHA2('senha123', 256) ou bcrypt
    senha_hash VARCHAR(255) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    endereco VARCHAR(255) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE restaurantes (
    id_restaurante INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    categoria VARCHAR(60) NOT NULL,
    taxa_entrega DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    tempo_medio_min INT NOT NULL DEFAULT 35,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_taxa_entrega CHECK (taxa_entrega >= 0),
    CONSTRAINT chk_tempo_medio CHECK (tempo_medio_min BETWEEN 5 AND 180)
);

CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    id_restaurante INT NOT NULL,
    nome VARCHAR(120) NOT NULL,
    descricao VARCHAR(255),
    preco DECIMAL(8,2) NOT NULL,
    disponivel BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_produtos_restaurante
        FOREIGN KEY (id_restaurante) REFERENCES restaurantes(id_restaurante)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_produto_preco CHECK (preco > 0)
);

CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    id_restaurante INT NOT NULL,
    status VARCHAR(25) NOT NULL DEFAULT 'PENDENTE',
    valor_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pedidos_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedidos_restaurante
        FOREIGN KEY (id_restaurante) REFERENCES restaurantes(id_restaurante)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_pedido_status
        CHECK (status IN ('PENDENTE', 'EM_PREPARO', 'SAIU_PARA_ENTREGA', 'ENTREGUE', 'CANCELADO')),
    CONSTRAINT chk_pedido_valor CHECK (valor_total >= 0)
);

CREATE TABLE itens_pedido (
    id_item_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(8,2) NOT NULL,
    CONSTRAINT fk_itens_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_itens_produto
        FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_item_quantidade CHECK (quantidade > 0),
    CONSTRAINT chk_item_preco CHECK (preco_unitario > 0)
);

CREATE TABLE avaliacoes (
    id_avaliacao INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,
    nota INT NOT NULL,
    comentario VARCHAR(300),
    avaliado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_avaliacoes_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_avaliacao_nota CHECK (nota BETWEEN 1 AND 5)
);

CREATE INDEX idx_restaurantes_nome ON restaurantes(nome);
CREATE INDEX idx_produtos_restaurante ON produtos(id_restaurante);
CREATE INDEX idx_pedidos_status_data ON pedidos(status, data_pedido);

INSERT INTO usuarios (nome, email, senha_hash, telefone, endereco, ativo) VALUES
('Ana Silva', 'ana.silva@email.com', '$2b$12$exemploHashAnaSilva1234567890', '21999990001', 'Rua das Flores, 120', TRUE),
('Bruno Costa', 'bruno.costa@email.com', '$2b$12$exemploHashBrunoCosta12345678', '21999990002', 'Av. Brasil, 450', TRUE),
('Carla Mendes', 'carla.mendes@email.com', '$2b$12$exemploHashCarlaMendes1234567', '21999990003', 'Rua do Sol, 88', TRUE),
('Diego Rocha', 'diego.rocha@email.com', '$2b$12$exemploHashDiegoRocha12345678', '21999990004', 'Rua XV de Novembro, 310', TRUE),
('Elena Santos', 'elena.santos@email.com', '$2b$12$exemploHashElenaSantos1234567', '21999990005', 'Av. Central, 900', TRUE);

INSERT INTO restaurantes (nome, categoria, taxa_entrega, tempo_medio_min, ativo) VALUES
('Burger House', 'Hamburgueria', 6.50, 30, TRUE),
('Sabor da Italia', 'Pizzaria', 8.00, 45, TRUE),
('Sakura Sushi', 'Japonesa', 9.50, 40, TRUE),
('Casa do Pastel', 'Lanches', 4.50, 20, TRUE),
('Verde & Sabor', 'Saudavel', 7.00, 25, TRUE);

INSERT INTO produtos (id_restaurante, nome, descricao, preco, disponivel) VALUES
(1, 'X-Bacon Duplo', 'Dois burgers, bacon crocante e cheddar', 32.00, TRUE),
(1, 'Batata Rustica', 'Porcao media com alecrim', 16.00, TRUE),
(2, 'Pizza Margherita', 'Molho de tomate, mozzarella e manjericao', 48.00, TRUE),
(3, 'Combo Hot Roll 12 pecas', 'Hot rolls de salmao com cream cheese', 39.00, TRUE),
(4, 'Pastel de Carne com Queijo', 'Pastel crocante frito na hora', 14.00, TRUE),
(5, 'Bowl Frango Grelhado', 'Arroz integral, frango e legumes', 29.00, TRUE);

INSERT INTO pedidos (id_usuario, id_restaurante, status, valor_total, data_pedido) VALUES
(1, 1, 'ENTREGUE', 54.50, '2025-11-20 19:30:00'),
(2, 2, 'ENTREGUE', 56.00, '2025-11-21 20:15:00'),
(3, 3, 'ENTREGUE', 48.50, '2025-11-22 21:00:00'),
(4, 4, 'EM_PREPARO', 32.50, '2025-11-23 18:40:00'),
(5, 5, 'ENTREGUE', 36.00, '2025-11-24 12:20:00');

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(1, 1, 1, 32.00),
(1, 2, 1, 16.00),
(2, 3, 1, 48.00),
(3, 4, 1, 39.00),
(4, 5, 2, 14.00),
(5, 6, 1, 29.00);

INSERT INTO avaliacoes (id_pedido, nota, comentario) VALUES
(1, 5, 'Lanche quente e entrega rapida.'),
(2, 5, 'Pizza excelente.'),
(3, 4, 'Muito bom.'),
(4, 3, 'Demorou um pouco.'),
(5, 5, 'Comida fresca e bem embalada.');

-- Consulta 1: Pedidos entregues com cliente e restaurante
SELECT p.id_pedido, u.nome AS cliente, r.nome AS restaurante, p.status, p.valor_total
FROM pedidos p
JOIN usuarios u ON u.id_usuario = p.id_usuario
JOIN restaurantes r ON r.id_restaurante = p.id_restaurante
WHERE p.status = 'ENTREGUE'
ORDER BY p.data_pedido DESC;

-- Consulta 2: Faturamento total por restaurante
SELECT r.nome AS restaurante, COUNT(p.id_pedido) AS total_pedidos, SUM(p.valor_total) AS faturamento
FROM restaurantes r
JOIN pedidos p ON p.id_restaurante = r.id_restaurante
WHERE p.status = 'ENTREGUE'
GROUP BY r.id_restaurante, r.nome
HAVING SUM(p.valor_total) >= 40.00
ORDER BY faturamento DESC;

-- Consulta 3: Média de avaliações por restaurante
SELECT r.nome AS restaurante, ROUND(AVG(a.nota), 2) AS media_nota
FROM restaurantes r
JOIN pedidos p ON p.id_restaurante = r.id_restaurante
JOIN avaliacoes a ON a.id_pedido = p.id_pedido
GROUP BY r.id_restaurante, r.nome
ORDER BY media_nota DESC;

-- Consulta 4: Produtos mais vendidos
SELECT pr.nome AS produto, SUM(ip.quantidade) AS unidades_vendidas
FROM itens_pedido ip
JOIN produtos pr ON pr.id_produto = ip.id_produto
GROUP BY pr.id_produto, pr.nome
HAVING SUM(ip.quantidade) >= 1
ORDER BY unidades_vendidas DESC;

-- Consulta 5: Total gasto por cliente
SELECT u.nome AS cliente, COUNT(p.id_pedido) AS qtd_pedidos, COALESCE(SUM(p.valor_total), 0) AS total_gasto
FROM usuarios u
LEFT JOIN pedidos p ON p.id_usuario = u.id_usuario
GROUP BY u.id_usuario, u.nome
ORDER BY total_gasto DESC;

-- VIEW: Resumo detalhado dos pedidos não cancelados
CREATE OR REPLACE VIEW vw_resumo_pedidos_detalhado AS
SELECT
    p.id_pedido,
    p.data_pedido,
    p.status,
    u.nome AS nome_cliente,
    r.nome AS nome_restaurante,
    COUNT(ip.id_item_pedido) AS tipos_de_itens,
    SUM(ip.quantidade) AS total_unidades,
    p.valor_total
FROM pedidos p
JOIN usuarios u ON u.id_usuario = p.id_usuario
JOIN restaurantes r ON r.id_restaurante = p.id_restaurante
JOIN itens_pedido ip ON ip.id_pedido = p.id_pedido
WHERE p.status <> 'CANCELADO'
GROUP BY p.id_pedido, p.data_pedido, p.status, u.nome, r.nome, p.valor_total
HAVING COUNT(ip.id_item_pedido) >= 1
ORDER BY p.data_pedido DESC;

SELECT * FROM vw_resumo_pedidos_detalhado;
