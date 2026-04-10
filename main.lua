require("include_fun_loveUpdate")
require("include_fun_loveKeypressed")
require("include_fun_resetBall")

function love.load()
    -- 1. Load the image file as "ImageData"
    local icon = love.image.newImageData("assets/image/icon.png")
    love.window.setIcon(icon)

    love.window.setTitle("Ping Pong Power")
    width = love.graphics.getWidth()
    height = love.graphics.getHeight()

    -- Paddles with Pause Properties
    paddle = { 
        x = 50, y = 200, width = 20, height = 120, speed = 300,
        isPaused = false, pauseTimer = 0 
    }
    enemy = { 
        x = width - 60, y = 200, width = 20, height = 120, speed = 250,
        isPaused = false, pauseTimer = 0 
    }

    -- Ball
    ball = { 
        x = width / 2, y = height / 2, size = 40, 
        dx = 200, dy = 200, baseSpeed = 200,
        effect = "none", effectTimer = 0
    }

    playerScore = 0
    enemyScore = 0

    --BACKGROUND_IMAGE    
    math.randomseed(os.time())
    math.random(); math.random(); math.random()
    local bgFiles = {
        "assets/image/bg.png",
        "assets/image/bg_1.png",
        "assets/image/bg_2.png",
        "assets/image/bg_3.png",
        "assets/image/bg_4.png"
    }
    -- BACKGROUND_IMAGE-Pick a random number between 1 and the number of files in the list
    local randomIndex = math.random(1, #bgFiles)

    -- BACKGROUND_IMAGE-Load the chosen file into your bgImg variable
    bgImg = love.graphics.newImage(bgFiles[randomIndex])
    -- This line in your draw function handles the scaling perfectly regardless of which image is picked:
    love.graphics.draw(bgImg, 0, 0, 0, width / bgImg:getWidth(), height / bgImg:getHeight())
    
    -- Assets (Ensure these paths are correct)
    paddleImg = love.graphics.newImage("assets/image/paddle.png")
    ballImg   = love.graphics.newImage("assets/image/ball.png")
    

    powerSounds = {
        B = love.audio.newSource("assets/sound/power_b.mp3", "static"),
        F = love.audio.newSource("assets/sound/power_f.mp3", "static"),
        S = love.audio.newSource("assets/sound/power_s.mp3", "static"),
        N = love.audio.newSource("assets/sound/power_n.mp3", "static")
    }
    paddleSound = love.audio.newSource("assets/sound/paddle.wav", "static")
    wallSound   = love.audio.newSource("assets/sound/wall.wav", "static")
    scoreSound  = love.audio.newSource("assets/sound/score.wav", "static")

    bgm = love.audio.newSource("assets/sound/bgm.mp3", "stream")
    bgm:setLooping(true)
    bgm:play()

    -- Power-ups
    powerUps = {}
    powerTimer = 0
    powerInterval = 20
    powerRadius = 25
    powerFallSpeed = 40
    powerTypes = {
        {color = {1, 0, 0}, label = "B"},
        {color = {0, 0, 1}, label = "F"},
        {color = {0, 1, 0}, label = "S"},
        {color = {1, 1, 1}, label = "N"}
    }
    bullets = {}


    -- Start the game in the menu state
    gameState = "menu" 
    
    -- Create fonts for the menu
    titleFont = love.graphics.newFont(40)
    scoreFont = love.graphics.newFont(20)
end

function love.draw()
    -- Draw Background (Common to both states)
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(bgImg, 0, 0, 0, width / bgImg:getWidth(), height / bgImg:getHeight())

    if gameState == "menu" then
        drawMenu()
    elseif gameState == "play" then
        drawGame() -- Move your existing drawing logic into a function or keep it here
    end
end


function drawMenu()
    -- 1. Overlay a dark tint
    love.graphics.setColor(0, 0, 0, 0.7) -- Slightly darker for better contrast
    love.graphics.rectangle("fill", 0, 0, width, height)

    -- 2. Title Text
    love.graphics.setColor(1, 1, 0) -- Yellow Title to make it pop!
    love.graphics.setFont(titleFont)
    love.graphics.printf("PING PONG POWER", 0, height/2 - 120, width, "center")
    
    -- 3. Start Prompt
    love.graphics.setColor(1, 1, 1) -- White
    love.graphics.setFont(scoreFont)
    love.graphics.printf("Press ENTER to Start", 0, height/2 - 20, width, "center")
    
    -- 4. Instructions Box
    love.graphics.setColor(0.8, 0.8, 0.8) -- Light Gray
    love.graphics.printf("Controls: W/S to Move", 0, height/2 + 60, width, "center")
    
    -- Power-up Legend
    love.graphics.setFont(scoreFont) -- Ensure using the smaller font
    love.graphics.printf("B: Trap | F: Fire | S: Speed | N: Normal", 0, height/2 + 90, width, "center")
    
    -- 5. Credits (Fixed the Y-coordinate from 1200 to something visible)
    love.graphics.setColor(0, 0.8, 1, 0.8) -- Nice light blue for the dev credit
    love.graphics.printf("Developed by: neerajksharma00@gmail.com", 0, height - 40, width, "center")
    
    -- Reset color to white so other things don't draw tinted
    love.graphics.setColor(1, 1, 1)
end

function drawGame()
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(bgImg, 0, 0, 0, width / bgImg:getWidth(), height / bgImg:getHeight())

    -- Draw Paddles (Gray if paused)
    if paddle.isPaused then love.graphics.setColor(1, 0, 0, 0.5) end
    love.graphics.draw(paddleImg, paddle.x, paddle.y, 0, paddle.width/paddleImg:getWidth(), paddle.height/paddleImg:getHeight())
    
    love.graphics.setColor(1, 1, 1)
    if enemy.isPaused then love.graphics.setColor(1, 0, 0, 0.5) end
    love.graphics.draw(paddleImg, enemy.x, enemy.y, 0, enemy.width/paddleImg:getWidth(), enemy.height/paddleImg:getHeight())

    -- Draw Ball
    love.graphics.setColor(1, 1, 1)
    if ball.effect == "B" then love.graphics.setColor(1, 0, 0)
    elseif ball.effect == "F" then love.graphics.setColor(0, 0, 1)
    elseif ball.effect == "S" then love.graphics.setColor(0, 1, 0) end
    love.graphics.circle("fill", ball.x + ball.size/2, ball.y + ball.size/2, ball.size/2)

    -- Power-ups & Bullets
    love.graphics.setColor(1, 1, 0)
    for _, b in ipairs(bullets) do love.graphics.circle("fill", b.x, b.y, 5) end

    for _, p in ipairs(powerUps) do
        love.graphics.setColor(p.info.color)
        love.graphics.circle("fill", p.x, p.y, powerRadius)
        love.graphics.setColor(0, 0, 0)
        love.graphics.print(p.info.label, p.x - 5, p.y - 7)
    end

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Player: " .. playerScore, width / 4, 20)
    love.graphics.print("Enemy: " .. enemyScore, width * 3 / 4, 20)
end