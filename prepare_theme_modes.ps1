# Creates a revised test copy with four appearance modes.
# Keep this script in the same folder as index-test.html, then run it with PowerShell.

$ErrorActionPreference = "Stop"
$source = Join-Path $PSScriptRoot "index-test.html"
$destination = Join-Path $PSScriptRoot "index-test-final.html"

if (-not (Test-Path -LiteralPath $source)) {
    throw "index-test.html was not found beside this script."
}

$html = [System.IO.File]::ReadAllText($source)

# 1) Let the initial theme loader restore the new theme too.
$html = $html.Replace(
    'if(t==="light"||t==="dark")document.documentElement.dataset.theme=t',
    'if(t==="light"||t==="dark"||t==="turquoise")document.documentElement.dataset.theme=t'
)

# 2) Replace the added green theme block with a properly isolated theme.
$turquoiseCss = @'
:root[data-theme=turquoise]{
 color-scheme:dark;
 --bg:#061b18;--card:#0b2924;--glass:rgba(7,35,30,.91);
 --text:#e6fffa;--soft:#a5c9c1;--line:rgba(83,231,207,.20);
 --chip:#103a32;--link:#62ead7;--btn:#087f70;--btn-h:#0aa18d;
 --shadow:0 18px 48px -28px rgba(0,0,0,.8);
 --wall1:#082c25;--wall2:#06221e;--wall3:#0b3930;--wall4:#0b3029;--code:#03120f
}
:root[data-theme=turquoise] .hero{
 background-color:#061b18;
 background-image:
 radial-gradient(circle at 78% 28%,rgba(30,224,195,.17) 0 1px,transparent 2px),
 radial-gradient(circle at 18% 72%,rgba(30,224,195,.12) 0 1px,transparent 2px),
 linear-gradient(135deg,transparent 0 46%,rgba(42,221,197,.10) 46.15%,transparent 46.5% 69%,rgba(42,221,197,.08) 69.15%,transparent 69.5%),
 repeating-linear-gradient(135deg,transparent 0 74px,rgba(42,221,197,.045) 75px,transparent 76px),
 linear-gradient(125deg,#082c25 0%,#061b18 54%,#0b3930 100%);
 background-size:34px 34px,48px 48px,100% 100%,100% 100%,100% 100%
}
:root[data-theme=turquoise] .hero:before{
 content:"";position:absolute;inset:0;pointer-events:none;opacity:.55;
 background:
 linear-gradient(90deg,transparent 0 14%,rgba(55,229,207,.18) 14.1%,transparent 14.3% 100%),
 linear-gradient(0deg,transparent 0 78%,rgba(55,229,207,.14) 78.1%,transparent 78.3% 100%);
 mask-image:linear-gradient(90deg,#000,transparent 82%)
}
:root[data-theme=turquoise] .hero .wrap{position:relative;z-index:1}
:root[data-theme=turquoise] .role{color:#c8fff5;background:rgba(4,31,26,.78);border-color:rgba(82,235,213,.28)}
:root[data-theme=turquoise] .role:before{background:#39e3c3;box-shadow:0 0 12px #39e3c3}
:root[data-theme=turquoise] .panel,:root[data-theme=turquoise] .card{border-color:rgba(83,231,207,.19)}
:root[data-theme=turquoise] .panel{background:rgba(5,31,26,.88);box-shadow:0 20px 55px -28px rgba(0,0,0,.85)}
:root[data-theme=turquoise] .band{background:#041713;border-color:var(--line)}
:root[data-theme=turquoise] .band .card{background:#0a2822}
:root[data-theme=turquoise] .tile{background:#0d6257!important;color:#a4fff0;box-shadow:inset 0 0 0 1px rgba(105,255,229,.16)}
:root[data-theme=turquoise] .net,:root[data-theme=turquoise] .dc,:root[data-theme=turquoise] .cloud,:root[data-theme=turquoise] .app,:root[data-theme=turquoise] .db,:root[data-theme=turquoise] .dr{background:#0d6257}
:root[data-theme=turquoise] .tags li{background:#103a32;color:#b9eee4;border:1px solid rgba(83,231,207,.12)}
:root[data-theme=turquoise] .btn{box-shadow:0 0 22px rgba(20,211,183,.13)}
:root[data-theme=turquoise] .btn.second{background:#0b2924;border-color:var(--line)}
:root[data-theme=turquoise] a{color:var(--link)}
:root[data-theme=turquoise] blockquote{background:linear-gradient(90deg,#39e3c3,#39e3c3) left/4px 100% no-repeat}
:root[data-theme=turquoise] .contact{
 background:radial-gradient(circle at 80% 20%,rgba(68,239,213,.17),transparent 34%),
 repeating-linear-gradient(135deg,transparent 0 58px,rgba(83,231,207,.07) 59px,transparent 60px),
 linear-gradient(125deg,#06231d,#0b4036 62%,#0d5146);
 border:1px solid rgba(83,231,207,.24)
}
:root[data-theme=turquoise] .contact p{color:#c4eee5}
:root[data-theme=turquoise] .contact .btn{background:#d9fff7;color:#07352d}
:root[data-theme=turquoise] .contact .btn:hover{background:#fff}
:root[data-theme=turquoise] .track i:first-child{background:#278f80}
:root[data-theme=turquoise] .track i:nth-child(2){background:#39cdb4}
:root[data-theme=turquoise] .track b,:root[data-theme=turquoise] .track b:nth-of-type(2),:root[data-theme=turquoise] .track b:nth-of-type(3){border-color:#39e3c3}
:root[data-theme=turquoise] :focus-visible{outline-color:#62ead7}
@media(max-width:1060px){:root[data-theme=turquoise] .js nav{background:#0b2924}}
@media(prefers-reduced-transparency:reduce){:root[data-theme=turquoise] header,:root[data-theme=turquoise] .panel,:root[data-theme=turquoise] .role{background:#0b2924}}
'@

$styleMatches = [regex]::Matches($html, '(?s)<style>(.*?)</style>')
if ($styleMatches.Count -ne 2) {
    throw "Expected exactly two style blocks; found $($styleMatches.Count). No output was written."
}
$secondStyle = $styleMatches[1]
$oldStyleBlock = $secondStyle.Value
$newStyleBlock = "<style>`n$turquoiseCss`n</style>"
$html = $html.Substring(0, $secondStyle.Index) + $newStyleBlock + $html.Substring($secondStyle.Index + $secondStyle.Length)

# 3) Add the fourth choice to the existing theme cycle.
$oldThemeCode = 'const theme=$(".theme"),modes=["auto","light","dark"],names={auto:"Auto",light:"Light",dark:"Dark"};'
$newThemeCode = 'const theme=$(".theme"),modes=["auto","light","dark","turquoise"],names={auto:"Auto",light:"Light",dark:"Dark",turquoise:"Dark – Turquoise"};'
if (-not $html.Contains($oldThemeCode)) {
    throw "The expected original theme selector code was not found. No output was written."
}
$html = $html.Replace($oldThemeCode, $newThemeCode)

# 4) Recalculate CSP hashes for every inline style and executable inline script.
$styleHashes = @()
foreach ($m in [regex]::Matches($html, '(?s)<style>(.*?)</style>')) {
    $content = $m.Groups[1].Value.Replace("`r`n", "`n").Replace("`r", "`n")
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($content)
    $hasher = [System.Security.Cryptography.SHA256]::Create()
    try { $sha = $hasher.ComputeHash($bytes) } finally { $hasher.Dispose() }
    $styleHashes += "'sha256-$([Convert]::ToBase64String($sha))'"
}

$scriptHashes = @()
foreach ($m in [regex]::Matches($html, '(?s)<script(.*?)>(.*?)</script>')) {
    $tag = $m.Groups[1].Value
    if ($tag -match 'application/ld\+json' -or $tag -match '\bsrc\s*=') { continue }
    $content = $m.Groups[2].Value.Replace("`r`n", "`n").Replace("`r", "`n")
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($content)
    $hasher = [System.Security.Cryptography.SHA256]::Create()
    try { $sha = $hasher.ComputeHash($bytes) } finally { $hasher.Dispose() }
    $scriptHashes += "'sha256-$([Convert]::ToBase64String($sha))'"
}

if ($styleHashes.Count -ne 2 -or $scriptHashes.Count -ne 2) {
    throw "Unexpected inline block count (styles: $($styleHashes.Count), scripts: $($scriptHashes.Count)). No output was written."
}

$styleDirective = "style-src " + ($styleHashes -join " ")
$scriptDirective = "script-src " + ($scriptHashes -join " ")
$html = [regex]::Replace($html, "style-src [^;]+", [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $styleDirective }, 1)
$html = [regex]::Replace($html, "script-src [^;]+", [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $scriptDirective }, 1)

[System.IO.File]::WriteAllText($destination, $html, [System.Text.UTF8Encoding]::new($false))
Write-Host ""
Write-Host "Created: $destination" -ForegroundColor Green
Write-Host "Open index-test-final.html in your browser. Your original index.html was not changed."
Write-Host "Theme order: Auto -> Light -> Dark -> Dark – Turquoise -> Auto"
