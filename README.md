# Hytale Server Docker

A Dockerized Hytale server setup that follows the official [Hytale Server Manual](https://support.hytale.com/hc/en-us/articles/45326769420827-Hytale-Server-Manual).

## Prerequisites
- Docker and Docker Compose installed.
- A Hytale account for authentication.

## Getting Started

1. **Build and Start the Container:**
   ```bash
   docker-compose up -d --build
   ```

2. **Authenticate the Downloader:**
   Because Hytale requires authentication to download the server files, you must attach to the container to see the OAuth code:
   ```bash
   docker attach hytale-server
   ```
   - You will see a URL and a code.
   - Open the URL in your browser, log in to your Hytale account, and enter the code.
   - Once the download is complete, the server will automatically start.

3. **Authenticate the Server (First Launch):**
   The server itself needs to be linked to your account on the first run. While still attached to the container:
   - Wait for the server console to appear.
   - Type: `/auth login device`
   - Follow the displayed URL and code to link the server.

4. **Detach from the Container:**
   Press `Ctrl+P` followed by `Ctrl+Q` to detach without stopping the server.

## Configuration

### Persistence
Server files, world data, and configurations are stored in the `./hytale-data` directory on your host machine.

> [!NOTE]
> The container runs as a non-root user `hytale` (UID/GID 1000) for security. On Linux host systems, you should ensure that the `./hytale-data` directory has the correct permissions:
> ```bash
> mkdir -p hytale-data
> sudo chown -R 1000:1000 hytale-data
> ```

### Environment Variables
You can modify these in `docker-compose.yml`:
- `JAVA_OPTS`: Customize JVM memory settings (default: `-Xmx4G -Xms4G`).
- `HYTALE_DISABLE_UPDATES`: Set to `true` to disable automatic updates.

### Ports
- `5520/udp`: The default Hytale port (QUIC). Ensure this is open in your firewall.

## Manual Updates
To update the server, you can delete the `Server` folder in `./hytale-data` and restart the container. The entrypoint script will trigger the downloader again.
