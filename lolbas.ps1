
$PrefetchPath = "C:\Windows\Prefetch"
$OutputFolder = "C:\ss1"
$OutputPath = Join-Path $OutputFolder "lolbas.csv"

$LolbasBinaries = @(
    "AddinUtil.exe", "AppInstaller.exe", "Applaunch.exe",
    "Aspnet_Compiler.exe", "At.exe", "Atbroker.exe",
    "Bash.exe", "Bitsadmin.exe", "CertOC.exe",
    "CertReq.exe", "Certutil.exe", "Change.exe",
    "Cipher.exe", "Cmd.exe", "Cmdkey.exe",
    "cmdl32.exe", "Cmstp.exe", "Colorcpl.exe",
    "ComputerDefaults.exe", "ConfigSecurityPolicy.exe",
    "Conhost.exe", "Control.exe", "Csc.exe",
    "Cscript.exe", "CustomShellHost.exe", "DataSvcUtil.exe",
    "Desktopimgdownldr.exe", "DeviceCredentialDeployment.exe",
    "Dfsvc.exe", "Diantz.exe", "Diskshadow.exe",
    "Dnscmd.exe", "Esentutl.exe", "Eudcedit.exe",
    "Eventvwr.exe", "Expand.exe", "Explorer.exe",
    "Extexport.exe", "Extrac32.exe", "Findstr.exe",
    "Finger.exe", "fltMC.exe", "Forfiles.exe",
    "Fsutil.exe", "Ftp.exe", "Gpscript.exe",
    "Hh.exe", "IMEWDBLD.exe", "Ie4uinit.exe",
    "iediagcmd.exe", "Ieexec.exe", "Ilasm.exe",
    "Infdefaultinstall.exe", "Installutil.exe", "iscsicpl.exe",
    "Jsc.exe", "Ldifde.exe", "Makecab.exe",
    "Mavinject.exe", "Microsoft.Workflow.Compiler.exe",
    "Mmc.exe", "Mofcomp.exe", "MpCmdRun.exe",
    "Msbuild.exe", "Msconfig.exe", "Msdt.exe",
    "Msedge.exe", "Mshta.exe", "Msiexec.exe",
    "msoxmled.exe", "Netsh.exe", "Ngen.exe",
    "Odbcconf.exe", "OfflineScannerShell.exe",
    "OneDriveStandaloneUpdater.exe", "Pcalua.exe",
    "Pcwrun.exe", "Pktmon.exe", "Pnputil.exe",
    "Presentationhost.exe", "Print.exe", "PrintBrm.exe",
    "Provlaunch.exe", "Psr.exe", "Query.exe",
    "Rasautou.exe", "rdrleakdiag.exe", "Reg.exe",
    "Regasm.exe", "Regedit.exe", "Regini.exe",
    "Register-cimprovider.exe", "Regsvcs.exe",
    "Regsvr32.exe", "Replace.exe", "Reset.exe",
    "Rpcping.exe", "Rundll32.exe", "Runexehelper.exe",
    "Runonce.exe", "Runscripthelper.exe", "Sc.exe",
    "Schtasks.exe", "scp.exe", "Scriptrunner.exe",
    "Setres.exe", "SettingSyncHost.exe", "Sftp.exe",
    "Sigverif.exe", "ssh.exe", "Stordiag.exe",
    "SyncAppvPublishingServer.exe", "Tar.exe",
    "Ttdinject.exe", "Tttracer.exe", "Unregmp2.exe",
    "vbc.exe", "Verclsid.exe", "Vssadmin.exe",
    "Wab.exe", "wbadmin.exe", "wbemtest.exe",
    "winget.exe", "Wlrmdr.exe", "Wmic.exe",
    "WorkFolders.exe", "Wscript.exe", "Wsreset.exe",
    "wuauclt.exe", "Xwizard.exe", "msedge_proxy.exe",
    "msedgewebview2.exe", "odbcad32.exe", "setupugc.exe",
    "write.exe", "wt.exe", "AccCheckConsole.exe",
    "adplus.exe", "AgentExecutor.exe", "AppLauncher.exe",
    "AppCert.exe", "Appvlp.exe", "Bcp.exe",
    "Bginfo.exe", "Cdb.exe", "coregen.exe",
    "Createdump.exe", "csi.exe", "DbgSrv.exe",
    "DefaultPack.EXE", "Devinit.exe", "Devtoolslauncher.exe",
    "dnx.exe", "Dotnet.exe", "dsdbutil.exe",
    "dtutil.exe", "Dump64.exe", "DumpMinitool.exe",
    "Dxcap.exe", "ECMangen.exe", "Excel.exe",
    "Fsi.exe", "FsiAnyCpu.exe", "IntelliTrace.exe",
    "Logger.exe", "Mftrace.exe",
    "Microsoft.NodejsTools.PressAnyKey.exe",
    "Mpiexec.exe", "MSAccess.exe", "Mscopilot.exe",
    "Mscopilot_proxy.exe", "Msdeploy.exe", "MsoHtmEd.exe",
    "Mspub.exe", "msxsl.exe", "Nmcap.exe",
    "ntdsutil.exe", "Ntsd.exe", "OpenConsole.exe",
    "Outlook.exe", "Pixtool.exe", "Powerpnt.exe",
    "Procdump.exe", "ProtocolHandler.exe", "rcsi.exe",
    "Remote.exe", "Sqldumper.exe", "Sqlps.exe",
    "SQLToolsPS.exe", "Squirrel.exe", "te.exe",
    "Teams.exe", "TestWindowRemoteAgent.exe", "Tracker.exe",
    "Update.exe", "VSDiagnostics.exe", "VSIISExeLauncher.exe",
    "Visio.exe", "VisualUiaVerifyNative.exe",
    "VSLaunchBrowser.exe", "Vshadow.exe",
    "vsjitdebugger.exe", "WFMFormat.exe", "Wfc.exe",
    "WinDbg.exe", "WinProj.exe", "Winword.exe",
    "wsb.exe", "Wsl.exe", "wslc.exe",
    "XBootMgr.exe", "XBootMgrSleep.exe", "devtunnel.exe",
    "dotnet-counters.exe", "dotnet-trace.exe",
    "vsls-agent.exe", "vstest.console.exe",
    "winfile.exe", "xsd.exe"
)

if (!(Test-Path -LiteralPath $PrefetchPath)) {
    Write-Error "Prefetch directory not found."
    exit 1
}

if (!(Test-Path -LiteralPath $OutputFolder)) {
    New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null
}

$BinaryLookup = @{}
foreach ($Binary in $LolbasBinaries) {
    $BinaryLookup[$Binary.ToLowerInvariant()] = $Binary
}

$Results = @(
    Get-ChildItem -LiteralPath $PrefetchPath -Filter "*.pf" -File |
    ForEach-Object {
        if ($_.Name -match '^(.+?\.exe)-[A-Fa-f0-9]+\.pf$') {
            $ExecutableName = $Matches[1]
            $LookupName = $ExecutableName.ToLowerInvariant()

            if ($BinaryLookup.ContainsKey($LookupName)) {
                [PSCustomObject]@{
                    PrefetchFile = $_.Name
                    Executable = $ExecutableName
                    LOLBASBinary = $BinaryLookup[$LookupName]
                    LastModified = $_.LastWriteTime
                    FullPath = $_.FullName
                }
            }
        }
    }
)

$Results |
    Sort-Object Executable |
    Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8

Write-Host "Matches found: $($Results.Count)" -ForegroundColor Green
Write-Host "CSV saved to: $OutputPath" -ForegroundColor Cyan
