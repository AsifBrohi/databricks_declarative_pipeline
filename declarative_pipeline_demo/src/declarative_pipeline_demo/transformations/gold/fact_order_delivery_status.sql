----------------------------
-- Creating gold accumulating snapshot fact for delivery status
-- 1 row per order with milestone timestamps and transit durations
---------------------------
CREATE OR REFRESH MATERIALIZED VIEW databricks_demo_gold.fact_delivery_status
(
    CONSTRAINT valid_order_sk EXPECT (order_sk IS NOT NULL)
)
COMMENT "Accumulating snapshot fact table tracking order payment, shipping, delivery, and cancellation milestones"
TBLPROPERTIES ("quality" = "gold")
AS
SELECT
    o.order_sk,
    o.order_bk,
    MAX_BY(os.tracking_number, order_status_updated_at) AS tracking_number,
    MAX_BY(os.carrier, order_status_updated_at) AS carrier,
    MAX_BY(os.status, order_status_updated_at) AS current_status,

    -- Milestone Timestamps
    MIN(CASE WHEN status = 'paid' THEN order_status_updated_at END) AS paid_ts,
    MIN(CASE WHEN status = 'shipped' THEN order_status_updated_at END) AS shipped_ts,
    MIN(CASE WHEN status = 'delivered' THEN order_status_updated_at END) AS delivered_ts,
    MIN(CASE WHEN status = 'cancelled' THEN order_status_updated_at END) AS cancelled_ts,

    -- Duration Metrics (in hours)
    ROUND(
        (unix_timestamp(MIN(CASE WHEN os.status = 'shipped' THEN order_status_updated_at END)) - 
         unix_timestamp(MIN(CASE WHEN os.status = 'paid' THEN order_status_updated_at END))) / 3600, 
        2
    ) AS hours_to_ship,

    ROUND(
        (unix_timestamp(MIN(CASE WHEN os.status = 'delivered' THEN order_status_updated_at END)) - 
         unix_timestamp(MIN(CASE WHEN os.status = 'shipped' THEN order_status_updated_at END))) / 3600, 
        2
    ) AS hours_in_transit,

    MAX(order_status_updated_at) AS last_updated_at
FROM databricks_demo_silver.orderstatus os
LEFT JOIN databricks_demo_gold.dim_orders o on o.order_bk=os.order_id

GROUP BY o.order_bk,o.order_sk;
