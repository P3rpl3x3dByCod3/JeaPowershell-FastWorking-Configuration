# JeaPowershell-FastWorking-Installation
Automated and none automated configuration of Jea powershell on Windows Server 2022

# Before starting the script create user and group
Passwords and names are your responsibility

```powershell
net user help-desk P@ssw77d1 /add
```

 Create OU "Groups" or just remove "OU=Groups"`
 
```powershell
New-ADGroup -Name "HelpDeskGroup" -GroupScope DomainLocal -GroupCategory Security -Description "Members can access JEA endpoints for basic admin tasks" -Path "OU=Groups,DC=YOUR,DC=DOMAIN"
```

# You must enable winrm and add user to "Remote Management Users" group and to HeldDeskGroup
```powershell
Enable-PSRemoting -Force
````

```powershell
PS C:\Users\Administrator> net localgroup "Remote Management Users" help-desk /add
```

```powershell
Add-ADGroupMember -Identity "HelpDeskGroup" -Members "help-desk"
```
# Connection

```powershell
$c = Get-Credential
```

```powershell
Enter-PSSession -ComputerName DC01 -ConfigurationName JEAHelpDesk -Credential $c
```