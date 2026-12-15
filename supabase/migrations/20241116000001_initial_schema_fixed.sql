-- Superseded: table dependency order (products before sales_items) has been
-- fixed directly inside 20241116000001_initial_schema.sql so clean migrations
-- execute without duplicate-table collisions.
SELECT 1;
