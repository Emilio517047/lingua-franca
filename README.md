# lingua-franca

A spaced repetition web application to help me in my language learning journey.

## 🐳 Docker

- [Docker](https://docker.com) (v20.10 or greater)
- [Docker Compose](https://docker.com) (v2.0 or greater)
- **RAM:** It's recommended to assign at least **4GB of RAM** to Docker Desktop.

## 💾 Database

The database architecture for this application will consist of an Oracle SQL database to store relational data and a NoSQL MongoDB database to store data as documents. Each database will be run in a Docker container, where Docker Compose will be used to bring the databases up/down.

### Oracle database
