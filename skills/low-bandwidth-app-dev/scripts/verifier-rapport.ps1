<#
.SYNOPSIS
  Vérifie la structure d'un rapport de conformité et de ses preuves.
.NOTES
  Vérifie les métadonnées et l'existence des preuves, pas leur authenticité.
  -Strict échoue aussi si une exigence critique n'est ni conforme ni non applicable.
#>
param(
    [string]$Rapport = 'docs/conformite/rapport.md',
    [string]$Projet = '.',
    [string]$Profil = 'docs/conformite/profil.md',
    [switch]$Strict
)
$ErrorActionPreference = 'Stop'
$exigences = Join-Path (Split-Path $PSScriptRoot -Parent) 'references/exigences.md'
$statuts = 'conforme', 'partiel', 'non conforme', 'non applicable', 'non vérifié'
$erreurs = New-Object System.Collections.Generic.List[string]
$bloquants = New-Object System.Collections.Generic.List[string]
$projetRoot = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Projet)
$projetRoot = [System.IO.Path]::GetFullPath($projetRoot)
$projectPrefix = $projetRoot.TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar

function Resolve-ProjectPath([string]$RelativePath) {
    if ([System.IO.Path]::IsPathRooted($RelativePath) -or $RelativePath -match '(^|[\\/])\.\.([\\/]|$)') {
        return $null
    }
    $full = [System.IO.Path]::GetFullPath((Join-Path $projetRoot $RelativePath))
    if (-not $full.StartsWith($projectPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $null
    }
    return $full
}

function Read-Rows([string]$Path) {
    foreach ($line in (Get-Content -LiteralPath $Path -Encoding UTF8)) {
        if ($line -match '^\|\s*[A-Z]+-\d{2}\s*\|') {
            , @($line.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim() })
        }
    }
}

function Test-Files([string]$Id, [string]$Cell, [string]$Label) {
    $paths = @($Cell -split '[,;]' | ForEach-Object { $_.Trim().Trim('`') } | Where-Object { $_ })
    if ($paths.Count -eq 0) { $erreurs.Add("$Id : $Label manquant"); return }
    foreach ($p in $paths) {
        $full = Resolve-ProjectPath $p
        if (-not $full) { $erreurs.Add("$Id : chemin $Label invalide ou hors projet ($p)"); continue }
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
            $erreurs.Add("$Id : $Label introuvable ou non fichier ($p)")
        }
        elseif ((Get-Item -LiteralPath $full).Length -eq 0) {
            $erreurs.Add("$Id : $Label vide ($p)")
        }
    }
}

function Get-ProofField([string]$Content, [string]$Field) {
    $escaped = [regex]::Escape($Field)
    $match = [regex]::Match($Content, "(?im)^\s*-\s*$escaped\s*:\s*(.*?)\s*$")
    if ($match.Success) { return $match.Groups[1].Value.Trim() }
    return ''
}

function Test-Proofs([string]$Id, [string]$Cell, [string]$ReportStatus) {
    $paths = @($Cell -split '[,;]' | ForEach-Object { $_.Trim().Trim('`') } | Where-Object { $_ })
    if ($paths.Count -eq 0) { $erreurs.Add("$Id : preuve manquante"); return }

    foreach ($p in $paths) {
        $full = Resolve-ProjectPath $p
        if (-not $full) { $erreurs.Add("$Id : chemin de preuve invalide ou hors projet ($p)"); continue }
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
            $erreurs.Add("$Id : preuve introuvable ($p)")
            continue
        }
        if ((Get-Item -LiteralPath $full).Length -eq 0) {
            $erreurs.Add("$Id : preuve vide ($p)")
            continue
        }

        $content = Get-Content -LiteralPath $full -Raw -Encoding UTF8
        $proofId = Get-ProofField $content 'ID'
        $date = Get-ProofField $content 'Date UTC'
        $commit = Get-ProofField $content 'Commit'
        $environment = Get-ProofField $content 'Environnement'
        $method = Get-ProofField $content 'Commande/méthode'
        $result = (Get-ProofField $content 'Résultat').ToUpperInvariant()

        if ($proofId -ne $Id) { $erreurs.Add("$Id : ID absent ou incorrect dans la preuve ($p)") }
        if ($date -notmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$') {
            $erreurs.Add("$Id : date UTC ISO 8601 absente ou invalide dans la preuve ($p)")
        }
        else {
            $parsedDate = [System.DateTimeOffset]::MinValue
            $validDate = [System.DateTimeOffset]::TryParse($date, [System.Globalization.CultureInfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::AssumeUniversal, [ref]$parsedDate)
            if (-not $validDate) { $erreurs.Add("$Id : date UTC impossible dans la preuve ($p)") }
        }
        if (-not $commit -or $commit -match '^<.*>$') { $erreurs.Add("$Id : commit ou mention sans Git absent/incomplète dans la preuve ($p)") }
        if (-not $environment -or $environment -match '^<.*>$') { $erreurs.Add("$Id : environnement absent/incomplet dans la preuve ($p)") }
        if (-not $method -or $method -match '^<.*>$') { $erreurs.Add("$Id : commande/méthode absente/incomplète dans la preuve ($p)") }
        if (@('PASS', 'FAIL', 'BLOCKED', 'REVIEWED') -notcontains $result) {
            $erreurs.Add("$Id : résultat de preuve invalide ($p)")
        }
        $outputMatch = [regex]::Match($content, '(?is)##\s+Sortie ou constat\s*(.*?)(?:\r?\n##\s+|\z)')
        if (-not $outputMatch.Success -or -not $outputMatch.Groups[1].Value.Trim() -or $outputMatch.Groups[1].Value.Trim() -match '^<[^>]+>$') {
            $erreurs.Add("$Id : sortie ou constat absent/incomplet dans la preuve ($p)")
        }
        if ($ReportStatus -ne 'partiel' -and @('PASS', 'REVIEWED') -notcontains $result) {
            $erreurs.Add("$Id : une exigence conforme ou non applicable doit avoir une preuve PASS ou REVIEWED ($p)")
        }
    }
}

