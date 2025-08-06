# Oracle Database Docker Setup

This project provides a containerized Oracle Database XE 21c setup using Docker Compose.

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

3. **Start the database and backup scheduler**:

   ```bash
   docker compose up -d
   ```

   This will start:

   - Oracle Database XE 21c on port 1521
   - Automated backup scheduler (daily backups at 2:00 AM)

4. **Check service status**:
   ```bash
   ./oracle-manager.sh status
   ```

## Easy Management

Use the management script for common operations:

```bash
# Start services
./oracle-manager.sh start

# Check status
./oracle-manager.sh status

# View logs
./oracle-manager.sh logs

# Run manual backup
./oracle-manager.sh backup-now

# Run health check
./oracle-manager.sh health-check

# Connect to database
./oracle-manager.sh connect

# List backups
./oracle-manager.sh list-backups

# See all commands
./oracle-manager.sh help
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

## Automated Daily Backups 🤖

Your setup includes **fully automated daily backups** using Docker containers:

### How It Works

- **Backup Scheduler Container**: Runs Alpine Linux with cron
- **Schedule**: Daily backups at 2:00 AM UTC
- **Method**: Oracle Data Pump (expdp) for reliable backups
- **Retention**: Automatically keeps last 7 days, deletes older backups
- **Logging**: All backup operations are logged

### Managing Automated Backups

```bash
# Check backup scheduler status
./oracle-manager.sh status

# View backup scheduler logs
./oracle-manager.sh backup-logs

# Run manual backup (test the automation)
./oracle-manager.sh backup-now

# List all backups
./oracle-manager.sh list-backups

# Clean old backups manually
./oracle-manager.sh clean-old-backups
```

### Backup Schedule Customization

To change the backup schedule, edit `docker-compose.yml`:

```yaml
# Current: Daily at 2:00 AM UTC
echo '0 2 * * * cd /scripts && ./container-backup.sh >> /backups/cron.log 2>&1'
# Examples:
# Every 6 hours:    0 */6 * * *
# Every Sunday:     0 2 * * 0
# Twice daily:      0 2,14 * * *
```

## Backup and Restore

### Create a backup

```bash
./scripts/backup.sh
```

### Run health check

```bash
./scripts/health-check.sh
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
├── oracle-manager.sh          # Management script for easy operations
├── scripts/                   # Backup and utility scripts
│   ├── backup.sh             # Manual backup script (Data Pump)
│   ├── backup-simple.sh      # Simple SQL-based backup
│   ├── backup-exp.sh         # Export utility backup
│   ├── restore.sh            # Restore script (Data Pump)
│   ├── restore-exp.sh        # Export-based restore
│   ├── auto-backup.sh        # Automated backup for cron
│   ├── container-backup.sh   # Docker-based automated backup
│   ├── health-check.sh       # Database health monitoring
│   └── performance-monitor.sh # Performance metrics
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
