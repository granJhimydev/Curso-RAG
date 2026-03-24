#!/bin/bash
set -e  # Detener si hay error

# Variables (nombres únicos para evitar conflictos globales)
RESOURCE_GROUP="rg-rag-platzi-jhimy"
LOCATION="eastus2"
OPENAI_NAME="openai-rag-platzi-jhimy"
SEARCH_NAME="search-rag-platzi-jhimy"
DEPLOYMENT_NAME="gpt-4o"
MODEL_NAME="gpt-4o"
MODEL_VERSION="2024-11-20"
SKU="S0"

# 0. Registrar providers necesarios
echo "📦 Registrando providers..."
az provider register --namespace Microsoft.CognitiveServices --wait
az provider register --namespace Microsoft.Storage --wait
az provider register --namespace Microsoft.Search --wait

# 1. Crear grupo de recursos
echo "🔧 Creando grupo de recursos..."
az group create --name $RESOURCE_GROUP --location $LOCATION

# 2. Crear recurso de Azure OpenAI
az cognitiveservices account create --name $OPENAI_NAME  --resource-group $RESOURCE_GROUP --kind OpenAI --sku $SKU --location $LOCATION --yes --custom-domain $OPENAI_NAME

# 3. Desplegar modelo GPT-4
az cognitiveservices account deployment create --name $OPENAI_NAME --resource-group $RESOURCE_GROUP --deployment-name $DEPLOYMENT_NAME --model-name $MODEL_NAME --model-version $MODEL_VERSION --model-format OpenAI --sku Standard --sku-capacity 1

# 3.1 Crear cuenta de almacenamiento con acceso público
STORAGE_NAME="storageragplatzi$RANDOM"
az storage account create --name $STORAGE_NAME --resource-group $RESOURCE_GROUP --location $LOCATION --sku Standard_LRS --kind StorageV2 --public-network-access Enabled --allow-blob-public-access true

# 4. Crear Azure AI Search
az search service create --name $SEARCH_NAME --resource-group $RESOURCE_GROUP --location $LOCATION --sku basic --partition-count 1 --replica-count 1

# 5. Obtener claves y endpoints
echo "🔑 Azure OpenAI Key:"
az cognitiveservices account keys list --name $OPENAI_NAME --resource-group $RESOURCE_GROUP

echo "🔑 Azure AI Search Key:"
az search admin-key show --service-name $SEARCH_NAME --resource-group $RESOURCE_GROUP

echo "✅ ¡Entorno RAG listo para usar!"