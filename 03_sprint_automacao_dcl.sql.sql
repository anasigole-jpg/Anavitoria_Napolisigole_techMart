USE db_techmart;

DROP PROCEDURE IF EXISTS sp_aplicar_desconto_categoria;


-- Campanha Promocional Automatizada --
DELIMITER //

CREATE PROCEDURE sp_aplicar_desconto_categoria(
    IN p_id_categoria INT,
    IN p_percentual_desconto DECIMAL(5,2)
)
BEGIN
    DECLARE v_qtd_afetada INT DEFAULT 0;

    -- Trava de segurança: bloqueia <= 0 ou > 50%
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

-- Teste --
CALL sp_aplicar_desconto_categoria(2,10);

SELECT * FROM log_auditoria_operacoes;


-- Baixa de Prateleira e Atualização da Conta (Logo após registrar o item vendido --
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

SELECT 
    id_cliente,
    nome_completo,
    cidade,
    fn_classificar_fidelidade_cliente(id_cliente) AS selo_fidelidade
FROM clientes;


DELIMITER //


-- Devolução de Mercadoria (Quando um item é removido do pedido) --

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

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) 
VALUES (5002, 1003, 2, 0);

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) 
VALUES (5002, 1003, 999, 200.00);

DELETE FROM itens_pedido WHERE id_pedido = 5002 AND id_produto = 1003;

SELECT * FROM log_auditoria_operacoes;

-- Perfis de Acesso e Segurança da Informação --

-- Gerente Comercial --
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';

GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';

GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';

GRANT UPDATE ON db_techmart.produtos TO 'gerente_comercial'@'localhost';

GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';


-- Operador de caixa --

CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';

GRANT SELECT ON db_techmart.produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.clientes TO 'operador_pdv'@'localhost';

GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedido TO 'operador_pdv'@'localhost';


-- Ajuste de auditoria 

REVOKE UPDATE ON db_techmart.produtos FROM 'gerente_comercial'@'localhost';
FLUSH PRIVILEGES;

-- teste
SHOW GRANTS FOR 'admin_dba'@'localhost';
SHOW GRANTS FOR 'gerente_comercial'@'localhost';
SHOW GRANTS FOR 'operador_pdv'@'localhost';