if (-not (Test-Path -LiteralPath $exigences -PathType Leaf)) {
    Write-Error "Référentiel des exigences introuvable : $exigences"
    exit 1
}
$rapportPath = Resolve-ProjectPath $Rapport
if (-not $rapportPath -or -not (Test-Path -LiteralPath $rapportPath -PathType Leaf)) {
    Write-Error "Rapport introuvable ou hors projet : $Rapport"
    exit 1
}

$profilPath = Resolve-ProjectPath $Profil
if (-not $profilPath -or -not (Test-Path -LiteralPath $profilPath -PathType Leaf)) {
    Write-Output "Profil introuvable ou hors projet : $Profil"
    exit 1
}
function Read-Blocs([string]$Path) {
    foreach ($line in (Get-Content -LiteralPath $Path -Encoding UTF8)) {
        if ($line -cmatch '^\|\s*[A-Z]{5,}\s*\|') {
            , @($line.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim() })
        }
    }
}
$reponses = @{}
foreach ($r in (Read-Blocs $profilPath)) { $reponses[$r[0]] = $r }
$valide = [bool](Select-String -LiteralPath $profilPath -Pattern "^Validé par l'utilisateur\s*:\s*oui\s*$" -Encoding UTF8)
$dansBloc = @{}
$actifs = @{}
foreach ($def in (Read-Blocs (Join-Path (Split-Path $PSScriptRoot -Parent) 'references/profil.md'))) {
    $nom = $def[0]
    $r = $reponses[$nom]
    $reponse = 'inconnu'
    if (-not $r -or $r.Count -ne 4) { $erreurs.Add("$nom : ligne de profil absente ou incomplète") }
    else {
        $reponse = $r[1].ToLowerInvariant()
        if (@('oui', 'non', 'inconnu') -notcontains $reponse) { $erreurs.Add("$nom : réponse invalide ($($r[1]))") }
        if ($reponse -eq 'non') {
            if (-not $r[2] -or -not $r[3]) { $erreurs.Add("$nom : indices et justification obligatoires") }
            if (-not $valide) { $erreurs.Add("$nom : bloc écarté sans validation de l'utilisateur") }
        }
    }
    foreach ($i in ($def[2] -split '\s+')) {
        $dansBloc[$i] = $true
        if ($reponse -ne 'non') { $actifs[$i] = $true }
    }
}

$attendus = @{}
foreach ($r in (Read-Rows $exigences)) { $attendus[$r[0]] = ($r[1] -eq 'oui') }
$vus = @{}
$compte = @{}

foreach ($r in (Read-Rows $rapportPath)) {
    $id = $r[0]
    if (-not $attendus.ContainsKey($id)) { $erreurs.Add("$id : ID inconnu"); continue }
    if ($vus.ContainsKey($id)) { $erreurs.Add("$id : ligne en double"); continue }
    $vus[$id] = $true
    if ($r.Count -ne 5) { $erreurs.Add("$id : 5 colonnes attendues"); continue }
    $statut = $r[1].ToLowerInvariant()
    if ($statuts -notcontains $statut) { $erreurs.Add("$id : statut invalide ($($r[1]))"); continue }
    $compte[$statut] = 1 + $compte[$statut]

    if ($statut -eq 'conforme' -or $statut -eq 'partiel') {
        Test-Files $id $r[2] 'fichier'
        Test-Proofs $id $r[3] $statut
    }
    elseif (-not $r[4]) {
        $erreurs.Add("$id : remarque obligatoire pour le statut $statut")
    }
    if ($statut -eq 'non applicable' -and ($actifs[$id] -or ($attendus[$id] -and -not $dansBloc[$id]))) { Test-Proofs $id $r[3] $statut }
    if ($attendus[$id] -and $statut -ne 'conforme' -and $statut -ne 'non applicable') {
        $bloquants.Add($id)
    }
}
foreach ($id in ($attendus.Keys | Sort-Object)) {
    if (-not $vus.ContainsKey($id)) { $erreurs.Add("$id : absent du rapport") }
}

foreach ($s in $statuts) { Write-Output ('{0,-15} {1}' -f $s, [int]$compte[$s]) }
if ($bloquants.Count) { Write-Output "Critiques à traiter : $($bloquants -join ', ')" }
if ($erreurs.Count) {
    Write-Output "Erreurs : $($erreurs.Count)"
    $erreurs | ForEach-Object { Write-Output "  $_" }
    exit 1
}
if ($Strict -and $bloquants.Count) { exit 2 }
Write-Output 'Rapport structurellement valide. Les preuves doivent toujours être examinées pour leur authenticité et leur pertinence.'
exit 0
