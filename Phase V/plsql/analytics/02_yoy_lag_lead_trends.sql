/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 02_yoy_lag_lead_trends.sql (LAG / LEAD Trend Analytics)
 */
SELECT i.item_name,
       e.element_name,
       u.unit_name,
       y.year_value,
       o.value AS current_value,
       LAG(o.value) OVER (
         PARTITION BY i.item_name, e.element_name, u.unit_name
         ORDER BY y.year_value
       ) AS prev_year_value,
       LEAD(o.value) OVER (
         PARTITION BY i.item_name, e.element_name, u.unit_name
         ORDER BY y.year_value
       ) AS next_year_value,
       ROUND(
         o.value - LAG(o.value) OVER (
           PARTITION BY i.item_name, e.element_name, u.unit_name
           ORDER BY y.year_value
         ),
         2
       ) AS abs_change_from_prev,
       CASE
         WHEN LAG(o.value) OVER (
           PARTITION BY i.item_name, e.element_name, u.unit_name
           ORDER BY y.year_value
         ) IS NULL OR LAG(o.value) OVER (
           PARTITION BY i.item_name, e.element_name, u.unit_name
           ORDER BY y.year_value
         ) = 0 THEN NULL
         ELSE ROUND(
           ((o.value - LAG(o.value) OVER (
             PARTITION BY i.item_name, e.element_name, u.unit_name
             ORDER BY y.year_value
           )) / LAG(o.value) OVER (
             PARTITION BY i.item_name, e.element_name, u.unit_name
             ORDER BY y.year_value
           )) * 100,
           2
         )
       END AS pct_growth_from_prev
FROM   observation o
JOIN   country     c ON c.country_id = o.country_id
JOIN   item        i ON i.item_id    = o.item_id
JOIN   element     e ON e.element_id = o.element_id
JOIN   unit        u ON u.unit_id    = o.unit_id
JOIN   year        y ON y.year_id    = o.year_id
WHERE  UPPER(TRIM(c.country_name)) = 'RWANDA'
ORDER  BY i.item_name, e.element_name, u.unit_name, y.year_value;