#!/bin/bash

usage() {
  echo "Usage: $0 ENVIRONMENT"
  echo
  echo "ENVIRONMENT should be: development|test|production"
}

ENV=$1

if [ -z "$ENV" ]; then
  usage
  exit 255
fi

set -x # turns on stacktrace mode which gives useful debug information

export RAILS_ENV=$ENV
rails db:environment:set RAILS_ENV=$ENV

USERNAME=`ruby -ryaml -e "puts YAML::load_file('config/database.yml',aliases: true)['${ENV}']['username']"`
PASSWORD=`ruby -ryaml -e "puts YAML::load_file('config/database.yml',aliases: true)['${ENV}']['password']"`
DATABASE=`ruby -ryaml -e "puts YAML::load_file('config/database.yml',aliases: true)['${ENV}']['database']"`
HOST=`ruby -ryaml -e "puts YAML::load_file('config/database.yml',aliases: true)['${ENV}']['host']"`
PORT=`ruby -ryaml -e "puts YAML::load_file('config/database.yml',aliases: true)['${ENV}']['port']"`

# Folder containing the data-only SQL files that seed one admin user (with a
# department and lab location) so it can log in. Run `rails db:create && rails
# db:migrate` first to set up the schema itself.
SQL_FOLDER="db/sql/init_db"

# Loop through all files ending with ".sql" in the specified folder, in name order
# (files are numbered to reflect the order their foreign keys depend on each other).
for sql_file in $(ls "$SQL_FOLDER"/*.sql | sort); do
  # Check if the file exists and is readable
  if [ -r "$sql_file" ]; then
    # Run the MySQL command to execute the SQL file. FOREIGN_KEY_CHECKS is disabled
    # per-connection via --init-command since each file below is a separate session.
    mysql --host="$HOST" --port="$PORT" --user="$USERNAME" --password="$PASSWORD" \
      --init-command="SET FOREIGN_KEY_CHECKS=0" "$DATABASE" < "$sql_file"
  else
    echo "Error: $sql_file does not exist or is not readable."
  fi
done
