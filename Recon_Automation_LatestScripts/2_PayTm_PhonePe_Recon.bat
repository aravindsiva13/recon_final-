@echo off
Start powershell.exe -NoProfile -ExecutionPolicy Bypass -File "E:\Recon_Automation\Process_PayTm.ps1" -WindowStyle Hidden
Start powershell.exe -NoProfile -ExecutionPolicy Bypass -File "E:\Recon_Automation\Process_PhonePe.ps1" -WindowStyle Hidden
Start powershell.exe -NoProfile -ExecutionPolicy Bypass -File "E:\Recon_Automation\Process_iCloud_Payment.ps1" -WindowStyle Hidden
Start powershell.exe -NoProfile -ExecutionPolicy Bypass -File "E:\Recon_Automation\Process_iCloud_Refund.ps1" -WindowStyle Hidden
