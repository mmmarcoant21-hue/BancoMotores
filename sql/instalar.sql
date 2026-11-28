-- Script mestre para psql; banco gestao_motores já deve existir e estar vazio.
\set ON_ERROR_STOP on
BEGIN;
\ir 01_ddl.sql
\ir 04_functions.sql
\ir 03_views.sql
\ir 05_procedures.sql
\ir 06_triggers.sql
\ir 02_dml.sql
COMMIT;
