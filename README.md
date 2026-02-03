# n8n Queue Project

A production-ready n8n deployment with queue-based architecture for scalable workflow automation.

## Overview

This project implements a distributed n8n setup using Docker Compose, featuring separate services for different responsibilities (editor, workers, webhooks, and task runners) with PostgreSQL for data persistence and Redis for queue management.

## Architecture

The deployment consists of the following services:

### Core Services

- **n8n-editor** (Port 5678): Main n8n interface for workflow creation and management
- **n8n-workers** (Port 5676): Dedicated workers for executing workflows from the queue
- **n8n-webhooks** (Port 5677): Specialized service for handling webhook requests
- **n8n-task-runners**: External task runners for executing workflow tasks with native Python support

### Infrastructure Services

- **PostgreSQL** (Port 5432): Database backend using `ankane/pgvector` for vector support
- **Redis** (Port 6379): Message broker for queue management using Bull

## Features

- ✅ **Queue-based execution**: Workflows are executed asynchronously via Redis queue
- ✅ **Horizontal scalability**: Multiple workers can be added to handle increased load
- ✅ **Webhook isolation**: Dedicated service for handling incoming webhooks
- ✅ **External task runners**: Support for native Python execution
- ✅ **Data persistence**: PostgreSQL with pgvector extension for advanced capabilities
- ✅ **Manual execution offloading**: Even manual workflow executions are offloaded to workers

## Prerequisites

- Docker
- Docker Compose
- Make (optional, for using Makefile commands)

## Quick Start

### 1. Clone and Setup

```bash
git clone https://github.com/talvanes/n8n-queue-project.git
cd n8n-queue-project
```

### 2. Environment Configuration

Copy the example environment file and configure as needed:

```bash
cp .env.example .env
```

The [`.env`](.env:1) file contains all necessary configuration. Key settings include:

```env
# Database Configuration
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=postgres-myubuntu
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=postgres
DB_POSTGRESDB_PASSWORD=postgres

# Queue Configuration
QUEUE_BULL_REDIS_HOST=redis-myubuntu
EXECUTIONS_MODE=queue
OFFLOAD_MANUAL_EXECUTIONS_TO_WORKERS=true

# Task Runners
N8N_RUNNERS_MODE=external
N8N_NATIVE_PYTHON_RUNNER=true
N8N_RUNNERS_AUTH_TOKEN=your-secure-auth-token-here
```

See [`.env.example`](.env.example:1) for a complete configuration template.

### 3. Deploy

Using Make:
```bash
make deploy
```

Or using Docker Compose directly:
```bash
docker compose down -v && docker compose up -d
```

## Service Details

### n8n-editor
- **Container**: `n8n-editor-myubuntu`
- **Purpose**: Web UI for workflow design and management
- **Access**: http://localhost:5678
- **Data**: Shared volume at `./n8n-data`

### n8n-workers
- **Container**: `n8n-workers-myubuntu`
- **Purpose**: Execute workflows from the Redis queue
- **Access**: http://localhost:5676
- **Command**: `worker`
- **Scaling**: Can be scaled horizontally by adding more worker instances

### n8n-webhooks
- **Container**: `n8n-webhooks-myubuntu`
- **Purpose**: Handle incoming webhook requests
- **Access**: http://localhost:5677
- **Command**: `webhook`
- **Benefit**: Isolates webhook processing from main editor

### n8n-task-runners
- **Container**: `n8n-task-runners-myubuntu`
- **Purpose**: Execute workflow tasks with native Python support
- **Image**: `n8nio/runners:latest`
- **Mode**: External runners with broker communication

### PostgreSQL
- **Container**: `postgres-myubuntu`
- **Image**: `ankane/pgvector`
- **Database**: `n8n`
- **Credentials**: postgres/postgres
- **Volume**: `./postgres-data`

### Redis
- **Container**: `redis-myubuntu`
- **Image**: `redis:alpine`
- **Purpose**: Queue broker for Bull
- **Volume**: `./redis-data`

## Network

All services communicate via the `n8n-myubuntu` bridge network, ensuring isolated and secure inter-service communication.

## Data Persistence

The following directories are created for data persistence and are excluded from version control via [`.gitignore`](.gitignore:1):

- `./n8n-data`: n8n workflows, credentials, and configuration
- `./postgres-data`: PostgreSQL database files
- `./redis-data`: Redis persistence files

**Note**: The `.env` file containing sensitive credentials is also excluded from version control. Use [`.env.example`](.env.example:1) as a template.

## Configuration Reference

### Queue Mode Settings

