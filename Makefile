# The module is plain Python, so one tarball serves every platform ("any").
# run.sh builds the virtual environment on the machine at first start.
MODULE_FILES := meta.json run.sh requirements.txt $(shell find src -name '*.py')
VENV := viam-env
# viam-sdk needs Python 3.10 or newer; override with e.g. make test PYTHON=python3.11.
PYTHON ?= python3

.PHONY: module setup test clean

module: module.tar.gz

module.tar.gz: $(MODULE_FILES)
	tar -czf $@ $(MODULE_FILES)

# A local virtual environment for testing, like the one run.sh creates.
setup: $(VENV)/.installed

$(VENV)/.installed: requirements.txt
	$(PYTHON) -m venv $(VENV)
	$(VENV)/bin/pip install --upgrade -r requirements.txt
	touch $@

# Compiles every source file and imports the module, which registers its model.
test: setup
	$(VENV)/bin/python -m py_compile $(filter %.py,$(MODULE_FILES))
	$(VENV)/bin/python -c 'import src'
	bash -n run.sh

clean:
	rm -rf module.tar.gz $(VENV)
