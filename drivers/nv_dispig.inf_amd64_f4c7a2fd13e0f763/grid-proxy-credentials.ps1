###############################################################################
# Copyright (c) 2023 NVIDIA Corporation
###############################################################################
# All rights reserved.  All information contained herein is proprietary and
# confidential to NVIDIA Corporation.  Any use, reproduction, or disclosure
# without the written permission of NVIDIA Corporation is prohibited.
###############################################################################
###############################################################################

<#
.SYNOPSIS
    Script to encrypt and save password in a file that will be used by
    vGPU licensing service for proxy server authentication

.DESCRIPTION
    Establishing connection to authenticated proxy server using Basic, NTLM
    authentication requires proxy user credentials. This script prompts
    for password to be entered. The entered password is encrypted and saved
    in the output file path selected from 'Select Output File Path' dialog box.
    This credentials file will be used by vGPU licensing service for
    proxy server authentication.
    
.EXAMPLE
    PS> grid-proxy-credentials.ps1"
#>

<# .SYNOPSIS #>


# Public Key to encrypt
$publicKey = "BgIAAACkAABSU0ExABAAAAEAAQCZ0LNe+OCxlbULJvFn3tDKJky0EeuOCo3/mbBI7N24YNyZyO9h
bDTJ6u5ti/DKM44PNFxr8u5It50mNs/JL1BXCAYe3Uhm2agQfpEdIDNmgtx1MjYkLrGz64OBbJaW
9lxjNnlxwCBZQ525HIRWLLINNaxoXThL5GzmNyaXLeu2uzBgGao3Pxl409XBWj3U4hdcBRo233Mj
LUfh+agOD4HmtbsHnQKgsI3dmvjmtkZb2GOUQLr9gNZxz3ySGMNGiMOYVkIANHKB9IJdyMFvfjtC
dmWK+c/YqGHBc4c2e7f2k6OcEq0+Al5mCrGV8NV4AUJG6Blc6v2fZMTuTKfuhg9N0X6s0Kb07qnG
5LLVkiUxhHFtgGif3YW9bHOPrWGXit788yiAXemParqAcpFXM2Nkwtk/g2WV/hkm8iOqW96zeXCp
KB4B6KGx8OvDxKDm3L547zMAD3ovhnC0lvi7lFSpj8dREf5ddVP56KiyQ1l1NzNQX/g9h0Cnojed
5WPe5QMWwU8uPYrV1oKCMx8NM/4uf/WwDjOzBnq3OnuzjJYe/G7l02qzXmvQ1QNsR52eZA0Muu/W
69zdqWoxB0WBBl8Gaqf6/yOeCon6VdwthJZLm7aZUcPr54JIpyG4WYZHWojmcvsu9oWu9vx6/HGQ
GAhpX25PcFGcGzqco3BHUkdtuw=="

Function EncryptCredentials
{
    # Set flag to stop script execution on error
    $ErrorActionPreference = "Stop"
    
    
    # Check if System.Security.Cryptography.RSACng exists
    try
    {
       $isRsaCngFound = [System.Security.Cryptography.RSACng] -is [type]
    }
    catch
    {
        Write-Host "ERROR: Cannot run this script due to missing dependency. $_"
        return
    }
    
    # Base64 Decode the public key buffer
    $publicKeyBytes = [System.Convert]::FromBase64String($publicKey)
    
    # Import decoded public key buffer
    $cngPublicKey = [System.Security.Cryptography.CngKey]::Import($publicKeyBytes, [System.Security.Cryptography.CngKeyBlobFormat]::GenericPublicBlob)
    if ([string]::IsNullOrEmpty($cngPublicKey))
    {
        Write-Host "ERROR: Failed to import public key"
        return
    }
    
    Add-Type -AssemblyName System.Windows.Forms
    $saveDlg = New-Object System.Windows.Forms.SaveFileDialog
    $saveDlg.Title = "Select Output File Path"
    $saveDlg.Filter = "All Files (*.*)|*.*"
    $saveDlg.SupportMultiDottedExtensions = $true
    $saveDlg.InitialDirectory = "C:\Program Files\NVIDIA Corporation\vGPU Licensing\ProxySettings\"
    $saveDlg.CheckFileExists = $false

    if($saveDlg.ShowDialog() -eq 'Ok')
    {
        # Get user input password to encrypt
        $password = Read-Host -AsSecureString "Enter Password"
        $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($password)
        $cleartext = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

        # Check for user input
        if ([string]::IsNullOrEmpty($cleartext))
        {
            Write-Host "ERROR: Cannot encrypt an empty string"
            return
        }

        # Encrypt the input data
        $dataBytes = [System.Text.Encoding]::UTF8.GetBytes($cleartext)
        $encryptor = [System.Security.Cryptography.RSACng]::new($cngPublicKey)
        $encryptedBytes = $Encryptor.Encrypt($DataBytes, [System.Security.Cryptography.RSAEncryptionPadding]::OaepSHA1)
        $encryptedBase64String = [System.Convert]::ToBase64String($encryptedBytes)
        $cleartext = ""

        # Write the encrypted content in selected file
        Set-Content -Path $saveDlg.filename -Value $encryptedBase64String -NoNewline
        Write-Host "Encrypted credentials file is created at $($saveDlg.filename)"
    }
}

