/*
   YARA Detection Rules for Red vs Blue Pi
   Classifies artifacts from Ransomware, Web Shells, and Recon Scripts
*/

rule LockBit_Ransomware_Note {
    meta:
        description = "Detects LockBit style simulated ransomware extortion notes"
        author = "SecureBytez DFIR Team"
        date = "2026-11-18"
        reference = "MITRE ATT&CK T1486"
    strings:
        $header = "ALL YOUR CORPORATE ACTIVE DIRECTORY DATA" nocase
        $key = "LOCKBIT-SIM-PI" nocase
        $onion = "onion.box" nocase
    condition:
        2 of them
}

rule Python_Reverse_Shell_Artifact {
    meta:
        description = "Detects interactive Python socket reverse shell payloads"
        author = "SecureBytez DFIR Team"
        reference = "MITRE ATT&CK T1059.004"
    strings:
        $s1 = "import socket"
        $s2 = "subprocess"
        $s3 = "dup2(s.fileno()"
        $s4 = "/bin/sh"
    condition:
        all of them
}

rule Mimikatz_Secretsdump_Artifact {
    meta:
        description = "Detects DCSync / secretsdump NTDS credential extraction strings"
        author = "SecureBytez DFIR Team"
        reference = "MITRE ATT&CK T1003.006"
    strings:
        $drsr = "DRSGetNCChanges" nocase
        $ntds = ":::500:"
    condition:
        any of them
}
