function love.load()
    love.math.setRandomSeed(os.time())
    love.window.setTitle("Simple Rhythm Game Alpha")
    love.window.setMode(800, 600)

    score = 0
    combo = 0
    misses = 0
    health = 50
    maxHealth = 100

    lastJudgement = ""
    startOffset = 2
    
    bpm = 130
    crochet = 60 / bpm
    songTime = -startOffset
    isPlaying = true

    scrollSpeed = 400
    targetY = 100
    
    laneCount = 4
    laneWidth = 70
    laneGap = 15
    totalWidth = (laneWidth * laneCount) + (laneGap * (laneCount - 1))
    startX = (love.graphics.getWidth() - totalWidth) / 2
    
    keys = {
        ['d'] = 1, ['f'] = 2, ['j'] = 3, ['k'] = 4,
        ['left'] = 1, ['down'] = 2, ['up'] = 3, ['right'] = 4
    }
    
    laneColors = {
        {1, 0.4, 0.4},
        {0.4, 0.4, 1},
        {0.4, 1, 0.4},
        {1, 0.4, 1}
    }

    notes = {}
    
    local currentTime = 0
    for i = 1, 100 do
        currentTime = currentTime + crochet
        local lane = love.math.random(1, 4)
        table.insert(notes, {lane = lane, time = currentTime, hit = false, missed = false})
        
        if love.math.random() > 0.8 then
             local otherLane = (lane % 4) + 1
             table.insert(notes, {lane = otherLane, time = currentTime, hit = false, missed = false})
        end
    end
end

function love.update(dt)
    if not isPlaying then return end

    songTime = songTime + dt

    for _, note in ipairs(notes) do
        if not note.hit and not note.missed then
            if songTime > note.time + 0.15 then
                note.missed = true
                misses = misses + 1
                combo = 0
                health = math.max(0, health - 5)
                lastJudgement = "MISS"
            end
        end
    end
end

function love.draw()
    love.graphics.setColor(0.1, 0.1, 0.1)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())

    love.graphics.setColor(1, 1, 1)
    local font = love.graphics.newFont(20)
    love.graphics.setFont(font)
    love.graphics.print("Score: " .. score, 10, 10)
    love.graphics.print("Combo: " .. combo, 10, 35)
    love.graphics.print("Misses: " .. misses, 10, 60)
    love.graphics.print("Health: " .. health .. "%", 10, 85)

    local feedbackFont = love.graphics.newFont(30)
    love.graphics.setFont(feedbackFont)
    if lastJudgement == "MISS" then
        love.graphics.setColor(1, 0, 0)
    elseif lastJudgement == "SICK!!" then
        love.graphics.setColor(0, 1, 1)
    elseif lastJudgement == "GOOD" then
        love.graphics.setColor(0, 1, 0)
    else
        love.graphics.setColor(1, 1, 1)
    end
    love.graphics.printf(lastJudgement, 0, 150, love.graphics.getWidth(), "center")

    love.graphics.setColor(1, 1, 1)

    for i = 1, laneCount do
        local x = startX + (i - 1) * (laneWidth + laneGap)
        
        love.graphics.setColor(0.3, 0.3, 0.3)
        love.graphics.setLineWidth(3)
        love.graphics.rectangle("line", x, targetY, laneWidth, laneWidth)
        
        love.graphics.setColor(1, 1, 1)
        local keyLabel = ""
        if i == 1 then keyLabel = "D" end
        if i == 2 then keyLabel = "F" end
        if i == 3 then keyLabel = "J" end
        if i == 4 then keyLabel = "K" end
        love.graphics.setFont(love.graphics.newFont(15))
        love.graphics.printf(keyLabel, x, targetY + laneWidth + 5, laneWidth, "center")
    end

    for _, note in ipairs(notes) do
        if not note.hit then
            local timeDiff = note.time - songTime
            local y = targetY + (timeDiff * scrollSpeed)

            if y > -laneWidth - 50 and y < love.graphics.getHeight() + 50 then
                local x = startX + (note.lane - 1) * (laneWidth + laneGap)
                
                if note.missed then
                    love.graphics.setColor(0.5, 0.5, 0.5, 0.5) 
                else
                    local r, g, b = unpack(laneColors[note.lane])
                    love.graphics.setColor(r, g, b)
                end
                
                love.graphics.rectangle("fill", x, y, laneWidth, laneWidth)
            end
        end
    end
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end

    local lane = keys[key]
    if lane then
        local bestNote = nil
        local bestDiff = 1000
        
        for _, note in ipairs(notes) do
            if note.lane == lane and not note.hit and not note.missed then
                local diff = math.abs(note.time - songTime)
                
                if diff < 0.2 then
                    if diff < bestDiff then
                        bestDiff = diff
                        bestNote = note
                    end
                end
            end
        end

        if bestNote then
            bestNote.hit = true
            combo = combo + 1
            health = math.min(maxHealth, health + 2)
            
            if bestDiff < 0.05 then
                score = score + 300
                lastJudgement = "SICK!!"
            elseif bestDiff < 0.1 then
                score = score + 100
                lastJudgement = "GOOD"
            else
                score = score + 50
                lastJudgement = "BAD"
            end
        else
            score = score - 10
            lastJudgement = "MISS"
            health = math.max(0, health - 2)
            combo = 0 
        end
    end
end
