# Journal des modifications

Le format s'inspire de Keep a Changelog et le projet suit le versionnage sémantique.

## [1.0.0] - 2026-11-19

### Ajouté

- Fonction Get-CopilotAgentSiteReadinessReport qui lit une liste de sites SharePoint avec Get-SPOSite et retourne pour chacun sa capacité de partage (SharingCapability) et son état de découverte à l'échelle de l'organisation (RestrictContentOrgWideSearch), avec un rapport HTML simple optionnel.
- Fonction Set-CopilotAgentSiteSearchRestriction qui exclut des sites de la découverte à l'échelle de l'organisation. Elle est en lecture seule par défaut et exige le paramètre -Apply, en passant par SupportsShouldProcess pour prendre en charge -WhatIf et -Confirm.
