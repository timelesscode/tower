-- Tower Defense Game in Love2D
-- Polished version with juice, unlocks, and win condition
function game = {
  state = "playing", -- playing, won, lost
  money = 200,
  lives = 15,
  wave = 1,
  maxWave = 20,
  waveActive = false,
  waveTimer = 0,
  spawnTimer = 0,
  spawnCount = 0,
  selectedTower = nil,
  shake = 0,
  shakeX = 0,
  shakeY = 0,
  particles = {},
  floatingText = {}
}

local path = {
  {x=0, y=300}, {x=200, y=300}, {x=200, y=100}, 
  {x=400, y=100}, {x=400, y=400}, {x=600, y=400}, {x=800, y=400}, {x=900, y=400}
}

local towerTypes = {
  {name="Basic", cost=50, range=100, damage=10, fireRate=1, color={0.5,0.5,1}, unlocked=true, desc="Balanced tower"},
  {name="Sniper", cost=100, range=200, damage=35, fireRate=2, color={1,0.5,0.5}, unlocked=true, desc="Long range, slow fire"},
  {name="Rapid", cost=75, range=80, damage=5, fireRate=0.25, color={0.5,1,0.5}, unlocked=true, desc="Fast attacks"},
  {name="Splash", cost=120, range=90, damage=15, fireRate=1.5, color={1,0.7,0.2}, unlocked=false, unlockWave=5, desc="Area damage"},
  {name="Freeze", cost=90, range=110, damage=3, fireRate=0.8, color={0.3,0.8,1}, unlocked=false, unlockWave=8, desc="Slows enemies"},
  {name="Laser", cost=150, range=150, damage=2, fireRate=0.05, color={1,0.3,1}, unlocked=false, unlockWave=12, desc="Continuous beam"}
}

local towers = {}
local enemies = {}
local projectiles = {}

function love.load()
  love.window.setTitle("Tower Defense: 20 Waves to Victory!")
  love.window.setMode(800, 600)
  math.randomseed(os.time())
end

function love.update(dt)
  if game.state ~= "playing" then return end
  
  -- Screen shake
  if game.shake > 0 then
    game.shake = game.shake - dt * 5
    game.shakeX = (math.random() - 0.5) * game.shake * 10
    game.shakeY = (math.random() - 0.5) * game.shake * 10
  else
    game.shakeX = 0
    game.shakeY = 0
  end
  
  -- Unlock towers
  for _, tt in ipairs(towerTypes) do
    if tt.unlockWave and game.wave >= tt.unlockWave and not tt.unlocked then
      tt.unlocked = true
      addFloatingText("NEW TOWER: " .. tt.name, 400, 300, {1,1,0})
    end
  end
  
  -- Wave management
  if not game.waveActive then
    game.waveTimer = game.waveTimer + dt
    if game.waveTimer >= 5 then
      startWave()
    end
  else
    game.spawnTimer = game.spawnTimer + dt
    local enemyCount = math.min(8 + game.wave * 3, 50)
    if game.spawnCount < enemyCount and game.spawnTimer >= 0.8 then
      spawnEnemy()
      game.spawnTimer = 0
      game.spawnCount = game.spawnCount + 1
    end
  end
  
  -- Update enemies
  for i = #enemies, 1, -1 do
    local e = enemies[i]
    updateEnemy(e, dt)
    
    -- Check if enemy is completely off screen (past last path point and off screen)
    if e.x > 850 then
      game.lives = game.lives - e.damage
      addFloatingText("-" .. e.damage .. " LIFE", 800, e.y, {1,0.3,0.3})
      createParticles(800, e.y, {1,0,0}, 15)
      game.shake = 1
      table.remove(enemies, i)
      if game.lives <= 0 then
        game.state = "lost"
      end
    elseif e.health <= 0 then
      game.money = game.money + e.reward
      addFloatingText("+$" .. e.reward, e.x, e.y, {0.3,1,0.3})
      createParticles(e.x, e.y, {1,0,0}, 10)
      table.remove(enemies, i)
    end
  end
  
  -- Check wave completion
  if game.waveActive and #enemies == 0 and game.spawnCount >= (8 + (game.wave-1) * 3) then
    game.waveActive = false
    game.waveTimer = 0
    game.spawnCount = 0
    game.money = game.money + 25 -- Wave completion bonus
    addFloatingText("WAVE " .. game.wave .. " COMPLETE! +$25", 400, 200, {1,1,0})
    
    game.wave = game.wave + 1
    
    if game.wave > game.maxWave then
      game.state = "won"
    end
  end
  
  -- Update towers
  for _, t in ipairs(towers) do
    t.cooldown = t.cooldown - dt
    if t.cooldown <= 0 then
      local target = findTarget(t)
      if target then
        shoot(t, target)
        t.cooldown = t.fireRate
      end
    end
  end
  
  -- Update projectiles
  for i = #projectiles, 1, -1 do
    local p = projectiles[i]
    
    if p.type == "laser" then
      if p.target.health and p.target.health > 0 then
        p.target.health = p.target.health - p.damage
        p.life = p.life - dt
        if p.life <= 0 then
          table.remove(projectiles, i)
        end
      else
        table.remove(projectiles, i)
      end
    else
      local dx = p.target.x - p.x
      local dy = p.target.y - p.y
      local dist = math.sqrt(dx*dx + dy*dy)
      
      if dist < 5 or not p.target.health or p.target.health <= 0 then
        if p.target.health and p.target.health > 0 then
          p.target.health = p.target.health - p.damage
          
          -- Splash damage
          if p.splash then
            for _, e in ipairs(enemies) do
              if e ~= p.target then
                local d = math.sqrt((e.x - p.target.x)^2 + (e.y - p.target.y)^2)
                if d < 40 then
                  e.health = e.health - p.damage * 0.5
                end
              end
            end
            createParticles(p.target.x, p.target.y, {1,0.5,0}, 20)
          end
          
          -- Freeze effect
          if p.freeze then
            p.target.frozen = 1.5
            p.target.speed = p.target.baseSpeed * 0.3
          end
        end
        table.remove(projectiles, i)
      else
        p.x = p.x + (dx/dist) * 400 * dt
        p.y = p.y + (dy/dist) * 400 * dt
      end
    end
  end
  
  -- Update particles
  for i = #game.particles, 1, -1 do
    local p = game.particles[i]
    p.life = p.life - dt
    p.x = p.x + p.vx * dt
    p.y = p.y + p.vy * dt
    p.vy = p.vy + 100 * dt
    p.color[4] = p.life / p.maxLife
    if p.life <= 0 then
      table.remove(game.particles, i)
    end
  end
  
  -- Update floating text
  for i = #game.floatingText, 1, -1 do
    local t = game.floatingText[i]
    t.life = t.life - dt
    t.y = t.y - 30 * dt
    t.color[4] = t.life / t.maxLife
    if t.life <= 0 then
      table.remove(game.floatingText, i)
    end
  end
