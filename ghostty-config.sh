#!/usr/bin/env zsh

# Define Ghostty config directory and file
GHOSTTY_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"
GHOSTTY_CONFIG_FILE="$GHOSTTY_CONFIG_DIR/config"
TMP_CONFIG=$(mktemp)

echo "🔧 Ensuring Ghostty configuration..."

# Create the directory if it doesn't exist
mkdir -p "$GHOSTTY_CONFIG_DIR"

# Generate the desired configuration in a temporary file
cat << 'EOF' > "$TMP_CONFIG"
# Ghostty Configuration (Managed by setup script)

# Font settings
font-family = "JetBrains Mono"
font-size = 12

# Window settings
background-opacity = 0.85
confirm-close-surface = false

# Theme
theme = Citruszest
EOF

# Idempotent check: Only update if the file doesn't exist or is different
if [ ! -f "$GHOSTTY_CONFIG_FILE" ]; then
    mv "$TMP_CONFIG" "$GHOSTTY_CONFIG_FILE"
    echo "  ➕ Created new Ghostty configuration."
elif ! diff -q "$TMP_CONFIG" "$GHOSTTY_CONFIG_FILE" > /dev/null; then
    mv "$TMP_CONFIG" "$GHOSTTY_CONFIG_FILE"
    echo "  🔄 Updated Ghostty configuration (changes detected)."
else
    rm "$TMP_CONFIG"
    echo "  ✅ Ghostty configuration is already up to date."
fi

echo "🎉 Done!"
