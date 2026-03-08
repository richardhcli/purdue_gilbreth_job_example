#!/bin/bash
# ==========================================
# MAIN EXECUTION SCRIPT
# This script handles running the Python code.
# It is called by job.sh after the environment setup step
# Assumes the conda environment is already created and activated, and that the working directory is set to where the python scripts are located.
# ==========================================
echo "* Hello from execution script"




#==========================================
# EXECUTE PYTHON SCRIPTS
# Execute actual run information
#==========================================

echo "Running hello_world.py:"
python hello_world.py

echo -e "\nRunning sine.py:"
python sine.py

