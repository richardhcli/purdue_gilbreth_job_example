#!/bin/bash
#SBATCH --account yunglu
#SBATCH --partition=a10
#SBATCH --qos=standby
#SBATCH --ntasks=1 --cpus-per-task=1
#SBATCH --nodes=1 --gpus-per-node=1 
#SBATCH --mem=16G
#SBATCH --time=00:10:00
#SBATCH --job-name python_helloworld
#SBATCH --output=/home/li5042/ondemand/data/sys/myjobs/projects/testing/pythonJob/output/myjob.out
#SBATCH --error=/home/li5042/ondemand/data/sys/myjobs/projects/testing/pythonJob/output/myjob.err

# at least 16G for conda env setup and package installation
#===========================================

# ==========================================
# 1. DEFINE VARIABLES & PATHS
# ==========================================
WORKING_DIR=/home/li5042/ondemand/data/sys/myjobs/projects/testing/pythonJob
OUTPUT_DIR=$WORKING_DIR/output
VENV_DIR=$WORKING_DIR/jobVenv
REQ_FILE="requirements.txt"
HASH_FILE="$VENV_DIR/requirements.txt.hash" 

# NEW: Define a separate log file for all package installation output
INSTALL_LOG="$OUTPUT_DIR/install.log"

# ==========================================
# 2. JOB DIRECTORY SETUP
# ==========================================
cd $WORKING_DIR

echo "* Hello from batch file! || Job ID: $SLURM_JOB_ID || Job Name: $SLURM_JOB_NAME || Running on: $(hostname) || Time: $(date)"
echo "* Starting environment check. Installation details are being routed to: $INSTALL_LOG"

# Clear the old install log for this new run
echo "--- Installation Log for Job $SLURM_JOB_ID ---" > $INSTALL_LOG

# ==========================================
# 3. CONDA INITIALIZATION
# ==========================================
module load conda
conda config --set solver libmamba

# ==========================================
# 4. SMART ENVIRONMENT SETUP
# ==========================================
# Calculate the current MD5 fingerprint of requirements.txt
CURRENT_HASH=$(md5sum $REQ_FILE | awk '{print $1}')

# Check if the environment directory already exists
if [ ! -d "$VENV_DIR" ]; then
    echo -e "\t* Environment not found. Creating a new one..."
    
    # Create environment and route all output to install.log
    conda create --prefix=$VENV_DIR python=3.8 -y >> $INSTALL_LOG 2>&1
    
    echo -e "\t* Installing packages..."
    # Install numpy/pytorch via conda, routing output to install.log
    conda install --prefix=$VENV_DIR -c pytorch -c conda-forge pytorch matplotlib numpy -y >> $INSTALL_LOG 2>&1
    
    # Temporarily activate to run pip, routing output to install.log
    eval "$(conda shell.bash hook)"
    conda activate $VENV_DIR
    pip install -r $REQ_FILE >> $INSTALL_LOG 2>&1
    conda deactivate
    
    # Save the new fingerprint to the hash file
    echo $CURRENT_HASH > $HASH_FILE
    echo -e "\t* Environment creation and setup complete!"

else
    echo -e "\t* Existing environment found at $VENV_DIR."
    
    STORED_HASH=$(cat $HASH_FILE 2>/dev/null)
    
    if [ "$CURRENT_HASH" != "$STORED_HASH" ]; then
        echo -e "\t* Changes detected in $REQ_FILE! Updating packages..."
        
        eval "$(conda shell.bash hook)"
        conda activate $VENV_DIR
        pip install -r $REQ_FILE >> $INSTALL_LOG 2>&1
        conda deactivate
        
        echo $CURRENT_HASH > $HASH_FILE
        echo -e "\t* Packages updated successfully!"
    else
        echo -e "\t* Requirements unchanged. Skipping installation overhead."
    fi
fi

# Log the final conda list to the install log, keeping .out clean
echo -e "\nFinal Conda list:" >> $INSTALL_LOG
conda list --prefix=$VENV_DIR >> $INSTALL_LOG 2>&1

echo -e "-------------------------------------\n"

#==========================================
# 5. ACTIVATE ENVIRONMENT 
#==========================================
# Accept the virtual environment directory passed from job.sh
#VENV_DIR=$1


# Initialize conda for this sub-shell
eval "$(conda shell.bash hook)"

# Activate the existing environment
conda activate $VENV_DIR
echo "* Conda environment ($VENV_DIR) successfully activated."
echo -e "-------------------------------------\n"

# ==========================================
# 5. EXECUTE MAIN RUN SCRIPT
# ==========================================
bash main.sh


#===========================================
# Closure
#===========================================

echo -e "\n-------------------------------------\n"
echo "* Job completed. Job ID: $SLURM_JOB_ID"

conda deactivate
echo "* Execution script finished."