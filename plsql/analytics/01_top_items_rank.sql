/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 01_top_items_rank.sql (Window Ranking Analytics)
 */
WITH ranked_obs AS (
  SELECT y.year_value,
         e.element_name,
         u.unit_name,
         i.item_name,
         o.value,
         DENSE_RANK() OVER (
           PARTITION BY y.year_value, e.element_name, u.unit_name
           ORDER BY o.value DESC
         ) AS dense_rank_val,
         RANK() OVER (
           PARTITION BY y.year_value, e.element_name, u.unit_name
           ORDER BY o.value DESC
         ) AS rank_val
  FROM   observation o
  JOIN   country     c ON c.country_id = o.country_id
  JOIN   item        i ON i.item_id    = o.item_id
  JOIN   element     e ON e.element_id = o.element_id
  JOIN   unit        u ON u.unit_id    = o.unit_id
  JOIN   year        y ON y.year_id    = o.year_id
  WHERE  UPPER(TRIM(c.country_name)) = 'RWANDA'
)
SELECT year_value,
       element_name,
       unit_name,
       item_name,
       value,
       dense_rank_val,
       rank_val
FROM   ranked_obs
WHERE  dense_rank_val <= 5
ORDER  BY year_value DESC, element_name, unit_name, dense_rank_val, item_name;