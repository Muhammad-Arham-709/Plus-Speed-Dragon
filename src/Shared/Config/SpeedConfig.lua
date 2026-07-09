-- Shared/Config/SpeedConfig.lua
local SpeedConfig = {}

-- How much StatSpeed is gained per stud walked (before multipliers)
SpeedConfig.SPEED_PER_STUD = 0.1

-- Minimum distance (studs) the player must move in a frame before we count
-- it. Filters out physics jitter while standing still.
SpeedConfig.MIN_DELTA_THRESHOLD = 0.05

-- Level thresholds: key = Level, value = StatSpeed required to reach it.
-- Level 1 is the starting level (0 StatSpeed required).
SpeedConfig.LEVEL_THRESHOLDS = {
	[1] = 0,
	[2] = 50,
	[3] = 150,
	[4] = 350,
	[5] = 700,
	[6] = 1300,
	[7] = 2300,
	[8] = 4000,
	[9] = 7000,
	[10] = 12000,
}

-- Base WalkSpeed every player starts with at Level 1
SpeedConfig.BASE_WALKSPEED = 16

-- How much WalkSpeed is added per Level gained above Level 1
SpeedConfig.WALKSPEED_PER_LEVEL = 2

-- Hard cap so WalkSpeed from Level alone can't spiral out of control.
-- Rebirth/Dragon multipliers are applied ON TOP of this, uncapped.
SpeedConfig.MAX_LEVEL_WALKSPEED = SpeedConfig.BASE_WALKSPEED + (SpeedConfig.WALKSPEED_PER_LEVEL * 40)

return SpeedConfig
