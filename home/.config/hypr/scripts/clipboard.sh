#!/usr/bin/env bash
# Clipboard history picker (cliphist + wofi).
cliphist list | wofi --dmenu --prompt "clipboard" | cliphist decode | wl-copy
