# TemperatureConverter Automated Runner Script

$tomcatVersion = "9.0.91"
$tomcatZipUrl = "https://archive.apache.org/dist/tomcat/tomcat-9/v9.0.91/bin/apache-tomcat-9.0.91-windows-x64.zip"
$tomcatZipFile = "apache-tomcat-$tomcatVersion-windows-x64.zip"
$tomcatDirName = "apache-tomcat-$tomcatVersion"

# 1. Download and Extract Tomcat if not exists
if (-not (Test-Path "tomcat\$tomcatDirName")) {
    Write-Host "Tomcat not found. Downloading Apache Tomcat $tomcatVersion..." -ForegroundColor Cyan
    if (Test-Path $tomcatZipFile) { Remove-Item $tomcatZipFile -Force }
    curl.exe -L -o $tomcatZipFile $tomcatZipUrl
    Write-Host "Extracting Tomcat..." -ForegroundColor Cyan
    Expand-Archive -Path $tomcatZipFile -DestinationPath "tomcat"
    Remove-Item $tomcatZipFile
}

$tomcatHome = (Resolve-Path "tomcat\$tomcatDirName").Path
$deployDir = "$tomcatHome\webapps\TemperatureConverter"
$classesDir = "$deployDir\WEB-INF\classes"

# 2. Clear and Re-create deployment folders
if (Test-Path $deployDir) {
    Write-Host "Cleaning previous deployment..." -ForegroundColor Yellow
    Remove-Item -Recurse -Force $deployDir
}
New-Item -ItemType Directory -Path $classesDir -Force | Out-Null

# 3. Copy WebContent static resources
Write-Host "Deploying web assets..." -ForegroundColor Cyan
Copy-Item -Path "TemperatureConverter\WebContent\*" -Destination $deployDir -Recurse -Force

# 4. Compile Java Servlet
Write-Host "Compiling Java Servlet..." -ForegroundColor Cyan
$servletApiJar = "$tomcatHome\lib\servlet-api.jar"
$srcFile = "TemperatureConverter\src\com\temp\TemperatureServlet.java"

javac -encoding UTF-8 -cp $servletApiJar -d $classesDir -source 1.8 -target 1.8 $srcFile

if ($LASTEXITCODE -eq 0) {
    Write-Host "Compilation successful!" -ForegroundColor Green
} else {
    Write-Host "Compilation failed! Check errors." -ForegroundColor Red
    exit $LASTEXITCODE
}

# 5. Start Tomcat in the foreground and open browser in background job
Write-Host "Starting Tomcat on port 8080 in foreground..." -ForegroundColor Green

# Set environment variables for Tomcat (JAVA_HOME)
if (-not $env:JAVA_HOME) {
    $env:JAVA_HOME = [System.Environment]::GetEnvironmentVariable("JAVA_HOME", "Machine")
}
if (-not $env:JAVA_HOME) {
    $env:JAVA_HOME = [System.Environment]::GetEnvironmentVariable("JAVA_HOME", "User")
}
if (-not $env:JAVA_HOME) {
    $javaPath = (Get-Command java.exe).Source
    $env:JAVA_HOME = (Split-Path (Split-Path $javaPath -Parent) -Parent)
}

Write-Host "Using JAVA_HOME: $env:JAVA_HOME" -ForegroundColor DarkCyan

# Start a background job to open the browser after a short delay
Start-Job -ScriptBlock {
    Start-Sleep -Seconds 6
    Start-Process "http://localhost:8080/TemperatureConverter/"
} | Out-Null

# Run Tomcat in the foreground
$env:CATALINA_HOME = $tomcatHome
$env:CATALINA_BASE = $tomcatHome
& "$tomcatHome\bin\catalina.bat" run
