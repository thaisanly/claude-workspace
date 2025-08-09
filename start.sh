#!/bin/bash

# Kill existing tmux sessions if they exist
tmux kill-session -t api 2>/dev/null
tmux kill-session -t admin 2>/dev/null
tmux kill-session -t marketplace 2>/dev/null
tmux kill-session -t dealer 2>/dev/null

# Start api API
tmux new-session -d -s api -c ./sellup-api "yarn start:dev --host 0.0.0.0"

# Start admin frontend
tmux new-session -d -s admin -c ./sellup-frontend "yarn run dev:admin --host 0.0.0.0"

# Start marketplace frontend
tmux new-session -d -s marketplace -c ./sellup-frontend "yarn run dev:marketplace --host 0.0.0.0"

# Start dealer frontend
tmux new-session -d -s dealer -c ./sellup-frontend "yarn run dev:dealer --host 0.0.0.0"

echo "Stringing all service in tmux sessions:"
tmux ls
