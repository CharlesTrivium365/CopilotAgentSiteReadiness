@{
    RootModule        = 'CopilotAgentSiteReadiness.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = 'a4d2f6b8-3c1e-4e7a-9b2d-5f8c1e0a7d34'
    Author            = 'Charles Jenkins'
    CompanyName       = 'Charles Jenkins'
    Copyright         = '(c) 2026 Charles Jenkins. Tous droits reserves.'
    Description       = "Verifie en lecture seule la capacite de partage et l'etat de decouverte des sites SharePoint avant d'y brancher un agent Copilot."
    PowerShellVersion = '5.1'
    RequiredModules   = @('Microsoft.Online.SharePoint.PowerShell')
    FunctionsToExport = @('Get-CopilotAgentSiteReadinessReport', 'Set-CopilotAgentSiteSearchRestriction')
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData       = @{
        PSData = @{
            Tags = @('SharePoint', 'Copilot', 'Governance', 'ReadOnly')
        }
    }
}
