<#
.SYNOPSIS
  Crée (une seule fois) la tâche Windows « diplo_es drafts quotidiens » : du lundi au vendredi à 10:10,
  elle lance tools\auto_drafts.ps1 (git pull + brouillons Outlook). Pas besoin d'être admin.
  Si le PC est éteint à l'heure prévue, la tâche se lance dès qu'il est rallumé.
  Outlook classique doit pouvoir s'ouvrir sur ta session (tâche "uniquement si connecté").

  Pour la supprimer : Unregister-ScheduledTask -TaskName "diplo_es drafts quotidiens" -Confirm:$false
#>
param([string]$Heure = "10:10", [string]$Rattrapage = "15:10")
$ErrorActionPreference = "Stop"
$script = Join-Path $PSScriptRoot "auto_drafts.ps1"
$action  = New-ScheduledTaskAction -Execute "powershell.exe" -Argument ('-NoProfile -ExecutionPolicy Bypass -File "' + $script + '"')
$jours = "Monday","Tuesday","Wednesday","Thursday","Friday"
# 2e passage l'apres-midi : rattrape un run GitHub en retard (deja fait = ignore, rien en double)
$trigger = @(
    (New-ScheduledTaskTrigger -Weekly -DaysOfWeek $jours -At $Heure),
    (New-ScheduledTaskTrigger -Weekly -DaysOfWeek $jours -At $Rattrapage)
)
$set     = New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 20)
Register-ScheduledTask -TaskName "diplo_es drafts quotidiens" -Action $action -Trigger $trigger -Settings $set -Description "git pull + brouillons Outlook (rien n'est envoye)" -Force | Out-Null
Write-Host "Tache creee : diplo_es drafts quotidiens, du lundi au vendredi a $Heure et $Rattrapage." -ForegroundColor Green
Write-Host "Test immediat : Start-ScheduledTask -TaskName 'diplo_es drafts quotidiens' ; puis regarde auto_drafts.log"
