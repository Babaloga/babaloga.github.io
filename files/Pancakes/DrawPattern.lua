local args = {...}

if not pcall(GoToCoords.IsLoaded)
then
    os.loadAPI("GoToCoords.lua")
end

local counter = 1
local clockwise = true
local amplitude = 8
turtle.select(1)

if args[1] then
    counter = tonumber(args[1])
    clockwise = args[2] == "true"
    amplitude = tonumber(args[3])
end

local function SavePrintingState()
    local state = fs.open("state.file", "w")
    state.writeLine("Printing")
    state.writeLine(GoToCoords.GetX())
    state.writeLine(GoToCoords.GetY())
    state.writeLine(GoToCoords.GetZ())
    state.writeLine(GoToCoords.GetFacing())
    state.writeLine(counter)
    state.writeLine(clockwise)
    state.writeLine(amplitude)
    state.close()
end

local sum = GoToCoords.GetX() + GoToCoords.GetY() + GoToCoords.GetZ()
clockwise = (sum % 2) == 0
amplitude = 4 + (sum % 13)

local posLog = {}
local stuckCheck = {}

while true 
do
    GoToCoords.SetCounter(counter, clockwise, amplitude)
    for i=0,counter
    do
        if not GoToCoords.MoveForward() 
        then
            if not GoToCoords.MoveUp()
	    then
		if turtle.detectDown()
		then
		    break
		end
	    end
            GoToCoords.MoveForward()
        end
	
	local blockKey = tostring(GoToCoords.GetX()) .. tostring(GoToCoords.GetY()) .. tostring(GoToCoords.GetZ())
	if posLog[blockKey]
	then
		if stuckCheck[blockKey]
		then
			--stuck
			clockwise = not clockwise
			stuckCheck = {}
		else
			stuckCheck[blockKey] = true
		end
	else
		posLog[blockKey] = true
		stuckCheck = {}
	end

        sum = GoToCoords.GetX() + GoToCoords.GetZ()
	
	local stack = math.abs(sum) % amplitude
	
	if stack == (amplitude - 1)
	then
		stack = stack + 1
	end
        
	for j=0,stack
        do
            if turtle.getItemCount(turtle.getSelectedSlot()) < 1 
            then
                if turtle.getSelectedSlot() == 16
                then
                    print("Pancakes Depleted")
                    return
                end
                turtle.select(turtle.getSelectedSlot() + 1)
            end
            if not turtle.placeDown() 
            then
                if turtle.detectDown() 
                then
                    GoToCoords.MoveUp()
                    if turtle.placeDown()
		    then
			stuckCheck = {}
		    end               
                else
                    GoToCoords.MoveDown()
                    if turtle.placeDown()
		    then
			stuckCheck = {}
		    end
                end
            else
		stuckCheck = {}
	    end
        end
    end
    if clockwise
    then
        GoToCoords.TurnRight()
    else
        GoToCoords.TurnLeft()      
    end
    counter = counter + 1
 end
    
