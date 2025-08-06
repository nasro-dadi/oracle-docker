-- Switch to pluggable database
ALTER SESSION SET CONTAINER = XEPDB1;

-- Create a new user using environment variables
CREATE USER &APP_USER IDENTIFIED BY &APP_USER_PASSWORD;

-- Grant necessary permissions
GRANT CONNECT, RESOURCE TO &APP_USER;

GRANT
CREATE TABLE,
CREATE VIEW,
CREATE SEQUENCE,
CREATE PROCEDURE TO &APP_USER;

-- Set default tablespace quota (more secure than unlimited)
ALTER USER &APP_USER QUOTA 100M ON USERS;