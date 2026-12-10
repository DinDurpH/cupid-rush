local speed = 200
local cupid = require("cupid")
local time = 0
local player = {x = 384, y= 284, w=64, h=64}
local state = "title"
local images = {}
local font
local bigfont

local function startGame()
  state = "play"
  player.x, player.y = 384, 284
end

local function drawSprite(image, box)
  local scaleX = box.w / image:getWidth()
  local scaleY = box.h /image:getHeight()
  love.graphics.draw(image, box.x, box.y, 0, scaleX, scaleY)
end

local function drawAnimated(sprite, box)
  local frame = math.floor(time * sprite.fps) % sprite.frames + 1
  local scaleX = box.w / sprite.width
  local scaleY = box.h / sprite.height
  love.graphics.draw(sprite.image, sprite.quads[frame], box.x, box.y, 0, scaleX, scaleY)
end

function love.load()
  x, y = 400, 300
  love.graphics.setDefaultFilter("nearest", "nearest")
  font = love.graphics.newFont(30)
  bigfont = love.graphics.newFont(48)
  biggestfont = love.graphics.newFont(60)

  images.player = cupid.sprite("sprites/Player.png")
  images.box = love.graphics.newImage("sprites/Box.png")
  images.Time = love.graphics.newImage("sprites/Time.png")

  cupid.input.bind("start", { "space", "return", "pad:a"})
end

function love.update(dt)
  cupid.update(dt)
  time = time + dt

  if state == "play" then
    local dx = cupid.input.axis("left", "right") * speed * dt
    local dy = cupid.input.axis("up", "down") * speed * dt
    cupid.move(player, dx, dy)
  elseif cupid.input.pressed("start") then
    startGame()
  end
end

local function drawCentered(text, y)
    if text == "Rush" then
      love.graphics.setFont(biggestfont)
    elseif text == "Space to start" then
      love.graphics.setFont(font)
    else
      love.graphics.setFont(bigfont)
    end
    love.graphics.printf(text, 200, y, 400, "center")
end

function love.draw()
  love.graphics.clear(0.3,0.3,1)
  if state ~= "play" then
    love.graphics.setColor(0.12, 0.1, 0.18)
    love.graphics.clear(0.7, 0, 1)
    love.graphics.setColor(1, 1, 1)
  end
  if state == "title" then
    drawCentered("Rush", 10)
    drawCentered("Run through randomly generated rooms and beat as many as you can before time is out!", 100)
    drawCentered("Space to start", 520)
  elseif state == "over" then
    drawCentered("Game over", 190, bigFont)
    drawCentered("Coins: " .. score, 270, font)
    drawCentered("Press Space to play again.", 300, font)
  else
    love.graphics.setColor(1, 1, 1)
    drawAnimated(images.player, player)
  end
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
