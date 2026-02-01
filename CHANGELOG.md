# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial reference implementation release
- Terraform configurations for Azure OpenAI landing zone
- Multi-environment support (dev, qa, prod with primary/secondary)
- Private endpoint configurations for all services
- Customer-managed key (CMK) encryption
- Jenkins CI/CD pipeline samples
- PowerShell deployment scripts
- Copilot agents and skills for development assistance
- Documentation for architecture and operations

### Security
- Private-only network configuration
- CMK encryption for Key Vault, Storage, and Azure OpenAI
- NSG rules with deny-all defaults
- User-assigned managed identities
- Optional resource locks

## [1.0.0] - TBD

Initial public release of the Azure OpenAI Landing Zone for Regulated Industries.
