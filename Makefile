ENV_NAME=synthetic_dataset
IMAGE_NAME=$(ENV_NAME)_image

# ========= ENV MANAGEMENT =========
create_env:
	@echo "Creating conda environment for $(ENV_NAME)..."
	@echo "This may take a few minutes, please be patient."
	@echo "Using the conda_env.yml file to create the environment."
	conda env create -n $(ENV_NAME) -f conda_env.yaml

activate_env:
	@echo "To activate the conda env ==> conda activate $(ENV_NAME)"
	@echo "To deactivate, run 'conda deactivate'."

remove-env:
	@echo "Removing the conda environment"
	conda env remove -n $(ENV_NAME) || true

# ========= ENV SETUP =========
install_requirements:
	@echo "Installing versioned requirements for $(ENV_NAME)..."
	@echo "This may take a few minutes, please be patient."
	pip install -r requirements.txt --retries 10 --resume-retries 5

install_base_requirements:
	@echo "Installing un-versioned requirements for $(ENV_NAME)..."
	@echo "NOTE: This will install the latest versions of the packages."
	@echo "This may take a few minutes, please be patient."
	pip install -r requirements_base.txt --retries 10 --resume-retries 5

# ========= NEEDED FILES =========
copy_src:
	@echo "Copying only needed files from src to the directory..."
	@echo "This will create an src folder if not available in the current directory."
	@mkdir -p src
	@echo "Copying key files..."

	@echo "Copying src files..."

	@echo "Copying src support files..."


# ========= SCRIPT EXECUTION =========
run_local:
	@echo "Running $(JOB_NAME) script locally..."
	python main.py

run_image_local:
	@echo "Running $(JOB_NAME) LOCAL docker image..."
	docker run -it $(IMAGE_NAME)-local

run_image:
	@echo "Running $(JOB_NAME) LINUX docker image..."
	docker run -it $(IMAGE_NAME)-image

# ========= CONTAINERIZATION =========
build_docker_local:
	@echo "Building  for testing on Mac..."
	@echo "This will take a while if there has been major changes in requirements.txt or the dockerfile..."
	docker build -t $(IMAGE_NAME)-local -f Dockerfile .

build_docker:
	@echo "Building dockerfile..."
	@echo "This will take a while if there has been major changes in requirements.txt or the dockerfile..."
	docker build --platform="linux/amd64" -t $(IMAGE_NAME)-image -f Dockerfile .

clean_docker:
	@echo "Removing dangling docker images..."
	@echo "This will remove all dangling images that are not tagged."
	@echo "This may take a while if there are many dangling images."
	docker image rm -f $$(docker images -f dangling=true -q)

