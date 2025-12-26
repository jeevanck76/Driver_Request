CREATE USER driver_app_user WITH PASSWORD 'jeevan123';
GRANT ALL PRIVILEGES ON DATABASE driver_app TO driver_app_user;
ALTER DATABASE driver_app OWNER TO driver_app_user;
