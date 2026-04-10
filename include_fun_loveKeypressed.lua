function love.keypressed(key)
    -- Toggle music
    if key == "m" then
        if bgm:isPlaying() then
            bgm:pause()
        else
            bgm:play()
        end
    end

    -- Toggle music-- Volume down
    if key == "down" then
        local v = bgm:getVolume()
        bgm:setVolume(math.max(0, v - 0.1))
    end

    -- Toggle music-- Volume up
    if key == "up" then
        local v = bgm:getVolume()
        bgm:setVolume(math.min(1, v + 0.1))
    end

    -- Start the game if in menu
    if gameState == "menu" and (key == "return" or key == "enter") then
        gameState = "play"
    end

    -- Restart or quit (Optional)
    if key == "escape" then
        love.event.quit()
    end
end