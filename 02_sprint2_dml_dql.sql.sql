USE db_techmart;

INSERT INTO regioes (id_regiao, nome_regiao) VALUES
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

INSERT INTO filiais (id_filial, nome_filial, cidade, id_regiao) VALUES
(10, 'TechMart SP Paulista', 'São Paulo', 1),
(20, 'TechMart RJ Copacabana', 'Rio De Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', 'Recife', 3);

INSERT INTO departamentos ( id_departamentos, nome_departamento) VALUES
(2, 'TI & Inovação'),
(3, 'Comercial & Vendas'),
(4, 'Recursos Humanos'),
(5, 'Logísticas & Suprimentos');

INSERT INTO colaboradores ( id_colaborador, nome_completo, email_corporativo, cargo, salario_mensal, id_filial, id_departamentos, id_supervisor) VALUES
(1, 'Fernando Silva', 'fernado@techmart.com', 'Diretor geral', 12000.00, 10, 2, NULL),
(2, 'Roberto Costa', 'roberto@techmart.com', 'Líder TI', 8500.00, 10, 2, 1),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5800.00, 10, 2, 2),
(4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4200.00, 10, 3, 1),
(5, 'Camila Rocha', 'camila@techmart.com', 'Gerente Regional', 9000.00, 20, 3, 1),
(6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendendor Pleno', 3400.00, 20, 3, 5),
(7, 'Patricia Melo', 'patricia@techmart.com', 'Analista de RH', 4600.00, 30, 4, 5),
(8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2100.00, 40, NULL, 3);


INSERT INTO clientes ( id_cliente, nome_completo, documento, tipo_pessoa, cidade) VALUES
(101, 'Alpha Tech Solutions SA', 11.222.333/0001-01, 'PJ', 'São Paulo'),
(102, ' Ana Beatriz Nogueira ', 123.456.789-00, 'PF', 'São Paulo'),
(103, 'Carlos Eduardo Lopes', 234.567.890-11, 'PF', 'Rio de Janeiro'),
(104, ' SulVarejo Comércio LTDA', 44.555.666/0001-99, 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', 345.678.901-22, 'PF', 'Belo Horizonte'),
(106,  'Nordeste Digital ME', 77.888.999/0001-55, 'PJ', 'Recife');


INSERT INTO categorias ( id_categoria, nome_categoria) VALUES
(1, 'Hardwarw & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, ' Mobiliário Corporativo');

INSERT INTO produtos ( id_produto, nome_produto, preco_unitario, estoque, id_categoria) VALUES
(1001, 'Notebook Pro Workstantion', 6000.00, '20 unidades em estoque', 1),
(1002, 'SSD NVMe 1TB Ultra', 500.00, '40 unidades em estoque', 1),
(1003, 'Mouse Vertical Ergonômico', 200.00, '60 unidades em estoque', 2),
(1004, 'Teclado Mecânico RGB', 400.00, '35 unidades em estoque', 2),
(1005, 'Swicth Gigabit 24 Portas', 1500.00, '12 unidades em estqoue', 3),
(1006, 'Roteador Wi-Fi 6 Mesh', 800.00, '25 unidades em estoque'),
( NULL, 4);

INSERT INTO pedidos (id_pedido, data_pedido, valor_total, id_cliente, id_filial, id_colaborador) VALUES
(5001, '2026-10-01', 13000.00, 101, 10, 4),
(5002, '2026-10-03', 600.00, 102, 10, 4),
(5003, '2026-10-05', 3000.00, 103, 20, 6),
(5004, '2026-10-10', 1600.00, 104, 30, 7),
(5005, '2026-10-12', 1500.00, 101, 10, 4),
(5006, '2026-10-15', 400.00, NULL, 20, 6);

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(5001, 1001, 2, 6000.00),
(5001, 1002, 2, 500.00),
(5002, 1003, 1, 200.00),
(5002, 1004, 1, 400.00),
(5003, 1005, 2, 1500.00),
(5004, 1006, 2, 800.00),
(5005, 1002, 3, 500.00),
(5006, 1003, 2, 200.00);
