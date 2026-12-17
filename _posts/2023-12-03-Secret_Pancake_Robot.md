---
layout: post
title:  "Secret Pancake Robot in Lua"
---
![Discord Screenshot. George: Ok so there's pancakes in one of the mods, and they work like cakes, you place them in the world to eat them, and unlike cakes they stack up. hacceuee: I love cakes because they're the one vanilla food designed to share. It's so cute. George: So what I'm gonna do, as an elaboration on my failed rice delivery system is make a pancake machine and program a computercraft turtle to distribute them. Maybe randomly, maybe it'll seek out players and just place a stack in front of them. Idk yet.](</images/blog images/Pancakes/Pancakes1.png>)
### The Plan
An autonomous robot placing pancakes in the world to confuse and delight other players on the server.

### Design Goals
 * The placement of pancakes is fully procedural
 * Placement patterns are unique, reacting to their position in the world and/or the terrain
 * The patterns are obvious but not disruptive
 * Patterns don't take so long to place that the robot risks being discovered while placing them

### Ideation
![Various shapes and arrangements of pancake spirals in a flat minecraft world](</images/blog images/Pancakes/Pancakes2.png>)

To begin with, I manually placed patterns based on various mathematical formulas, including Fibonacci spirals, simple arithmetic sequences, and more. Eventually I moved my experimentation to Lua, programming behaviors into the turtle and seeing what emerged.

![Lua code](</images/blog images/Pancakes/Pancakes2andHalf.png>) 

In this experiment the robot moved in a simple spiral, placing an amount of pancakes at each square equivalent to the sum of the x, y, and z coordinates mod 8. It created an interesting procedural ridge structure, evocative of a sawblade or tooth whorl, that I decided to move forward with.

![A ridged pancake spiral](</images/blog images/Pancakes/Pancakes4.png>)

### Execution
I introduced a few more procedural variables to the process, such as the maximum number of pancakes the robot would place. It would build the spiral until it ran out of pancakes, so a flatter spiral also meant a wider one, leading to more variation in the final shapes of different spirals.

The robot would also turn early when it encountered an obstacle, allowing spirals to overlap themselves and bend around the surrounding landscape.

The first pancake spiral in the live server ended up being on flat ground, making for a very simple first example.
![A pancake spiral seen from far above](</images/blog images/Pancakes/Pancakes5.png>)

### Function Overview
The final bot would start at a home base and monitor its onboard fuel and pancake supplies. Once it was full, it would randomly select target coordinates. Initially this was random within a range, but that resulted in about half of the spirals appearing in the oceans. To make the output more interesting, I defined regions around landmasses, and had the bot select a random position from within one of those regions.

Once a location is selected, the bot flies straight upward until it reaches its cruising altitude of 200 blocks, flies to its destination coordinates, then flies straight downward until it detects a block beneath itself.

At this point it switches into spiral mode, executing a procedural pattern of moving, placing, and turning left until it has run out of pancakes to place, at which point it will ascend back to cruising altitude and return home to repeat the process.

### Code
Below is the Lua code that makes the system work.

This is the file `startup.lua`, which runs when the system first starts. It begins by checking for a redstone input on the left side of the bot. This was my way of bypassing the recovery programming when I had to manually retrieve the robot and place it back at home base.

The rest of this file is the recovery program. The bot knew its starting position, and would update its position and facing in a file every time it moved so that if the server crashed the bot would not become stranded in the sky somewhere. I made this change after the second time I had to manually track down the bot from the sparse position logs it had initially. Many of the changes I made over the span of this project were in the interest of keeping track of the bot.
```lua
if redstone.getInput("left") then
    return
end

if fs.exists("state.file") then
    local state = fs.open("state.file","r")
    local recoveryState = state.readLine()
    
    if recoveryState == nil
    then
	local modem = peripheral.find("modem") or error("No modem attached", 0)
	local broadcastChannel = 98
	while true
	do
	    modem.transmit(broadcastChannel, broadcastChannel, "RECOVERY PING: Error has occurred")
	    sleep(2)
	end
    end


    --Establish position and facing
    os.loadAPI("GoToCoords.lua")

    local X = tonumber(state.readLine())
    local Y = tonumber(state.readLine())
    local Z = tonumber(state.readLine())
    local facing = tonumber(state.readLine())

    print(X)
    print(Y)
    print(Z)
    print(facing)

    GoToCoords.Recover(X, Y, Z, facing)

    print(recoveryState)
                  
    local log = fs.open("interruptionEvents.file", "a")

    if recoveryState == "Outbound"
    then
	log.writeLine(os.date("%D") .. " " .. textutils.formatTime(os.time("local")) .. " | " .. string.format("[%d, %d, %d] Facing: %d, %s", X,Y,Z, facing, recoveryState))
	log.close()
        local GoalX = tonumber(state.readLine())
        local GoalZ = tonumber(state.readLine())
        shell.run("Pancakes", "Outbound", GoalX, GoalZ)
    elseif recoveryState == "Printing"
    then
	log.writeLine(os.date("%D") .. " " .. textutils.formatTime(os.time("local")) .. " | " .. string.format("[%d, %d, %d] Facing: %d, %s", X,Y,Z, facing, recoveryState))
	log.close()
        state.readLine()
        state.readLine()
        local counter = tonumber(state.readLine())
        local clockwise = state.readLine()
        local amplitude = tonumber(state.readLine())
        shell.run("Pancakes", "Printing", counter, clockwise, amplitude)
    elseif recoveryState == "Homebound"
    then
	log.writeLine(os.date("%D") .. " " .. textutils.formatTime(os.time("local")) .. " | " .. string.format("[%d, %d, %d] Facing: %d, %s", X,Y,Z, facing, recoveryState))
	log.close()
        shell.run("Pancakes", "Homebound")
    else
        shell.run("Pancakes")
    end
    
else
    print("No Recovery File Found")
end
```

Below is the movement code, `GoToCoords.lua`. The bot has no way of determining its location aside from remembering where it started and keeping track of its movements.
Aside from movement this file also contains the functions that would communicate the bot's position and state to my hand terminal, as well as the stuck recovery function `SpiralSearch`, which aimed to resolve situations where the robot would wander into a cave or under a dense tree canopy while placing its spiral.

The spiral search function didn't cover 100% of cases where the robot got stuck. If the robot got stuck in the high point of a ceiling it would need to be recovered manually. I considered having the bot record every movement so that it could retrace its steps if it got stuck, but that would be an imperfect solution because the bot was capable of closing routes off by placing pancakes, and spiral search alone made it rare that the robot needed to be manually retrieved anyway.

```lua
print("Going Now")

-- Facing: 1 = -Z, 2 = +X, 3 = +Z, 4 = -X

local args = {...}

local HomeX = 253
local HomeZ = 163
local HomeY = 30

local X = HomeX
local Z = HomeZ
local Y = HomeY

local facing = 3

local GoalX
local GoalZ

currentPhase = "test"
counter = 0
clockwise = true
amplitude = 8

modem = peripheral.find("modem") or error("No modem attached", 0)
local broadcastChannel = 98

function SetPhase(inPhase)
    currentPhase = inPhase
end

function SetCounter(inCounter, inClockwise, inAmplitude)
    counter = inCounter
    clockwise = inClockwise
    amplitude = inAmplitude
end

function Recover(reX, reY, reZ, reFacing)
    X = reX
    Y = reY
    Z = reZ
    facing = reFacing
end

local function SaveState()
    local state = fs.open("state.file", "w")
    state.writeLine(currentPhase)
    state.writeLine(X)
    state.writeLine(Y)
    state.writeLine(Z)
    state.writeLine(facing)
    state.writeLine(GoalX)
    state.writeLine(GoalZ)
    state.writeLine(counter)
    state.writeLine(clockwise)
    state.writeLine(amplitude)
    state.close()
    return
end

function TurnLeft()
    turtle.turnLeft()
    facing = facing - 1
    if facing == 0 then
        facing = 4
    end
    SaveState()
    return
end

function TurnRight()
    turtle.turnRight()
    facing = facing + 1
    if facing == 5 then
        facing = 1
    end
    SaveState()
    return
end

function FaceNorth()
    if facing == 1 then
        return
    elseif facing == 2 then
        TurnLeft()
        return
    elseif facing == 3 then
        TurnLeft()
        TurnLeft()
        return
    else
        TurnRight()
        return
    end
end

function FaceEast()
    if facing == 2 then
        return
    elseif facing == 3 then
        TurnLeft()
        return
    elseif facing == 4 then
        TurnLeft()
        TurnLeft()
        return
    else
        TurnRight()
        return
    end
end

function FaceSouth()
    if facing == 3 then
        return
    elseif facing == 4 then
        TurnLeft()
        return
    elseif facing == 1 then
        TurnLeft()
        TurnLeft()
        return
    else
        TurnRight()
        return
    end
end

function FaceWest()
    if facing == 4 then
        return
    elseif facing == 1 then
        TurnLeft()
        return
    elseif facing == 2 then
        TurnLeft()
        TurnLeft()
        return
    else
        TurnRight()
        return
    end
end

local function OutOfFuel()
    while true do
        modem.transmit(broadcastChannel, broadcastChannel, "OUT OF FUEL: " .. X .. ", " .. Y .. ", " .. Z)
        sleep(10)
    end
    return
end

local function AtHome()
    return (X == HomeX) and (Z == HomeZ)
end

function GoTo(inGoalX, inGoalZ)
    GoalX = inGoalX
    GoalZ = inGoalZ

    if X ~= GoalX or Z ~= GoalZ then
	
	if AtHome()
	then
	    modem.transmit(broadcastChannel, broadcastChannel, "Open")
	end

        while Y < 200 do
            if turtle.getFuelLevel() == 0 then
                OutOfFuel()
            end
            if not MoveUp() then
                SpiralSearch()
            end
        end

	if AtHome()
	then
	    modem.transmit(broadcastChannel, broadcastChannel, "Close")
	end

        if GoalX > X then
            while X < GoalX do
                if turtle.getFuelLevel() == 0 then
                    OutOfFuel()
                end
                if not MoveEast() then
                    MoveUp()
                end
            end
        elseif GoalX < X then
            while X > GoalX do
                if turtle.getFuelLevel() == 0 then
                    OutOfFuel()
                end

                if not MoveWest() then
                    MoveUp()
                end
            end
        end

        if GoalZ > Z then
            while Z < GoalZ do
                if turtle.getFuelLevel() == 0 then
                    OutOfFuel()
                end
                if not MoveSouth() then
                    MoveUp()
                end
            end
        elseif GoalZ < Z then
            while Z > GoalZ do
                if turtle.getFuelLevel() == 0 then
                    OutOfFuel()
                end
                if not MoveNorth() then
                    MoveUp()
                end
            end
        end

	if AtHome()
	then
	    modem.transmit(broadcastChannel, broadcastChannel, "Open")
	end

        while true do
            if turtle.getFuelLevel() == 0 then
                OutOfFuel()
                return
            end

            if not MoveDown() then
                break
            end

        end

	if AtHome()
	then
	    modem.transmit(broadcastChannel, broadcastChannel, "Close")
	end

        return
    end
end

function SpiralSearch()
    local escapeCounter = 1
    while turtle.detectUp() do
        for i = 0, escapeCounter do
            if not MoveForward() then
		--TurnRight()
		--TurnRight()

                break
            elseif not turtle.detectUp() then
                return
            end
        end
        TurnRight()
        for i = 0, escapeCounter do
            if not MoveForward() then
		--TurnRight()
		--TurnRight()
                break
            elseif not turtle.detectUp() then
                return
            end
        end
        escapeCounter = escapeCounter + 1
        TurnRight()
    end
end

function MoveNorth()
    FaceNorth()
    return MoveForward()
end

function MoveEast()
    FaceEast()
    return MoveForward()
end

function MoveSouth()
    FaceSouth()
    return MoveForward()
end

function MoveWest()
    FaceWest()
    return MoveForward()
end

function MoveForward()
    modem.transmit(broadcastChannel, broadcastChannel, "Current Position: " .. X .. ", " .. Y .. ", " .. Z)
    if facing == 1 then
        if turtle.forward() then
            Z = Z - 1
            SaveState()
            return true
        else
            return false
        end
    elseif facing == 2 then
        if turtle.forward() then
            X = X + 1
            SaveState()
            return true
        else
            return false
        end
    elseif facing == 3 then
        if turtle.forward() then
            Z = Z + 1
            SaveState()
            return true
        else
            return false
        end
    else
        if turtle.forward() then
            X = X - 1
            SaveState()
            return true
        else
            return false
        end
    end
end

function MoveUp()
    modem.transmit(broadcastChannel, broadcastChannel, "Current Position: " .. X .. ", " .. Y .. ", " .. Z)
    if turtle.up() then
        Y = Y + 1
        SaveState()
        return true
    else
        return false
    end
end

function MoveDown()
    modem.transmit(broadcastChannel, broadcastChannel, "Current Position: " .. X .. ", " .. Y .. ", " .. Z)
    if turtle.down() then
        Y = Y - 1
        SaveState()
        return true
    else
        return false
    end
end

function IsLoaded()
    return true
end

function GetX()
    return X
end

function GetY()
    return Y
end

function GetZ()
    return Z
end

function GetHomeX()
    return HomeX
end

function GetHomeY()
    return HomeY
end

function GetHomeZ()
    return HomeZ
end

function GetFacing()
    return facing
end

--[[
if args[1] == "Recovery" then
    for i,v in ipairs(args) do print(i .. " " .. v) end
    X = tonumber(args[2])
    Y = tonumber(args[3])
    Z = tonumber(args[4])
    facing = tonumber(args[5])
    local GoalX = tonumber(args[6])
    local GoalZ = tonumber(args[7])
    
    print(X)
    print(Y)
    print(Z)
    print(facing)
    print(GoalX)
    print(GoalZ)
    sleep(10)
    GoTo(GoalX, GoalZ)
end
--]]
function GoHome()
    GoTo(HomeX, HomeZ)
    FaceSouth()
end
```