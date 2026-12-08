---Answer 6 - to generate the depth
---first block with depth level 1 is anchor block
---block with depth level + 1 is recursive
---replicate function is just repeating the spaces based on depth level just to give the visible highlight to the depth
WITH ctgryCTE AS (
    SELECT 
        category_id,
        category_name,
        1 AS depth_level,
        CAST(category_name AS VARCHAR(MAX)) AS category_path
    FROM dim_category
    WHERE parent_category_id IS NULL
    UNION ALL
    SELECT 
        main_ctgry.category_id,
        main_ctgry.category_name,
        cte.depth_level + 1,
        CAST(cte.category_path + ' -> ' + main_ctgry.category_name AS VARCHAR(MAX))
    FROM dim_category AS main_ctgry
    INNER JOIN ctgryCTE AS cte 
        ON main_ctgry.parent_category_id = cte.category_id
)
SELECT 
    category_id,
    REPLICATE('    ', depth_level - 1) + category_name AS category_name,
    depth_level,
    category_path
FROM ctgryCTE
ORDER BY category_path;
