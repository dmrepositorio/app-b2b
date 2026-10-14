#!/bin/bash

cp scripts/server.py build/web/
cd build/web/ || exit
python3 server.py
