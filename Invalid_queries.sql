SELECT *
FROM FLOWFILE
WHERE NOT (
  TRIM(id) IS NOT NULL
  AND CAST(id AS INTEGER) IS NOT NULL
  AND TRIM(username) IS NOT NULL
  AND TRIM(username) <> ''
  AND TRIM(password) IS NOT NULL
  AND CHAR_LENGTH(TRIM(password)) >= 8
  AND TRIM(age) IS NOT NULL
  AND CAST(age AS INTEGER) BETWEEN 13 AND 120
  AND TRIM(email) IS NOT NULL
  AND TRIM(email) <> ''
  AND TRIM(email) LIKE '%@%'
  AND TRIM(email) NOT LIKE '%@@%'
  AND TRIM(email) NOT LIKE '@%'
  AND TRIM(email) NOT LIKE '%@'
  AND TRIM(country) IN ('FR','US','DE','ES','IT')
  AND TRIM(address) IS NOT NULL
  AND TRIM(address) <> ''
  AND TRIM(phone) IS NOT NULL
  AND TRIM(phone) <> ''
  AND CHAR_LENGTH(TRIM(phone)) >= 10
  AND (
    TRIM(phone) LIKE '+%' OR
    TRIM(phone) LIKE '0%' OR TRIM(phone) LIKE '1%' OR TRIM(phone) LIKE '2%' OR TRIM(phone) LIKE '3%' OR TRIM(phone) LIKE '4%' OR
    TRIM(phone) LIKE '5%' OR TRIM(phone) LIKE '6%' OR TRIM(phone) LIKE '7%' OR TRIM(phone) LIKE '8%' OR TRIM(phone) LIKE '9%'
  )
)
