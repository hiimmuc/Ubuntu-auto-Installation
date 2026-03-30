#!/bin/bash
# Cleanup script to remove old installation files

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Cleaning up old installation files...${NC}"
echo ""

# Files to remove (old versions without numeric prefixes)
OLD_FILES=(
    "basics_install.sh"
    "docker_install.sh"
    "cuda_2004_drivers_install.sh"
    "cuda_2204_drivers_install.sh"
    "cuda_2404_drivers_install.sh"
    "cuda_container_toolkit.sh"
    "ros2_humble_install.sh"
    "miniconda_install.sh"
    "opencv_install.sh"
    "realsense_ros2_install.sh"
    "terminal_customize.sh"
    "vscode_install.sh"
    "setup_git.sh"
    "virtual_machine_install.sh"
    "bamboo_ibus_install.sh"
)

REMOVED=0

for file in "${OLD_FILES[@]}"; do
    if [[ -f "$file" ]]; then
        echo -e "${RED}Removing:${NC} $file"
        rm -f "$file" || true
        ((REMOVED++))
    fi
done

# Remove CUDA .deb files (large files)
echo ""
echo -e "${YELLOW}Removing large CUDA .deb files...${NC}"
for file in cuda-repo-*.deb; do
    if [[ -f "$file" ]]; then
        SIZE=$(du -h "$file" | cut -f1)
        echo -e "${RED}Removing:${NC} $file ($SIZE)"
        rm -f "$file" || true
        ((REMOVED++))
    fi
done

echo ""
echo -e "${GREEN}Cleanup completed!${NC}"
echo "Removed: $REMOVED files"

# Show remaining files
echo ""
echo -e "${YELLOW}Current installation files:${NC}"
ls -lh [0-9]*.sh install.sh *.md 2>/dev/null | awk '{print $9, "(" $5 ")"}'
