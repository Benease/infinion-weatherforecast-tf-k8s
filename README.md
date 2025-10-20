Infinion Weather API Deployment
Overview
This project deploys the infinion-weather-api, an ASP.NET Core Web API, to Azure Kubernetes Service (AKS) using Terraform for infrastructure provisioning, GitHub Actions for continuous integration and deployment (CI/CD), and Kubernetes manifests for deploying the application. The API is containerized and stored in Azure Container Registry (ACR), with a Kubernetes LoadBalancer service exposing it externally. The deployment prioritizes security through Azure Role-Based Access Control (RBAC), managed identities, and network policies, ensuring a robust and scalable production environment.

Architecture

Resource Group (RG): Central container for all Azure resources, named dynamically with a random prefix for uniqueness.
Azure Container Registry (ACR): Stores the infinion-weather-api Docker image, configured with a Premium SKU for advanced security features like vulnerability scanning and content trust.
Azure Kubernetes Service (AKS): Hosts the API with a single node initially, scalable to multiple nodes, using a managed identity for secure interactions with ACR.
Deployment: Kubernetes Deployment runs two replicas of the API with non-root containers, resource limits, and a NetworkPolicy for traffic control, exposed via a LoadBalancer.
CI/CD: GitHub Actions pipeline automates building and pushing the Docker image to ACR on code pushes to the main branch.


Deployment Steps
The deployment process was executed systematically, starting with local validation, followed by infrastructure setup, CI/CD automation, and AKS deployment.
1. Local Setup and Validation

Installed the .NET 8 SDK to support development and build tasks for the ASP.NET Core application.
Built the project locally to verify compilation, addressing issues with multiple project files in the directory.
Ran the application on localhost, resolving a port conflict on 5167 to confirm functionality.
Tested the API locally using browser requests or API calls to ensure expected behavior.
Established an SSH tunnel from a Windows machine to an Ubuntu VM, forwarding port 5167, to simulate remote access and validate API connectivity.

2. Containerization

Created a GitHub repository for the application code at https://github.com/Benease/infinion-assessment.git and pushed the project.
Added a Dockerfile to containerize the API using a multi-stage build for efficiency, along with a .dockerignore file to exclude unnecessary files.
Built and tested the Docker image locally, confirming it ran correctly and responded to API requests.

3. Infrastructure Provisioning with Terraform

Created a separate GitHub repository for Terraform configurations to manage the resource group, ACR, and AKS.
Developed Terraform modules, split into separate files for main configuration, variables, outputs, and providers, to provision:
A resource group with a unique name.
An ACR instance with a Basic SKU, disabled admin user, and content trust for secure image storage.
An AKS cluster with a single node, managed identity, Azure RBAC, Azure Policy.


Configured a service principal for Terraform authentication, granting the Contributor role to manage Azure resources securely. The service principal’s credentials were stored as environment variables to avoid hardcoding secrets.
Executed Terraform commands to initialize, validate, plan, and apply the configuration, generating outputs for resource group name, ACR login server, AKS cluster name, and kubeconfig.

4. CI/CD Pipeline with GitHub Actions

Set up a GitHub Actions pipeline to automate building and pushing the Docker image to ACR on pushes to the master branch.
Reused the same service principal (created for Terraform) for GitHub Actions to authenticate with Azure and ACR. Stored its credentials (client ID, client secret, tenant ID, subscription ID) and ACR credentials (username, password, login server) as GitHub repository secrets for secure access.
Pushed changes to the main branch, triggering the pipeline to build the Docker image and push it to ACR, where it was stored for AKS deployment.

5. AKS Deployment

Generated a kubeconfig for the AKS cluster using Azure CLI, enabling interaction with the cluster via kubectl.
Configured AKS to pull images from ACR by assigning the AcrPull role to the AKS managed identity, leveraging Azure RBAC for secure access control.
Created Kubernetes manifests to define a Deployment (two replicas, health probes), a LoadBalancer Service, and a NetworkPolicy to restrict pod traffic.
Applied the manifests to AKS, deploying the API and exposing it externally via a public IP.
Tested the deployment by accessing the API’s endpoints through the LoadBalancer’s external IP, verifying functionality.

Security Best Practices

Azure RBAC:
Used a service principal with the Contributor role for GitHub Actions to manage resources and push images securely.
Assigned the AcrPull role to the AKS managed identity, ensuring least-privilege access to ACR for image pulls, a core component of Azure RBAC.
Enabled Azure RBAC in AKS for cluster-level access control, complementing Kubernetes RBAC for pod and user permissions.


ACR: Configured with Basic SKU 
AKS: Utilized a managed identity, enabled Azure Policy for compliance, used a CNI network plugin for advanced networking.
Pipeline: Secured GitHub Actions with repository secrets.

