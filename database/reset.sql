-- Devolve a demo ao estado inicial, com pedidos dos últimos 90 dias. Tudo em uma transação.
BEGIN;
SELECT setseed(0.42);
TRUNCATE "ItensPedido", "Pedidos", "Produtos", "Clientes" RESTART IDENTITY;

INSERT INTO "Clientes" ("Nome", "Email") VALUES
    ('Ana Souza', 'ana.souza@exemplo.com'),
    ('Bruno Lima', 'bruno.lima@exemplo.com'),
    ('Carla Mendes', 'carla.mendes@exemplo.com'),
    ('Diego Ferreira', 'diego.ferreira@exemplo.com'),
    ('Elisa Rocha', 'elisa.rocha@exemplo.com'),
    ('Felipe Andrade', 'felipe.andrade@exemplo.com'),
    ('Gabriela Nunes', 'gabriela.nunes@exemplo.com'),
    ('Henrique Castro', 'henrique.castro@exemplo.com');

INSERT INTO "Produtos" ("Nome", "Preco", "Estoque") VALUES
    ('Notebook 14"', 4299.90, 25),
    ('Monitor 27" 4K', 2199.00, 40),
    ('Teclado mecânico', 459.90, 120),
    ('Mouse sem fio', 129.90, 200),
    ('Headset USB', 349.00, 80),
    ('Webcam Full HD', 289.90, 60),
    ('Cadeira ergonômica', 1899.00, 15),
    ('SSD NVMe 1TB', 549.90, 70);

INSERT INTO "Pedidos" ("ClienteId", "DataPedido")
SELECT 1 + n % 8, now() - n * interval '30 hours'
FROM generate_series(1, 70) AS n;

-- Dois produtos diferentes por pedido.
INSERT INTO "ItensPedido" ("PedidoId", "ProdutoId", "Quantidade", "PrecoUnitario")
SELECT p."Id", pr."Id", 1 + floor(random() * 3)::int, pr."Preco"
FROM "Pedidos" p
JOIN "Produtos" pr ON pr."Id" IN (1 + p."Id" % 8, 1 + (p."Id" + 3) % 8);
COMMIT;
