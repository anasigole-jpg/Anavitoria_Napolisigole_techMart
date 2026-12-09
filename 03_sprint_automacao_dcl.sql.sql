USE db_techmart;

-- Limpeza preventiva para evitar erro caso já existam
DROP PROCEDURE IF EXISTS sp_aplicar_desconto_categoria;
DROP FUNCTION IF EXISTS fn_classificar_fidelidade_cliente;
DROP TRIGGER IF EXISTS trg_itens_pedido_before_insert;
DROP TRIGGER IF EXISTS trg_itens_pedido_after_insert;
DROP TRIGGER IF EXISTS trg_itens_pedido_after_delete;


-- 1. Campanha Promocional Automatizada
DELIMITER //
CREATE PROCEDURE sp_aplicar_desconto_categoria(
    IN p_id_categoria INT,
    IN p_percentual_desconto DECIMAL(5,2)
)
BEGIN
    DECLARE v_qtd_afetada INT DEFAULT 0;

    IF p_percentual_desconto <= 0 OR p_percentual_desconto > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro de segurança: O percentual de desconto deve ser maior que 0% e no máximo 50%.';
    END IF;

    UPDATE produtos
    SET preco_unitario = preco_unitario - (preco_unitario * (p_percentual_desconto / 100))
    WHERE id_categoria = p_id_categoria;

    SET v_qtd_afetada = ROW_COUNT();

    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_banco)
    VALUES (
        'DESCONTO_CATEGORIA',
        CONCAT('Desconto de ', p_percentual_desconto, '% aplicado na categoria ', p_id_categoria, '. Produtos remarcados: ', v_qtd_afetada),
        CURRENT_USER()
    );
END //
DELIMITER ;

-- 2. Classificador Automático de Clientes
DELIMITER //
CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT)
RETURNS VARCHAR(30)
READS SQL DATA
BEGIN
    DECLARE v_total_gasto DECIMAL(10,2);
    DECLARE v_selo VARCHAR(30);

    SELECT COALESCE(SUM(valor_total), 0.00)
    INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente;
    
    IF v_total_gasto > 10000.00 THEN
        SET v_selo = 'DIAMANTE';
    ELSEIF v_total_gasto >= 2000.00 THEN
        SET v_selo = 'OURO';
    ELSEIF v_total_gasto >= 1.00 THEN
        SET v_selo = 'PRATA';
    ELSE
        SET v_selo = 'PROSPECT (SEM COMPRAS)';
    END IF;

    RETURN v_selo;
END //
DELIMITER ;


-- 1. Barreira Contra Furo de Estoque & Preenchimento Automático de Preço (BEFORE INSERT)
DELIMITER //
CREATE TRIGGER trg_itens_pedido_before_insert
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_oficial DECIMAL(10,2);

    SELECT estoque, preco_unitario 
    INTO v_estoque_atual, v_preco_oficial
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    -- Bloqueia venda se estoque for insuficiente
    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro de Estoque: Quantidade solicitada excede o saldo disponível na prateleira.';
    END IF;

    -- Preenche com o preço oficial se vier 0 ou NULL
    IF NEW.preco_unitario IS NULL OR NEW.preco_unitario <= 0 THEN
        SET NEW.preco_unitario = v_preco_oficial;
    END IF;
END //
DELIMITER ;

-- 2. Baixa de Prateleira e Atualização da Conta (AFTER INSERT)
DELIMITER //
CREATE TRIGGER trg_itens_pedido_after_insert
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    UPDATE pedidos
    SET valor_total = COALESCE(valor_total, 0.00) + (NEW.quantidade * NEW.preco_unitario)
    WHERE id_pedido = NEW.id_pedido;

    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_banco)
    VALUES (
        'VENDA_ITEM',
        CONCAT('Pedido #', NEW.id_pedido, ': Baixa de ', NEW.quantidade, ' un. do produto ID ', NEW.id_produto),
        CURRENT_USER()
    );
END //
DELIMITER ;

-- 3. Devolução de Mercadoria (AFTER DELETE)
DELIMITER //
CREATE TRIGGER trg_itens_pedido_after_delete
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

    UPDATE pedidos
    SET valor_total = GREATEST(0.00, COALESCE(valor_total, 0.00) - (OLD.quantidade * OLD.preco_unitario))
    WHERE id_pedido = OLD.id_pedido;

    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_banco)
    VALUES (
        'ESTORNO_ITEM',
        CONCAT('Pedido #', OLD.id_pedido, ': Devolução de ', OLD.quantidade, ' un. do produto ID ', OLD.id_produto),
        CURRENT_USER()
    );
END //
DELIMITER ;


DROP USER IF EXISTS 'admin_dba'@'localhost';
DROP USER IF EXISTS 'gerente_comercial'@'localhost';
DROP USER IF EXISTS 'operador_pdv'@'localhost';

-- 1. Administrador do Banco
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

-- 2. Gerente Comercial
CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT UPDATE ON db_techmart.produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

-- 3. Operador de Caixa
CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';
GRANT SELECT ON db_techmart.produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedido TO 'operador_pdv'@'localhost';

-- 4. Ajuste de Auditoria (Remove UPDATE direto na tabela produtos do gerente)
REVOKE UPDATE ON db_techmart.produtos FROM 'gerente_comercial'@'localhost';
FLUSH PRIVILEGES;
