#!/bin/bash

set -e

cd "$(dirname "$0")"

export DB_PASSWORD="$(cat "$HOME/.config/nbp-etl/db_password")"

.venv/bin/python main.py