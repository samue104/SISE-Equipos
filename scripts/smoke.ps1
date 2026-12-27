param([Parameter(Mandatory=$true)][string]$BaseUrl)
$ErrorActionPreference = "Stop"
$BaseUrl = $BaseUrl.TrimEnd("/")
$id = "EA2-" + [guid]::NewGuid().ToString("N").Substring(0,10)

function Check([string]$uri,[int]$expected,[string]$method="GET",$body=$null) {
  try {
    if ($null -ne $body) {
      $r = Invoke-WebRequest -Uri $uri -Method $method -ContentType "application/json" -Body ($body|ConvertTo-Json -Compress) -UseBasicParsing
    } else {
      $r = Invoke-WebRequest -Uri $uri -Method $method -UseBasicParsing
    }
  } catch {
    $response = $_.Exception.Response
    if ($null -eq $response) { throw "Request failed for $uri (expected $expected): $_" }
    $status = [int]$response.StatusCode
    $content = ""
    try {
      $stream = $response.GetResponseStream()
      if ($null -ne $stream) {
        $reader = New-Object System.IO.StreamReader($stream)
        $content = $reader.ReadToEnd()
        $reader.Dispose()
      }
    } catch {}
    $r = [pscustomobject]@{ StatusCode = $status; Content = $content }
  }
  if ([int]$r.StatusCode -ne $expected) {
    throw "Expected $expected, got $($r.StatusCode) at $uri"
  }
  return $r
}
$health = Check "$BaseUrl/health" 200
$item = @{id=$id;equipo="Tablet";responsable="Alumno demo";dias=2}
$created = Check "$BaseUrl/prestamos" 201 "POST" $item
$read = Check "$BaseUrl/prestamos/$id" 200
$dup = Check "$BaseUrl/prestamos" 409 "POST" @{id=$id;equipo="Proyector";responsable="Otro demo";dias=3}
$bad = Check "$BaseUrl/prestamos" 400 "POST" @{id="EA2-BAD";equipo="Tablet";responsable="Alumno demo";dias=8}
$missing = Check "$BaseUrl/prestamos/EA2-INEXISTENTE" 404
$actual = $read.Content | ConvertFrom-Json
if ($actual.equipo -ne "Tablet") { throw "Duplicate overwrote original record." }
[pscustomobject]@{health=$health.StatusCode;create=$created.StatusCode;read=$read.StatusCode;duplicate=$dup.StatusCode;invalidDays=$bad.StatusCode;missing=$missing.StatusCode;id=$id}|Format-List
