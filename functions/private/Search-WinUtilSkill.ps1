function Search-WinUtilSkill {
    <#
    .SYNOPSIS
        Returns skills from the skills.sh catalogue, most relevant first

    .PARAMETER Query
        What to look for. The site needs two characters; anything shorter returns the 200 most installed.
    #>
    param([string]$Query)

    $Query = "$Query".Trim()
    $uri = if ($Query.Length -lt 2) {
        "https://skills.sh/api/skills/all-time/0"
    } else {
        "https://skills.sh/api/search?limit=200&q=$([uri]::EscapeDataString($Query))"
    }

    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12
    foreach ($skill in (Invoke-RestMethod -Uri $uri -TimeoutSec 20 -ErrorAction Stop).skills) {
        # Skills hosted outside GitHub have a bare domain as source, listed under /site/
        $page = if ($skill.source -like "*/*") { $skill.source } else { "site/$($skill.source)" }
        [pscustomobject]@{
            Name = $skill.name
            Source = $skill.source
            Installs = $skill.installs
            Url = "https://skills.sh/$page/$($skill.skillId)"
        }
    }
}
