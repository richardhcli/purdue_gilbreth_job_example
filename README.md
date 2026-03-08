# Slurm Python Job Environment

This directory contains a modularized Slurm job setup for running Python scripts within an automatically managed Conda environment.

## File Structure
* **`job.sh`**: The main Slurm batch script. It requests cluster resources, manages the creation and updating of the Conda virtual environment, and redirects verbose installation logs to keep the main output clean.
* **`main.sh`**: The execution script. It activates the configured Conda environment and runs the actual Python scripts. 
* **`requirements.txt`**: A list of pip-installable packages required for the Python scripts.
* **`hello_world.py` / `sine.py`**: The target Python scripts to be executed.

## Features
1. **Smart Environment Caching:** The script hashes `requirements.txt`. It will only rebuild or update the Conda environment if changes are detected, saving massive amounts of compute time on subsequent runs.
2. **Clean Logging:** All verbose Conda and Pip installation logs are routed to `output/install.log`, keeping the primary `myjob.out` file clean and strictly focused on your script's output.

## How to Run
1. Ensure your scripts are executable. Run this once in your terminal:
   `chmod +x main.sh`
2. Submit the job to the cluster:
   `sbatch job.sh`