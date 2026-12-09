DROP DATABASE IF EXISTS db_techmart;
CREATE DATABASE db_techmart;
USE db_techmart;

-- TABELA REGIÕES --
CREATE TABLE IF NOT EXISTS regioes (
id_regiao INT PRIMARY KEY AUTO_INCREMENT,
nome_regiao VARCHAR(50) NOT NULL UNIQUE
);


 
 -- TABELA FILIAIS
CREATE TABLE IF NOT EXISTS filiais (
id_filial INT PRIMARY KEY AUTO_INCREMENT,
nome_filial VARCHAR (50) NOT NULL UNIQUE,
cidade VARCHAR (50) NOT NULL,
id_regiao INT NOT NULL,
CONSTRAINT fk_filial_regiao
FOREIGN KEY (id_regiao) REFERENCES regioes (id_regiao)
);

-- TABELA DEPARTAMENTOS
CREATE TABLE departamentos (
id_departamentos INT PRIMARY KEY AUTO_INCREMENT,
nome_departamento VARCHAR (50) NOT NULL UNIQUE
);


-- TABELA COLABORADORES
CREATE TABLE IF NOT EXISTS colaboradores  (
id_colaborador INT PRIMARY KEY AUTO_INCREMENT,
nome_completo VARCHAR (150) NOT NULL,
email_corporativo VARCHAR (150) NOT NULL UNIQUE,
cargo VARCHAR(100) NOT NULL,
salario_mensal DECIMAL (10,2) NOT NULL,
id_filial INT NOT NULL,
id_departamentos INT NULL,
id_supervisor INT NULL,

 CONSTRAINT fk_colaborador_filial 
  FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
        
CONSTRAINT fk_colaborador_departamentos
  FOREIGN KEY (id_departamentos) REFERENCES departamentos(id_departamentos),
        
CONSTRAINT fk_colaborador_supervisor 
 FOREIGN KEY (id_supervisor) REFERENCES colaboradores(id_colaborador)
);

-- TABELA CLIENTES
CREATE TABLE clientes (
id_cliente INT PRIMARY KEY AUTO_INCREMENT,
nome_completo VARCHAR (150) NOT NULL,
documento VARCHAR (50) NOT NULL UNIQUE,
tipo_pessoa ENUM ('PF', 'PJ') NOT NULL,
cidade VARCHAR (50) NOT NULL 
); 

-- TABELA CATEGORIA DE CATEGORIAS
CREATE TABLE categorias (
id_categoria INT PRIMARY KEY AUTO_INCREMENT,
nome_categoria VARCHAR (50) NOT NULL UNIQUE
);


-- TABELA PRODUTOS
CREATE TABLE IF NOT EXISTS produtos (
id_produto INT PRIMARY KEY AUTO_INCREMENT,
nome_produto VARCHAR(100) NOT NULL,
preco_unitario DECIMAL (10,2) NOT NULL,
estoque INT NOT NULL DEFAULT 0,
id_categoria INT NOT NULL, 
CONSTRAINT fk_produto_categoria
FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);



-- TABELA PEDIDOS
CREATE TABLE pedidos (
id_pedido INT PRIMARY KEY AUTO_INCREMENT,
data_compra DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
id_filial INT NOT NULL,
id_colaborador INT NOT NULL,
id_cliente INT NULL,
valor_total DECIMAL(10, 2) NOT NULL DEFAULT 0.00, 
    
CONSTRAINT fk_pedido_filial 
  FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
        
CONSTRAINT fk_pedido_colaborador 
 FOREIGN KEY (id_colaborador) REFERENCES colaboradores(id_colaborador),
        
CONSTRAINT fk_pedido_cliente 
 FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);


-- TABELA ITENS PEDIDOS
CREATE TABLE itens_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL, 
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    
CONSTRAINT fk_item_pedido 
 FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
        
CONSTRAINT fk_item_produto 
 FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);


-- TABELA AUDITORIA
CREATE TABLE log_auditoria_operacoes (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, 
    tipo_operacao VARCHAR(20) NOT NULL, 
    descricao TEXT NOT NULL,
    usuario_banco VARCHAR(100) NOT NULL
);




