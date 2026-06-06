# Use Java 25 as required by Hytale
FROM eclipse-temurin:25-jdk

# Install dependencies
RUN apt-get update && apt-get install -y \
    wget \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /hytale

# Download the Hytale Downloader CLI
RUN wget https://downloader.hytale.com/hytale-downloader.zip \
    && unzip hytale-downloader.zip \
    && chmod +x hytale-downloader-linux-amd64 \
    && rm hytale-downloader.zip

# Create a data directory for persistent files
RUN mkdir -p /hytale/data

# Copy the entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Expose Hytale default port (QUIC over UDP)
EXPOSE 5520/udp

# Set volume for persistence
VOLUME /hytale/data

ENTRYPOINT ["/entrypoint.sh"]