| Variable | Value | Description |
|----------|-------|-------------|
| `EXECUTIONS_MODE` | `queue` | Enables queue-based execution |
| `OFFLOAD_MANUAL_EXECUTIONS_TO_WORKERS` | `true` | Routes manual executions to workers |
| `QUEUE_BULL_REDIS_HOST` | `redis-myubuntu` | Redis host for Bull queue |

### Task Runner Settings

| Variable | Value | Description |
|----------|-------|-------------|
| `N8N_RUNNERS_MODE` | `external` | Use external task runners |
| `N8N_NATIVE_PYTHON_RUNNER` | `true` | Enable native Python execution |
| `N8N_RUNNERS_BROKER_LISTEN_ADDRESS` | `0.0.0.0` | Broker listen address |
| `N8N_RUNNERS_AUTH_TOKEN` | `n8n-myubuntu-n8n-secret` | Authentication token for runners |

## Management Commands

### Deploy/Redeploy
```bash
make deploy
```
This command stops all containers, removes volumes, and starts fresh instances.

### View Logs
```bash
docker compose logs -f [service-name]
```

### Scale Workers
```bash
docker compose up -d --scale n8n-workers=3
```

### Stop Services
```bash
docker compose down
```

### Stop and Remove Volumes
```bash
docker compose down -v
```

## Port Reference

| Service | Port | Purpose |
|---------|------|---------|
| n8n-editor | 5678 | Main UI |
| n8n-workers | 5676 | Worker API |
| n8n-webhooks | 5677 | Webhook endpoint |
| PostgreSQL | 5432 | Database |
| Redis | 6379 | Queue broker |

## Troubleshooting

### Check Service Status
```bash
docker compose ps
```

### View Service Logs
```bash
docker compose logs -f n8n-editor
docker compose logs -f n8n-workers
docker compose logs -f n8n-webhooks
```

### Restart Specific Service
```bash
docker compose restart n8n-workers
```

### Database Connection Issues
Ensure PostgreSQL is fully started before n8n services:
```bash
docker compose up -d postgres redis
# Wait a few seconds
docker compose up -d
```

## Security Considerations

⚠️ **Important**: This configuration is intended for development/testing. For production:

1. Change default PostgreSQL credentials in [`.env`](.env:1)
2. Update `N8N_RUNNERS_AUTH_TOKEN` to a secure, randomly generated value
3. Configure proper network security and firewall rules
4. Enable SSL/TLS for external connections
5. Use Docker secrets for sensitive data
6. Implement proper backup strategies
7. Restrict port exposure (consider using reverse proxy)

## Backup and Recovery

### Backup Data
```bash
# Backup n8n data
tar -czf n8n-backup-$(date +%Y%m%d).tar.gz n8n-data/

# Backup PostgreSQL
docker exec postgres-myubuntu pg_dump -U postgres n8n > n8n-db-backup-$(date +%Y%m%d).sql
```

### Restore Data
```bash
# Restore n8n data
tar -xzf n8n-backup-YYYYMMDD.tar.gz

# Restore PostgreSQL
docker exec -i postgres-myubuntu psql -U postgres n8n < n8n-db-backup-YYYYMMDD.sql
```

## Performance Tuning

### Scale Workers
Increase the number of worker instances based on workload:
```bash
docker compose up -d --scale n8n-workers=5
```

### Redis Configuration
For high-throughput scenarios, consider tuning Redis persistence settings in [`docker-compose.yml`](docker-compose.yml:82).

### PostgreSQL Optimization
Adjust PostgreSQL settings for better performance by mounting a custom `postgresql.conf`.

## Contributing

When contributing to this project:

1. Test changes locally using `make deploy`
2. Ensure all services start successfully
3. Verify queue functionality with test workflows
4. Update this README with any configuration changes

## License

This project is licensed under a Custom Attribution License.

Copyright (c) 2026 Talvanes Ferreira

You are free to use, modify, and distribute this software for any purpose (personal or commercial), with the only requirement being appropriate attribution to the original author. See the [`LICENSE`](LICENSE:1) file for full details.

## Project Structure

```
n8n-queue-project/
├── docker-compose.yml    # Service orchestration configuration
├── .env.example          # Environment variables template
├── .env                  # Your local environment configuration (not in git)
├── .gitignore           # Git ignore rules
├── Makefile             # Deployment shortcuts
├── LICENSE              # Custom Attribution License
├── README.md            # This file
├── n8n-data/            # n8n persistent data (created on first run)
├── postgres-data/       # PostgreSQL data (created on first run)
└── redis-data/          # Redis data (created on first run)
```

## Author

**Talvanes Ferreira**
- GitHub: [@talvanes](https://github.com/talvanes)

## Support

For n8n-specific issues, refer to the [official n8n documentation](https://docs.n8n.io/).

For project-specific issues, please open an issue in the [GitHub repository](https://github.com/talvanes/n8n-queue-project).
