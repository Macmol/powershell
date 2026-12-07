# Download Cleanup
# Marc Lange 14.03.2023
# 21.11.2023 zusätzliche Extensions
# November 2026: Trashbin und weitere Extensions
# 7.12.2026: added stp


$downdir = [environment]::getfolderpath("Userprofile") + "\Downloads" 


$filetypes = @{}

#MS
$filetypes.add( "pptx", "\Archiv\Office\PowerPoint" )
$filetypes.add( "ppt", "\Archiv\Office\PowerPoint" )
$filetypes.add( "docx", "\Archiv\Office\Word" )
$filetypes.add( "dotx", "\Archiv\Office\Word" )
$filetypes.add( "doc", "\Archiv\Office\Word" )
$filetypes.add( "xlsx", "\Archiv\Office\Excel" )
$filetypes.add( "xls", "\Archiv\Office\Excel" )
$filetypes.add( "xltx", "\Archiv\Office\Excel" )

#Archiv
$filetypes.add( "zip", "\Archiv\ZIP" )
$filetypes.add( "7z", "\Archiv\ZIP" )

#Grafik
$filetypes.add( "png", "\Archiv\Media" )
$filetypes.add( "jpg", "\Archiv\Media" )
$filetypes.add( "jpeg", "\Archiv\Media" )
$filetypes.add( "jfif", "\Archiv\Media" )
$filetypes.add( "avif", "\Archiv\Media" )
$filetypes.add( "webp", "\Archiv\Media" )
$filetypes.add( "wico", "\Archiv\Media" )
$filetypes.add( "webm", "\Archiv\Media" )
$filetypes.add( "tif", "\Archiv\Media" )
$filetypes.add( "gif", "\Archiv\Media" )
$filetypes.add( "mp4", "\Archiv\Media" )

#PDF
$filetypes.add( "pdf", "\Archiv\PDF" )

#Sonstiges
$filetypes.add( "exe", "\Archiv\Sonstiges" )
$filetypes.add( "csv", "\Archiv\Sonstiges" )
$filetypes.add( "html", "\Archiv\Sonstiges" )
$filetypes.add( "htm", "\Archiv\Sonstiges" )
$filetypes.add( "xml", "\Archiv\Sonstiges" )
$filetypes.add( "txt", "\Archiv\Sonstiges" )

#Mail
$filetypes.add( "eml", "\Archiv\EMail" )
$filetypes.add( "msg", "\Archiv\EMail" )
$filetypes.add( "stl", "\Archiv\3Dprint" )

#3d
$filetypes.add( "3mf", "\Archiv\3Dprint" )
$filetypes.add( "stp", "\Archiv\3Dprint" )

#Termine
$filetypes.add( "ics", "\Archiv\Termine" )

#Trash
$filetypes.add( "sap", "$Trashbin" )


$myerror = $false

foreach ($key in $filetypes.keys) {
    
    $ftype = "*." + $key
    $files = Get-ChildItem -Path $downdir $ftype

    foreach ($file in $files) {

        $lastWrite = (get-item $downdir\$file).LastWriteTime
		if ($ftype -ne "*.ics") {			
			$timespan = new-timespan -days 30
		}
		else {
			$timespan = new-timespan -days 7
		}
		

        try {
            $doit = ((get-date) - $lastWrite) -gt $timespan     
        }
        catch {
            $doit = $false
            $myerror = $true
            write-host $file -ForegroundColor red
        }

       
        if ($doit) {
                        
						
			if ($filetypes[$key] -eq "$Trashbin") {
				#echo "remove "+ $downdir + "\" + $file
				    $rfile = $downdir + "\" + $file
				 Remove-Item -LiteralPath $rfile
			}
			else
			{
						
				$destdir = $downdir + $filetypes[$key]
				if (!(Test-Path -PathType Container $destdir)) {
					New-Item -ItemType Directory -Path $destdir
				}

				# Prüfen, ob Datei vorhanden
				$testfile = $destdir + "\" + $file 
				if (Test-Path $testfile -PathType Leaf) {
					# Umbenennen
					$timestamp = get-date -format "yyyyMMddHHmmss"

					$newfile = $file.basename + "_" + $timestamp + $file.Extension
					Rename-Item -Path $downdir\$file -NewName $downdir\$newfile
					$file = $file.basename + "_" + $timestamp + $file.Extension
				}
					
				Move-Item $downdir\$file $destdir #-WhatIf
				write-host "Archiviere: "  $file
			}

        } 
    }     
}

if ($myerror) {
    [console]::beep(500,200)
    [console]::beep(400,200)
    Read-Host "Fehler beim Verschieben. Bitte Enter drücken"
}


