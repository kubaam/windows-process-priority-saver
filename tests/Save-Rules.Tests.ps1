# Run: powershell -NoProfile -File .\tests\Save-Rules.Tests.ps1
param([string]$Source = (Join-Path (Split-Path -Parent $PSScriptRoot) 'ProcessPrioritySaver.ps1'))
$ErrorActionPreference='Stop'
$new=Get-Content -LiteralPath $Source -Raw
function Get-SaveFunction($text) {
    $tokens=$null; $errors=$null
    $ast=[System.Management.Automation.Language.Parser]::ParseInput($text,[ref]$tokens,[ref]$errors)
    if($errors.Count){throw ($errors | Out-String)}
    ($ast.Find({param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Save-Rules'},$true)).Extent.Text
}

$root=Join-Path ([IO.Path]::GetTempPath()) ('PrioritySaverQA-'+[Guid]::NewGuid().ToString('N'))
[IO.Directory]::CreateDirectory($root) | Out-Null
$ConfigPath=Join-Path $root 'rules.json'
try {
[IO.File]::WriteAllText($ConfigPath,'{"demo":"Normal"}')
. ([scriptblock]::Create((Get-SaveFunction $new)))
$unicodeName=([string][char]0x010D)+'esk'+[char]0x00FD
$unicodeRules=@{demo='High'}; $unicodeRules[$unicodeName]='BelowNormal'
if(-not (Save-Rules $unicodeRules)){throw 'replace returned false'}
$parsed=Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json
if($parsed.demo -ne 'High' -or $parsed.$unicodeName -ne 'BelowNormal'){throw 'replace round-trip failed'}
'PASS existing replace and Unicode'
$before=[IO.File]::ReadAllText($ConfigPath)
$lock=[IO.File]::Open($ConfigPath,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
try {
  if(Save-Rules @{demo='Idle'}){throw 'locked target unexpectedly written'}
  if([IO.File]::ReadAllText($ConfigPath) -ne $before){throw 'prior JSON changed'}
} finally {$lock.Dispose()}
if(@(Get-ChildItem -LiteralPath $root -Filter ((Split-Path $ConfigPath -Leaf)+'.*.tmp')).Count){throw 'temp residue'}
'PASS locked target preserved original, returned false, no temp residue'
if(-not (Save-Rules @{demo='Idle'})){throw 'retry failed'}
if((Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json).demo -ne 'Idle'){throw 'retry value mismatch'}
'PASS retry after release'
$ConfigPath=Join-Path $root 'new.json'
if(-not (Save-Rules @{test='Normal'})){throw 'creation failed'}
if((Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json).test -ne 'Normal'){throw 'creation value mismatch'}
'PASS first write'
if($new -notmatch '\$RulesDirty\s+-and\s+\(Save-Rules \$Rules\)' -or $new -notmatch 'if \(\$RulesDirty -and \(Save-Rules \$Rules\)\) \{\s+\$RulesDirty = \$false'){throw 'retry call contract missing'}
'PASS poll retry contract'
"PowerShell $($PSVersionTable.PSVersion) : 5/5 PASS; no actual process priority changed"

} finally {
    # The unique QA folder contains only files created by these tests.
    foreach($file in [IO.Directory]::GetFiles($root)){
        [IO.File]::Delete($file)
    }
    [IO.Directory]::Delete($root)
}
