#!/bin/bash

# Creates a self-signed certificate for consistent app signing

CERT_NAME="LiquidGlassShot Development"

# Check if certificate already exists
if security find-certificate -c "$CERT_NAME" >/dev/null 2>&1; then
    echo "✅ Certificate '$CERT_NAME' already exists"
    exit 0
fi

echo "Creating self-signed certificate for development..."
echo "This will prompt for your login password."

# Create a self-signed certificate in login keychain
security create-certificate \
    -c "$CERT_NAME" \
    -t codesigning \
    -s \
    -r \
    -k ~/Library/Keychains/login.keychain-db

echo "✅ Certificate created: $CERT_NAME"
echo ""
echo "Next steps:"
echo "1. Open Keychain Access app"
echo "2. Find '$CERT_NAME' in login keychain"
echo "3. Right-click → Get Info → Trust → Code Signing → Always Trust"
echo "4. Then rebuild with: ./build-app.sh"
