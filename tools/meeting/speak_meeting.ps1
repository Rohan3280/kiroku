# Reads script.json aloud with the Japanese voices built into Windows, one WAV per line.
param([string]$Dir)
Add-Type -AssemblyName System.Runtime.WindowsRuntime
[void][Windows.Media.SpeechSynthesis.SpeechSynthesizer,Windows.Media.SpeechSynthesis,ContentType=WindowsRuntime]
[void][Windows.Storage.Streams.DataReader,Windows.Storage.Streams,ContentType=WindowsRuntime]
$asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function Wait-Op($op, $type) { $t = $asTask.MakeGenericMethod($type).Invoke($null, @($op)); $t.Wait(); $t.Result }
$lines = Get-Content -Raw -Encoding utf8 (Join-Path $Dir 'script.json') | ConvertFrom-Json
$i = 0
foreach ($l in $lines) {
  $s = New-Object Windows.Media.SpeechSynthesis.SpeechSynthesizer
  $s.Voice = [Windows.Media.SpeechSynthesis.SpeechSynthesizer]::AllVoices | Where-Object { $_.Id -like "*$($l[0])" }
  $st = Wait-Op ($s.SynthesizeTextToStreamAsync($l[1])) ([Windows.Media.SpeechSynthesis.SpeechSynthesisStream])
  $r = New-Object Windows.Storage.Streams.DataReader($st.GetInputStreamAt(0))
  [void](Wait-Op ($r.LoadAsync([uint32]$st.Size)) ([uint32]))
  $b = New-Object byte[] ([int]$st.Size); $r.ReadBytes($b)
  [IO.File]::WriteAllBytes((Join-Path $Dir ("line_{0:d2}.wav" -f $i)), $b); $i++
}
"$i lines spoken"
