#!/bin/bash

# Git Worktree Creator
# Creates a new git worktree from a base branch
# Designed to run in a bare repository

set -e

# Display usage information
usage() {
    cat << EOF
Usage: $(basename "$0") <branch_name> [folder_name] <base_branch>

Create a new git worktree with automatic branch creation.

Parameters:
  branch_name  - Name of the branch to create (required)
                 Can include path structure (e.g., feature/my-feature)
  folder_name  - Name of the worktree folder (optional)
                 If omitted, uses the last part of branch_name
  base_branch  - The branch to create from (required)
                 e.g., main, develop, origin/master

Examples:
  # Create worktree with auto-generated folder name
  $(basename "$0") feature/new-feature main

  # Create worktree with specific folder name
  $(basename "$0") feature/new-feature my-feature-work develop

  # Branch with path structure
  $(basename "$0") user/feature/experimental ./experimental-work staging

EOF
    exit 1
}

# Validate minimum arguments
if [ $# -lt 2 ]; then
    echo "Error: Insufficient arguments"
    echo ""
    usage
fi

# Parse arguments
branch_name=$1

if [ $# -eq 2 ]; then
    # Two arguments: branch_name and base_branch
    base_branch=$2
    folder_name=""
elif [ $# -eq 3 ]; then
    # Three arguments: branch_name, folder_name, and base_branch
    folder_name=$2
    base_branch=$3
else
    echo "Error: Too many arguments"
    echo ""
    usage
fi

# Extract the last part of branch_name if it contains path separators
short_branch_name="${branch_name##*/}"

# Use short_branch_name as folder_name if not provided
if [ -z "$folder_name" ]; then
    folder_name="$short_branch_name"
fi

# Validate required parameters
if [ -z "$branch_name" ] || [ -z "$base_branch" ]; then
    echo "Error: branch_name and base_branch are required"
    usage
fi

# Display configuration
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  🌳 Git Worktree Creator"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Branch name:     $branch_name"
echo "  Folder name:     $folder_name"
echo "  Base branch:     $base_branch"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Step 1: Fetch the base branch
echo "📥 Step 1: Fetching '$base_branch' from origin..."
if ! git fetch origin "$base_branch":"$base_branch"; then
    echo "❌ Error: Failed to fetch '$base_branch' from origin"
    echo "   Make sure the branch exists and you have access to the remote"
    exit 1
fi
echo "✅ Fetch completed successfully"
echo ""

# Step 2: Create the worktree
echo "🔧 Step 2: Creating worktree with new branch..."
if ! git worktree add -b "$branch_name" "$folder_name" "origin/$base_branch"; then
    echo "❌ Error: Failed to create worktree"
    echo "   Check if the folder already exists or branch name is invalid"
    exit 1
fi
echo "✅ Worktree created successfully"
echo ""

# Display next steps
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ✨ Ready to work!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Next steps:"
echo "  1. cd $folder_name"
echo "  2. Make your changes"
echo "  3. Push the branch: git push -u origin $branch_name"
echo ""
echo "View all worktrees: git worktree list"
echo "Remove worktree:    git worktree remove $folder_name"
echo ""
