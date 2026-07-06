<#
.SYNOPSIS
    A simpple logging module.
.DESCRIPTION
    This module gives you a simple logging function that is both easy to setup but also with a lot of customization.
.NOTES
    Author: Jonas Helmig
    Date:   2026-06-24
#>

<#
.SYNOPSIS
    Logs the specified message.
.DESCRIPTION
    Logs the specified message, using the default parameters or with the specified log level.
.PARAMETER Message
    Specified the message to be logged.
.PARAMETER Level
    Specifies the log level.
.PARAMETER File
    Specifies the log file. If none specified or set as default, "EasyLog.log" will be used. Extension of file will be set to ".log". Overwrites defaults set by Set-EasyLogConfiguration.
.PARAMETER Directory
    Specifies the log directory. If none specified or set as default, the current working directory will be used. Overwrites defaults set by Set-EasyLogConfiguration.
.EXAMPLE
    Write-EasyLog -Message "This is an INFO level log message, written to the default log"
    [2026-06-24 17:03:06] [INFO] This is an INFO level log message, written to the default log
.EXAMPLE
    Write-EasyLog -Message "This is a WARNING level log message, written to C:\Temp\WarnLog.log" -Level WARNING -File WarnLog -Directory C:\Temp
    [2026-06-24 17:02:43] [WARNING] This is a WARNING level log message, written to C:\Temp\WarnLog.log 
#>
function Write-EasyLog {
    param (
        #Message that needs to be logged
        [Parameter(Mandatory=$true)] 
        [string]$Message,

        #Log level
        [ValidateSet("DEBUG", "INFO", "WARNING", "SUCCESS", "ERROR", "CRITICAL")] 
        [string]$Level = "INFO",

        #File and directory path
        [string]$File,
        [string]$Directory
    )
    
    #Compare severity levels from config and terminate if needed
    $currentSeverity = $script:EasyLogConfig.LogLevels[$Level]
    $minimumSeverity = $script:EasyLogConfig.LogLevels[$script:EasyLogConfig.MinimumLevel]
    if ($currentSeverity -lt $minimumSeverity) {
        return
    }

    #Change default log level if specified
    if ($Script:EasyLogConfig.DefaultLevel){
        $Level = $Script:EasyLogConfig.DefaultLevel
    }

    #Get timestamp and format the message
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Level] $Message"

    #If file/directory is not specified, use file/directory from config if specified, else use default values
    if (-not $PSBoundParameters.ContainsKey("File")) {
        $File = if ($Script:EasyLogConfig.File) { $Script:EasyLogConfig.File } else { "EasyLog.log" }
    }
    if (-not $PSBoundParameters.ContainsKey("Directory")) {
        $Directory = if ($Script:EasyLogConfig.Directory) { $Script:EasyLogConfig.Directory } else { $PWD }
    }

    #Prepare path and set extension
    $logPath = Join-Path $Directory $File
    $logPath = [System.IO.Path]::ChangeExtension($logPath, ".log")

    #If logfile doesn't exist, create it
    if (-not (Test-Path -LiteralPath $logPath)) { New-Item -Path $logPath -ItemType File -ErrorAction Stop | Out-Null}

    #Display one time warning about default log location if it wasn't changed and not set to hidden
    if (-not $Script:EasyLogConfig.HideDefaultLogLocationWarning -and $File -eq "EasyLog.log" -and $Directory -eq $PWD) {
        Write-Host "[$timestamp] [WARNING] Default location $logPath will be used, consider changing it." -ForegroundColor Yellow
        $Script:EasyLogConfig.HideDefaultLogLocationWarning = $true
    }

    #Write message to file
    $logMessage | Out-File -FilePath $logPath -Append -Encoding UTF8
    
    #Prepare parameter for display in console
    $params = @{
        Object = $logMessage
    }

    #Set foreground and background color
    $params.ForegroundColor = $script:EasyLogConfig.LevelTextColors[$Level]
    if ($Script:EasyLogConfig.LevelBackgroundColors[$Level]) {
        $params.BackgroundColor = $Script:EasyLogConfig.LevelBackgroundColors[$Level]
    }

    #Display message in console if not disabled
    if(-not $Script:EasyLogConfig.DisableConsoleOutput) {
        Write-Host @params
    }
}


<#
.SYNOPSIS
    Changes the default configuration options for Write-EasyLog.
.DESCRIPTION
    Changes the default configuration options for Write-EasyLog, such as the file name, output directory, default log level, minimum log level, disabling console output, and changing certain options for the given log levels.
.PARAMETER File
    Specifies the default log file. Extension of file will be set to ".log".
.PARAMETER Directory
    Specifies the default log directory.
.PARAMETER HideDefaultLogLocationWarning
    Disabled the warning about the default directory on the first call of Write-EasyLog, if the log location was not changed. The warning itself only appear in the console and does not get logged.
.PARAMETER DefaultLevel
    Specifies the default log level.
.PARAMETER MinimumLevel
    Specifies the minimum log level that gets logged. If the logged message would have a lower level than than the specified minimum, it does not get logged.
    Defaults are as follows:
    DEBUG    = 0
    INFO     = 1
    SUCCESS  = 1
    WARNING  = 2
    ERROR    = 3
    CRITICAL = 4
.PARAMETER DisableConsoleOutput
    Disables the output to console.
.PARAMETER ChangeLogLevel
    Specifies the log level that should be changed with -Value, -TextColor or -BackgroundColor
.PARAMETER Value
    Specifies the log levels value. For more information, see -MinimumLevel.
