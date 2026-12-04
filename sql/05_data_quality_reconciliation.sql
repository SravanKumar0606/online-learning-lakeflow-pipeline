
CREATE OR REFRESH MATERIALIZED VIEW gold_data_quality AS
WITH bronze_metrics AS (
  SELECT
    COUNT(*)                                                              AS bronze_rows,
    COUNT(*) - COUNT(DISTINCT TRIM(enrollment_id))                        AS duplicate_rows,
    SUM(CASE WHEN progress_pct < 0 OR progress_pct > 100 THEN 1 ELSE 0 END) AS invalid_progress_rows,
    SUM(CASE WHEN COALESCE(price_paid, list_price - discount_amount) < 0 THEN 1 ELSE 0 END) AS negative_price_rows,
    SUM(CASE WHEN category IS NULL OR TRIM(category) = '' THEN 1 ELSE 0 END) AS missing_category_rows,
    SUM(CASE WHEN learner_city IS NULL OR TRIM(learner_city) = '' THEN 1 ELSE 0 END) AS missing_city_rows,
    SUM(CASE WHEN price_paid IS NULL THEN 1 ELSE 0 END)                  AS missing_price_rows,
    SUM(CASE WHEN learner_email <> LOWER(TRIM(learner_email)) THEN 1 ELSE 0 END) AS messy_email_rows,
    COUNT(DISTINCT learner_email)                                         AS learners_before_email_fix,
    COUNT(DISTINCT LOWER(TRIM(learner_email)))                            AS learners_after_email_fix
  FROM bronze_course_enrollments
),
silver_metrics AS (
  SELECT
    (SELECT COUNT(*) FROM silver_enrollments_clean)    AS clean_rows,
    (SELECT COUNT(*) FROM silver_enrollments_rejected) AS rejected_rows
)
SELECT
  b.bronze_rows,
  s.clean_rows,
  s.rejected_rows,
  b.duplicate_rows,
  b.invalid_progress_rows,
  b.negative_price_rows,
  b.missing_category_rows,
  b.missing_city_rows,
  b.missing_price_rows,
  b.messy_email_rows,
  b.learners_before_email_fix,
  b.learners_after_email_fix,
  (b.learners_before_email_fix - b.learners_after_email_fix) AS double_counted_learners,
  CASE
    WHEN b.bronze_rows = (s.clean_rows + s.rejected_rows + b.duplicate_rows) THEN 'Yes'
    ELSE 'No'
  END AS reconciliation_passed
FROM bronze_metrics b
CROSS JOIN silver_metrics s;
