CREATE TABLE IF NOT EXISTS db_test.stage_ref_product_category (
  category_id BIGINT NOT NULL,
  product_id BIGINT NOT NULL
);
TRUNCATE TABLE db_test.stage_ref_product_category;
\copy db_test.stage_ref_product_category (category_id, product_id) FROM '/tmp/category_links.csv' WITH (FORMAT csv)
SELECT COUNT(*) AS staged_links FROM db_test.stage_ref_product_category;
