-- Day 9 Set 1: Transactional order placement procedure and helper functions

USE Day9RetailFulfilmentDB;
GO

-- Scalar function applying 18% GST to an order's line-item subtotal.
CREATE OR ALTER FUNCTION dbo.fn_OrderTotalWithTax (@OrderId INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Subtotal DECIMAL(12,2);

    SELECT @Subtotal = ISNULL(SUM(qty * unit_price), 0)
    FROM dbo.order_items
    WHERE order_id = @OrderId;

    RETURN CAST(ROUND(@Subtotal * 1.18, 2) AS DECIMAL(12,2));
END;
GO

-- Inline TVF returning all orders for a customer with subtotal and tax-inclusive total.
CREATE OR ALTER FUNCTION dbo.fn_CustomerOrders (@CustomerId INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        o.order_id,
        o.order_date,
        o.status,
        COUNT(oi.item_id) AS item_lines,
        CAST(ISNULL(SUM(oi.qty * oi.unit_price), 0) AS DECIMAL(12,2)) AS subtotal,
        CAST(ROUND(ISNULL(SUM(oi.qty * oi.unit_price), 0) * 1.18, 2) AS DECIMAL(12,2)) AS total_with_tax
    FROM dbo.orders o
    LEFT JOIN dbo.order_items oi ON oi.order_id = o.order_id
    WHERE o.customer_id = @CustomerId
    GROUP BY o.order_id, o.order_date, o.status
);
GO

CREATE OR ALTER PROCEDURE dbo.usp_PlaceOrder
    @CustomerId INT,
    @ProductId  INT,
    @Qty        INT,
    @Notes      NVARCHAR(200) = NULL,
    @NewOrderId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @NewOrderId = NULL;

    IF @Qty IS NULL OR @Qty <= 0
    BEGIN
        THROW 50001, 'Order quantity must be greater than zero.', 1;
    END;

    BEGIN TRY
        BEGIN TRAN;

        IF NOT EXISTS (SELECT 1 FROM dbo.customers WHERE customer_id = @CustomerId)
            THROW 50002, 'Customer not found.', 1;

        DECLARE @CurrentStock INT;
        DECLARE @UnitPrice DECIMAL(10,2);

        SELECT
            @CurrentStock = stock_qty,
            @UnitPrice    = unit_price
        FROM dbo.products WITH (UPDLOCK, ROWLOCK)
        WHERE product_id = @ProductId;

        IF @UnitPrice IS NULL
            THROW 50003, 'Product not found.', 1;

        IF @CurrentStock < @Qty
            THROW 50004, 'Insufficient stock for requested quantity.', 1;

        INSERT INTO dbo.orders (customer_id, order_date, status, notes)
        VALUES (@CustomerId, CAST(GETDATE() AS DATE), 'Pending', @Notes);

        SET @NewOrderId = CAST(SCOPE_IDENTITY() AS INT);

        INSERT INTO dbo.order_items (order_id, product_id, qty, unit_price)
        VALUES (@NewOrderId, @ProductId, @Qty, @UnitPrice);

        UPDATE dbo.products
        SET stock_qty = stock_qty - @Qty
        WHERE product_id = @ProductId;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        SET @NewOrderId = NULL;
        THROW;
    END CATCH;
END;
GO

-- Test 1: Valid order
PRINT '--- Valid usp_PlaceOrder test ---';
DECLARE @OrderId1 INT;
EXEC dbo.usp_PlaceOrder
    @CustomerId = 1,
    @ProductId  = 1,
    @Qty        = 3,
    @Notes      = N'Placed via usp_PlaceOrder',
    @NewOrderId = @OrderId1 OUTPUT;

SELECT
    @OrderId1 AS new_order_id,
    dbo.fn_OrderTotalWithTax(@OrderId1) AS total_with_tax;
SELECT product_id, product_name, stock_qty FROM dbo.products WHERE product_id = 1;

-- Test 2: Insufficient stock triggers rollback
PRINT '--- Insufficient stock rollback test ---';
DECLARE @StockBefore INT = (SELECT stock_qty FROM dbo.products WHERE product_id = 5);
DECLARE @OrderId2 INT;

BEGIN TRY
    EXEC dbo.usp_PlaceOrder
        @CustomerId = 2,
        @ProductId  = 5,
        @Qty        = 99,
        @Notes      = N'Should roll back',
        @NewOrderId = @OrderId2 OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'Expected rollback error: ' + ERROR_MESSAGE();
END CATCH;

SELECT
    @StockBefore AS stock_before,
    stock_qty    AS stock_after,
    @OrderId2    AS new_order_id_should_be_null
FROM dbo.products
WHERE product_id = 5;

-- Calling scalar function and inline TVF
PRINT '--- Scalar fn_OrderTotalWithTax ---';
SELECT
    order_id,
    status,
    dbo.fn_OrderTotalWithTax(order_id) AS total_with_tax
FROM dbo.orders
ORDER BY order_id;

PRINT '--- Inline TVF fn_CustomerOrders(1) ---';
SELECT * FROM dbo.fn_CustomerOrders(1) ORDER BY order_id;
GO
