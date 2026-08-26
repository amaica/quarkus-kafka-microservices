SELECT 'init quarkus dbs';
SELECT 'CREATE DATABASE proposaldb' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'proposaldb')\gexec
SELECT 'CREATE DATABASE reportdb' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'reportdb')\gexec
