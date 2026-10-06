#!/usr/bin/env bash
# Splits sql/extracts.sql on the "-- @name" markers and saves each result to tableau/<name>.csv
# Needs the olist database from the olist-ecommerce-sql repo.
set -e
export PGHOST=${PGHOST:-localhost} PGUSER=${PGUSER:-postgres} PGPASSWORD=${PGPASSWORD:-postgres}
DB=${PGDATABASE:-olist}
mkdir -p tableau
awk '/^-- @/{name=$2; sub("@","",name); sub(":","",name); next} name{print > ("/tmp/extract_" name ".sql")}' sql/extracts.sql
for f in /tmp/extract_*.sql; do
  n=$(basename "$f" .sql); n=${n#extract_}
  psql -d "$DB" -q -v ON_ERROR_STOP=1 --csv -c "SET search_path TO olist;" -f "$f" | sed '/^SET$/d' > "tableau/$n.csv"
  echo "tableau/$n.csv  $(($(wc -l < tableau/$n.csv) - 1)) rows"
  rm "$f"
done
