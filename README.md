A simple module to making logging easier.

# Usage
Import the module like usual...

```
Import-Module [Path to Module]\EasyLog.psm1 -Force
```
...and start logging!
```
Write-EasyLog "This is a test message!"
```
You can check the parameter as usual with Get-Help too!
```
Get-Help -Name Write-EasyLog -Full
Get-Help -Name Set-EasyLogConfiguration -Full
```
Write-Log accepts -Message, -Level, -File and -Directory. For all but -Message you can set a default with Set-EasyLogConfiguration for the duration of the script.

Set-EasyLogConfiguration accepts -File, -Direcoty, -HideDefaultLogLocationWarning, -DefaultLevel, -MinimumLevel, -DisableConsoleOutput, -ChangeLogLevel, -Value, -TextColor and -BackgroundColor.

-Value, -TextColor and -BackgroundColor require a specified log level with -ChangeLogLevel. -TextColor and -BackgroundColor change the colors respectively, while -Value changes the internal value of the level, which is used for -MinimumLevel.

If a default filename or directory is specified with Set-EasyLogConfiguration, you can still overwrite it by using -File or -Directory on Write-EasyLog itself. Note that the file extension will be changed to .log, regardless of what is specified:
```
Write-EasyLog Test
//Writes to the current working directory, e.g. C:\Users\Administrator\EasyLog.log

Set-EasyLogConfiguration -File JustATest -Directory C:\Temp
Write-EasyLog Test
//Writes to C:\Temp\JustATest.log

Set-EasyLogConfiguration -File AnotherTest.txt -Directory C:\Temp
Write-EasyLog Test -Directory D:\Logs
//Writes to D:\Logs\AnotherTest.log
```
