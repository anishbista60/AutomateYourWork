#!/bin/bash

# Configuration
TARGET_ACR=""  # Replace with your ACR name (without .azurecr.io)
SOURCE_REGISTRY="<account_id>.dkr.ecr.us-east-1.amazonaws.com" # Replace with your source AWS registry
AWS_REGION="us-east-1" # Replace with actual region

# Get AWS ECR password
echo "Getting AWS ECR credentials..."
AWS_PASSWORD=$(aws ecr get-login-password --region $AWS_REGION)

if [ -z "$AWS_PASSWORD" ]; then
    echo "ERROR: Failed to get AWS ECR password. Make sure AWS CLI is configured."
    exit 1
fi

echo "AWS credentials obtained successfully."
echo "Starting image import to ACR: $TARGET_ACR"
echo "=========================================="

# Function to import image
import_image() {
    local image=$1
    local source_image="${SOURCE_REGISTRY}/${image}"
    
    echo ""
    echo "Importing: $image"
    echo "From: $source_image"
    
    az acr import \
        --name $TARGET_ACR \
        --source $source_image \
        --image $image \
        --username AWS \
        --password $AWS_PASSWORD \
        --force
    
    if [ $? -eq 0 ]; then
        echo "✓ SUCCESS: $image"
    else
        echo "✗ FAILED: $image"
        echo "$image" >> failed_imports.txt
    fi
}

# Array of all images from AWS ECR
declare -a ECR_IMAGES=(
    "image_name",
    "another_image",
---- So on ----- # Pass all the image name 
)

# Clear failed imports log
rm -f failed_imports.txt

# Import all ECR images
echo "=========================================="
echo "Importing images from AWS ECR..."
echo "Total images to import: ${#ECR_IMAGES[@]}"
echo "=========================================="

for image in "${ECR_IMAGES[@]}"; do
    import_image "$image"
done

echo ""
echo "=========================================="
echo "ALL IMPORTS COMPLETED!"
echo "=========================================="

# Summary
if [ -f failed_imports.txt ]; then
    echo ""
    echo "⚠ WARNING: Some imports failed. Check failed_imports.txt"
    echo "Failed images:"
    cat failed_imports.txt
else
    echo ""
    echo "✓ All images imported successfully!"
fi

echo ""
echo "You can verify imported images with:"
echo "az acr repository list --name $TARGET_ACR --output table"
