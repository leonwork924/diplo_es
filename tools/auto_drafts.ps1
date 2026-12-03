<#
.SYNOPSIS
  Version "sans surveillance" de create_outlook_drafts.ps1, lancée chaque matin par le Planificateur
  de tâches Windows (voir install_daily_task.ps1). RIEN n'est envoyé : ça crée seulement des
  brouillons dans Outlook classique, tu relis et tu envoies toi-même.

.DESCRIPTION
  - Ne fait rien si Outlook classique (COM) n'est pas disponible (jamais de page de secours ni de
    "marqué traité" à tort). Le motif est écrit dans auto_drafts.log.
  - Ne prépare que les notifications mises en file dans les 4 derniers jours (couvre un week-end
    ou un PC éteint un jour), et jamais deux fois la même (.drafted_ids.txt + deja_envoyes.csv).
  - git pull est fait par create_outlook_drafts.ps1.
#>
$ErrorActionPreference = "Stop"
$Repo = Split-Path -Parent $PSScriptRoot
Set-Location $Repo
$Log = Join-Path $Repo "auto_drafts.log"
function Log([string]$m) { Add-Content -Path $Log -Encoding UTF8 -Value ("[{0}] {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm"), $m) }

try { $null = New-Object -ComObject Outlook.Application }
catch { Log "Outlook classique indisponible (nouvel Outlook ou Outlook ferme) : rien fait."; exit 0 }

Log "Debut"
try {
    & (Join-Path $PSScriptRoot "create_outlook_drafts.ps1") -Depuis 4 -Yes *>> $Log
    Log "Fin OK"
} catch {
    Log ("ERREUR : " + $_.Exception.Message)
    exit 1
}
