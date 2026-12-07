function Get-CopilotAgentSiteReadinessReport {
    <#
    .SYNOPSIS
        Affiche la capacite de partage et l'etat de decouverte des sites SharePoint qu'un agent Copilot doit lire.

    .DESCRIPTION
        Pour une liste de sites SharePoint, la fonction lit chaque site avec Get-SPOSite puis retourne un
        objet par site indiquant sa capacite de partage (SharingCapability) et son etat de decouverte a
        l'echelle de l'organisation (RestrictContentOrgWideSearch). La fonction est en lecture seule et ne
        modifie jamais le locataire. Un rapport HTML simple peut etre produit.

        La propriete RestrictContentOrgWideSearch vaut True quand le site est exclu de la recherche a
        l'echelle de l'organisation et donc de la decouverte par Copilot. Un site largement partageable
        dont cette propriete reste False est a revoir avant d'y brancher un agent.

    .PARAMETER SiteUrl
        Une ou plusieurs adresses de sites SharePoint a examiner.

    .PARAMETER AdminUrl
        Adresse du centre d'administration SharePoint. Quand elle est fournie, la fonction appelle
        Connect-SPOService avant la lecture. Sans ce parametre, une connexion existante est utilisee.

    .PARAMETER HtmlReportPath
        Chemin de fichier pour un rapport HTML simple. Quand il est absent, aucun fichier n'est ecrit.

    .EXAMPLE
        Get-CopilotAgentSiteReadinessReport -SiteUrl "https://contoso.sharepoint.com/sites/Approvisionnement"

        Lit un site et retourne son etat de partage et de decouverte.

    .EXAMPLE
        $sites = @(
            "https://contoso.sharepoint.com/sites/Approvisionnement",
            "https://contoso.sharepoint.com/sites/Fournisseurs"
        )
        Get-CopilotAgentSiteReadinessReport -SiteUrl $sites -AdminUrl "https://contoso-admin.sharepoint.com" -HtmlReportPath ".\readiness.html"

        Se connecte au centre d'administration, lit deux sites et ecrit un rapport HTML.

    .OUTPUTS
        System.Management.Automation.PSCustomObject

    .NOTES
        Module requis : Microsoft.Online.SharePoint.PowerShell.
        Permission minimale : role SharePoint Administrator (lecture).
        RestrictContentOrgWideSearch exige au moins une licence Copilot et SharePoint Advanced Management.
    #>
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$SiteUrl,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$AdminUrl,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$HtmlReportPath
    )

    begin {
        if ($PSBoundParameters.ContainsKey('AdminUrl')) {
            Write-Verbose -Message "Connexion au centre d'administration SharePoint : $AdminUrl"
            Connect-SPOService -Url $AdminUrl
        }

        $results = [System.Collections.Generic.List[psobject]]::new()
    }

    process {
        foreach ($url in $SiteUrl) {
            Write-Verbose -Message "Lecture du site : $url"
            $site = Get-SPOSite -Identity $url |
                Select-Object -Property Url, SharingCapability, RestrictContentOrgWideSearch

            $discoverable = -not [bool]$site.RestrictContentOrgWideSearch

            if ($discoverable) {
                $recommendation = "Decouvrable a l'echelle de l'organisation : verifier le partage avant d'y brancher un agent."
            }
            else {
                $recommendation = "Exclu de la decouverte a l'echelle de l'organisation."
            }

            $record = [pscustomobject]@{
                Url                          = $site.Url
                SharingCapability            = $site.SharingCapability
                RestrictContentOrgWideSearch = $site.RestrictContentOrgWideSearch
                DiscoverableOrgWide          = $discoverable
                Recommendation               = $recommendation
            }

            $results.Add($record)
            Write-Output -InputObject $record
        }
    }

    end {
        if ($PSBoundParameters.ContainsKey('HtmlReportPath')) {
            Write-Verbose -Message "Ecriture du rapport HTML : $HtmlReportPath"
            $html = $results |
                ConvertTo-Html -Property Url, SharingCapability, RestrictContentOrgWideSearch, DiscoverableOrgWide, Recommendation -Title 'CopilotAgentSiteReadiness'
            $html | Out-File -FilePath $HtmlReportPath -Encoding utf8
        }
    }
}

function Set-CopilotAgentSiteSearchRestriction {
    <#
    .SYNOPSIS
        Exclut des sites SharePoint de la decouverte a l'echelle de l'organisation.

    .DESCRIPTION
        Pour une liste de sites SharePoint, la fonction active RestrictContentOrgWideSearch afin de sortir
        chaque site de la recherche a l'echelle de l'organisation et donc de la decouverte par Copilot.
        La fonction est en lecture seule par defaut : sans le parametre -Apply elle n'ecrit rien et se
        contente de decrire l'action prevue. Avec -Apply elle passe par SupportsShouldProcess, ce qui
        active -WhatIf et -Confirm.

    .PARAMETER SiteUrl
        Une ou plusieurs adresses de sites SharePoint a restreindre.

    .PARAMETER Apply
        Applique reellement la restriction avec Set-SPOSite. Sans ce commutateur, aucune modification
        n'est faite sur le locataire.

    .PARAMETER AdminUrl
        Adresse du centre d'administration SharePoint. Quand elle est fournie, la fonction appelle
        Connect-SPOService avant toute operation.

    .EXAMPLE
        Set-CopilotAgentSiteSearchRestriction -SiteUrl "https://contoso.sharepoint.com/sites/Approvisionnement" -Apply -WhatIf

        Montre, via -WhatIf, l'action que -Apply effectuerait sans la realiser.

    .EXAMPLE
        Set-CopilotAgentSiteSearchRestriction -SiteUrl "https://contoso.sharepoint.com/sites/Approvisionnement" -Apply

        Active RestrictContentOrgWideSearch sur le site.

    .OUTPUTS
        System.Management.Automation.PSCustomObject

    .NOTES
        Module requis : Microsoft.Online.SharePoint.PowerShell.
        Permission minimale : role SharePoint Administrator.
        RestrictContentOrgWideSearch exige au moins une licence Copilot et SharePoint Advanced Management
        et ne s'applique pas a OneDrive.
    #>
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$SiteUrl,

        [Parameter()]
        [switch]$Apply,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$AdminUrl
    )

    begin {
        if ($PSBoundParameters.ContainsKey('AdminUrl')) {
            Write-Verbose -Message "Connexion au centre d'administration SharePoint : $AdminUrl"
            Connect-SPOService -Url $AdminUrl
        }
    }

    process {
        foreach ($url in $SiteUrl) {
            if (-not $Apply.IsPresent) {
                Write-Information -MessageData "Mode lecture seule : aucune modification pour $url. Ajoutez -Apply pour exclure le site de la decouverte." -InformationAction Continue
                [pscustomobject]@{
                    Url     = $url
                    Applied = $false
                    Action  = "Aucune (mode lecture seule)"
                }
                continue
            }

            if ($PSCmdlet.ShouldProcess($url, "Activer RestrictContentOrgWideSearch")) {
                Set-SPOSite -Identity $url -RestrictContentOrgWideSearch $true
                [pscustomobject]@{
                    Url     = $url
                    Applied = $true
                    Action  = "RestrictContentOrgWideSearch active"
                }
            }
        }
    }
}

Export-ModuleMember -Function 'Get-CopilotAgentSiteReadinessReport', 'Set-CopilotAgentSiteSearchRestriction'
