#!/bin/bash

# Hugo to GitHub Pages deployment script
set -e  # Exit on any error

echo "🏗️  Building Hugo site..."
hugo

echo "📦 Preparing gh-pages branch..."

# Store the public directory path
PUBLIC_DIR="public"

# Check if public directory exists
if [ ! -d "$PUBLIC_DIR" ]; then
    echo "❌ Error: public directory not found. Build may have failed."
    exit 1
fi

# Check if gh-pages branch exists remotely
if git ls-remote --exit-code --heads origin gh-pages >/dev/null 2>&1; then
    echo "✓ gh-pages branch exists"
    # Fetch the latest gh-pages branch
    git fetch origin gh-pages
    BRANCH_EXISTS=true
else
    echo "ℹ️  gh-pages branch doesn't exist yet, will create it"
    BRANCH_EXISTS=false
fi

# Create a temporary directory for gh-pages
TEMP_DIR=$(mktemp -d)
echo "📁 Using temporary directory: $TEMP_DIR"

# Initialize git in temp directory
cd "$TEMP_DIR"
git init
git remote add origin "$(git -C "$OLDPWD" remote get-url origin)"

if [ "$BRANCH_EXISTS" = true ]; then
    # Checkout existing gh-pages branch
    git fetch origin gh-pages
    git checkout -b gh-pages origin/gh-pages
else
    # Create new orphan branch
    git checkout --orphan gh-pages
fi

# Remove all existing files
git rm -rf . 2>/dev/null || true

# Copy built site to temp directory
echo "📋 Copying built site..."
cp -r "$OLDPWD/$PUBLIC_DIR"/* .

# Add CNAME file if you have a custom domain (optional)
# echo "yourdomain.com" > CNAME

# Create .nojekyll file to prevent GitHub from processing with Jekyll
touch .nojekyll

# Stage all changes
git add .

# Commit changes
COMMIT_MSG="Deploy Hugo site: $(date '+%Y-%m-%d %H:%M:%S')"
if git diff --staged --quiet; then
    echo "ℹ️  No changes to commit"
else
    echo "💾 Committing changes..."
    git commit -m "$COMMIT_MSG"
    
    # Push to gh-pages branch
    echo "🚀 Pushing to gh-pages..."
    git push origin gh-pages --force
    
    echo "✅ Deployment successful!"
fi

# Cleanup
cd "$OLDPWD"
rm -rf "$TEMP_DIR"

echo "🎉 Done!"
