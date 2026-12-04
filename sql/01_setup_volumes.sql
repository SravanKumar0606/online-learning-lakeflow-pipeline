SELECT *
FROM read_files(
  '/Volumes/edtech_catalog/learning/raw_files/',
  format => 'csv',
  header => true
)
LIMIT 10;
