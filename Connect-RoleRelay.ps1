param([string]$Folder = 'D:\Siftra\RoleRelay')
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $Folder
function Invoke-ProjectGit {
  & git @args
  if ($LASTEXITCODE -ne 0) { throw "Git failed. Check GitHub sign-in and the output above." }
}
$remote = 'https://github.com/chotushikari/RoleRelay.git'
$paths = @('.gitignore','CONNECTORS.md','README.md','Start.cmd','api','design','examples','package-lock.json','package.json','public','schema.sql','server.mjs','tests','rolerelay-cover.png','rolerelay-pipeline.png')
foreach($path in $paths){if(!(Test-Path -LiteralPath $path)){throw "Missing $path. Select the extracted project root."}}
if (!(Test-Path .git)) {
  Invoke-ProjectGit init -b main
  Invoke-ProjectGit remote add origin $remote
}
if ((Invoke-ProjectGit remote get-url origin) -ne $remote){throw 'Unexpected origin. Stopping.'}
if ((Invoke-ProjectGit branch --show-current) -ne 'main'){throw 'Expected main.'}
Invoke-ProjectGit fetch origin main
& git rev-parse --verify HEAD 2>$null
if ($LASTEXITCODE -ne 0) {
  Invoke-ProjectGit reset --mixed origin/main
}
foreach($doc in @('HANDOFF.md','Connect-RoleRelay.ps1')){
  if (!(Test-Path -LiteralPath $doc)) {Invoke-ProjectGit restore --source=origin/main --worktree -- $doc}
}
Invoke-ProjectGit branch --set-upstream-to=origin/main main
Invoke-ProjectGit add -- @paths
Invoke-ProjectGit diff --cached --name-status
$files = @(Invoke-ProjectGit diff --cached --name-only)
if ($files -match '(^|/)(\.env|node_modules/|\.vercel/)|\.(pem|key|pfx)$'){throw 'Review sensitive files before continuing.'}
if ($files.Count -gt 0) {
  Write-Host 'Review staged changes for secrets or private data before publishing to the public repository.'
  if ((Read-Host 'Type PUBLISH to commit and push') -ne 'PUBLISH'){return}
  Invoke-ProjectGit commit -m 'Publish RoleRelay application, connectors, tests and design kit'
}
Invoke-ProjectGit push -u origin main
Invoke-ProjectGit fetch origin main
if ((Invoke-ProjectGit rev-parse HEAD) -ne (Invoke-ProjectGit rev-parse origin/main)){throw 'Remote head differs'}
Invoke-ProjectGit status -sb
Invoke-ProjectGit ls-tree -r --name-only origin/main
