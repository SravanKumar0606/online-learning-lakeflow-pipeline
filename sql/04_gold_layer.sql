CREATE OR REFRESH MATERIALIZED VIEW gold_monthly_enrollments AS
SELECT
  DATE_TRUNC('MONTH', enrollment_date)                                  AS enrollment_month,
  COUNT(*)                                                              AS enrollments,
  COUNT(DISTINCT learner_email)                                         AS unique_learners,
  SUM(price_paid)                                                       AS revenue,
  SUM(discount_amount)                                                  AS total_discount,
  SUM(CASE WHEN learner_status = 'Completed' THEN 1 ELSE 0 END)         AS completions,
  SUM(hours_watched)                                                    AS hours_watched
FROM silver_enrollments_clean
GROUP BY DATE_TRUNC('MONTH', enrollment_date);

CREATE OR REFRESH MATERIALIZED VIEW gold_category_summary AS
SELECT
  category,
  COUNT(*)                                                              AS enrollments,
  SUM(price_paid)                                                       AS revenue,
  SUM(CASE WHEN learner_status = 'Completed'   THEN 1 ELSE 0 END)       AS completed,
  SUM(CASE WHEN learner_status = 'In Progress' THEN 1 ELSE 0 END)       AS in_progress,
  SUM(CASE WHEN learner_status = 'Not Started' THEN 1 ELSE 0 END)       AS not_started,
  ROUND(
    SUM(CASE WHEN learner_status = 'Completed' THEN 1 ELSE 0 END) * 100.0
    / NULLIF(COUNT(*), 0),
    2
  )                                                                     AS completion_rate_pct,
  ROUND(AVG(progress_pct), 2)                                           AS avg_progress_pct
FROM silver_enrollments_clean
GROUP BY category;

CREATE OR REFRESH MATERIALIZED VIEW gold_course_summary AS
SELECT
  category,
  course_name,
  course_level,
  instructor_name,
  COUNT(*)                                                              AS enrollments,
  SUM(price_paid)                                                       AS revenue,
  ROUND(
    SUM(CASE WHEN learner_status = 'Completed' THEN 1 ELSE 0 END) * 100.0
    / NULLIF(COUNT(*), 0),
    2
  )                                                                     AS completion_rate_pct,
  ROUND(AVG(course_rating), 2)                                          AS avg_rating,
  SUM(hours_watched)                                                    AS hours_watched
FROM silver_enrollments_clean
GROUP BY category, course_name, course_level, instructor_name;

CREATE OR REFRESH MATERIALIZED VIEW gold_channel_summary AS
SELECT
  enrollment_channel,
  COUNT(*)                                                              AS enrollments,
  SUM(price_paid)                                                       AS revenue,
  ROUND(
    SUM(CASE WHEN learner_status = 'Completed' THEN 1 ELSE 0 END) * 100.0
    / NULLIF(COUNT(*), 0),
    2
  )                                                                     AS completion_rate_pct
FROM silver_enrollments_clean
GROUP BY enrollment_channel;
