# M365 Offboarding Toolkit - By Harpreet Dhillon
Connect-MgGraph -Scopes "User.ReadWrite.All", "Group.ReadWrite.All", "User.RevokeSessions.All"
$UPN = Read-Host "Enter UPN of user leaving"
$User = Get-MgUser -UserId $UPN
Update-MgUser -UserId $User.Id -AccountEnabled:$false
Write-Host "1. Sign-in BLOCKED" -ForegroundColor Red
Revoke-MgUserSignInSession -UserId $User.Id
Write-Host "2. All sessions REVOKED" -ForegroundColor Red
$Groups = Get-MgUserMemberOf -UserId $User.Id -All
foreach ($Group in $Groups) {
Remove-MgGroupMemberByRef -GroupId $Group.Id -DirectoryObjectId $User.Id -ErrorAction SilentlyContinue
}
Write-Host "3. Removed from groups" -ForegroundColor Green
$Licenses = (Get-MgUser -UserId $User.Id -Property AssignedLicenses).AssignedLicenses
$SkuIds = $Licenses.SkuId
if ($SkuIds) { Set-MgUserLicense -UserId $User.Id -AddLicenses @() -RemoveLicenses $SkuIds }
Write-Host "4. Licenses REMOVED" -ForegroundColor Green
Write-Host "OFFBOARDING COMPLETE for $UPN" -ForegroundColor Cyan
