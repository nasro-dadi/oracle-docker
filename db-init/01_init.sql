-- Create a new user
CREATE USER myuser IDENTIFIED BY mypassword;

-- Grant necessary permissions
GRANT CONNECT, RESOURCE, UNLIMITED TABLESPACE TO myuser;
