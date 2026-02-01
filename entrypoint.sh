#!/bin/bash
set -e

echo "Waiting for SQL Server to be ready..."
max_attempts=60
attempt=0

until /opt/mssql-tools/bin/sqlcmd -S db -U sa -P "YourStrong@Passw0rd" -Q "SELECT 1" -b &> /dev/null
do
  attempt=$((attempt+1))
  if [ $attempt -eq $max_attempts ]; then
    echo "SQL Server did not become ready in time"
    exit 1
  fi
  echo "SQL Server is unavailable - sleeping (attempt $attempt/$max_attempts)"
  sleep 2
done

echo "SQL Server is up - starting application..."
echo "Database migrations will run automatically on startup"
exec dotnet InternetBanking.WebApp.dll
