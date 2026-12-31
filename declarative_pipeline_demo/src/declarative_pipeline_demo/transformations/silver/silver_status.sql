----------------------------
-- creating silver streaming table for order status , 
-- this table will be used for order status and delivery information
---------------------------
CREATE OR REFRESH STREAMING TABLE databricks_demo_silver.orderstatus
(
    -- add contraint to ensure valid order status and warn if not
    CONSTRAINT valid_order_status
    EXPECT(
        status IN (
            'paid',
            'shipped',
            'delivered',
            'cancelled'
        )
    )
)
COMMENT "Order status and delivery information"
TBLPROPERTIES ("quality"="silver")
AS 
SELECT 
    delivery_event_id,
    order_id,
    status,
    updated_at as order_status_updated_at,
    tracking_number,
    carrier
FROM STREAM dev.databricks_demo_bronze.raw_deliverystatus