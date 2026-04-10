function love.update(dt)
    if gameState == "play" then

         -- 1. Handle Paddle Timers & Movement
        if paddle.isPaused then
            paddle.pauseTimer = paddle.pauseTimer - dt
            if paddle.pauseTimer <= 0 then paddle.isPaused = false end
        else
            if love.keyboard.isDown("w") then paddle.y = paddle.y - paddle.speed * dt end
            if love.keyboard.isDown("s") then paddle.y = paddle.y + paddle.speed * dt end
        end
        paddle.y = math.max(0, math.min(height - paddle.height, paddle.y))

        -- --- SMARTER AI SECTION ---
        if enemy.isPaused then
            enemy.pauseTimer = enemy.pauseTimer - dt
            if enemy.pauseTimer <= 0 then enemy.isPaused = false end
        else
            -- 1. Determine where the AI wants to go (Target)
            local targetY = height / 2 -- Default: return to center
            
            if ball.dx > 0 then
                -- If ball is coming toward AI, track the ball's Y
                targetY = ball.y + ball.size / 2
            end

            -- 2. Move toward target with a "Deadzone" to prevent jitter
            local paddleCenter = enemy.y + enemy.height / 2
            local deadzone = 15 -- AI won't move if within 15 pixels of target

            if math.abs(paddleCenter - targetY) > deadzone then
                if paddleCenter < targetY then
                    enemy.y = enemy.y + enemy.speed * dt
                else
                    enemy.y = enemy.y - enemy.speed * dt
                end
            end
        end
        enemy.y = math.max(0, math.min(height - enemy.height, enemy.y))
        -- ---------------------------

        -- 2. Ball Movement (Always Free)
        ball.x = ball.x + ball.dx * dt
        ball.y = ball.y + ball.dy * dt

        if ball.effectTimer > 0 then
            ball.effectTimer = ball.effectTimer - dt
            if ball.effectTimer <= 0 then ball.effect = "none" end
        end

        -- 3. Power-up Spawning & Falling
        powerTimer = powerTimer + dt
        if powerTimer >= powerInterval then
            powerTimer = 0
            table.insert(powerUps, {
                x = math.random(50, width - 50), y = -50,
                info = powerTypes[math.random(1, #powerTypes)]
            })
        end

        for i = #powerUps, 1, -1 do
            local p = powerUps[i]
            p.y = p.y + powerFallSpeed * dt
            local dx, dy = (ball.x + ball.size/2) - p.x, (ball.y + ball.size/2) - p.y
            if math.sqrt(dx*dx + dy*dy) < (ball.size/2 + powerRadius) then
                ball.effect = p.info.label
                ball.effectTimer = 10
                if powerSounds[ball.effect] then powerSounds[ball.effect]:play() end
                if ball.effect == "S" then 
                    ball.dx = (ball.dx > 0 and 1 or -1) * 400
                elseif ball.effect == "N" then 
                    ball.dx = (ball.dx > 0 and 1 or -1) * 200 
                end
                table.remove(powerUps, i)
            elseif p.y > height + 50 then 
                table.remove(powerUps, i) 
            end
        end

        -- 4. Bullets
        for i = #bullets, 1, -1 do
            local b = bullets[i]
            b.x = b.x + b.dx * dt
            if b.x > enemy.x and b.x < enemy.x + enemy.width and b.y > enemy.y and b.y < enemy.y + enemy.height then
                enemy.isPaused, enemy.pauseTimer = true, 5
                table.remove(bullets, i)
            elseif b.x > paddle.x and b.x < paddle.x + paddle.width and b.y > paddle.y and b.y < paddle.y + paddle.height then
                paddle.isPaused, paddle.pauseTimer = true, 5
                table.remove(bullets, i)
            elseif b.x < 0 or b.x > width then 
                table.remove(bullets, i) 
            end
        end

        -- 5. Collisions
        if ball.y <= 0 or ball.y + ball.size >= height then
            ball.dy = -ball.dy
            wallSound:play()
        end

        local function handlePaddleHit(hp)
            paddleSound:play()
            if ball.effect == "B" then
                hp.isPaused, hp.pauseTimer = true, 10
                ball.effect = "none"
            elseif ball.effect == "F" then
                table.insert(bullets, {x = ball.x, y = ball.y + ball.size/2, dx = (ball.dx > 0 and 500 or -500)})
            end
        end

        if ball.x <= paddle.x + paddle.width and ball.y + ball.size >= paddle.y and ball.y <= paddle.y + paddle.height then
            ball.dx = math.abs(ball.dx)
            handlePaddleHit(paddle)
        elseif ball.x + ball.size >= enemy.x and ball.y + ball.size >= enemy.y and ball.y <= enemy.y + enemy.height then
            ball.dx = -math.abs(ball.dx)
            handlePaddleHit(enemy)
        end

        -- 6. Score
        if ball.x < 0 then 
            enemyScore = enemyScore + 1; scoreSound:play(); resetBall(1)
        elseif ball.x > width then 
            playerScore = playerScore + 1; scoreSound:play(); resetBall(-1)
        end

    end

end