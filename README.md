# Inception

<p align="center">
  <img src="https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker"/>
  <img src="https://img.shields.io/badge/Norm-42-00babc?style=for-the-badge" alt="42"/>
  <img src="https://img.shields.io/badge/Alpine-3.19-0D597F?style=for-the-badge&logo=alpinelinux&logoColor=white" alt="Alpine"/>
</p>

<p align="center">
  <strong>Containerized WordPress infrastructure with Docker Compose</strong><br>
  A system administration project building a complete LEMP stack from custom Docker images
</p>

---

## About The Project

This project sets up a **complete WordPress infrastructure** inside Docker containers, orchestrated with Docker Compose. Each service runs in its own container built from a custom Dockerfile based on **Alpine Linux 3.19**.

The challenge lies in configuring each service from scratch, managing inter-container communication, and enforcing **TLS encryption** on all traffic.

### Key Concepts Demonstrated

- **Containerization** — Building custom Docker images from Alpine base
- **Service Orchestration** — Multi-container management with Docker Compose
- **Reverse Proxy** — NGINX handling TLS termination and PHP-FPM proxying
- **Database Administration** — MariaDB initialization and user management
- **Network Security** — HTTPS-only access with self-signed certificates
- **Volume Persistence** — Data survival across container restarts

---

## Technical Implementation

### Architecture

```
                          ┌──────────────┐
                          │    Client    │
                          └──────┬───────┘
                                 │ HTTPS :443
                                 ▼
┌─────────────────────────────────────────────────────────────┐
│  Docker Network (backend)                                   │
│                                                             │
│  ┌─────────────────┐                                        │
│  │      NGINX      │                                        │
│  │  TLS Termination│                                        │
│  │  Reverse Proxy  │                                        │
│  └────────┬────────┘                                        │
│           │ FastCGI :9000                                    │
│           ▼                                                 │
│  ┌─────────────────┐       ┌─────────────────┐              │
│  │    WordPress    │       │    MariaDB      │              │
│  │    PHP-FPM 8.3  │──────▶│    Database     │              │
│  └────────┬────────┘ :3306 └────────┬────────┘              │
│           │                         │                       │
│           ▼                         ▼                       │
│  [ wordpress_data ]        [ mariadb_data ]                 │
│      (volume)                  (volume)                     │
└─────────────────────────────────────────────────────────────┘
```

### Container Details

| Service | Base Image | Role | Port |
|---------|-----------|------|------|
| **NGINX** | Alpine 3.19 | TLS reverse proxy, static file serving | 443 (exposed) |
| **WordPress** | Alpine 3.19 | PHP-FPM application server, WP-CLI setup | 9000 (internal) |
| **MariaDB** | Alpine 3.19 | Relational database engine | 3306 (internal) |

### Security

- **TLS only** — NGINX enforces HTTPS with a self-signed RSA 2048-bit certificate
- **Internal networking** — Only port 443 is exposed to the host; MariaDB and PHP-FPM communicate over an isolated Docker network
- **Environment variables** — Credentials are injected via `.env` file, never hardcoded in images
- **Minimal images** — Alpine-based containers reduce attack surface

### Service Startup Flow

```
1. MariaDB starts → initializes database and users
2. WordPress waits for MariaDB :3306 → installs WP via WP-CLI → starts PHP-FPM
3. NGINX waits for WordPress :9000 → starts serving on :443
```

Each container uses a custom entrypoint script with **health-check loops** (`nc -z`) to ensure proper dependency ordering.

---

## Getting Started

### Prerequisites

- Docker
- Docker Compose v2 (`sudo apt install docker-compose-v2`) or v1 (`sudo apt install docker-compose`)
- Make

### Installation

```bash
git clone https://github.com/sanaggar/inception.git
cd inception
```

### Configuration

**1. Environment variables** — Copy the example and adjust if needed:

```bash
cp srcs/.env.example srcs/.env
```

**2. Host resolution** — Add the domain to your `/etc/hosts`:

```bash
echo "127.0.0.1 sanaggar.42.fr" | sudo tee -a /etc/hosts
```

### Usage

```bash
# Build and launch all containers
make build

# Start existing containers
make

# Stop all containers
make down

# Clean containers and volumes
make clean

# Full cleanup (all Docker resources)
make fclean

# Rebuild from scratch
make re
```

Then access `https://sanaggar.42.fr` in your browser (accept the self-signed certificate warning).

---

## Project Structure

```
inception/
├── Makefile                              # Build and lifecycle commands
└── srcs/
    ├── .env                              # Environment variables (not tracked)
    ├── docker-compose.yml                # Service orchestration
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile                # NGINX image build
        │   └── conf/
        │       ├── nginx.conf            # Main NGINX configuration
        │       ├── server.conf           # Virtual host with TLS + FastCGI
        │       └── sanaggar.sh           # Entrypoint: wait for WP, start NGINX
        ├── wordpress/
        │   ├── Dockerfile                # WordPress image build
        │   └── conf/
        │       ├── www.conf              # PHP-FPM pool configuration
        │       └── sanaggar.sh           # Entrypoint: install WP, start PHP-FPM
        └── mariadb/
            ├── Dockerfile                # MariaDB image build
            └── conf/
                ├── my.cnf                # MariaDB server configuration
                ├── init.sql              # Database and user initialization
                └── sanaggar.sh           # Entrypoint: init DB, start MariaDB
```

---

## Skills Demonstrated

<table>
<tr>
<td width="50%">

**DevOps & Infrastructure**
- Docker multi-container architecture
- Docker Compose orchestration
- TLS/SSL certificate management
- Reverse proxy configuration

</td>
<td width="50%">

**System Administration**
- NGINX web server setup
- MariaDB database management
- PHP-FPM configuration
- Shell scripting for automation

</td>
</tr>
</table>

---

## Build

```bash
make build    # Build and start all containers
make          # Start containers
make down     # Stop containers
make clean    # Stop and prune containers + data
make fclean   # Full Docker cleanup
make re       # Rebuild all containers
```

---

## Author

**sanaggar** — 42 Nice

---

<p align="center">
  <sub>Made with Docker and coffee at 42</sub>
</p>
