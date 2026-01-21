#!/bin/bash
#===============================================================================
#
#   BRIJESH-DEVAGENT: VS Code Extensions Installer
#   
#   Installs all VS Code extensions from extensions.txt
#
#   Usage:
#     chmod +x install-extensions.sh
#     ./install-extensions.sh
#
#===============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXTENSIONS_FILE="$SCRIPT_DIR/extensions.txt"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}Installing VS Code extensions...${NC}"
echo ""

# Check if code command is available
if ! command -v code &> /dev/null; then
    echo -e "${RED}VS Code 'code' command not found!${NC}"
    echo "Make sure VS Code is installed and 'code' is in your PATH."
    echo "In VS Code: Cmd/Ctrl+Shift+P → 'Shell Command: Install 'code' command in PATH'"
    exit 1
fi

# Check if extensions file exists
if [ ! -f "$EXTENSIONS_FILE" ]; then
    echo -e "${RED}Extensions file not found: $EXTENSIONS_FILE${NC}"
    exit 1
fi

# Count extensions
total=$(grep -v '^#' "$EXTENSIONS_FILE" | grep -v '^$' | wc -l)
count=0

# Install each extension
while IFS= read -r extension; do
    # Skip comments and empty lines
    [[ "$extension" =~ ^#.*$ ]] && continue
    [[ -z "$extension" ]] && continue
    
    ((count++))
    echo -e "${YELLOW}[$count/$total]${NC} Installing: $extension"
    code --install-extension "$extension" --force 2>/dev/null || echo -e "${RED}  Failed: $extension${NC}"
done < "$EXTENSIONS_FILE"

echo ""
echo -e "${GREEN}✅ Finished installing $count extensions!${NC}"
echo "Reload VS Code to activate new extensions."

