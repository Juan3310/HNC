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


While ($true) {
    switch ($position) {
        "Main Menu" {
            $activestories = 5
            $currentstories = 0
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
                "7" { Write-Host "Exiting the program."
                    break 
                }
            }
        }
        "Top Stories" {
            if (-not $inspecting) {
                Write-Host "$currentstories, $activestories"
                if (-not $skipStoryList) {
                    Write-Host "Look at the top stories currently  OR  press 0 to go back to the main menu"
                    $i = 1
                      
                    foreach ($storyId in $topstories[$currentstories..($activestories - 1)]) {
                        $story = Get-Story -storyId $storyId
                        Write-Host "$($currentstories + $i). $($story.title)"
                        $i++
                    }
                }
                $skipStoryList = $false
                
                $currentstories = $activestories
                $choice = Read-Host "Enter your choice  OR  press 0 to go back  OR  press Q to see more"

                if ($choice -in 1..$activestories) {
                    $storyId = $topstories[$choice - 1]
                    $story = Get-Story -storyId $storyId
                    Write-Host "Title: $($story.title)"
                    Write-Host "URL: $($story.url)"
                    Write-Host "Score: $($story.score)"
                    Write-Host "By: $($story.by)"
                    Write-Host "Time: $(Get-Date -UnixTimeSeconds $($story.time))"
                    $inspecting = $true
                }
                elseif ($choice -eq "Q") {
                    $activestories += $add
                    if ($activestories -gt $topstories.Count) {
                        Write-Host "No more stories available."
                        $activestories = $topstories.Count
                    }
                }
                elseif ($choice -eq "0") {
                    $position = "Main Menu"
                    $inspecting = $false
                    break
                }
            }
            else {
                $choice = Read-Host "Press Q to go back"
                if ($choice -eq "Q") {
                    $inspecting = $false
                    $skipStoryList = $true
                }
            }
        }
        # Add cases for other story types
    }
}
