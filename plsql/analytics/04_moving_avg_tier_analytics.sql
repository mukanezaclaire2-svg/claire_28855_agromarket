/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 04_moving_avg_tier_analytics.sql (Moving Average & Quartile Tiers)
 */
SELECT i.item_name,
       e.element_name,
       u.unit_name,
       y.year_value,
       o.value,
       ROUND(
         AVG(o.value) OVER (
           PARTITION BY i.item_name, e.element_name, u.unit_name
           ORDER BY y.year_value
           ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
         ),
         2
       ) AS moving_2yr_avg,
       ROUND(
         AVG(o.value) OVER (
           PARTITION BY y.year_value, e.element_name, u.unit_name
         ),
         2
       ) AS cohort_avg_value,
       NTILE(4) OVER (
         PARTITION BY y.year_value, e.element_name, u.unit_name
         ORDER BY o.value DESC
       ) AS performance_quartile
FROM   observation o
JOIN   country     c ON c.country_id = o.country_id
JOIN   item        i ON i.item_id    = o.item_id
JOIN   element     e ON e.element_id = o.element_id
JOIN   unit        u ON u.unit_id    = o.unit_id
JOIN   year        y ON y.year_id    = o.year_id
WHERE  UPPER(TRIM(c.country_name)) = 'RWANDA'
ORDER  BY y.year_value DESC, e.element_name, u.unit_name, performance_quartile, o.value DESC;