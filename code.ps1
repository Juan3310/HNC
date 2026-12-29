$topstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/topstories.json"
$newstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/newstories.json"
$beststories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/beststories.json"

$showstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/showstories.json"
$askstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/askstories.json"
$jobstories = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/jobstories.json"

$position = "Main Menu"

$add = 5


While ($true) {
    switch ($position) {
        "Main Menu" {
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
                "7" { break }
            }
        }
        "Top Stories" {
            Write-Host "Look at the top stories currently  OR  press any key to go back to the main menu"
            $i = 1
            $activestories = 5
            foreach ($storyId in $topstories[0..($activestories - 1)]) {
                $story = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/item/$storyId.json"
                Write-Host "$i. $($story.title)"
                $i++
            }
            $choice = Read-Host "Enter your choice  OR  press Q to see more"
            switch ($choice) {
                "1" { $storyId = $topstories[0] }
                "2" { $storyId = $topstories[1] }
                "3" { $storyId = $topstories[2] }
                "4" { $storyId = $topstories[3] }
                "5" { $storyId = $topstories[4] }
                "Q" {
                foreach ($storyId in $topstories[$activestories..($activestories + $add - 1)]) {
                $story = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/item/$storyId.json"
                Write-Host "$i. $($story.title)"
                $i++
                }
                $activestories += $add
                }
                default {
                    $position = "Main Menu"
                    break
                }
            }

            if (-not $storyId) {
                continue
            }

            $story = Invoke-RestMethod -Uri "https://hacker-news.firebaseio.com/v0/item/$storyId.json"
            Write-Host "Title: $($story.title)"
            Write-Host "URL: $($story.url)"
            Write-Host "Score: $($story.score)"
            Write-Host "By: $($story.by)"
            Write-Host "Time: $(Get-Date -UnixTimeSeconds $($story.time))"
        }
        # Add cases for other story types
    }
}
