/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 03_cumulative_share_analytics.sql (Running Total & Share Analytics)
 */
SELECT i.item_name,
       e.element_name,
       u.unit_name,
       y.year_value,
       o.value,
       SUM(o.value) OVER (
         PARTITION BY i.item_name, e.element_name, u.unit_name
         ORDER BY y.year_value
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_value_by_item,
       SUM(o.value) OVER (
         PARTITION BY y.year_value, e.element_name, u.unit_name
       ) AS group_total_value,
       CASE
         WHEN SUM(o.value) OVER (
           PARTITION BY y.year_value, e.element_name, u.unit_name
         ) = 0 THEN NULL
         ELSE ROUND(
           (o.value / SUM(o.value) OVER (
             PARTITION BY y.year_value, e.element_name, u.unit_name
           )) * 100,
           2
         )
       END AS pct_share_of_group
FROM   observation o
JOIN   country     c ON c.country_id = o.country_id
JOIN   item        i ON i.item_id    = o.item_id
JOIN   element     e ON e.element_id = o.element_id
JOIN   unit        u ON u.unit_id    = o.unit_id
JOIN   year        y ON y.year_id    = o.year_id
WHERE  UPPER(TRIM(c.country_name)) = 'RWANDA'
ORDER  BY y.year_value DESC, e.element_name, u.unit_name, pct_share_of_group DESC NULLS LAST;