# Encrypt proxy server credentials
EncryptCredentials

# SIG # Begin signature block
# MIIofwYJKoZIhvcNAQcCoIIocDCCKGwCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCCmEeE13xitgxSo
# 6SKsJXG1zP+UjiczQyRZUQ5G4Q4LlaCCDbUwggawMIIEmKADAgECAhAIrUCyYNKc
# TJ9ezam9k67ZMA0GCSqGSIb3DQEBDAUAMGIxCzAJBgNVBAYTAlVTMRUwEwYDVQQK
# EwxEaWdpQ2VydCBJbmMxGTAXBgNVBAsTEHd3dy5kaWdpY2VydC5jb20xITAfBgNV
# BAMTGERpZ2lDZXJ0IFRydXN0ZWQgUm9vdCBHNDAeFw0yMTA0MjkwMDAwMDBaFw0z
# NjA0MjgyMzU5NTlaMGkxCzAJBgNVBAYTAlVTMRcwFQYDVQQKEw5EaWdpQ2VydCwg
# SW5jLjFBMD8GA1UEAxM4RGlnaUNlcnQgVHJ1c3RlZCBHNCBDb2RlIFNpZ25pbmcg
# UlNBNDA5NiBTSEEzODQgMjAyMSBDQTEwggIiMA0GCSqGSIb3DQEBAQUAA4ICDwAw
# ggIKAoICAQDVtC9C0CiteLdd1TlZG7GIQvUzjOs9gZdwxbvEhSYwn6SOaNhc9es0
# JAfhS0/TeEP0F9ce2vnS1WcaUk8OoVf8iJnBkcyBAz5NcCRks43iCH00fUyAVxJr
# Q5qZ8sU7H/Lvy0daE6ZMswEgJfMQ04uy+wjwiuCdCcBlp/qYgEk1hz1RGeiQIXhF
# LqGfLOEYwhrMxe6TSXBCMo/7xuoc82VokaJNTIIRSFJo3hC9FFdd6BgTZcV/sk+F
# LEikVoQ11vkunKoAFdE3/hoGlMJ8yOobMubKwvSnowMOdKWvObarYBLj6Na59zHh
# 3K3kGKDYwSNHR7OhD26jq22YBoMbt2pnLdK9RBqSEIGPsDsJ18ebMlrC/2pgVItJ
# wZPt4bRc4G/rJvmM1bL5OBDm6s6R9b7T+2+TYTRcvJNFKIM2KmYoX7BzzosmJQay
# g9Rc9hUZTO1i4F4z8ujo7AqnsAMrkbI2eb73rQgedaZlzLvjSFDzd5Ea/ttQokbI
# YViY9XwCFjyDKK05huzUtw1T0PhH5nUwjewwk3YUpltLXXRhTT8SkXbev1jLchAp
# QfDVxW0mdmgRQRNYmtwmKwH0iU1Z23jPgUo+QEdfyYFQc4UQIyFZYIpkVMHMIRro
# OBl8ZhzNeDhFMJlP/2NPTLuqDQhTQXxYPUez+rbsjDIJAsxsPAxWEQIDAQABo4IB
# WTCCAVUwEgYDVR0TAQH/BAgwBgEB/wIBADAdBgNVHQ4EFgQUaDfg67Y7+F8Rhvv+
# YXsIiGX0TkIwHwYDVR0jBBgwFoAU7NfjgtJxXWRM3y5nP+e6mK4cD08wDgYDVR0P
# AQH/BAQDAgGGMBMGA1UdJQQMMAoGCCsGAQUFBwMDMHcGCCsGAQUFBwEBBGswaTAk
# BggrBgEFBQcwAYYYaHR0cDovL29jc3AuZGlnaWNlcnQuY29tMEEGCCsGAQUFBzAC
# hjVodHRwOi8vY2FjZXJ0cy5kaWdpY2VydC5jb20vRGlnaUNlcnRUcnVzdGVkUm9v
# dEc0LmNydDBDBgNVHR8EPDA6MDigNqA0hjJodHRwOi8vY3JsMy5kaWdpY2VydC5j
# b20vRGlnaUNlcnRUcnVzdGVkUm9vdEc0LmNybDAcBgNVHSAEFTATMAcGBWeBDAED
# MAgGBmeBDAEEATANBgkqhkiG9w0BAQwFAAOCAgEAOiNEPY0Idu6PvDqZ01bgAhql
# +Eg08yy25nRm95RysQDKr2wwJxMSnpBEn0v9nqN8JtU3vDpdSG2V1T9J9Ce7FoFF
# UP2cvbaF4HZ+N3HLIvdaqpDP9ZNq4+sg0dVQeYiaiorBtr2hSBh+3NiAGhEZGM1h
# mYFW9snjdufE5BtfQ/g+lP92OT2e1JnPSt0o618moZVYSNUa/tcnP/2Q0XaG3Ryw
# YFzzDaju4ImhvTnhOE7abrs2nfvlIVNaw8rpavGiPttDuDPITzgUkpn13c5Ubdld
# AhQfQDN8A+KVssIhdXNSy0bYxDQcoqVLjc1vdjcshT8azibpGL6QB7BDf5WIIIJw
# 8MzK7/0pNVwfiThV9zeKiwmhywvpMRr/LhlcOXHhvpynCgbWJme3kuZOX956rEnP
# LqR0kq3bPKSchh/jwVYbKyP/j7XqiHtwa+aguv06P0WmxOgWkVKLQcBIhEuWTatE
# QOON8BUozu3xGFYHKi8QxAwIZDwzj64ojDzLj4gLDb879M4ee47vtevLt/B3E+bn
# KD+sEq6lLyJsQfmCXBVmzGwOysWGw/YmMwwHS6DTBwJqakAwSEs0qFEgu60bhQji
# WQ1tygVQK+pKHJ6l/aCnHwZ05/LWUpD9r4VIIflXO7ScA+2GRfS0YW6/aOImYIbq
# yK+p/pQd52MbOoZWeE4wggb9MIIE5aADAgECAhAD9Ji1XduKtdNh8paPeQSVMA0G
# CSqGSIb3DQEBCwUAMGkxCzAJBgNVBAYTAlVTMRcwFQYDVQQKEw5EaWdpQ2VydCwg
# SW5jLjFBMD8GA1UEAxM4RGlnaUNlcnQgVHJ1c3RlZCBHNCBDb2RlIFNpZ25pbmcg
# UlNBNDA5NiBTSEEzODQgMjAyMSBDQTEwHhcNMjUwNzAyMDAwMDAwWhcNMjgwNzA1
# MjM1OTU5WjCBhDELMAkGA1UEBhMCVVMxEzARBgNVBAgTCkNhbGlmb3JuaWExFDAS
# BgNVBAcTC1NhbnRhIENsYXJhMRswGQYDVQQKExJOVklESUEgQ29ycG9yYXRpb24x
# EDAOBgNVBAsTBzEwMDR5eDQxGzAZBgNVBAMTEk5WSURJQSBDb3Jwb3JhdGlvbjCC
# AaIwDQYJKoZIhvcNAQEBBQADggGPADCCAYoCggGBAMTcJYzCHgcpj+4GVkw2sc64
# S/8PztKCbCF+zP5jRkj8VHkvfDfFth6PmmKqIU0xEGN/+zgOMax5HMSFN5zm07jS
# neQ0ukS2vcmhp7V2xQAM1gAHNr8YFSi7ViwEyuHq2dCLR+zC7fT7YgoJ3+T15D8e
# 208P2pKjUPRq7w28c4VFOTbxEP2awvC6AzhWySKBcihj39Hqa3EUyua/DBMKkRSf
# natxP5IF99WnxG9jS7qD3dBS5Gs9GECR00d+CIe2fWg8N4hUhS4fQsW1+4SILvFE
# +5juCY0LXYiHRKjokr9y9ut/GCCmvTWVuADRN0HW2AI939YVG94mRcGmQFfX7/4y
# XORRj2X1C/WHYK4upUM/KgePxZQP7dd+cilEBZo6YXwOXUNhO+rNgiMlm52AMOfr
# GP7PmgUM21kwNNzeF+L+LjVyFxfM6v4v8VMFE8vbJ+jKOfV/XwVJxDsZQrwsYOpI
# +R7aKXTraE69Fk+Hk/h6l5t8UIVXmLEuxmJqS9XQLwIDAQABo4ICAzCCAf8wHwYD
# VR0jBBgwFoAUaDfg67Y7+F8Rhvv+YXsIiGX0TkIwHQYDVR0OBBYEFJ7xVO+YKCNl
# PF/Oc2dApQcpkWpRMD4GA1UdIAQ3MDUwMwYGZ4EMAQQBMCkwJwYIKwYBBQUHAgEW
# G2h0dHA6Ly93d3cuZGlnaWNlcnQuY29tL0NQUzAOBgNVHQ8BAf8EBAMCB4AwEwYD
# VR0lBAwwCgYIKwYBBQUHAwMwgbUGA1UdHwSBrTCBqjBToFGgT4ZNaHR0cDovL2Ny
# bDMuZGlnaWNlcnQuY29tL0RpZ2lDZXJ0VHJ1c3RlZEc0Q29kZVNpZ25pbmdSU0E0
# MDk2U0hBMzg0MjAyMUNBMS5jcmwwU6BRoE+GTWh0dHA6Ly9jcmw0LmRpZ2ljZXJ0
# LmNvbS9EaWdpQ2VydFRydXN0ZWRHNENvZGVTaWduaW5nUlNBNDA5NlNIQTM4NDIw
# MjFDQTEuY3JsMIGUBggrBgEFBQcBAQSBhzCBhDAkBggrBgEFBQcwAYYYaHR0cDov
# L29jc3AuZGlnaWNlcnQuY29tMFwGCCsGAQUFBzAChlBodHRwOi8vY2FjZXJ0cy5k
# aWdpY2VydC5jb20vRGlnaUNlcnRUcnVzdGVkRzRDb2RlU2lnbmluZ1JTQTQwOTZT
# SEEzODQyMDIxQ0ExLmNydDAJBgNVHRMEAjAAMA0GCSqGSIb3DQEBCwUAA4ICAQBq
# +CNG1z9rnCmijtrWTYI9p1DjlK5jlj+Ds2RERqvooh+4wFH5yYV8XFIUGtdwyd74
# 755INfoK8Hvb7gqRHMgFRqvX76RZ1VayVdsciUuhCdyACAGx2vdG3dpXSAvdm83j
# Ek6drPhrY0aZcAocntS9O3SGRiqxqXx52HXTYlnDGU7O6zhk3HulmB7uwfQ36O3m
# 8ePDYVDakq42mNNaNSHnLzBbYjYdcT3mfgoOSY9mhGlOXcBUju1wOHaonEnuaC9f
# 84C6nD/2nSY5txvJ4AdFhiWlz1ml/X60GeqtHa280qhasdQJ5Zx37360x8qA72gV
# IvjZgcu20jWifIZMUoYJi9xAohRt/nzqNHaXxsPdf1xwDQDGwY0eFzD5HX+Wh0Gy
# BpwIlfudb57FjR/otswKfMVJ+LTXUNa8OfiDA/j9t3BmeAy9zJxbafU3OCNykbt+
# l7IoXl57oeBgbVhZHhqrDlTKZc+eZt0+b2pJp2W4AmMp20yK4oz4JfPOnLj7uRav
# 4zKVRsq079n7BaJYb23Glycs9tTcfV8ZsH1d//go47rVp8ETuzWPXUl2OZxaBCpl
# LK9DG8cIzWRhpwwTC85P0d27OV2BDHQl+gTr8if70JEXwfoSGkpxf4rwvCbtBymy
# TCX6Bw/Y1v3e+kbSzUZt3dzpO6AqW+rsP398djgsUDGCGiAwghocAgEBMH0waTEL
# MAkGA1UEBhMCVVMxFzAVBgNVBAoTDkRpZ2lDZXJ0LCBJbmMuMUEwPwYDVQQDEzhE
# aWdpQ2VydCBUcnVzdGVkIEc0IENvZGUgU2lnbmluZyBSU0E0MDk2IFNIQTM4NCAy
# MDIxIENBMQIQA/SYtV3birXTYfKWj3kElTANBglghkgBZQMEAgEFAKB8MBAGCisG
# AQQBgjcCAQwxAjAAMBkGCSqGSIb3DQEJAzEMBgorBgEEAYI3AgEEMBwGCisGAQQB
# gjcCAQsxDjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCAxieKVd2R8d8XI
# R+OEx7jcMo3kDHCdqO6Oqte9CSbxwTANBgkqhkiG9w0BAQEFAASCAYCUIUkCbeV/
# YYIqPklRb1FxUVb9uijIxmJrIL9jP0j/WBH/nyn7X23c7aMnAf5KgeYom6ECJb2T
# PnEO15jI5IOk5jpdIVJU3S+GpYq3lI0hHDgT2onMq2MigM305MKxaDj2W8jIYbE8
# Bd6jNtOKDwCwIkITKbWV6+PDPaXyz96vjh20/DDl1jk9Y9XV6VpvRzeO0DyP1++L
# c/o5VD4AZ+n76KQr2GBjQaB6Ts88Sdu9rvNM5vJX22ema6v81CP59EL7rzl0cgZe
# MIuIi+WlDE4du1j96v9Q1s+Ufuk+b1N8PC0v6r1UZSxJcNwVbRt/JzSrCpJiOS9/
# eFFyf6fovglDi0wlhgUXIiRvRX9aVQEIzsqQl7rUQqM4qCLghpMsCika95tZwQGp
# ktOrmk7YYUEY+VIvxq8bfUV8njbmG8w/C6iM4HYWt2CxPu3guRROviUIzaEv4Frs
# olfJv5kJAth7+PZIbfZnItVHWkkz5blhc0cgzQv/bbTARo+YpBAK6Nqhghd2MIIX
# cgYKKwYBBAGCNwMDATGCF2IwghdeBgkqhkiG9w0BBwKgghdPMIIXSwIBAzEPMA0G
# CWCGSAFlAwQCAQUAMHcGCyqGSIb3DQEJEAEEoGgEZjBkAgEBBglghkgBhv1sBwEw
# MTANBglghkgBZQMEAgEFAAQgRYu4oh81FCjuk+x1bX0yXh6b3PMzVG45oguiG1of
# 2eQCEDk8IFOaN3bEuW6Szh5bY8cYDzIwMjYwMTIwMDcyNjM0WqCCEzowggbtMIIE
# 1aADAgECAhAKgO8YS43xBYLRxHanlXRoMA0GCSqGSIb3DQEBCwUAMGkxCzAJBgNV
# BAYTAlVTMRcwFQYDVQQKEw5EaWdpQ2VydCwgSW5jLjFBMD8GA1UEAxM4RGlnaUNl
# cnQgVHJ1c3RlZCBHNCBUaW1lU3RhbXBpbmcgUlNBNDA5NiBTSEEyNTYgMjAyNSBD
# QTEwHhcNMjUwNjA0MDAwMDAwWhcNMzYwOTAzMjM1OTU5WjBjMQswCQYDVQQGEwJV
# UzEXMBUGA1UEChMORGlnaUNlcnQsIEluYy4xOzA5BgNVBAMTMkRpZ2lDZXJ0IFNI
# QTI1NiBSU0E0MDk2IFRpbWVzdGFtcCBSZXNwb25kZXIgMjAyNSAxMIICIjANBgkq
# hkiG9w0BAQEFAAOCAg8AMIICCgKCAgEA0EasLRLGntDqrmBWsytXum9R/4ZwCgHf
# yjfMGUIwYzKomd8U1nH7C8Dr0cVMF3BsfAFI54um8+dnxk36+jx0Tb+k+87H9WPx
# NyFPJIDZHhAqlUPt281mHrBbZHqRK71Em3/hCGC5KyyneqiZ7syvFXJ9A72wzHpk
# BaMUNg7MOLxI6E9RaUueHTQKWXymOtRwJXcrcTTPPT2V1D/+cFllESviH8YjoPFv
# ZSjKs3SKO1QNUdFd2adw44wDcKgH+JRJE5Qg0NP3yiSyi5MxgU6cehGHr7zou1zn
# OM8odbkqoK+lJ25LCHBSai25CFyD23DZgPfDrJJJK77epTwMP6eKA0kWa3osAe8f
# cpK40uhktzUd/Yk0xUvhDU6lvJukx7jphx40DQt82yepyekl4i0r8OEps/FNO4ah
# fvAk12hE5FVs9HVVWcO5J4dVmVzix4A77p3awLbr89A90/nWGjXMGn7FQhmSlIUD
# y9Z2hSgctaepZTd0ILIUbWuhKuAeNIeWrzHKYueMJtItnj2Q+aTyLLKLM0MheP/9
# w6CtjuuVHJOVoIJ/DtpJRE7Ce7vMRHoRon4CWIvuiNN1Lk9Y+xZ66lazs2kKFSTn
# nkrT3pXWETTJkhd76CIDBbTRofOsNyEhzZtCGmnQigpFHti58CSmvEyJcAlDVcKa
# cJ+A9/z7eacCAwEAAaOCAZUwggGRMAwGA1UdEwEB/wQCMAAwHQYDVR0OBBYEFOQ7
# /PIx7f391/ORcWMZUEPPYYzoMB8GA1UdIwQYMBaAFO9vU0rp5AZ8esrikFb2L9RJ
# 7MtOMA4GA1UdDwEB/wQEAwIHgDAWBgNVHSUBAf8EDDAKBggrBgEFBQcDCDCBlQYI
# KwYBBQUHAQEEgYgwgYUwJAYIKwYBBQUHMAGGGGh0dHA6Ly9vY3NwLmRpZ2ljZXJ0
# LmNvbTBdBggrBgEFBQcwAoZRaHR0cDovL2NhY2VydHMuZGlnaWNlcnQuY29tL0Rp
# Z2lDZXJ0VHJ1c3RlZEc0VGltZVN0YW1waW5nUlNBNDA5NlNIQTI1NjIwMjVDQTEu
# Y3J0MF8GA1UdHwRYMFYwVKBSoFCGTmh0dHA6Ly9jcmwzLmRpZ2ljZXJ0LmNvbS9E
# aWdpQ2VydFRydXN0ZWRHNFRpbWVTdGFtcGluZ1JTQTQwOTZTSEEyNTYyMDI1Q0Ex
# LmNybDAgBgNVHSAEGTAXMAgGBmeBDAEEAjALBglghkgBhv1sBwEwDQYJKoZIhvcN
# AQELBQADggIBAGUqrfEcJwS5rmBB7NEIRJ5jQHIh+OT2Ik/bNYulCrVvhREafBYF
# 0RkP2AGr181o2YWPoSHz9iZEN/FPsLSTwVQWo2H62yGBvg7ouCODwrx6ULj6hYKq
# dT8wv2UV+Kbz/3ImZlJ7YXwBD9R0oU62PtgxOao872bOySCILdBghQ/ZLcdC8cbU
# UO75ZSpbh1oipOhcUT8lD8QAGB9lctZTTOJM3pHfKBAEcxQFoHlt2s9sXoxFizTe
# HihsQyfFg5fxUFEp7W42fNBVN4ueLaceRf9Cq9ec1v5iQMWTFQa0xNqItH3CPFTG
# 7aEQJmmrJTV3Qhtfparz+BW60OiMEgV5GWoBy4RVPRwqxv7Mk0Sy4QHs7v9y69NB
# qycz0BZwhB9WOfOu/CIJnzkQTwtSSpGGhLdjnQ4eBpjtP+XB3pQCtv4E5UCSDag6
# +iX8MmB10nfldPF9SVD7weCC3yXZi/uuhqdwkgVxuiMFzGVFwYbQsiGnoa9F5AaA
# yBjFBtXVLcKtapnMG3VH3EmAp/jsJ3FVF3+d1SVDTmjFjLbNFZUWMXuZyvgLfgyP
# ehwJVxwC+UpX2MSey2ueIu9THFVkT+um1vshETaWyQo8gmBto/m3acaP9QsuLj3F
# NwFlTxq25+T4QwX9xa6ILs84ZPvmpovq90K8eWyG2N01c4IhSOxqt81nMIIGtDCC
# BJygAwIBAgIQDcesVwX/IZkuQEMiDDpJhjANBgkqhkiG9w0BAQsFADBiMQswCQYD
# VQQGEwJVUzEVMBMGA1UEChMMRGlnaUNlcnQgSW5jMRkwFwYDVQQLExB3d3cuZGln
# aWNlcnQuY29tMSEwHwYDVQQDExhEaWdpQ2VydCBUcnVzdGVkIFJvb3QgRzQwHhcN
# MjUwNTA3MDAwMDAwWhcNMzgwMTE0MjM1OTU5WjBpMQswCQYDVQQGEwJVUzEXMBUG
# A1UEChMORGlnaUNlcnQsIEluYy4xQTA/BgNVBAMTOERpZ2lDZXJ0IFRydXN0ZWQg
# RzQgVGltZVN0YW1waW5nIFJTQTQwOTYgU0hBMjU2IDIwMjUgQ0ExMIICIjANBgkq
# hkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAtHgx0wqYQXK+PEbAHKx126NGaHS0URed
# Ta2NDZS1mZaDLFTtQ2oRjzUXMmxCqvkbsDpz4aH+qbxeLho8I6jY3xL1IusLopuW
# 2qftJYJaDNs1+JH7Z+QdSKWM06qchUP+AbdJgMQB3h2DZ0Mal5kYp77jYMVQXSZH
# ++0trj6Ao+xh/AS7sQRuQL37QXbDhAktVJMQbzIBHYJBYgzWIjk8eDrYhXDEpKk7
# RdoX0M980EpLtlrNyHw0Xm+nt5pnYJU3Gmq6bNMI1I7Gb5IBZK4ivbVCiZv7PNBY
# qHEpNVWC2ZQ8BbfnFRQVESYOszFI2Wv82wnJRfN20VRS3hpLgIR4hjzL0hpoYGk8
# 1coWJ+KdPvMvaB0WkE/2qHxJ0ucS638ZxqU14lDnki7CcoKCz6eum5A19WZQHkqU
# JfdkDjHkccpL6uoG8pbF0LJAQQZxst7VvwDDjAmSFTUms+wV/FbWBqi7fTJnjq3h
# j0XbQcd8hjj/q8d6ylgxCZSKi17yVp2NL+cnT6Toy+rN+nM8M7LnLqCrO2JP3oW/
# /1sfuZDKiDEb1AQ8es9Xr/u6bDTnYCTKIsDq1BtmXUqEG1NqzJKS4kOmxkYp2WyO
# Di7vQTCBZtVFJfVZ3j7OgWmnhFr4yUozZtqgPrHRVHhGNKlYzyjlroPxul+bgIsp
# zOwbtmsgY1MCAwEAAaOCAV0wggFZMBIGA1UdEwEB/wQIMAYBAf8CAQAwHQYDVR0O
# BBYEFO9vU0rp5AZ8esrikFb2L9RJ7MtOMB8GA1UdIwQYMBaAFOzX44LScV1kTN8u
# Zz/nupiuHA9PMA4GA1UdDwEB/wQEAwIBhjATBgNVHSUEDDAKBggrBgEFBQcDCDB3
# BggrBgEFBQcBAQRrMGkwJAYIKwYBBQUHMAGGGGh0dHA6Ly9vY3NwLmRpZ2ljZXJ0
# LmNvbTBBBggrBgEFBQcwAoY1aHR0cDovL2NhY2VydHMuZGlnaWNlcnQuY29tL0Rp
# Z2lDZXJ0VHJ1c3RlZFJvb3RHNC5jcnQwQwYDVR0fBDwwOjA4oDagNIYyaHR0cDov
# L2NybDMuZGlnaWNlcnQuY29tL0RpZ2lDZXJ0VHJ1c3RlZFJvb3RHNC5jcmwwIAYD
# VR0gBBkwFzAIBgZngQwBBAIwCwYJYIZIAYb9bAcBMA0GCSqGSIb3DQEBCwUAA4IC
# AQAXzvsWgBz+Bz0RdnEwvb4LyLU0pn/N0IfFiBowf0/Dm1wGc/Do7oVMY2mhXZXj
# DNJQa8j00DNqhCT3t+s8G0iP5kvN2n7Jd2E4/iEIUBO41P5F448rSYJ59Ib61eoa
# lhnd6ywFLerycvZTAz40y8S4F3/a+Z1jEMK/DMm/axFSgoR8n6c3nuZB9BfBwAQY
# K9FHaoq2e26MHvVY9gCDA/JYsq7pGdogP8HRtrYfctSLANEBfHU16r3J05qX3kId
# +ZOczgj5kjatVB+NdADVZKON/gnZruMvNYY2o1f4MXRJDMdTSlOLh0HCn2cQLwQC
# qjFbqrXuvTPSegOOzr4EWj7PtspIHBldNE2K9i697cvaiIo2p61Ed2p8xMJb82Yo
# sn0z4y25xUbI7GIN/TpVfHIqQ6Ku/qjTY6hc3hsXMrS+U0yy+GWqAXam4ToWd2UQ
# 1KYT70kZjE4YtL8Pbzg0c1ugMZyZZd/BdHLiRu7hAWE6bTEm4XYRkA6Tl4KSFLFk
# 43esaUeqGkH/wyW4N7OigizwJWeukcyIPbAvjSabnf7+Pu0VrFgoiovRDiyx3zEd
# mcif/sYQsfch28bZeUz2rtY/9TCA6TD8dC3JE3rYkrhLULy7Dc90G6e8BlqmyIjl
# gp2+VqsS9/wQD7yFylIz0scmbKvFoW2jNrbM1pD2T7m3XDCCBY0wggR1oAMCAQIC
# EA6bGI750C3n79tQ4ghAGFowDQYJKoZIhvcNAQEMBQAwZTELMAkGA1UEBhMCVVMx
# FTATBgNVBAoTDERpZ2lDZXJ0IEluYzEZMBcGA1UECxMQd3d3LmRpZ2ljZXJ0LmNv
# bTEkMCIGA1UEAxMbRGlnaUNlcnQgQXNzdXJlZCBJRCBSb290IENBMB4XDTIyMDgw
# MTAwMDAwMFoXDTMxMTEwOTIzNTk1OVowYjELMAkGA1UEBhMCVVMxFTATBgNVBAoT
# DERpZ2lDZXJ0IEluYzEZMBcGA1UECxMQd3d3LmRpZ2ljZXJ0LmNvbTEhMB8GA1UE
# AxMYRGlnaUNlcnQgVHJ1c3RlZCBSb290IEc0MIICIjANBgkqhkiG9w0BAQEFAAOC
# Ag8AMIICCgKCAgEAv+aQc2jeu+RdSjwwIjBpM+zCpyUuySE98orYWcLhKac9WKt2
# ms2uexuEDcQwH/MbpDgW61bGl20dq7J58soR0uRf1gU8Ug9SH8aeFaV+vp+pVxZZ
# VXKvaJNwwrK6dZlqczKU0RBEEC7fgvMHhOZ0O21x4i0MG+4g1ckgHWMpLc7sXk7I
# k/ghYZs06wXGXuxbGrzryc/NrDRAX7F6Zu53yEioZldXn1RYjgwrt0+nMNlW7sp7
# XeOtyU9e5TXnMcvak17cjo+A2raRmECQecN4x7axxLVqGDgDEI3Y1DekLgV9iPWC
# PhCRcKtVgkEy19sEcypukQF8IUzUvK4bA3VdeGbZOjFEmjNAvwjXWkmkwuapoGfd
# pCe8oU85tRFYF/ckXEaPZPfBaYh2mHY9WV1CdoeJl2l6SPDgohIbZpp0yt5LHucO
# Y67m1O+SkjqePdwA5EUlibaaRBkrfsCUtNJhbesz2cXfSwQAzH0clcOP9yGyshG3
# u3/y1YxwLEFgqrFjGESVGnZifvaAsPvoZKYz0YkH4b235kOkGLimdwHhD5QMIR2y
# VCkliWzlDlJRR3S+Jqy2QXXeeqxfjT/JvNNBERJb5RBQ6zHFynIWIgnffEx1P2Ps
# IV/EIFFrb7GrhotPwtZFX50g/KEexcCPorF+CiaZ9eRpL5gdLfXZqbId5RsCAwEA
# AaOCATowggE2MA8GA1UdEwEB/wQFMAMBAf8wHQYDVR0OBBYEFOzX44LScV1kTN8u
# Zz/nupiuHA9PMB8GA1UdIwQYMBaAFEXroq/0ksuCMS1Ri6enIZ3zbcgPMA4GA1Ud
# DwEB/wQEAwIBhjB5BggrBgEFBQcBAQRtMGswJAYIKwYBBQUHMAGGGGh0dHA6Ly9v
# Y3NwLmRpZ2ljZXJ0LmNvbTBDBggrBgEFBQcwAoY3aHR0cDovL2NhY2VydHMuZGln
# aWNlcnQuY29tL0RpZ2lDZXJ0QXNzdXJlZElEUm9vdENBLmNydDBFBgNVHR8EPjA8
# MDqgOKA2hjRodHRwOi8vY3JsMy5kaWdpY2VydC5jb20vRGlnaUNlcnRBc3N1cmVk
# SURSb290Q0EuY3JsMBEGA1UdIAQKMAgwBgYEVR0gADANBgkqhkiG9w0BAQwFAAOC
# AQEAcKC/Q1xV5zhfoKN0Gz22Ftf3v1cHvZqsoYcs7IVeqRq7IviHGmlUIu2kiHdt
# vRoU9BNKei8ttzjv9P+Aufih9/Jy3iS8UgPITtAq3votVs/59PesMHqai7Je1M/R
# Q0SbQyHrlnKhSLSZy51PpwYDE3cnRNTnf+hZqPC/Lwum6fI0POz3A8eHqNJMQBk1
# RmppVLC4oVaO7KTVPeix3P0c2PR3WlxUjG/voVA9/HYJaISfb8rbII01YBwCA8sg
# sKxYoA5AY8WYIsGyWfVVa88nq2x2zm8jLfR+cWojayL/ErhULSd+2DrZ8LaHlv1b
# 0VysGMNNn3O3AamfV6peKOK5lDGCA3wwggN4AgEBMH0waTELMAkGA1UEBhMCVVMx
# FzAVBgNVBAoTDkRpZ2lDZXJ0LCBJbmMuMUEwPwYDVQQDEzhEaWdpQ2VydCBUcnVz
# dGVkIEc0IFRpbWVTdGFtcGluZyBSU0E0MDk2IFNIQTI1NiAyMDI1IENBMQIQCoDv
# GEuN8QWC0cR2p5V0aDANBglghkgBZQMEAgEFAKCB0TAaBgkqhkiG9w0BCQMxDQYL
# KoZIhvcNAQkQAQQwHAYJKoZIhvcNAQkFMQ8XDTI2MDEyMDA3MjYzNFowKwYLKoZI
# hvcNAQkQAgwxHDAaMBgwFgQU3WIwrIYKLTBr2jixaHlSMAf7QX4wLwYJKoZIhvcN
# AQkEMSIEICnqkiJfuhBzbFut4xIaEV44PhZwRFy1XRuceV3T8gSFMDcGCyqGSIb3
# DQEJEAIvMSgwJjAkMCIEIEqgP6Is11yExVyTj4KOZ2ucrsqzP+NtJpqjNPFGEQoz
# MA0GCSqGSIb3DQEBAQUABIICAIuLOlmMYbqyPI3yHGAAvVGu/aCidhIViHMYeoxF
# QnzLx3rBJZ0jpPT6slUL0+quTv2utjge2+/aw2l4w6pdemMpoFpggOBlwD3SJeak
# dViKW2kqHaPrrdKFE5LVxUiFvVFbGi2VqKRE2YxftgsUJZY1hx4sfZBBtPB3atZY
# Mm4YYmVNQZpKYoIXIBwfvPNTSg62kPiBeChcysGu1YpZSyRIT0N6ULQhoo5IEWJi
# b/m+C0yzTKWw299bDy+bJf8VIgLQfV6O9Br2WFRGOLBTxJRJ/ruVMyJNqKk2/bum
# KkU7NCmO35DBI9rejbgBf7VmVY0w8fVB4ymrdaCTbplAOUP/+38LiFO6Bt+WQAru
# g84BYoOCgjJ8qREJ+9pHJMSbVmeMU71ZzafSBimHYJP1IfPw3Z4sX5qvXHKh1j7e
# NQkCvH4Z1tbULkKEqtrvwYOnJ65kVf8iCu1gdv0qYFbN8BOcjaC4/gEVtuwVzqln
# lYVVW95B3Zk9G+mlCksCjPM0+bW7NrPG96xWIYm0H4IRTdLi4PorXE3DRDOFHrEe
# leT6dkQ8+zWWbB226mWXqlfVRT/8hiKZcj6u6Ep/11A+2plntAVDJL2CWrMYo0PG
# vl7mDebi9XmBZ8AXiRwJIWJ0Ga6yEbRjip9kYVknRQUivb7PFEHML6+QeOGWM61A
# 0Pgd
# SIG # End signature block
