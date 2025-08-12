# Oracle Database Connection Guide

## 🔌 Connection Information

Based on your current setup, here are the connection details for your Oracle database:

### **Basic Connection Details:**

- **Host:** `localhost` (or your server IP if remote)
- **Port:** `1521`
- **Service Name:** `XEPDB1`
- **SID:** `XE` (for container database)

### **User Accounts:**

1. **System Administrator (SYS):**

   - Username: `SYS`
   - Password: `your_strong_password_here` (from .env file)
   - Role: `SYSDBA`

2. **Application User:**
   - Username: `myuser` (from .env file)
   - Password: `mypassword` (from .env file)
   - Database: `XEPDB1`

## 🛠️ Connection Methods

### **1. Using Oracle Manager Script (Recommended)**

Connect as SYS user:

```bash
./oracle-manager.sh connect
```

Connect as application user:

```bash
./oracle-manager.sh connect-app
```

### **2. Direct Docker Command**

Connect as SYS:

```bash
docker exec -it oracle-db sqlplus sys/your_strong_password_here@XEPDB1 as sysdba
```

Connect as application user:

```bash
docker exec -it oracle-db sqlplus myuser/mypassword@XEPDB1
```

### **3. External Oracle Client (SQL\*Plus)**

If you have Oracle client installed on your host:

Connect as SYS:

```bash
sqlplus sys/your_strong_password_here@localhost:1521/XEPDB1 as sysdba
```

Connect as application user:

```bash
sqlplus myuser/mypassword@localhost:1521/XEPDB1
```

### **4. Connection Strings for Applications**

**JDBC URL:**

```
jdbc:oracle:thin:@localhost:1521:XEPDB1
```

**TNS Connect String:**

```
(DESCRIPTION=
  (ADDRESS=(PROTOCOL=TCP)(HOST=localhost)(PORT=1521))
  (CONNECT_DATA=(SERVICE_NAME=XEPDB1))
)
```

**Easy Connect String:**

```
localhost:1521/XEPDB1
```

## 🖥️ GUI Database Clients

### **Oracle SQL Developer**

- Download from Oracle website
- Connection Type: Basic
- Hostname: localhost
- Port: 1521
- Service name: XEPDB1
- Username: myuser
- Password: mypassword

### **DBeaver (Free)**

- Database: Oracle
- Host: localhost
- Port: 1521
- Database: XEPDB1
- Username: myuser
- Password: mypassword

### **DataGrip (JetBrains)**

- Data Source: Oracle
- Host: localhost
- Port: 1521
- Service: XEPDB1
- User: myuser
- Password: mypassword

## 🌐 Web-Based Access

### **Oracle APEX (if enabled)**

- URL: `http://localhost:8080/apex`
- Workspace: `INTERNAL`
- Username: `ADMIN`
- Password: Your Oracle password

## 🔧 Connection Examples for Different Languages

### **Python (cx_Oracle)**

```python
import cx_Oracle

# Connection string
dsn = cx_Oracle.makedsn("localhost", 1521, service_name="XEPDB1")
connection = cx_Oracle.connect(user="myuser", password="mypassword", dsn=dsn)

# Or simple connection
connection = cx_Oracle.connect("myuser/mypassword@localhost:1521/XEPDB1")
```

### **Node.js (oracledb)**

```javascript
const oracledb = require('oracledb')

const config = {
  user: 'myuser',
  password: 'mypassword',
  connectString: 'localhost:1521/XEPDB1',
}

const connection = await oracledb.getConnection(config)
```

### **Java (JDBC)**

```java
String url = "jdbc:oracle:thin:@localhost:1521:XEPDB1";
String username = "myuser";
String password = "mypassword";

Connection conn = DriverManager.getConnection(url, username, password);
```

### **.NET (Oracle.ManagedDataAccess)**

```csharp
string connectionString = "Data Source=localhost:1521/XEPDB1;User Id=myuser;Password=mypassword;";
using (OracleConnection conn = new OracleConnection(connectionString))
{
    conn.Open();
    // Your code here
}
```

## 🔍 Testing Connection

### **Quick Connection Test:**

```bash
# Test if Oracle is responding
./oracle-manager.sh status

# Test connection with simple query
./oracle-manager.sh connect-app
# Then run: SELECT 'Connection successful!' FROM dual;
```

### **Verify Test Data:**

```bash
# Run test queries to verify your 4 tables
./oracle-manager.sh test-queries
```

## 🚨 Troubleshooting

### **Common Issues:**

1. **Connection refused:**

   - Check if Oracle container is running: `docker ps`
   - Start Oracle: `./oracle-manager.sh start`

2. **Port 1521 not accessible:**

   - Check if port is exposed: `docker port oracle-db`
   - Verify firewall settings

3. **Invalid username/password:**

   - Check .env file values
   - Ensure you're using the correct user (SYS vs application user)

4. **Service name not found:**
   - Use `XEPDB1` for pluggable database
   - Use `XE` for container database (rarely needed)

## 📋 Quick Reference

| Purpose     | Username | Password                  | Database | Connection Method                 |
| ----------- | -------- | ------------------------- | -------- | --------------------------------- |
| Admin Tasks | SYS      | your_strong_password_here | XEPDB1   | `./oracle-manager.sh connect`     |
| Application | myuser   | mypassword                | XEPDB1   | `./oracle-manager.sh connect-app` |
| Test Data   | myuser   | mypassword                | XEPDB1   | Use for your 4 test tables        |

## 💡 Next Steps

1. **Start Oracle:** `./oracle-manager.sh start`
2. **Initialize test data:** `./oracle-manager.sh init-test-data`
3. **Connect and explore:** `./oracle-manager.sh connect-app`
4. **Run test queries:** `./oracle-manager.sh test-queries`
