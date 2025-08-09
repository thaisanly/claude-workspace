#!/bin/bash

# Kill existing tmux sessions if they exist
tmux kill-session -t api 2>/dev/null
tmux kill-session -t admin 2>/dev/null
tmux kill-session -t marketplace 2>/dev/null
tmux kill-session -t dealer 2>/dev/null

echo "All services Stop in tmux sessions:"
tmux ls
