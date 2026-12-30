$topstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/topstories.json"
$newstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/newstories.json"
$beststories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/beststories.json"

$showstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/showstories.json"
$askstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/askstories.json"
$jobstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/jobstories.json"

$position = "Main Menu"

$add = 5
$inspecting = $false
$skipStoryList = $false

$storyCache = @{}

function Remove-Line {
    Write-Host "`e[1A" -NoNewline
    Write-Host "`e[2K" -NoNewline
}

function Get-Story {
    param (
        [int]$storyId
    )

    if ($storyCache.ContainsKey($storyId)) {
        return $storyCache[$storyId]
    }
    
    $story = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/item/$storyId.json"
    $storyCache[$storyId] = $story
    return $story
}

function Show-StoryDetails {
    param (
        [int]$storyId,
        [string]$label
    )
    Clear-Host
    $story = Get-Story -storyId $storyId
    Write-Host "Title: $($story.title)"
    Write-Host "URL: `e]8;;$($story.url)`e\$label`e]8;;`e\"
    Write-Host "Score: $($story.score)"
    Write-Host "By: $($story.by)"
    Write-Host "Time: $(Get-Date -UnixTimeSeconds $($story.time))"
}

function Step-Stories {
    param (
        [int[]]$storyIds,
        [int]$current,
        [int]$active
    )
    $i = 1
    
    if ($storyIds.Count -gt 5) {
        foreach ($storyId in $storyIds[$current..($active - 1)]) {
            $story = Get-Story -storyId $storyId
            Write-Host "$($current + $i). $($story.title)"
            $i++
        }
    }
    elseif ($storyIds.Count -le 5 -and $storyIds.Count -gt 0) {
        foreach ($storyId in $storyIds) {
            $story = Get-Story -storyId $storyId
            Write-Host "$($current + $i). $($story.title)"
            $i++
        }
    }
    elseif ($storyIds.Count -eq 0 -or $current -ge $storyIds.Count) {
        Write-Host "No stories available."
    }
}

function Show-Story {
    param (
        [int[]]$storyIds,
        [string]$choice
    )
    $storyId = $storyIds[$choice - 1]
    Show-StoryDetails -storyId $storyId -label "Access Story Here"
}


