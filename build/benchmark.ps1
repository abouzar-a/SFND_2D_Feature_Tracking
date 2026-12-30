$env:PATH += ";C:\opencv\build\x64\vc16\bin"
$detectors = @("SHITOMASI","HARRIS","FAST","BRISK","ORB","AKAZE","SIFT")
$descriptors = @("BRISK","ORB","AKAZE","SIFT")
$src = "..\src\MidTermProject_Camera_Student.cpp"
foreach ($det in $detectors) {
  foreach ($desc in $descriptors) {
    if ($desc -eq "AKAZE" -and $det -ne "AKAZE") { continue }
    (Get-Content $src) -replace 'string detectorType = ".*";', "string detectorType = `"$det`";" -replace 'string descriptorType = ".*";', "string descriptorType = `"$desc`";" | Set-Content $src
    cmake --build . --config Release | Out-Null
    Write-Output "=== $det + $desc ==="
    .\Release\2D_feature_tracking.exe | Select-String "MP3:|MP8:|detection with|descriptor extraction"
  }
}