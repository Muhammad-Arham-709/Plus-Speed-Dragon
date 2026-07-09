--[[
	PlateEffects

	Shared visual-feedback helpers for any touchable plate (ObbyPlates,
	DragonPlates). Server-side only calls these, but it lives in Shared so
	client code could reuse the same tuning later if you build real UI/FX.
]]

local TweenService = game:GetService("TweenService")

local PlateEffects = {}

-- Quick color+size pulse, used every time a plate is touched (Win awarded,
-- or a Dragon plate that's already owned gets re-touched).
function PlateEffects.FlashPlate(plate: BasePart, flashColor: Color3?)
	flashColor = flashColor or Color3.new(1, 1, 1)

	local originalColor = plate:GetAttribute("BaseColor")
	if not originalColor then
		originalColor = plate.Color
		plate:SetAttribute("BaseColor", originalColor)
	end
	local originalSize = plate:GetAttribute("BaseSize")
	if not originalSize then
		originalSize = plate.Size
		plate:SetAttribute("BaseSize", originalSize)
	end

	local upTween = TweenService:Create(
		plate,
		TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Color = flashColor, Size = originalSize * 1.15 }
	)
	upTween:Play()

	upTween.Completed:Connect(function()
		TweenService:Create(
			plate,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Color = originalColor, Size = originalSize }
		):Play()
	end)
end

-- One-shot particle burst. Expects a ParticleEmitter child named "TouchEffect".
function PlateEffects.BurstParticles(plate: BasePart, count: number?)
	local emitter = plate:FindFirstChild("TouchEffect")
	if emitter and emitter:IsA("ParticleEmitter") then
		emitter:Emit(count or 25)
	end
end

-- Permanent visual change for a Dragon plate once claimed: brighter color,
-- a soft glow light, and a faint constant sparkle so it visibly reads as
-- "owned" from a distance, forever.
function PlateEffects.PermanentUnlockGlow(plate: BasePart, glowColor: Color3)
	plate.Color = glowColor
	plate:SetAttribute("BaseColor", glowColor)

	local light = plate:FindFirstChildOfClass("PointLight")
	if not light then
		light = Instance.new("PointLight")
		light.Parent = plate
	end
	light.Color = glowColor
	light.Brightness = 2
	light.Range = 12

	local emitter = plate:FindFirstChild("TouchEffect")
	if emitter and emitter:IsA("ParticleEmitter") then
		emitter.Rate = 4 -- faint constant sparkle once owned
	end
end

return PlateEffects