# Oracle Database Docker Setup

This project provides a containerized Oracle Database XE 18c setup using Docker Compose.

## Prerequisites

- Docker and Docker Compose installed
- Git (optional, for version control)

## Quick Start

1. **Clone the repository** (if applicable):

   ```bash
   git clone <your-repo-url>
   cd oracle
   ```

2. **Configure environment variables**:
   Copy the `.env.example` to `.env` and update the values:

   ```bash
   cp .env.example .env
   ```

   Edit `.env` and set your passwords:

   ```
   ORACLE_PWD=your_strong_admin_password
   APP_USER=your_app_username
   APP_USER_PASSWORD=your_strong_app_password
   ```

3. **Start the database**:

   ```bash
   docker compose up -d
   ```

4. **Check database health**:
   ```bash
   docker compose ps
   ```

## Database Connection Details

### For Applications (Recommended)

- **Host**: localhost
- **Port**: 1521
- **Service Name**: XEPDB1
- **Username**: Value from `APP_USER` in `.env`
- **Password**: Value from `APP_USER_PASSWORD` in `.env`
- **JDBC URL**: `jdbc:oracle:thin:@//localhost:1521/XEPDB1`

### For Administration (SYS user)

- **Username**: SYS
- **Password**: Value from `ORACLE_PWD` in `.env`
- **Role**: SYSDBA

## Useful Commands

### Connect to database as SYS

```bash
docker exec -it oracle-db sqlplus sys/$(grep ORACLE_PWD .env | cut -d '=' -f2)@XEPDB1 as sysdba
```

### Connect as application user

```bash
docker exec -it oracle-db sqlplus $(grep APP_USER .env | cut -d '=' -f2)/$(grep APP_USER_PASSWORD .env | cut -d '=' -f2)@XEPDB1
```

### View logs

```bash
docker compose logs -f oracle-db
```

### Stop database

```bash
docker compose down
```

### Reset database (WARNING: This will delete all data)

```bash
docker compose down -v
docker compose up -d
```

## Backup and Restore

### Create a backup

```bash
./scripts/backup.sh
```

### List available backups

```bash
ls -la ./backups/
```

### Restore from backup

```bash
./scripts/restore.sh <backup_file.dmp>
```

### Set up automated backups (optional)

Add to crontab for daily backups at 2 AM:

```bash
# Edit crontab
crontab -e

# Add this line for daily backups at 2 AM
0 2 * * * /path/to/your/oracle/scripts/auto-backup.sh

# Or for weekly backups (Sundays at 2 AM)
0 2 * * 0 /path/to/your/oracle/scripts/auto-backup.sh
```

### Backup best practices

- Backups are automatically cleaned up (keeps last 7 days)
- Each backup includes a timestamp
- Log files are created for each backup operation
- Backups use Oracle Data Pump for consistency

## File Structure

```
.
├── docker-compose.yml          # Docker Compose configuration
├── .env                        # Environment variables (not in git)
├── .env.example               # Template for environment variables
├── .gitignore                 # Git ignore file
├── scripts/                   # Backup and utility scripts
│   ├── backup.sh             # Manual backup script
│   ├── restore.sh            # Restore script
│   └── auto-backup.sh        # Automated backup for cron
├── backups/                   # Backup files (not in git)
├── db-init/                   # Database initialization scripts
│   └── 01_init.sql           # User creation script
└── README.md                  # This file
```

## Security Notes

- The `.env` file is excluded from version control to protect sensitive credentials
- The application user has limited privileges (no unlimited tablespace)
- Database data is persisted in a Docker volume
- Health checks ensure the database is running properly

## Troubleshooting

### Database not starting

1. Check logs: `docker compose logs oracle-db`
2. Ensure ports are not in use: `lsof -i :1521`
3. Verify environment variables in `.env`

### Connection refused

1. Wait for database to fully initialize (can take 2-3 minutes)
2. Check health status: `docker compose ps`
3. Verify connection details match the setup

### Need to recreate database

```bash
docker compose down -v  # This removes all data
docker compose up -d
```
