# Placeholder dev tfvars. Override per-app settings via deployments/<app>/tfvars/dev.tfvars
# Dev environment configuration for TestBiz/TestApp1
customer = "testbiz"
app_name = "testapp1"

dev_region          = "eastus2"
qa_primary_region   = "eastus2"
qa_secondary_region = "westus2"
prod_primary_region = "eastus2"
prod_secondary_region = "westus2"

allowed_models = {
  dev            = ["gpt-35-turbo", "text-embedding-ada-002"]
  qa_primary     = ["gpt-35-turbo", "text-embedding-ada-002"]
  qa_secondary   = ["gpt-35-turbo"]
  prod_primary   = ["gpt-35-turbo"]
  prod_secondary = ["gpt-35-turbo"]
}

onprem_ip_ranges = [
  "10.42.0.0/16"
]

tags = {
  owner       = "ai.platform@bank.example"
  cost_center = "AI1001"
  data_domain = "AzureOpenAI"
}
