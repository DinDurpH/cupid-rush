local speed = 400
local WIDTH = 800
local HEIGHT = 600
local cupid = require("cupid")
local time = 0
local gametime = 30
local currentlvl = 1
local player = {x = 384, y= 284, w=64, h=64}
local menu = {x=0, y=0, w=800, h=600}
local wallset1 = {
  {x=0, y=0, w=WIDTH, h=40},
  {x=0, y=HEIGHT-40, w=WIDTH, h=40},
  {x=0, y=0, w=40, h=HEIGHT},
  {x=WIDTH-40, y=0, w=40, h=HEIGHT},
  {x=150, y=0, w=30, h=HEIGHT / 2}
}
local levels = {
  wallset1,
}
local state = "title"
local images = {}
local font
local bigfont

local function hitsWall(box)
  for _, wall in ipairs(wallset1) do
    if box.x < wall.x + wall.w and wall.x < box.x + box.w
        and box.y < wall.y + wall.h and wall.y < box.y + box.h then
      return true
    end
  end
  return false
end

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
  font = love.graphics.newFont(35)
  bigfont = love.graphics.newFont(48)
  biggestfont = love.graphics.newFont(60)
  lilfont = love.graphics.newFont(15)

  images.player = cupid.sprite("sprites/Player.png")
  images.box = love.graphics.newImage("sprites/Box.png")
  images.Time = love.graphics.newImage("sprites/Time.png")
  images.Title = love.graphics.newImage("sprites/Menu.png")

  cupid.input.bind("start", { "space", "return", "pad:a"})
end

function love.update(dt)
  cupid.update(dt)
  time = time + dt
  if gametime > 0 and state ~= "title" then
    gametime = gametime - dt
    print(math.ceil(math.max(0, gametime)))
    if gametime == 0 then
      print("Done")
    end
  end
  if state == "play" then
    local dx = cupid.input.axis("left", "right") * speed * dt
    local dy = cupid.input.axis("up", "down") * speed * dt
    cupid.move(player, dx, dy, wallset1)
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
      love.graphics.setFont(font)
    end
    love.graphics.printf(text, 200, y, 400, "center")
end

function love.draw()
  love.graphics.clear(0.3,0.3,1)
  if state ~= "play" then
    love.graphics.setColor(1, 1, 1)
  end
  if state == "title" then
    drawSprite(images.Title, menu)
    drawCentered("Run through randomly generated rooms and beat as many as you can before time is out!", 250)
    drawCentered("Space to start", 500)
  elseif state == "over" then
    drawCentered("Game over", 190, bigFont)
    drawCentered("Press Space to play again.", 300, font)
  else
    love.graphics.setColor(1, 1, 1)
    drawAnimated(images.player, player)
    love.graphics.setFont(biggestfont)
    love.graphics.printf(math.ceil(math.max(0, gametime)), 620, 35, 200, "center")
    love.graphics.setColor(0.25, 0.2, 0.35)
    for _, wall in ipairs(levels[currentlvl]) do
      love.graphics.rectangle("fill", wall.x, wall.y, wall.w, wall.h)
    end
  end
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
