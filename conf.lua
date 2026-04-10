function love.conf(t)
    -- Window Settings
    t.window.title = "Ping Pong Power" -- The name in the title bar
    t.window.width = 800               -- Set your game width
    t.window.height = 600              -- Set your game height
    t.window.resizable = false         -- Keeps the window size fixed
    t.window.vsync = 1                 -- Prevents screen tearing
    
    -- Console (Useful for debugging)
    t.console = true                   -- Set to true to see print() errors in a separate window
    
    -- Identity (Used for save data)
    t.identity = "ping_pong_power_v1"
    t.author = "neerajksharma00@gmail.com"               -- Optional	
end
