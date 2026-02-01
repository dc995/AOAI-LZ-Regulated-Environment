---
applyTo: '**/*.ps1,**/*.psm1'
description: 'PowerShell cmdlet and scripting best practices based on Microsoft guidelines'
---

# PowerShell Development Guidelines

## Naming Conventions

- Use approved verbs from `Get-Verb` and pair them with singular nouns (PascalCase) for all functions and advanced cmdlets.
- Keep parameter names PascalCase and descriptive; avoid abbreviations and pluralization unless the parameter always contains multiple values.
- Prefer PascalCase for public variables and camelCase for private/internal helpers to signal usage.
- Avoid aliases such as `ls`, `%`, or `?`; always emit the full cmdlet name (e.g., `Get-ChildItem`, `ForEach-Object`).

## Parameter Design

- Declare `[CmdletBinding()]` on advanced functions and define parameters with `[Parameter()]` attributes to expose metadata (Mandatory, ValueFromPipeline, etc.).
- Use validation attributes (`[ValidateSet()]`, `[ValidateNotNullOrEmpty()]`, `[ValidateRange()]`) to guard bad input before business logic runs.
- Prefer `[switch]` for boolean toggles and default them to `$false`; no `$true/$false` parameters.
- Mirror PowerShell naming for common parameters (e.g., `-Path`, `-Name`, `-Force`) and surface aliases only when translating domain-specific language.

## Pipeline and Output Patterns

- Implement `begin/process/end` blocks for any function that supports pipeline input so streaming behaves like native cmdlets.
- Mark parameters with `ValueFromPipeline` / `ValueFromPipelineByPropertyName` when objects should flow through.
- Return objects (PSCustomObject or typed .NET instances) rather than formatted strings; reserve `Write-Host` for UI-only messages.
- For non-query cmdlets, stay silent by default and expose a `-PassThru` switch that returns the created/updated object when requested.

## Error Handling and Safety

- Turn on ShouldProcess for anything that mutates state: `[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]` and gate work behind `$PSCmdlet.ShouldProcess()`.
- Wrap critical sections in `try/catch`, set `$ErrorActionPreference = 'Stop'`, and throw structured `ErrorRecord` objects via `$PSCmdlet.WriteError()` or `$PSCmdlet.ThrowTerminatingError()`.
- Use the proper message streams: `Write-Verbose` for diagnostics, `Write-Warning` for soft alerts, and avoid `Write-Host` for data output.
- Keep scripts automation-friendly: avoid `Read-Host`, require input through parameters, and support `-Confirm` / `-WhatIf` when destructive.

## Documentation and Style

- Provide comment-based help (`<# .SYNOPSIS ... #>`) covering synopsis, description, parameters, outputs, and examples for any exported cmdlet.
- Follow consistent formatting: four-space indentation, braces on their own line, blank line between pipeline segments, and trailing whitespace trimmed.
- Organize modules so public functions live in dedicated ps1/psm1 files with clear regions for parameters, validation, processing, and helpers.

## Example Pattern

```powershell
function New-Resource {
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter()]
        [ValidateSet('Development', 'Production')]
        [string]$Environment = 'Development',

        [Parameter()]
        [switch]$PassThru
    )

    begin {
        Write-Verbose 'Starting resource creation process'
    }

    process {
        try {
            if ($PSCmdlet.ShouldProcess($Name, 'Create new resource')) {
                $result = [PSCustomObject]@{
                    Name        = $Name
                    Environment = $Environment
                    Created     = Get-Date
                }

                if ($PassThru) {
                    Write-Output $result
                }
            }
        }
        catch {
            $PSCmdlet.ThrowTerminatingError($_)
        }
    }

    end {
        Write-Verbose 'Completed resource creation process'
    }
}
```
