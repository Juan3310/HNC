$topstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/topstories.json"
$newstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/newstories.json"
$beststories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/beststories.json"

$showstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/showstories.json"
$askstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/askstories.json"
$jobstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/jobstories.json"

$x = $([char]27)
$x

$position = "Main Menu"

$add = 5
$inspecting = $false
$skipStoryList = $false

$commentCounter = 0

$storyCache = @{}

function Remove-Lines {
    param (
        [int]$count
    )
    for ($i = 0; $i -lt $count; $i++) {
        Write-Host "`e[1A" -NoNewline
        Write-Host "`e[2K" -NoNewline
    }
}

function Get-Object {
    param (
        [int]$ObjectId
    )

    if ($storyCache.ContainsKey($ObjectId)) {
        return $storyCache[$ObjectId]
    }
    
    $story = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/item/$ObjectId.json"
    $storyCache[$ObjectId] = $story
    return $story
}

function Show-Comment {
    param (
        [int]$ObjectId,
        [int]$depth = 0,
        [ref]$commentCounter
    )
    $object = Get-Object -ObjectId $ObjectId

    $maxComments = 8

    if ($depth -gt 3) {
        return
    }
    

    if ($object.kids -and $object.kids.Count -gt 0) {
        foreach ($kidId in $object.kids) {
            $comment = Get-Object -ObjectId $kidId
            Write-Host (" " * ($depth * 4)) + "`e[32m$($comment.by)`e[0m: $($comment.text)"
            $commentCounter.Value++
            if ($commentCounter.Value -ge $maxComments) {
                break
            }
            Show-Comment -ObjectId $comment.id -depth ($depth + 1) -commentCounter $commentCounter
        }
    }
    elseif ($depth -eq 1 -and $object.kids -eq $null) {
        Write-Host (" " * ($depth * 4)) + "`e[31mNothing...`e[0m"
    }
}

