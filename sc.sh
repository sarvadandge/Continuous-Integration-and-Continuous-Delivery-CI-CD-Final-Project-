#!/bin/bash

echo "Setting up project..."

# Init git if not already
if [ ! -d ".git" ]; then
  git init
  echo "Git repo initialized"
fi

# Create folders
mkdir -p .github/workflows
mkdir -p .tekton

# -----------------------------
# README.md
# -----------------------------
cat <<EOF > README.md
# Product Catalog CI/CD Project

This project demonstrates a CI/CD pipeline using GitHub Actions and OpenShift Pipelines.

## Features
- Linting with flake8
- Unit testing with nose
- Tekton pipeline integration
- OpenShift deployment
EOF

# -----------------------------
# GitHub Actions Workflow
# -----------------------------
cat <<EOF > .github/workflows/workflow.yml
name: CI Pipeline

on:
  push:
    branches: [ main ]

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
    - name: Checkout code
      uses: actions/checkout@v3

    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: "3.9"

    - name: Install dependencies
      run: |
        pip install flake8 nose

    - name: Lint with flake8
      run: |
        flake8 .

    - name: Run unit tests
      run: |
        nosetests
EOF

# -----------------------------
# Tekton Tasks
# -----------------------------
cat <<EOF > .tekton/tasks.yml
apiVersion: tekton.dev/v1beta1
kind: Task
metadata:
  name: cleanup
spec:
  steps:
    - name: cleanup
      image: alpine
      script: |
        echo "Cleaning workspace..."
        rm -rf /workspace/*

---
apiVersion: tekton.dev/v1beta1
kind: Task
metadata:
  name: nose-tests
spec:
  steps:
    - name: test
      image: python:3.9
      script: |
        pip install nose
        nosetests
EOF

# -----------------------------
# Git commit
# -----------------------------
git add .
git commit -m "Add CI/CD setup (README, GitHub Actions, Tekton tasks)"

echo "Files created and committed successfully!"

# Optional: push if remote exists
if git remote | grep origin > /dev/null; then
  git branch -M main
  git push -u origin main
  echo "Changes pushed to GitHub!"
else
  echo "No remote found. Add one using:"
  echo "git remote add origin <your-repo-url>"
fi