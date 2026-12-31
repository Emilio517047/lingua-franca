# lingua-franca

A spaced repetition web application to help me in my language learning journey.

## 🐳 Docker

### Prerequisites

- [Docker](https://docker.com) (v20.10 or greater)
- [Docker Compose](https://docker.com) (v2.0 or greater)
- **RAM:** It's recommended to assign at least **4GB of RAM** to Docker Desktop.
- **Architecture:** Supports both **ARM64 (Apple Silicon)** and **AMD64 (Intel/Windows)** natively.

## 💾 Database

This application uses a hybrid database architecture managed via Docker Compose on an isolated bridge network (`lingua_franca_net`):

- **Oracle Database (`oracle-db`):** Stores structured, relational data.
- **MongoDB:** Stores unstructured/semi-structured document data.

### Quick Start

1. _(Optional)_ Create a `.env` file in the root directory to override default credentials and ports:

   ```env
   ORACLE_PWD=YourStrongPassword123
   ORACLE_PORT=1521

   MONGO_USER=admin
   MONGO_PWD=YourStrongPassword123
   MONGO_DB=lingua_franca
   MONGO_PORT=27017
   ```

2. Start the database container in the background:
   ```bash
   docker compose up -d
   ```
3. Verify the container is healthy (first-time initialization takes **1–2 minutes**):
   ```bash
   docker compose ps
   ```
   Wait until the `STATUS` column shows `(healthy)` (or check logs with `docker logs -f oracle-database`).

---

### Oracle database

- **Image:** `gvenzl/oracle-free:latest`
- **Container Name:** `oracle-database`
- **Character Set:** `AL32UTF8`
- **Initialization Scripts:** Any `.sql` or `.sh` files placed in `./docker/oracle-init` run automatically when the database is created for the first time.

#### Environment Variables

| Variable      | Description                                  | Default Value  |
| :------------ | :------------------------------------------- | :------------- |
| `ORACLE_PWD`  | Password for `SYS`, `SYSTEM`, and `PDBADMIN` | `AdminPass123` |
| `ORACLE_PORT` | Host port mapped to container port `1521`    | `1521`         |

#### Connection Details

Use these details to connect from your application or a GUI client (such as SQL Developer, DBeaver, or DataGrip):

- **Host:** `localhost` _(or `oracle-db` from another container on `lingua_franca_net`)_
- **Port:** `1521` _(or your custom `ORACLE_PORT`)_
- **Service Name:** `FREEPDB1`
- **Username:** `SYSTEM`
- **Password:** `AdminPass123` _(or your `ORACLE_PWD`)_

**Connect via SQL\*Plus inside the container:**

```bash
docker exec -it oracle-database sqlplus system/AdminPass123@//localhost:1521/FREEPDB1
```

---

### MongoDB

- **Image:** `mongo:7.0`
- **Container Name:** `mongo-database`
- **Character Set:** `AL32UTF8`
- **Initialization Scripts:** Any `.js` or `.sh` files placed in `./docker/mongo-init` run automatically when the volume is created for the first time.

#### Environment Variables

| Variable     | Description                                | Default Value   |
| :----------- | :----------------------------------------- | :-------------- |
| `MONGO_USER` | Root administrator username                | `admin`         |
| `MONGO_PWD`  | Root administrator password                | `AdminPass123`  |
| `MONGO_DB`   | Default target database name               | `lingua_franca` |
| `MONGO_PORT` | Host port mapped to container port `27017` | `27017`         |

#### Connection Details

- **Connection URI (Host):** `mongodb://app_user:AppPassword123@localhost:27017/lingua_franca`
- **Connection URI (Docker Network):** `mongodb://app_user:AppPassword123@mongo-db:27017/lingua_franca`

**Connect via `mongosh` inside the container:**

```bash
docker exec -it mongo-database mongosh -u admin -p AdminPass123 --authenticationDatabase admin
```

---

#### Stopping & Resetting

- **Stop containers (preserves `oracle_data` volume):**
  ```bash
  docker compose down
  ```
- **Stop and wipe all database data (re-runs `./docker/oracle-init` on next start):**
  ```bash
  docker compose down -v
  ```
