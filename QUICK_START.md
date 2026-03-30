# Quick Start Guide

## Run Complete Installation Pipeline

```bash
cd ~/Downloads/scripts
bash install.sh
```

### What Happens:

1. **System Detection** - Auto-displays:
   - Ubuntu version and codename
   - CPU cores, RAM, architecture
   - GPU type (NVIDIA/AMD/Intel/CPU-only)
   - Available disk space

2. **Auto-Configuration** - Automatically:
   - Selects CUDA version for your Ubuntu
   - Sets optimal build threads based on cores
   - Detects GPU for CUDA installation

3. **Interactive Installation** - Prompts at each stage:
   - Stage 1: System updates ✓
   - Stage 2: Git config ✓
   - Stage 3: Docker ✓
   - Stage 4: CUDA (GPU) - Auto-selected ✓
   - Stage 5: NVIDIA Container Toolkit ✓
   - Stage 6: ROS 2 Humble ✓
   - Stage 7: Miniconda ✓
   - Stage 8: OpenCV (⏱️ ~20-30 min, smart parallel build)
   - Stage 9: Intel RealSense ✓
   - Stage 10: Bamboo IBUS (optional) ✓
   - Stage 11: Terminal customization (optional) ✓
   - Stage 12: VS Code ✓

## Individual Scripts

Run specific stages independently:

```bash
# Essential packages only
bash 01_basics_install.sh

# Add Docker
bash 02_docker_install.sh

# Ubuntu version auto-selected CUDA
bash 03_cuda_2204_drivers_install.sh  # Ubuntu 22.04
bash 03_cuda_2404_drivers_install.sh  # Ubuntu 24.04

# ROS 2
bash 05_ros2_humble_install.sh

# Python environment
bash 06_miniconda_install.sh

# Computer vision (smart build scaling)
bash 07_opencv_install.sh

# IDE
bash 11_vscode_install.sh
```

## Key Features

✅ **System Detection:**
- Automatic Ubuntu version detection
- Hardware capability analysis
- GPU detection
- Memory and CPU awareness

✅ **Smart Optimization:**
- Parallel builds scale with available cores
- Memory-aware compilation (half cores on high-core systems)
- Intelligent CUDA version selection

✅ **Fixed Issues:**
- Incomplete apt commands → Fixed
- Python 2/3 compatibility → Resolved
- Missing error handling → Added
- Conda initialization → Now works
- Hardcoded values → Auto-detected
- No dependency ordering → Proper sequence

## Installation Order

```
System → Git → Docker → CUDA (auto-selected) → ROS 2 → Miniconda → OpenCV (smart build) → RealSense → Terminal (optional) → VSCode
```

## System Info Example

```
════════════════════════════════════════════════════════════
              SYSTEM INFORMATION
════════════════════════════════════════════════════════════
Operating System:
  Ubuntu 22.04 (jammy) LTS
Hardware:
  Architecture: x86_64
  CPU Cores: 6
  Total Memory: 16GB
  GPU: NVIDIA GPU detected
  Available Disk Space (root): 450G
════════════════════════════════════════════════════════════
```

## After Installation

Reload shell to apply environment changes:
```bash
exec bash
# or
source ~/.bashrc
```

## Logs

View installation log:
```bash
cat ~/.setup_installation.log
```

## Cleanup

Remove old files and free up space (3+ GB):
```bash
bash CLEANUP.sh
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Scripts not executable | `chmod +x *.sh` |
| Permission denied | Scripts use `sudo` automatically |
| Disk full | OpenCV needs 10+ GB |
| Script failed | Check `~/.setup_installation.log` |
| Out of memory (OpenCV) | System auto-uses half cores for safety |
| CUDA version wrong | Detected Ubuntu version was incorrect |

## More Info

- **Full documentation**: `README.md`
- **Detailed changes**: `REFACTORING_SUMMARY.txt`
- **Cleanup utility**: `CLEANUP.sh`

## Individual Scripts

Run specific stages:

```bash
# Essential packages only
bash 01_basics_install.sh

# Add Docker
bash 02_docker_install.sh

# Choose CUDA for your Ubuntu version
bash 03_cuda_2204_drivers_install.sh  # Ubuntu 22.04
bash 03_cuda_2404_drivers_install.sh  # Ubuntu 24.04

# ROS 2
bash 05_ros2_humble_install.sh

# Python env
bash 06_miniconda_install.sh

# Vision
bash 07_opencv_install.sh

# IDE
bash 11_vscode_install.sh
```

## Key Improvements

✅ **Fixed issues:**
- Incomplete apt commands
- Python 2 vs 3
- Missing error handling
- Conda initialization missing
- Hardcoded values
- No dependency ordering

✅ **Added features:**
- Interactive Y/N prompts
- Comprehensive logging (~/.setup_installation.log)
- Verification tests
- Proper installation order
- Color-coded output
- Better error messages

## Installation Order

```
System → Git → Docker → CUDA (optional) → ROS 2 → Miniconda → OpenCV → RealSense → Terminal (optional) → VSCode
```

## After Installation

Reload shell to apply environment changes:
```bash
exec bash
# or
source ~/.bashrc
```

## Logs

View installation log:
```bash
cat ~/.setup_installation.log
```

## Troubleshooting

- **Scripts not executable?** → `chmod +x *.sh`
- **Permission denied?** → All scripts use `sudo` where needed
- **Disk full?** → OpenCV build needs 10+ GB
- **Script failed?** → Check `~/.setup_installation.log`

## More Info

- Full documentation: `README.md`
- Detailed changes: `REFACTORING_SUMMARY.txt`
