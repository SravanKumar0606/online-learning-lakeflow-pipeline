CREATE OR REFRESH MATERIALIZED VIEW silver_enrollments_clean (
  CONSTRAINT valid_progress EXPECT (progress_pct BETWEEN 0 AND 100) ON VIOLATION DROP ROW,
  CONSTRAINT valid_price    EXPECT (price_paid >= 0)                ON VIOLATION DROP ROW
) AS
WITH standardized AS (
  SELECT
    TRIM(enrollment_id)                                  AS enrollment_id,
    NULLIF(TRIM(learner_id), '')                         AS learner_id,
    LOWER(TRIM(learner_email))                           AS learner_email,
    COALESCE(NULLIF(INITCAP(TRIM(learner_city)), ''), 'Unknown') AS learner_city,
    TRIM(age_group)                                      AS age_group,
    TRIM(course_id)                                      AS course_id,
    TRIM(course_name)                                    AS course_name,
    COALESCE(NULLIF(INITCAP(TRIM(category)), ''), 'Unknown') AS category,
    INITCAP(TRIM(course_level))                          AS course_level,
    INITCAP(TRIM(instructor_name))                       AS instructor_name,
    CAST(enrollment_date AS DATE)                        AS enrollment_date,
    INITCAP(TRIM(enrollment_channel))                    AS enrollment_channel,
    TRIM(payment_method)                                 AS payment_method,
    CAST(list_price AS DOUBLE)                           AS list_price,
    CAST(discount_amount AS DOUBLE)                      AS discount_amount,
    COALESCE(
      CAST(price_paid AS DOUBLE),
      CAST(list_price AS DOUBLE) - CAST(discount_amount AS DOUBLE)
    )                                                    AS price_paid,
    CAST(progress_pct AS DOUBLE)                         AS progress_pct,
    CAST(hours_watched AS DOUBLE)                        AS hours_watched,
    CAST(course_rating AS DOUBLE)                        AS course_rating,
    INITCAP(TRIM(certificate_issued))                    AS certificate_issued,
    source_file,
    loaded_at
  FROM bronze_course_enrollments
),
deduped AS (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY enrollment_id
           ORDER BY enrollment_date DESC, loaded_at DESC
         ) AS rn
  FROM standardized
)
SELECT
  enrollment_id,
  learner_id,
  learner_email,
  learner_city,
  age_group,
  course_id,
  course_name,
  category,
  course_level,
  instructor_name,
  enrollment_date,
  enrollment_channel,
  payment_method,
  list_price,
  discount_amount,
  price_paid,
  progress_pct,
  hours_watched,
  course_rating,
  certificate_issued,
  source_file,
  loaded_at,
  CASE
    WHEN progress_pct = 100 THEN 'Completed'
    WHEN progress_pct > 0   THEN 'In Progress'
    ELSE 'Not Started'
  END AS learner_status
FROM deduped
WHERE rn = 1;



CREATE OR REFRESH MATERIALIZED VIEW silver_enrollments_rejected AS
SELECT *,
  CASE
    WHEN (progress_pct < 0 OR progress_pct > 100)
     AND COALESCE(price_paid, list_price - discount_amount) < 0
      THEN 'Progress is outside 0 to 100 and price paid is negative'
    WHEN progress_pct < 0 OR progress_pct > 100
      THEN 'Progress is outside 0 to 100'
    ELSE 'Price paid is negative'
  END AS reject_reason
FROM bronze_course_enrollments
WHERE progress_pct < 0
   OR progress_pct > 100
   OR COALESCE(price_paid, list_price - discount_amount) < 0;
