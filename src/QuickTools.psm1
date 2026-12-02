function Initialize-DimoboxPlugin($Api) {
    $Api.Commands['time'] = [pscustomobject]@{
        Title = 'QuickTools'; Description = 'Текущие дата и время'
        Handler = { param($Text) Get-Date -Format 'yyyy-MM-dd HH:mm:ss (dddd)' }
    }
    $Api.Commands['sys'] = [pscustomobject]@{
        Title = 'QuickTools'; Description = 'Инфо о системе: CPU, RAM, диск, батарея'
        Handler = { param($Text)
            $os = Get-CimInstance Win32_OperatingSystem
            $cpu = (Get-CimInstance Win32_Processor).Name
            $ram = '{0:N1} / {1:N1} ГБ' -f (($os.TotalVisibleMemorySize-$os.FreePhysicalMemory)/1MB), ($os.TotalVisibleMemorySize/1MB)
            $disk = Get-PSDrive C | ForEach-Object { '{0:N1} ГБ свободно из {1:N1}' -f ($_.Free/1GB), (($_.Free+$_.Used)/1GB) }
            $bat = (Get-CimInstance Win32_Battery | ForEach-Object { "$($_.EstimatedChargeRemaining)%" })
            "CPU: $cpu`nRAM: $ram`nДиск C: $disk`nБатарея: $(if($bat){$bat}else{'нет'})"
        }
    }
    $Api.Commands['clip'] = [pscustomobject]@{
        Title = 'QuickTools'; Description = 'Вставить текст из буфера обмена'
        Handler = { param($Text) Get-Clipboard }
    }
    $Api.Commands['note'] = [pscustomobject]@{
        Title = 'QuickTools'; Description = 'Сохранить заметку: /note текст'
        Handler = { param($Text)
            $f = Join-Path $env:USERPROFILE 'Documents\dimobox-notes.txt'
            Add-Content -LiteralPath $f -Value ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm'), $Text)
            "Заметка сохранена в $f"
        }
    }
}
Export-ModuleMember -Function Initialize-DimoboxPlugin
