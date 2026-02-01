<div class="github-widget" data-repo="Code-and-Sorts/awesome-copilot-agents"></div>
<!--lint disable remark-lint:awesome-list-item-->

#

<!-- [![Awesome](https://awesome.re/badge-flat2.svg)](https://awesome.re) -->
<div align="center">
  <img src="https://raw.githubusercontent.com/Code-and-Sorts/awesome-copilot-agents/master/./imgs/awesome-github-copilot.svg?sanitize=true" alt="Awesome Copilot Instructions" height="300">
</div>

<h4 align="center">✨ A curated list of awesome GitHub instructions, prompt and chat mode markdown files for enhancing your GitHub Copilot AI experience.</h4>

<!--lint enable remark-lint:awesome-badge-->

<p align="center">
  <a href="https://awesome.re">
    <img src="https://awesome.re/badge-flat2.svg" alt="Awesome">
  </a>
</p>

<hr>

<p align="center">
 <a href="CONTRIBUTING.md">📖 Contribution Guide</a>
</p>
<br>



## Why Copilot Instructions

`copilot-instructions.md` and `*.instructions.md` files help guide GitHub Copilot by providing contextual details about your repository such as the type of workflow your team follows, tools and other project specific details such as coding style, frameworks used or project specific rules.

### Azure Cloud Development collection

- For Azure-focused prompts and patterns, see the official collection: [Azure Cloud Development](https://github.com/github/awesome-copilot/blob/main/collections/azure-cloud-development.md). Use it as a reference; keep local instructions in `.github/copilot/instructions/` aligned to our repo.
- Key items in that collection you may want to mirror locally:
  - Agents: `azure-principal-architect`, `azure-saas-architect`, `azure-logic-apps-expert`, `azure-verified-modules-bicep`, `azure-verified-modules-terraform`, `terraform-azure-planning`, `terraform-azure-implement`.
  - Instructions: `bicep-code-best-practices.instructions.md`, `terraform.instructions.md`, `terraform-azure.instructions.md`, `azure-verified-modules-terraform.instructions.md`, `azure-functions-typescript.instructions.md`, `azure-logic-apps-power-automate.instructions.md`, `azure-devops-pipelines.instructions.md`, `containerization-docker-best-practices.instructions.md`, `kubernetes-deployment-best-practices.instructions.md`.
  - Prompts: `azure-resource-health-diagnose.prompt.md`, `az-cost-optimize.prompt.md` (local copies live in `.github/prompts/`).

**Tip**: Learn more about Copilot Instructions in the [VS Code documentation](https://code.visualstudio.com/docs/copilot/copilot-customization).

## Instructions

Instructions provides Copilot with repository-specific context, such as coding standards, frameworks, or workflows, to improve code suggestions.

### Boilerplates & Templates

#### Templates

- [General Language](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/boilerplate-and-templates/standard-language.instructions.md) - Standard language template to build instruction files.

#### Boilerplate

- [Standard IaC Tools Boilerplate](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/boilerplate-and-templates/standard-iac-tools.instructions.md) - Standard tool boilerplate for infrastructure-as-code tools.

### Language & Stack

#### C

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/c/c.instructions.md) - System libraries, CLI tools, and embedded applications with POSIX/GNU libc.

#### C-Sharp

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/csharp/csharp.instructions.md) - .NET applications with modern C# patterns and best practices.

#### C++

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/cplusplus/cplusplus.instructions.md) - Modern C++ development with STL, RAII, and performance optimization.

#### Go

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/go/go.instructions.md) - Go for microservices, CLI tools, and concurrent applications.

#### Java

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/java/java.instructions.md) - Enterprise Java development with Spring framework and modern patterns.

#### JavaScript

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/javascript/javascript.instructions.md) - Modern JavaScript with ES6+, Node.js, and browser development.

#### Kotlin

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/kotlin/kotlin.instructions.md) - Kotlin for Android development and multi-platform projects.

#### Lua

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/lua/lua.instructions.md) - Lua scripting for embedded systems, game development, and automation.

#### Python

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/python/python.instructions.md) - Python development for web applications, data science, and automation.

#### Rust

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/rust/rust.instructions.md) - Systems programming with Rust's ownership model and memory safety.

#### Swift

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/swift/swift.instructions.md) - iOS and macOS development with Swift and SwiftUI.

#### TypeScript

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/languages/typescript/typescript.instructions.md) - TypeScript development for web and Node.js applications.

### Framework / Library

#### Cobra CLI (Go)

- [Charmbracelet Bubbles CLI](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/frameworks/cobra-cli-go/charmbracelet-cli.instructions.md) - Interactive terminal applications with Charm's Bubble Tea framework and Golang Cobra CLI.