While ($true) {
    switch ($position) {
        "Main Menu" {
            $activestories = 5
            $currentstories = 0
            Clear-Host
            Write-Host "1. Top Stories  |   4. Show Stories"
            Write-Host "2. Best Stories |   5. Ask Stories"
            Write-Host "3. New Stories  |   6. Job Stories"
            Write-Host "7. Exit"
            $choice = Read-Host "Enter your choice"
            switch ($choice) {
                "1" { $position = "Top Stories" }
                "2" { $position = "Best Stories" }
                "3" { $position = "New Stories" }
                "4" { $position = "Show Stories" }
                "5" { $position = "Ask Stories" }
                "6" { $position = "Job Stories" }
                "7" { 
                    $position = "Exit"
                    break
                }
            }
        }
        "Top Stories" {
            if (-not $inspecting) {
                $thisId = $topstories

                if (-not $skipStoryList) {
                    Step-Stories -storyIds $thisId -current $currentstories -active $activestories
                }
                else {
                    $i = 1
                    foreach ($storyId in $thisId[0..($activestories - 1)]) {
                        $story = Get-Story -storyId $storyId
                        Write-Host "$($i). $($story.title)"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "Enter your choice  OR  press 0 to go back  OR  press Q to see more"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Line

                    $activestories += $add

                    if ($activestories -gt $thisId.Count) {
                        Write-Host "No more stories available."
                        $activestories = $thisId.Count
                    }
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
            else {
                $choice = Read-Host "Press Q to go back  OR  0 to go back to the main menu"
                if ($choice -eq "Q") {
                    Clear-Host
                    $inspecting = $false
                    $skipStoryList = $true
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
        }
        "Best Stories" {
            if (-not $inspecting) {
                $thisId = $beststories

                if (-not $skipStoryList) {
                    Step-Stories -storyIds $thisId -current $currentstories -active $activestories
                }
                else {
                    $i = 1
                    foreach ($storyId in $thisId[0..($activestories - 1)]) {
                        $story = Get-Story -storyId $storyId
                        Write-Host "$($i). $($story.title)"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "Enter your choice  OR  press 0 to go back  OR  press Q to see more"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Line
                    $activestories += $add

                    if ($activestories -gt $thisId.Count) {
                        Write-Host "No more stories available."
                        $activestories = $thisId.Count
                    }
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
            else {
                $choice = Read-Host "Press Q to go back  OR  0 to go back to the main menu"
                if ($choice -eq "Q") {
                    Clear-Host
                    $inspecting = $false
                    $skipStoryList = $true
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
        }
        "New Stories" {
            if (-not $inspecting) {
                $thisId = $newstories

                if (-not $skipStoryList) {
                    Step-Stories -storyIds $thisId -current $currentstories -active $activestories
                }
                else {
                    $i = 1
                    foreach ($storyId in $thisId[0..($activestories - 1)]) {
                        $story = Get-Story -storyId $storyId
                        Write-Host "$($i). $($story.title)"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "Enter your choice  OR  press 0 to go back  OR  press Q to see more"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Line
                    $activestories += $add

                    if ($activestories -gt $thisId.Count) {
                        Write-Host "No more stories available."
                        $activestories = $thisId.Count
                    }
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
            else {
                $choice = Read-Host "Press Q to go back  OR  0 to go back to the main menu"
                if ($choice -eq "Q") {
                    Clear-Host
                    $inspecting = $false
                    $skipStoryList = $true
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
        }
        "Show Stories" {
            if (-not $inspecting) {
                $thisId = $showstories

                if (-not $skipStoryList) {
                    Step-Stories -storyIds $thisId -current $currentstories -active $activestories
                }
                else {
                    $i = 1
                    foreach ($storyId in $thisId[0..($activestories - 1)]) {
                        $story = Get-Story -storyId $storyId
                        Write-Host "$($i). $($story.title)"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "Enter your choice  OR  press 0 to go back  OR  press Q to see more"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Line
                    $activestories += $add

                    if ($activestories -gt $thisId.Count) {
                        Write-Host "No more stories available."
                        $activestories = $thisId.Count
                    }
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
            else {
                $choice = Read-Host "Press Q to go back  OR  0 to go back to the main menu"
                if ($choice -eq "Q") {
                    Clear-Host
                    $inspecting = $false
                    $skipStoryList = $true
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
        }
        "Ask Stories" {
            if (-not $inspecting) {
                $thisId = $askstories

                if (-not $skipStoryList) {
                    Step-Stories -storyIds $thisId -current $currentstories -active $activestories
                }
                else {
                    $i = 1
                    foreach ($storyId in $thisId[0..($activestories - 1)]) {
                        $story = Get-Story -storyId $storyId
                        Write-Host "$($i). $($story.title)"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "Enter your choice  OR  press 0 to go back  OR  press Q to see more"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Line
                    $activestories += $add

                    if ($activestories -gt $thisId.Count) {
                        Write-Host "No more stories available."
                        $activestories = $thisId.Count
                    }
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
            else {
                $choice = Read-Host "Press Q to go back  OR  0 to go back to the main menu"
                if ($choice -eq "Q") {
                    Clear-Host
                    $inspecting = $false
                    $skipStoryList = $true
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
        }
        "Job Stories" {
            if (-not $inspecting) {
                $thisId = $jobstories

                if (-not $skipStoryList) {
                    Step-Stories -storyIds $thisId -current $currentstories -active $activestories
                }
                else {
                    $i = 1
                    foreach ($storyId in $thisId[0..($activestories - 1)]) {
                        $story = Get-Story -storyId $storyId
                        Write-Host "$($i). $($story.title)"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "Enter your choice  OR  press 0 to go back  OR  press Q to see more"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Line
                    $activestories += $add

                    if ($activestories -gt $thisId.Count) {
                        Write-Host "No more stories available."
                        $activestories = $thisId.Count
                    }
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
            else {
                $choice = Read-Host "Press Q to go back  OR  0 to go back to the main menu"
                if ($choice -eq "Q") {
                    Clear-Host
                    $inspecting = $false
                    $skipStoryList = $true
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
        }
    }
    if ($position -eq "Exit") {
        break
    }
}
