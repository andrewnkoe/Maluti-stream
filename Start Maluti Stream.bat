@echo off
title Maluti Stream Local Server
cd /d "%~dp0"
echo Starting Maluti Stream at http://localhost:8080/index.html ...
echo Keep this window open while watching trailers. Press Ctrl+C to stop.
start "" "http://localhost:8080/index.html"
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$root = (Get-Location).Path;" ^
  "$listener = New-Object System.Net.HttpListener;" ^
  "$listener.Prefixes.Add('http://localhost:8080/');" ^
  "$listener.Start();" ^
  "$mime = @{'.html'='text/html; charset=utf-8';'.css'='text/css; charset=utf-8';'.js'='application/javascript; charset=utf-8';'.jpg'='image/jpeg';'.jpeg'='image/jpeg';'.png'='image/png';'.svg'='image/svg+xml';'.json'='application/json'};" ^
  "while ($listener.IsListening) {" ^
  "  $ctx = $listener.GetContext();" ^
  "  $reqPath = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'));" ^
  "  if ([string]::IsNullOrEmpty($reqPath)) { $reqPath = 'index.html' };" ^
  "  $fullPath = [System.IO.Path]::GetFullPath((Join-Path $root $reqPath));" ^
  "  if ($fullPath.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase) -and (Test-Path $fullPath -PathType Leaf)) {" ^
  "    $ext = [System.IO.Path]::GetExtension($fullPath).ToLower();" ^
  "    $ctx.Response.ContentType = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { 'application/octet-stream' };" ^
  "    $bytes = [System.IO.File]::ReadAllBytes($fullPath);" ^
  "    $ctx.Response.ContentLength64 = $bytes.Length;" ^
  "    $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length);" ^
  "  } else {" ^
  "    $ctx.Response.StatusCode = 404;" ^
  "  }" ^
  "  $ctx.Response.Close();" ^
  "}"