#### Node.js (TypeScript)

- [Azure Function App](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/frameworks/nodejs-typescript/azure-function-app.instructions.md) - Azure Function Apps using TypeScript Node.js.
- [Express API](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/frameworks/nodejs-typescript/express-api.instructions.md) - REST API development with Express.js and TypeScript Node.js.

### Tools


#### Drupal

- [Standard Focus for Drupal 11](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/tools/cms/drupal/drupal-11.instructions.md) - Drupal 11 module and theme development.

#### Infra as Code (IaC)

##### Terraform

- [Standard Focus](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/tools/infra-as-code/terraform/terraform.instructions.md) - Standard Terraform instructions.
- [Azure Verified Modules](https://github.com/github/awesome-copilot/blob/main/instructions/azure-verified-modules-terraform.instructions.md) - Guidance for using Azure Verified Modules with Terraform.
- [Atmos](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/tools/infra-as-code/terraform/atmos-terraform.instructions.md) - Terraform workflow orchestration with Atmos framework.

### Workflows

#### AI Development Instructions

A comprehensive workflow for AI-assisted development featuring structured approaches to planning, task generation, and execution.

- [PRD Creation](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/workflows/ai-development-instructions/prd-creation.instructions.md) - Create detailed Product Requirements Documents.
- [Task Generation](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/workflows/ai-development-instructions/task-generation.instructions.md) - Break PRDs into actionable development tasks.
- [Task Execution](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/instructions/workflows/ai-development-instructions/task-execution.instructions.md) - Systematic task execution with proper testing and Git practices.

## Prompts

Prompts are reusable tasks or workflow instructions that help guide Copilot to perform specific actions or generate certain outputs.

### AI Development Tasks

A comprehensive workflow for AI-assisted development featuring structured approaches to planning, task generation, and execution.

- [PRD Creation Prompt](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/prompts/ai-development-tasks/prd-creation.prompt.md) - Create detailed Product Requirements Documents using prompt tasks.
- [Task Generation Prompt](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/prompts/ai-development-tasks/task-generation.prompt.md) - Break PRDs into actionable development tasks using prompt tasks.
- [Task Execution Prompt](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/prompts/ai-development-tasks/task-execution.prompt.md) - Systematic task execution with proper testing and Git practices using prompt tasks.

### Azure Operations Prompts (Local)

- `az-cost-optimize.prompt.md` in `.github/prompts/` - Azure cost optimization workflow (MCP-first, IaC-aware, creates optimization issues and EPIC).
- `azure-resource-health-diagnose.prompt.md` in `.github/prompts/` - Resource health assessment, diagnostics via telemetry, and remediation planning.

## Chat Modes

Chat modes in VS Code are predefined settings that customize the Copilots behavior for tasks like asking questions, editing code, or autonomous coding. You can switch between modes anytime in the Chat view based on your needs.

The built-in available chat modes are:

- Agent mode
- Plan
- Ask mode
- Edit mode
- Custom chat modes (create your own)

[Learn more](https://code.visualstudio.com/docs/copilot/chat/copilot-chat#_switch-between-chat-modes) about the built-in chat modes, how to customize them and how to switch between them.

### AI Development Mode

- [Architect](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/chatmodes/ai-development-mode/architect.chatmode.md) - Design and plan software systems.
- [Clean Code](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/chatmodes/ai-development-mode/clean-code.chatmode.md) - Write clean, readable, and maintainable code using clean code best practices.
- [Debugger](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/chatmodes/ai-development-mode/debugger.chatmode.md) - Debug your application code to find a fix.
- [PRD Creation](https://github.com/Code-and-Sorts/awesome-copilot-instructions/tree/main/chatmodes/ai-development-mode/prd-creation.chatmode.md) - Build Product Requirements Document (PRD).

## How to Use

### Setup Copilot in VSCode

1. Hover over the Copilot icon in the Status Bar and select Set up Copilot.
2. Select **Sign in** to sign in to your GitHub account or **Use Copilot** if you're already signed in.

**Tip**: Read more about setting up [VS Code Copilot](https://code.visualstudio.com/docs/copilot/setup).

### Setup Instructions

1. Create instruction files using the latest naming conventions:
    1. Workspace instructions (place `*.instructions.md` files in `.github/copilot/instructions/` directory).
    2. Workspace prompts (place `*.prompt.md` files in `.github/prompts/` directory).
    3. Workspace chat modes (place `*.chatmode.md` files in `.github/chatmodes` directory).
    4. Workspace single instruction (place `copilot-instructions.md` in `.github` directory).

#### File Types

##### Instruction Files

`.instructions.md` - Contextual instructions that apply to specific files or file types.

##### Prompt Files

`.prompt.md` - Reusable prompts for specific tasks or workflows.

##### Chat Mode Files

`.chatmode.md` - Predefined configurations that enable you to tailor the AI chat behavior in VS Code for specific tasks.

##### Formatting

Use YAML front matter to specify metadata like `applyTo`, `mode`, and `description`.

## Contributing

All contributions are welcome! If you would like to share instruction files (`.instructions.md`), prompt files (`.prompt.md`) or chat modes (`.chatmode.md`), see the [contribution guide](https://github.com/Code-and-Sorts/awesome-copilot-agents/blob/master/CONTRIBUTING.md) for details.

## Azure Developer CLI Sandbox Specification

### Objectives

- Provide a single `azd up` entry point for provisioning the secure Azure OpenAI landing zone in sandbox mode while preserving the existing Terraform root module.
- Support selectable targets (`dev`, `qa`, `prod`, or `all`) for both initial deployment and incremental updates so engineers can promote changes safely.
- Expose an on-demand private tunnel from the engineer’s workstation into the sandbox VNet for validation of private endpoints without opening public access.
- Capture deployment telemetry (start/end times, per-component durations, exit status) in wrapper scripts to simplify auditing and troubleshooting.
- Treat each deployment as **app-scoped**: a single request stands up sandbox/dev first, then can layer QA and Prod for that same app without redeploying unrelated tenants.

### azd Project Layout

```text
.
├── azure.yaml                     # azd project metadata + US region guardrails
├── .azure/                        # local azd env metadata (gitignored)
├── azd/                           # placeholder for azd artifacts
├── deployments/
│   └── <appName>/
│       ├── metadata.yaml          # CAF/WAF metadata + tagging contract
│       └── tfvars/                # per-environment overrides for terraform
├── terraform/                     # existing Terraform root module
├── scripts/
│   ├── azd-up.ps1                 # wrapper capturing duration + logging
│   ├── azd-down.ps1               # teardown with the same telemetry contract
│   ├── azd-plan.ps1               # executes terraform plan per target env
│   ├── report-latest.ps1          # summarizes telemetry into Markdown tables
│   ├── Validate-RegionDependencies.ps1  # US-region/SKU compatibility gate
│   ├── New-AppDeployment.ps1      # scaffolds app catalog + tfvars bundles
│   ├── New-RuntimeEnv.ps1         # scaffolds azd environment metadata
│   ├── sandbox-deploy/
│   │   ├── Deploy-Sandbox.ps1     # deploys app-scoped sandbox
│   │   └── Undeploy-Sandbox.ps1   # tears down sandbox
│   └── Modules/
│       └── Telemetry.psm1         # shared timestamping + JSON logging helpers
├── docs/
│   ├── azd-playbook.md            # operations guide & Jenkins parity notes
│   └── implementation-plan.md     # living task tracker for automation work
├── Pipelines/
│   └── Jenkins/
│       ├── Jenkinsfile             # CI pipeline entrypoint
│       ├── environments.json       # environment/subscription mapping
│       └── business-units.json     # allowed business units for pipeline inputs
├── state-backups/                 # timestamped copies pulled before plan/destroy
└── dist/
    └── terraform-bundle.zip       # clean artifact handed to Jenkins/platform
```

### Environment Selection & Lifecycle

- Declare an `environment` parameter in `azure.yaml` that maps to Terraform variable files (`terraform/envs/<env>.tfvars`) and app-specific overrides (`deployments/<app>/tfvars/<env>.tfvars`).
- Allow `azd env set target_env=<dev|qa|prod|all>` to toggle the desired scope. Wrapper scripts must default to `dev` but accept overrides via `--target`.
- `azd up --no-prompt` → runs `terraform init/plan/apply` through the wrapper and records component durations (network, key vault, openai, monitoring) in `scripts/logs/<env>-<timestamp>.json`.
- `azd down` leverages the same wrappers to destroy only the selected environment or, when `--target all`, performs batched destroys respecting dependency order.
- Wrapper scripts require remote state to exist before `up`/`down`; each run executes `terraform state pull` and writes a timestamped snapshot to `state-backups/<env>/<utc-timestamp>.tfstate` so operators can recover if the backend blob is corrupted.
- Maintain a `deployments/<appName>/` catalog containing TFVAR overlays per environment so each app's sandbox/qa/prod scope stays isolated and can be extended independently (e.g., deploy sandbox for App A today, add QA later without touching App B).

### Sandbox Tunnel Workflow (Optional)

- Use bastion tunnel scripts when a private endpoint tunnel is required for validation.
- Keep tunnel artifacts out of this repo; store connection metadata in local `.azure/` paths only.

### Terraform Update Path

- Developers modify code under `terraform/` as usual.
- `pwsh ./scripts/azd-plan.ps1 -AppName <app> -Environment qa -TfVarsPath deployments/<app>/tfvars/qa.tfvars` runs `terraform plan` inside the azd-managed state backend so engineers can preview changes for a single environment without touching others.
- `pwsh ./scripts/azd-up.ps1 -AppName <app> -Environment prod -Components openai,monitoring` supports partial applies by passing `-target` flags to Terraform (still orchestrated through azd to keep credentials consistent).
- App-level variable files include CAF/WAF-compliant metadata (`caf` = Cloud Adoption Framework, `waf` = Well-Architected Framework) such as `business_unit`, `application_name`, `criticality`, and `data_classification`. Wrapper scripts must ensure these tags propagate to every Azure resource via locals and default tags.

### Telemetry & Logging Requirements

- All wrapper scripts must emit structured JSON lines with: `timestamp`, `command`, `env`, `component`, `duration_ms`, `status`, and optional `error` fields.
- Logs persist under `scripts/logs/` and an optional summary can be appended to the team runbook for quick human review.
- Failures trigger a non-zero exit code and summarize the failing Terraform resource plus elapsed time.
- Provide a `scripts/report-latest.ps1` helper that collates the most recent run (per environment) into a Markdown table showing each component’s duration.

### azd Development Practices for Terraform Landing Zone

- **Single Source for Providers:** Keep `terraform/versions.tf` authoritative and let `azd` invoke `terraform` via the wrapper scripts rather than relying on `azd pipeline config`. This keeps provider upgrades centralized and auditable.
- **Environment Sync:** Use `azd env refresh` after any manual Azure change so local `.env` files stay aligned with Key Vault/Storage outputs. Each refresh should regenerate the `terraform/envs/<env>.tfvars` template.
- **`azd pipeline config` Guardrails:** Store the generated pipeline configuration under `Pipelines/Jenkins/` but run it through the wrappers so the same logging/telemetry applies whether engineers execute `azd up` locally or via Jenkins.
- **State Isolation:** Configure `azd env set state_key=<env>/landingzone.tfstate` to ensure each environment writes to a unique blob, mirroring the “one tfstate per environment” guidance.
- **US Region Allowlist:** Define `allowed_regions = ["eastus","eastus2","centralus","westus","westus2"]` in `azure.yaml` and validate all tfvars through a wrapper hook so sandbox deployments can only target compliant US regions.
- **Tunnel Validation:** When tunnels are enabled via the companion bastion scripts, run connectivity tests (nslookup, curl via proxy bypass) after each deployment to ensure private endpoints remain usable from developer workstations.
- **App Catalog Management:** Store each app's metadata (business unit, data sensitivity, required models) under `deployments/<appName>/metadata.yaml` so azd commands can look up CAF/WAF tags and enforce consistent naming, tagging, and retention policies per app.

### Enterprise Jenkins Pipeline Blueprint

- Update `Pipelines/Jenkins/Jenkinsfile` after spec approval. The pipeline should:
  - Use managed self-hosted agents with preinstalled Terraform, azd, az CLI, and jq.
  - Trigger via Git tags or PR merges and accept a `TARGET_ENV` parameter (`dev|qa|prod|all`).
  - Execute stages: `Checkout → StaticChecks (terraform fmt -check, tflint, checkov) → azd Plan (per env) → ManualApproval (prod only) → azd Up/Down → PostRun Telemetry Upload`.
  - Call the `scripts/azd-*.ps1` wrappers so component duration logging remains consistent across local and CI runs.
  - Publish artifacts (`tfplan`, telemetry JSON, tunnel test logs) to a retention-controlled storage account.
  - Enforce the US region allowlist by failing early if `TARGET_REGION` is not in the approved list.
  - Accept `APP_NAME` and `TARGET_ENV` parameters so a single Jenkins run can add QA or Prod to an existing sandbox deployment for the specified app without impacting other apps.
- Reference any available Copilot instruction packs or `agents.md` snippets for Jenkins once they exist in the repo; at present no Jenkins-specific instruction file is available, so this spec records the required behavior explicitly.

### Review & Next Steps

- Validate the specification with the platform team.
- Once approved, implement the `scripts/` directory, `azure.yaml`, environment scaffolding, and update the documentation to reference the new azd workflow.
