# LumaPuppet local control example for Windows PowerShell 5.1.
# Open Duet.luma and enable WebSocket in Inputs before running this.
$ErrorActionPreference = 'Stop'
$client = [System.Net.WebSockets.ClientWebSocket]::new()
$token = [System.Threading.CancellationToken]::None
try {
    $client.ConnectAsync([Uri]'ws://127.0.0.1:39241/control', $token).GetAwaiter().GetResult() | Out-Null
    foreach ($value in @(1, 0, 1, 0, 1, 0, 1, 0)) {
        $message = @{channel = 1; value = $value} | ConvertTo-Json -Compress
        $segment = [System.ArraySegment[byte]]::new([System.Text.Encoding]::UTF8.GetBytes($message))
        $client.SendAsync($segment, [System.Net.WebSockets.WebSocketMessageType]::Text, $true, $token).GetAwaiter().GetResult() | Out-Null
        Start-Sleep -Milliseconds 450
    }
    $client.CloseOutputAsync([System.Net.WebSockets.WebSocketCloseStatus]::NormalClosure, 'Finished', $token).GetAwaiter().GetResult() | Out-Null
} finally {
    $client.Dispose()
}