end

function love.draw()
  love.graphics.push()
  love.graphics.translate(game.shakeX, game.shakeY)
  
  -- Background
  love.graphics.setColor(0.1, 0.15, 0.2)
  love.graphics.rectangle("fill", 0, 0, 800, 600)
  
  -- Draw path
  love.graphics.setLineWidth(20)
  love.graphics.setColor(0.2, 0.25, 0.3)
  for i = 1, #path - 1 do
    love.graphics.line(path[i].x, path[i].y, path[i+1].x, path[i+1].y)
  end
  love.graphics.setLineWidth(1)
  
  -- Draw tower ranges (if selected)
  for _, t in ipairs(towers) do
    love.graphics.setColor(t.color[1], t.color[2], t.color[3], 0.15)
    love.graphics.circle("fill", t.x, t.y, t.range)
  end
  
  -- Draw towers
  for _, t in ipairs(towers) do
    love.graphics.setColor(t.color)
    love.graphics.circle("fill", t.x, t.y, 16)
    love.graphics.setColor(1, 1, 1, 0.3)
    love.graphics.circle("line", t.x, t.y, 16)
    love.graphics.circle("line", t.x, t.y, 12)
  end
  
  -- Draw enemies
  for _, e in ipairs(enemies) do
    if e.frozen and e.frozen > 0 then
      love.graphics.setColor(0.5, 0.8, 1)
      e.frozen = e.frozen - love.timer.getDelta()
      if e.frozen <= 0 then
        e.speed = e.baseSpeed
      end
    else
      love.graphics.setColor(1, 0.2, 0.2)
    end
    love.graphics.circle("fill", e.x, e.y, 8)
    
    -- Health bar
    love.graphics.setColor(0.1, 0.1, 0.1)
    love.graphics.rectangle("fill", e.x - 12, e.y - 15, 24, 4)
    love.graphics.setColor(0.2, 1, 0.2)
    love.graphics.rectangle("fill", e.x - 12, e.y - 15, 24 * (e.health / e.maxHealth), 4)
  end
  
  -- Draw projectiles
  for _, p in ipairs(projectiles) do
    if p.type == "laser" then
      love.graphics.setColor(p.color[1], p.color[2], p.color[3], 0.8)
      love.graphics.setLineWidth(2)
      love.graphics.line(p.x, p.y, p.target.x, p.target.y)
      love.graphics.setLineWidth(1)
    else
      love.graphics.setColor(p.color)
      love.graphics.circle("fill", p.x, p.y, p.splash and 5 or 3)
      if p.freeze then
        love.graphics.setColor(0.5, 0.8, 1, 0.5)
        love.graphics.circle("fill", p.x, p.y, 6)
      end
    end
  end
  
  -- Draw particles
  for _, p in ipairs(game.particles) do
    love.graphics.setColor(p.color)
    love.graphics.circle("fill", p.x, p.y, p.size)
  end
  
  -- Draw floating text
  for _, t in ipairs(game.floatingText) do
    love.graphics.setColor(t.color)
    love.graphics.print(t.text, t.x - 30, t.y)
  end
  
  love.graphics.pop()
  
  -- UI Panel
  love.graphics.setColor(0.1, 0.1, 0.15, 0.9)
  love.graphics.rectangle("fill", 0, 0, 800, 110)
  love.graphics.setColor(0.3, 0.3, 0.4)
  love.graphics.rectangle("line", 0, 0, 800, 110)
  
  -- Stats
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("💰 Money: $" .. game.money, 10, 10)
  love.graphics.print("❤️  Lives: " .. game.lives, 10, 30)
  love.graphics.print("🌊 Wave: " .. game.wave .. "/" .. game.maxWave, 10, 50)
  
  if not game.waveActive then
    love.graphics.print("⏱️  Next: " .. math.ceil(5 - game.waveTimer) .. "s (SPACE to start)", 10, 70)
  else
    love.graphics.print("🎯 Enemies: " .. #enemies, 10, 70)
  end
  
  -- Tower shop
  love.graphics.print("🏗️  BUILD TOWERS:", 250, 10)
  local x = 250
  for i, tt in ipairs(towerTypes) do
    if tt.unlocked then
      love.graphics.setColor(tt.color)
      love.graphics.rectangle("fill", x, 30, 90, 70)
      love.graphics.setColor(0, 0, 0)
      love.graphics.rectangle("line", x, 30, 90, 70)
      love.graphics.print(i, x + 5, 35)
      love.graphics.print(tt.name, x + 5, 50)
      love.graphics.print("$" .. tt.cost, x + 5, 65)
      love.graphics.setColor(1, 1, 1, 0.7)
      love.graphics.print(tt.desc, x + 5, 80, 80)
      x = x + 95
    else
      love.graphics.setColor(0.3, 0.3, 0.3)
      love.graphics.rectangle("fill", x, 30, 90, 70)
      love.graphics.setColor(0.5, 0.5, 0.5)
      love.graphics.rectangle("line", x, 30, 90, 70)
      love.graphics.setColor(0.6, 0.6, 0.6)
      love.graphics.print("LOCKED", x + 5, 40)
      love.graphics.print("Wave " .. tt.unlockWave, x + 5, 60)
      x = x + 95
    end
  end
  
  -- Ghost tower preview
  if game.selectedTower then
    local mx, my = love.mouse.getPosition()
    local canPlace = not onPath(mx, my) and not tooClose(mx, my) and game.money >= game.selectedTower.cost
    love.graphics.setColor(game.selectedTower.color[1], game.selectedTower.color[2], game.selectedTower.color[3], 0.3)
    love.graphics.circle("fill", mx, my, game.selectedTower.range)
    love.graphics.setColor(game.selectedTower.color[1], game.selectedTower.color[2], game.selectedTower.color[3], canPlace and 0.7 or 0.3)
    love.graphics.circle("fill", mx, my, 16)
    if not canPlace then
      love.graphics.setColor(1, 0, 0)
      love.graphics.circle("line", mx, my, 18)
    end
  end
  
  -- Game over states
  if game.state == "lost" then
    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", 0, 0, 800, 600)
    love.graphics.setColor(1, 0, 0)
    love.graphics.printf("DEFEAT!", 0, 200, 800, "center")
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("You reached Wave " .. (game.wave-1), 0, 250, 800, "center")
    love.graphics.printf("Press R to restart", 0, 300, 800, "center")
  elseif game.state == "won" then
    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", 0, 0, 800, 600)
    love.graphics.setColor(0.3, 1, 0.3)
    love.graphics.printf("🎉 VICTORY! 🎉", 0, 200, 800, "center")
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("You defended against all " .. game.maxWave .. " waves!", 0, 250, 800, "center")
    love.graphics.printf("Final Score: $" .. game.money, 0, 280, 800, "center")
    love.graphics.printf("Press R to play again", 0, 320, 800, "center")
  end
end

function love.keypressed(key)
  if key == "r" and (game.state == "lost" or game.state == "won") then
    resetGame()
  end
  
  if key == "space" and not game.waveActive and game.state == "playing" then
    startWave()
  end
  
  local num = tonumber(key)
  if num and towerTypes[num] and towerTypes[num].unlocked then
    game.selectedTower = towerTypes[num]
  end
  
  if key == "escape" then
    game.selectedTower = nil
  end
end

function love.mousepressed(x, y, button)
  if button == 1 and game.selectedTower and game.state == "playing" then
    if game.money >= game.selectedTower.cost and not onPath(x, y) and not tooClose(x, y) then
      table.insert(towers, {
        x = x, y = y,
        range = game.selectedTower.range,
        damage = game.selectedTower.damage,
        fireRate = game.selectedTower.fireRate,
        cooldown = 0,
        color = game.selectedTower.color,
        name = game.selectedTower.name
      })
      game.money = game.money - game.selectedTower.cost
      createParticles(x, y, game.selectedTower.color, 15)
      game.selectedTower = nil
    end
  end
end

function resetGame()
  game = {
    state = "playing",
    money = 200,
    lives = 15,
    wave = 1,
    maxWave = 20,
    waveActive = false,
    waveTimer = 0,
    spawnTimer = 0,
    spawnCount = 0,
    selectedTower = nil,
    shake = 0,
    shakeX = 0,
    shakeY = 0,
    particles = {},
    floatingText = {}
  }
  towers, enemies, projectiles = {}, {}, {}
  for _, tt in ipairs(towerTypes) do
    if tt.unlockWave then
      tt.unlocked = false
    end
  end
end

function startWave()
  game.waveActive = true
  game.spawnTimer = 0
  game.spawnCount = 0
end

function spawnEnemy()
  local baseHealth = 40 + game.wave * 12
  local baseSpeed = 45 + game.wave * 3
  table.insert(enemies, {
    x = path[1].x,
    y = path[1].y,
    pathIndex = 1,
    progress = 0,
    speed = baseSpeed,
    baseSpeed = baseSpeed,
    health = baseHealth,
    maxHealth = baseHealth,
    reward = 8 + math.floor(game.wave * 1.5),
    damage = 1
  })
end

function updateEnemy(e, dt)
  -- Always continue moving along the path, even past the last point
  if e.pathIndex > #path then
    -- Keep moving right off screen
    e.x = e.x + e.speed * dt
    return
  end
  
  local target = path[e.pathIndex]
  local dx = target.x - e.x
  local dy = target.y - e.y
  local dist = math.sqrt(dx*dx + dy*dy)
  
  if dist < 10 then
    e.pathIndex = e.pathIndex + 1
  else
    e.x = e.x + (dx/dist) * e.speed * dt
    e.y = e.y + (dy/dist) * e.speed * dt
  end
end

function findTarget(tower)
  local closest = nil
  local minDist = tower.range
  
  for _, e in ipairs(enemies) do
    local dist = math.sqrt((e.x - tower.x)^2 + (e.y - tower.y)^2)
    if dist <= minDist then
      closest = e
      minDist = dist
    end
  end
  
  return closest
end

function shoot(tower, target)
  local proj = {
    x = tower.x,
    y = tower.y,
    target = target,
    damage = tower.damage,
    color = tower.color
  }
  
  if tower.name == "Splash" then
    proj.splash = true
  elseif tower.name == "Freeze" then
    proj.freeze = true
  elseif tower.name == "Laser" then
    proj.type = "laser"
    proj.life = 0.15
  end
  
  table.insert(projectiles, proj)
end

function createParticles(x, y, color, count)
  for i = 1, count do
    table.insert(game.particles, {
      x = x,
      y = y,
      vx = (math.random() - 0.5) * 100,
      vy = (math.random() - 0.5) * 100 - 50,
      life = 0.5,
      maxLife = 0.5,
      size = math.random(2, 4),
      color = {color[1], color[2], color[3], 1}
    })
  end
end

function addFloatingText(text, x, y, color)
  table.insert(game.floatingText, {
    text = text,
    x = x,
    y = y,
    life = 2,
    maxLife = 2,
    color = {color[1], color[2], color[3], 1}
  })
end

function onPath(x, y)
  for i = 1, #path - 1 do
    local p1, p2 = path[i], path[i+1]
    local dist = pointToLineDistance(x, y, p1.x, p1.y, p2.x, p2.y)
    if dist < 40 then return true end
  end
  return false
end

-- function calculates an array the distance between towers
function tooClose(x, y)
  for _, t in ipairs(towers) do
    local dist = math.sqrt((t.x - x)^2 + (t.y - y)^2)
    if dist < 30 then return true end
  end
  return false
end


--lets make a function that calculates how far something is from something else
function pointToLineDistance(px, py, x1, y1, x2, y2)
  local dx, dy = x2 - x1, y2 - y1
  local len = math.sqrt(dx*dx + dy*dy)
  if len == 0 then return math.sqrt((px-x1)^2 + (py-y1)^2) end
  
  local t = math.max(0, math.min(1, ((px-x1)*dx + (py-y1)*dy) / (len*len)))
  local nx, ny = x1 + t*dx, y1 + t*dy
  return math.sqrt((px-nx)^2 + (py-ny)^2)
end
