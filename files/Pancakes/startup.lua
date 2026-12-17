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