function Show-StoryDetails {
    param (
        [int]$storyId,
        [string]$label
    )
    Clear-Host
    $story = Get-Object -ObjectId $storyId

    $labelRNG = @("Access Story Here", "Check it out", "View Full Story", "Read about it", "Go to Article")
    $labelId = Get-Random -Minimum 0 -Maximum $labelRNG.Length

    $label = $labelRNG[$labelId]
    $byLabel = "Published by `e[31m$($story.by)`e[0m on `e[33m$(Get-Date -UnixTimeSeconds $($story.time))`e[0m" + "    |   Score: `e[32m$($story.score)`e[0m"
    $titleLabel = "`e[36m$($story.title)`e[0m".PadLeft(10 + $story.title.Length).PadRight(10)

    $i = 0

    
    Write-Host "$titleLabel".PadLeft(9 + $titleLabel.Length)
    if ($($byLabel.Length - 27) -gt $titleLabel.Length) {
        Write-Host "=".PadRight($byLabel.Length - 17, "=")
        $i = $byLabel.Length - 17
    }
    else {
        Write-Host "=".PadRight($titleLabel.Length + 10, "=")
        $i = $titleLabel.Length + 10
    }
    Write-Host " "
    Write-Host "$byLabel".PadRight(10)
    Write-Host " "
    Write-Host "`e]8;;$($story.url)`e\$label`e]8;;`e\" -ForegroundColor DarkBlue -BackgroundColor White
    Write-Host " "
    
    Write-Host "`e[33mPeople say...`e[0m".PadLeft(29, "=").PadRight($($i + 9), "=")
    Show-Comment -ObjectId $story.id -depth 1 -commentCounter ([ref]$commentCounter)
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
            $story = Get-Object -ObjectId $storyId
            Write-Host "$x[34m$($current + $i). $x[37m$($story.title)$x[0m"
            $i++
        }
    }
    elseif ($storyIds.Count -le 5 -and $storyIds.Count -gt 0) {
        foreach ($storyId in $storyIds) {
            $story = Get-Object -ObjectId $storyId
            Write-Host "$x[34m$($current + $i). $x[37m$($story.title)$x[0m"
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
        [string]$choice,
        [ref]$inspecting,
        [ref]$skipStoryList
    )
    $storyId = $storyIds[$choice - 1]
    Show-StoryDetails -storyId $storyId -label "Access Story Here"

    $choice = Read-Host "$x[97;41mPress Q to go back  OR  0 to go back to the main menu$([char]27)[0m"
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


While ($true) {
    switch ($position) {
        "Main Menu" {
            $activestories = 5
            $currentstories = 0
            $commentCounter = 0
            Clear-Host
            Write-Host "$x[34m1.$x[0m $x[37mTop$x[0m Stories    |   $x[34m4.$x[0m $x[37mShow$x[0m Stories"
            Write-Host "$x[34m2.$x[0m $x[37mBest$x[0m Stories   |   $x[34m5.$x[0m $x[37mAsk$x[0m Stories"
            Write-Host "$x[34m3.$x[0m $x[37mNew$x[0m Stories    |   $x[34m6.$x[0m $x[37mJob$x[0m Stories"
            Write-Host "$x[34m7.$x[0m $x[37mSaved$x[0m Stories  |   $x[34m8.$x[0m $x[33mSearch...$x[0m"
            Write-Host "$x[31m0.$x[0m $x[37mExit$x[0m"
            $choice = Read-Host "$x[37mEnter your choice$x[0m"
            switch ($choice) {
                "1" { $position = "Top Stories" }
                "2" { $position = "Best Stories" }
                "3" { $position = "New Stories" }
                "4" { $position = "Show Stories" }
                "5" { $position = "Ask Stories" }
                "6" { $position = "Job Stories" }
                "7" { $position = "Saved Stories" }
                "8" { $position = "Search Stories" }
                "0" { 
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
                        $story = Get-Object -ObjectId $storyId
                        Write-Host "$x[34m$($i). $x[37m$($story.title)$x[0m"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "$x[97;41mEnter your choice  OR  press 0 to go back  OR  press Q to see more$x[0m"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice -inspecting ([ref]$inspecting) -skipStoryList ([ref]$skipStoryList)
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Lines -count 1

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
                else {
                    Clear-Host
                    $skipStoryList = $true
                }
            }
            else {
                $choice = Read-Host "$x[97;41mPress Q to go back  OR  0 to go back to the main menu$([char]27)[0m" 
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
                        $story = Get-Object -ObjectId $storyId
                        Write-Host "$x[34m$($i). $x[37m$($story.title)$x[0m"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "$x[97;41mEnter your choice  OR  press 0 to go back  OR  press Q to see more$x[0m"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice -inspecting ([ref]$inspecting) -skipStoryList ([ref]$skipStoryList)
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Lines -count 1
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
                $choice = Read-Host "$([char]27)[97;41mPress Q to go back  OR  0 to go back to the main menu$([char]27)[0m" 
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
                        $story = Get-Object -ObjectId $storyId
                        Write-Host "$x[34m$($i). $x[37m$($story.title)$x[0m"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "$x[97;41mEnter your choice  OR  press 0 to go back  OR  press Q to see more$x[0m"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice -inspecting ([ref]$inspecting) -skipStoryList ([ref]$skipStoryList)
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Lines -count 1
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
                $choice = Read-Host "$([char]27)[97;41mPress Q to go back  OR  0 to go back to the main menu$([char]27)[0m" 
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
                        $story = Get-Object -ObjectId $storyId
                        Write-Host "$x[34m$($i). $x[37m$($story.title)$x[0m"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "$x[97;41mEnter your choice  OR  press 0 to go back  OR  press Q to see more$x[0m"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice -inspecting ([ref]$inspecting) -skipStoryList ([ref]$skipStoryList)
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Lines -count 1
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
                $choice = Read-Host "$x[97;41mPress Q to go back  OR  0 to go back to the main menu$([char]27)[0m"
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
                        $story = Get-Object -ObjectId $storyId
                        Write-Host "$x[34m$($i). $x[37m$($story.title)$x[0m"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "$x[97;41mEnter your choice  OR  press 0 to go back  OR  press Q to see more$x[0m"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice -inspecting ([ref]$inspecting) -skipStoryList ([ref]$skipStoryList)
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Lines -count 1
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
                $choice = Read-Host "$x[97;41mPress Q to go back  OR  0 to go back to the main menu$([char]27)[0m"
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
                        $story = Get-Object -ObjectId $storyId
                        Write-Host "$x[34m$($i). $x[37m$($story.title)$x[0m"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories

                $choice = Read-Host "$x[97;41mEnter your choice  OR  press 0 to go back  OR  press Q to see more$x[0m"

                if ($choice -in 1..$activestories) {
                    Show-Story -storyIds $thisId -choice $choice -inspecting ([ref]$inspecting) -skipStoryList ([ref]$skipStoryList)
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    Remove-Lines -count 1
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
                $choice = Read-Host "$x [97;41mPress Q to go back  OR  0 to go back to the main menu$([char]27)[0m"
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
        "Search Stories" {
            Clear-Host
            $searchTerm = Read-Host "$x[97;41mEnter a search term (or press Enter to go back)$x[0m"
            if ([string]::IsNullOrWhiteSpace($searchTerm)) {
                $position = "Main Menu"
                continue
            }
            Clear-Host
            $i = 0
            $searchResults = Invoke-RestMethod -Uri "http://hn.algolia.com/api/v1/search?query=$searchTerm"
            
            foreach ($result in $searchResults.hits) {
                if ($i -ge 10) {
                    break
                }
                Get-Object -ObjectId $result.objectID | Out-Null
                Write-Host "$x[34m$($i + 1). $x[37m$($result.title)$x[0m"
                $i++
            }
            if ($i -eq 0) {
                Write-Host "$x[31mNo results found for '$searchTerm'.$x[0m"
            }
            $choice = Read-Host "$x[97;41mView details for a story, or press Enter to go back$x[0m"
            if ([string]::IsNullOrWhiteSpace($choice)) {
                $position = "Main Menu"
                continue
            }
            else {
                Show-Story -storyIds $searchResults.hits.objectID -choice $choice -inspecting ([ref]$inspecting) -skipStoryList ([ref]$skipStoryList) 
            }
        }
    }
    if ($position -eq "Exit") {
        break
    }
}
