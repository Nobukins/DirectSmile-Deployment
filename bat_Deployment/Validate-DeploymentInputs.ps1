[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string[]] $Names,
    [Parameter(Mandatory = $true)]
    [string] $InstallerVariable
)

$blocked = [char[]]@(38, 124, 60, 62, 94, 34, 37, 33, 10, 13)
foreach ($name in $Names) {
    $value = [Environment]::GetEnvironmentVariable($name)
    if ($value -and $value.IndexOfAny($blocked) -ge 0) {
        Write-Error "Unsafe shell characters are not allowed in $name."
        exit 1
    }
}

$installer = [Environment]::GetEnvironmentVariable($InstallerVariable)
$requiresInstaller = [Environment]::GetEnvironmentVariable("DEPLOY_VERSION") -like "*_SPECIFIC_VERSION"
if ($requiresInstaller -and [string]::IsNullOrWhiteSpace($installer)) {
    Write-Error "$InstallerVariable is required for specific-version deployments."
    exit 1
}

if (-not [string]::IsNullOrWhiteSpace($installer)) {
    $uri = $null
    if (-not [Uri]::TryCreate($installer, [UriKind]::Absolute, [ref]$uri) -or
        $uri.Scheme -ne "https" -or
        $uri.Host -ne "directsmile.blob.core.windows.net" -or
        -not $uri.AbsolutePath.EndsWith(".msi", [StringComparison]::OrdinalIgnoreCase)) {
        Write-Error "$InstallerVariable must reference a DirectSmile MSI over HTTPS."
        exit 1
    }
}
