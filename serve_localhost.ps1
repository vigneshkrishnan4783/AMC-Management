$port = 8080
$prefix = "http://localhost:$port/"
$baseDir = "d:\AMC-Management"

try {
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add($prefix)
    $listener.Start()
    Write-Output "AMC Server listening on $prefix"
} catch {
    # If 8080 is busy, fallback to 8081
    $port = 8081
    $prefix = "http://localhost:$port/"
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add($prefix)
    $listener.Start()
    Write-Output "AMC Server listening on fallback $prefix"
}

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        $path = $request.Url.LocalPath
        if ($path -eq "/" -or $path -eq "") {
            $targetPath = Join-Path $baseDir "web_preview.html"
        } else {
            $cleanPath = $path.TrimStart('/').Replace('/', '\')
            $targetPath = Join-Path $baseDir $cleanPath
        }

        if (Test-Path $targetPath -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($targetPath)
            if ($targetPath.EndsWith(".html")) {
                $response.ContentType = "text/html; charset=utf-8"
            } elseif ($targetPath.EndsWith(".js")) {
                $response.ContentType = "application/javascript"
            } elseif ($targetPath.EndsWith(".css")) {
                $response.ContentType = "text/css"
            } elseif ($targetPath.EndsWith(".png")) {
                $response.ContentType = "image/png"
            } elseif ($targetPath.EndsWith(".jpg") -or $targetPath.EndsWith(".jpeg")) {
                $response.ContentType = "image/jpeg"
            } elseif ($targetPath.EndsWith(".svg")) {
                $response.ContentType = "image/svg+xml"
            } elseif ($targetPath.EndsWith(".json")) {
                $response.ContentType = "application/json"
            } else {
                $response.ContentType = "application/octet-stream"
            }
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $response.StatusCode = 404
            $msg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
            $response.ContentLength64 = $msg.Length
            $response.OutputStream.Write($msg, 0, $msg.Length)
        }
        $response.Close()
    } catch {
        # continue handling requests
    }
}
