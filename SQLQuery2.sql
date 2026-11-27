supply_chain_data

SELECT
    Price,
    Manufacturing_costs      AS manufacturing_costs,
    Shipping_costs           AS shipping_costs,
    Production_volumes       AS production_volumes,
    Manufacturing_lead_time  AS manufacturing_lead_time
INTO supply_chain_model
FROM supply_chain_data
WHERE
    Price IS NOT NULL
    AND Manufacturing_costs IS NOT NULL
    AND Shipping_costs IS NOT NULL
    AND Production_volumes IS NOT NULL
    AND Manufacturing_lead_time IS NOT NULL;

SELECT TOP 10 * FROM supply_chain_model;
SELECT COUNT(*) AS n
FROM supply_chain_model;