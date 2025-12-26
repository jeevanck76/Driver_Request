-- Reset password for driver_app_user
ALTER USER driver_app_user WITH PASSWORD 'jeevan123';

-- Ensure the user has LOGIN privilege
ALTER USER driver_app_user WITH LOGIN;

-- Verify user privileges
SELECT usename, usecreatedb, usesuper, userepl, usebypassrls 
FROM pg_user 
WHERE usename = 'driver_app_user';
