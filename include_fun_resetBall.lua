function resetBall(direction)
    ball.x = width / 2
    ball.y = height / 2
    ball.dx = ball.baseSpeed * direction
    ball.dy = math.random(-150, 150)
    ball.effect = "none"
end