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

