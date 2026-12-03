# Repository tasks. Run `just` to list them.
zensical := "uvx zensical==0.1.5"

default:
    @just --list

# Serve the docs with live reload at http://localhost:8000
docs:
    {{zensical}} serve

# Build the docs site into site/ (what GitHub Pages publishes)
docs-build:
    {{zensical}} build --clean

# Run every security scanner over this repository
scan:
    sec-scan
