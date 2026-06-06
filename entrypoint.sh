#!/bin/bash
set -e

DATA_DIR="/hytale/data"
DOWNLOADER="./hytale-downloader-linux-amd64"

# Navigate to data directory for downloads and execution
cd "$DATA_DIR"

# Check if HytaleServer.jar already exists
if [ ! -f "Server/HytaleServer.jar" ]; then
    echo "Hytale server files not found. Starting downloader..."
    
    # Copy downloader to data dir or run from parent
    # It's better to run it in the data dir so the zip lands there
    cp /hytale/hytale-downloader-linux-amd64 .
    
    echo "------------------------------------------------------------"
    echo "IMPORTANT: You need to authenticate to download Hytale files."
    echo "Please follow the instructions below to get your code and"
    echo "visit the Hytale accounts page."
    echo "------------------------------------------------------------"
    
    ./hytale-downloader-linux-amd64
    
    # Find the most recently downloaded zip file
    LATEST_ZIP=$(ls -t *.zip 2>/dev/null | head -n 1)

    if [ -n "$LATEST_ZIP" ]; then
        echo "Extracting $LATEST_ZIP..."
        unzip -o "$LATEST_ZIP"
        echo "Extraction complete."
        # Optionally remove the zip to save space
        # rm "$LATEST_ZIP"
    else
        echo "Error: No download zip found. Downloader might have failed."
        exit 1
    fi
fi

# Ensure Assets.zip is in the root of the data dir (sometimes it's inside the extracted folder)
# Based on documentation, the ZIP contains 'Server/' folder and 'Assets.zip'.

echo "Starting Hytale Server..."
# The manual says: java -XX:AOTCache=HytaleServer.aot -jar HytaleServer.jar --assets Assets.zip
# We assume the jar is in Server/ and Assets.zip is in the current dir.

# Add some JVM options if provided via environment variable
JAVA_OPTS=${JAVA_OPTS:-"-Xmx4G -Xms4G"}

# Handle update disabling
if [ "$HYTALE_DISABLE_UPDATES" = "true" ]; then
    export HYTALE_DISABLE_UPDATES=true
fi

exec java $JAVA_OPTS -XX:AOTCache=Server/HytaleServer.aot -jar Server/HytaleServer.jar --assets Assets.zip "$@"
