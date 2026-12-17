#!/bin/bash
cd `dirname $0`

if [ -f .installed ]
  then
    source viam-env/bin/activate
  else
    python3 -m pip install --user virtualenv --break-system-packages
    python3 -m venv viam-env
    source viam-env/bin/activate
    pip3 install --upgrade -r requirements.txt
    if [ $? -eq 0 ]
      then
        touch .installed
      else
        # Starting without the requirements only crash-loops on a missing import.
        # viam-sdk needs Python 3.10 or newer.
        echo "Installing requirements failed (python3 is $(python3 --version 2>&1)); viam-sdk needs Python 3.10 or newer." >&2
        exit 1
    fi
fi

# Be sure to use `exec` so that termination signals reach the python process,
# or handle forwarding termination signals manually
exec python3 -m src $@