.PARAMETER TextColor
    Specifies the log levels font color in the console.
    Defaults are as follows:
    DEBUG    = "Gray"
    INFO     = "White"
    SUCCESS  = "Green"
    WARNING  = "Yellow"
    ERROR    = "Red"
    CRITICAL = "Black"
.PARAMETER BackgroundColor
    Specifies the log levels background color in the console.
    DEBUG    = $null
    INFO     = $null
    SUCCESS  = $null
    WARNING  = $null
    ERROR    = $null
    CRITICAL = "Red"
.EXAMPLE
    Set-EasyLogConfiguration -ChangeLogLevel WARNING -Value 1 -TextColor Magenta -BackgroundColor Cyan
    Changes the severity of the log level WARNING to be 1 and equal to INFO and SUCCESS, as well as changing the font color to magenta and the background to cyan.
.EXAMPLE
    Set-EasyLogConfiguration -File TestLog.txt -Directory C:\Temp
    Sets the logs default location to C:\Temp\TestLog.log. -File or -Directory specified in Write-EasyLog take precedence.
#>
function Set-EasyLogConfiguration {
    [CmdletBinding(DefaultParameterSetName = 'noChangeLevel')]
    param(
        [Parameter(ParameterSetName = 'noChangeLevel')]
        [Parameter(ParameterSetName = 'changeLevel')]
        [string]$File,
        [Parameter(ParameterSetName = 'noChangeLevel')]
        [Parameter(ParameterSetName = 'changeLevel')]
        [string]$Directory,
        [Parameter(ParameterSetName = 'changeLevel')]
        [Parameter(ParameterSetName = 'noChangeLevel')]
        [switch]$HideDefaultLogLocationWarning,
        [ValidateSet("DEBUG", "INFO", "WARNING", "SUCCESS", "ERROR", "CRITICAL")]
        [Parameter(ParameterSetName = 'noChangeLevel')]
        [Parameter(ParameterSetName = 'changeLevel')]
        [string]$DefaultLevel,
        [ValidateSet("DEBUG", "INFO", "WARNING", "SUCCESS", "ERROR", "CRITICAL")]
        [Parameter(ParameterSetName = 'noChangeLevel')]
        [Parameter(ParameterSetName = 'changeLevel')]
        [string]$MinimumLevel,
        [Parameter(ParameterSetName = 'changeLevel')]
        [Parameter(ParameterSetName = 'noChangeLevel')]
        [switch]$DisableConsoleOutput,
        [ValidateSet("DEBUG", "INFO", "WARNING", "SUCCESS", "ERROR", "CRITICAL")]
        [Parameter(Mandatory, ParameterSetName = 'changeLevel')]
        [string]$ChangeLogLevel,
        [Parameter(ParameterSetName = 'changeLevel')]
        [int]$Value,
        [ValidateSet("Black", "DarkBlue", "DarkGreen", "DarkCyan", "DarkRed", "DarkMagenta", "DarkYellow", "Gray", "DarkGray", "Blue", "Green", "Cyan", "Red", "Magenta", "Yellow", "White")]
        [Parameter(ParameterSetName = 'changeLevel')]
        [string]$TextColor,
        [ValidateSet("Black", "DarkBlue", "DarkGreen", "DarkCyan", "DarkRed", "DarkMagenta", "DarkYellow", "Gray", "DarkGray", "Blue", "Green", "Cyan", "Red", "Magenta", "Yellow", "White")]
        [Parameter(ParameterSetName = 'changeLevel')]
        [string]$BackgroundColor
    )

    if ($PSBoundParameters.ContainsKey("File")) { $Script:EasyLogConfig.File = $File }
    if ($PSBoundParameters.ContainsKey("Directory")) { $Script:EasyLogConfig.Directory = $Directory }
    if ($PSBoundParameters.ContainsKey("HideDefaultLogLocationWarning")) { $Script:EasyLogConfig.HideDefaultLogLocationWarning = $true }
    if ($PSBoundParameters.ContainsKey("DefaultLevel")) { $Script:EasyLogConfig.DefaultLevel = $DefaultLevel }
    if ($PSBoundParameters.ContainsKey("DisableConsoleOutput")) { $Script:EasyLogConfig.DisableConsoleOutput = $true }
    if ($PSBoundParameters.ContainsKey("MinimumLevel")) { $script:EasyLogConfig.MinimumLevel = $MinimumLevel }
    if ($PSBoundParameters.ContainsKey("Value")) { $script:EasyLogConfig.LogLevels[$ChangeLogLevel] = $Value }
    if ($PSBoundParameters.ContainsKey("TextColor")) { $script:EasyLogConfig.LevelTextColors[$ChangeLogLevel] = $TextColor }
    if ($PSBoundParameters.ContainsKey("BackgroundColor")) { $script:EasyLogConfig.LevelBackgroundColors[$ChangeLogLevel] = $BackgroundColor }
}

$Script:EasyLogConfig = [PSCustomObject]@{
    DisableConsoleOutput = $false
    HideDefaultLogLocationWarning = $false
    DefaultLevel = $null
    MinimumLevel = "DEBUG"
    File = $null
    Directory = $null
    LogLevels = @{
        DEBUG = 0
        INFO = 1
        SUCCESS = 1
        WARNING = 2
        ERROR = 3
        CRITICAL  = 4
    }
    LevelTextColors = @{
        DEBUG = "Gray"
        INFO = "White"
        SUCCESS = "Green"
        WARNING = "Yellow"
        ERROR = "Red"
        CRITICAL = "Black"
    }
    LevelBackgroundColors = @{
        DEBUG = $null
        INFO = $null
        SUCCESS = $null
        WARNING = $null
        ERROR = $null
        CRITICAL = "Red"
    }
    
}