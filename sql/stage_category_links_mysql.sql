CREATE TABLE IF NOT EXISTS db_test.stage_ref_product_category (
  category_id BIGINT NOT NULL,
  product_id BIGINT NOT NULL,
  KEY idx_stage_category (category_id),
  KEY idx_stage_product (product_id)
);
TRUNCATE TABLE db_test.stage_ref_product_category;
LOAD DATA LOCAL INFILE '/tmp/category_links.csv'
INTO TABLE db_test.stage_ref_product_category
FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n'
(category_id, product_id);
SELECT COUNT(*) AS staged_links FROM db_test.stage_ref_product_category;
