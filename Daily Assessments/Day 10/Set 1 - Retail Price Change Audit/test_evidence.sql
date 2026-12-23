-- Day 10 Set 1: Test evidence for retail price triggers

USE Day10RetailPriceAuditDB;
GO

-- 1. Single-row valid price update
UPDATE dbo.vw_product_price_edit
SET selling_price = 849.00
WHERE product_id = 1;
GO

-- 2. Single-row below-cost attempt (cost_price = 1800.00)
UPDATE dbo.vw_product_price_edit
SET selling_price = 1500.00
WHERE product_id = 2;
GO

-- 3. Multi-row mixed update: product 3 valid, product 4 below cost (500.00), product 5 valid
UPDATE dbo.vw_product_price_edit
SET selling_price = CASE product_id
    WHEN 3 THEN 1299.00
    WHEN 4 THEN 400.00
    WHEN 5 THEN 2099.00
END
WHERE product_id IN (3, 4, 5);
GO

-- 4. Non-price update should not add a row to price_audit
UPDATE dbo.vw_product_price_edit
SET product_name = N'Webcam Full HD'
WHERE product_id = 5;
GO

SELECT * FROM dbo.product_price ORDER BY product_id;
SELECT * FROM dbo.price_audit ORDER BY audit_id;
SELECT * FROM dbo.rejected_price_changes ORDER BY rejection_id;
GO
