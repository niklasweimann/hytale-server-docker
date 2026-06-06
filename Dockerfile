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

# Create a non-root user and group
RUN groupadd -g 1000 hytale && \
    useradd -u 1000 -g hytale -s /bin/bash hytale && \
    chown -R hytale:hytale /hytale

# Copy the entrypoint script
COPY --chown=hytale:hytale entrypoint.sh /hytale/entrypoint.sh
RUN chmod +x /hytale/entrypoint.sh

# Expose Hytale default port (QUIC over UDP)
EXPOSE 5520/udp

# Switch to non-root user
USER hytale

# Set volume for persistence
VOLUME /hytale/data

ENTRYPOINT ["/hytale/entrypoint.sh"]
