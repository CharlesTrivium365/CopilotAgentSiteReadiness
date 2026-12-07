# CopilotAgentSiteReadiness

CopilotAgentSiteReadiness est un module PowerShell en lecture seule qui examine une liste de sites SharePoint avant d'y brancher un agent Microsoft Copilot (anciennement Microsoft 365 Copilot). Pour chaque site il retourne sa capacité de partage et son état de découverte à l'échelle du locataire. Un site largement partageable qui reste découvrable est le genre de combinaison à revoir avant la mise en production d'un agent.

## Pourquoi maintenant

Les démarches présentées à la Power Platform Community Conference 2026 poussent les organisations à assembler des workflows et des agents sur un même processus. Un agent n'invente pas d'accès : il voit ce que voit la personne qui l'appelle et il se nourrit des sites que vous lui donnez comme source. La question utile pour l'équipe TI n'est pas de savoir si l'agent fonctionne mais sur quelles données exactement. Le point de contrôle reste le partage SharePoint et la découverte de contenu.

## Prérequis

- Module Microsoft.Online.SharePoint.PowerShell (SharePoint Online Management Shell)
- Rôle SharePoint Administrator : lecture pour le rapport et écriture pour la restriction
- Une connexion ouverte avec Connect-SPOService vers le centre d'administration du locataire
- Pour la propriété RestrictContentOrgWideSearch et la découverte de contenu restreinte : au moins une licence Copilot et SharePoint Advanced Management

## Installation

Copiez les fichiers du module puis importez le manifeste :

```powershell
Import-Module .\CopilotAgentSiteReadiness.psd1
```

## Utilisation

Lire un ou plusieurs sites et obtenir des objets PowerShell :

```powershell
$sites = @(
    "https://contoso.sharepoint.com/sites/Approvisionnement",
    "https://contoso.sharepoint.com/sites/Fournisseurs"
)
Get-CopilotAgentSiteReadinessReport -SiteUrl $sites -AdminUrl "https://contoso-admin.sharepoint.com"
```

Produire en plus un rapport HTML simple :

```powershell
Get-CopilotAgentSiteReadinessReport -SiteUrl $sites -HtmlReportPath ".\readiness.html"
```

Exclure un site de la découverte à l'échelle de l'organisation. La commande est en lecture seule tant que vous n'ajoutez pas -Apply et elle passe par SupportsShouldProcess donc -WhatIf est disponible :

```powershell
# Aperçu de l'action sans aucune modification
Set-CopilotAgentSiteSearchRestriction -SiteUrl $sites -Apply -WhatIf

# Application réelle de la restriction
Set-CopilotAgentSiteSearchRestriction -SiteUrl $sites -Apply
```

## Exemple de sortie

Les valeurs ci-dessous sont fictives et servent uniquement à illustrer le format de sortie :

```
Url                          : https://contoso.sharepoint.com/sites/Approvisionnement
SharingCapability            : ExternalUserSharingOnly
RestrictContentOrgWideSearch : False
DiscoverableOrgWide          : True
Recommendation               : Decouvrable a l'echelle de l'organisation : verifier le partage avant d'y brancher un agent.

Url                          : https://contoso.sharepoint.com/sites/Fournisseurs
SharingCapability            : Disabled
RestrictContentOrgWideSearch : True
DiscoverableOrgWide          : False
Recommendation               : Exclu de la decouverte a l'echelle de l'organisation.
```

## Limites connues

- Le module lit les sites un par un avec Get-SPOSite -Identity : la lecture peut être longue sur un grand nombre de sites.
- RestrictContentOrgWideSearch ne s'applique pas à OneDrive.
- La capacité de partage affichée est la valeur brute retournée par Get-SPOSite : l'appréciation du risque reste à l'administrateur.
- Le module ne vérifie ni les étiquettes de confidentialité ni les politiques DLP.
- Les pages Microsoft Learn citées dans l'article changent souvent (vérifiées le 6 octobre 2026 selon l'article) : revalidez avant une opération importante.

## Article

Billet qui accompagne cet outil : https://trivium365.com/blog/combiner-workflows-agents-copilot-studio-un-processus/

## Sources Microsoft

- Restricted Content Discovery : https://learn.microsoft.com/fr-fr/sharepoint/restricted-content-discovery
- SharePoint Advanced Management avec une licence Copilot : https://learn.microsoft.com/fr-fr/sharepoint/sharepoint-advanced-management-features-copilot-license
- Emplacement DLP Microsoft 365 Copilot and Copilot Chat : https://learn.microsoft.com/fr-fr/purview/dlp-microsoft365-copilot-location-learn-about
- PPCC 2026 : https://www.microsoft.com/en-us/copilot/blog/2026/09/03/ppcc-2026-bringing-ai-and-your-business-processes-together/

## Licence

MIT. Voir le fichier LICENSE.


## Démonstration en vidéo

https://www.youtube.com/watch?v=XkMtsOOPOD0
