-- Run this in pgAdmin Query Tool to create a dedicated user for the app
-- This bypasses any issues with the postgres superuser

-- Create a new user
CREATE USER driver_app_user WITH PASSWORD 'jeevan123';

-- Grant privileges on the database
GRANT ALL PRIVILEGES ON DATABASE driver_app TO driver_app_user;

-- Make the user the owner of the database
ALTER DATABASE driver_app OWNER TO driver_app_user;

-- Grant schema privileges
\c driver_app
GRANT ALL ON SCHEMA public TO driver_app_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO driver_app_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO driver_app_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO driver_app_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO driver_app_user;
