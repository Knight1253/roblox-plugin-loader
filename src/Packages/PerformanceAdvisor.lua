local PerformanceAdvisor = {}

local YIELD_INTERVAL = 500

function PerformanceAdvisor.Analyze(root)
    if typeof(root) ~= "Instance" then
        error("Performance scan requires an Instance root.")
    end

    local metrics = {
        instanceCount = 0,
        partCount = 0,
        unanchoredPartCount = 0,
        collidablePartCount = 0,
        scriptCount = 0,
        particleEmitterCount = 0,
        particleRate = 0,
        lightCount = 0,
        shadowCastingLightCount = 0,
    }

    local pending = { root }
    while #pending > 0 do
        local instance = table.remove(pending)
        metrics.instanceCount += 1

        if instance:IsA("BasePart") then
            metrics.partCount += 1
            if not instance.Anchored then
                metrics.unanchoredPartCount += 1
            end
            if instance.CanCollide then
                metrics.collidablePartCount += 1
            end
        end

        if instance:IsA("Script") or instance:IsA("LocalScript") then
            metrics.scriptCount += 1
        elseif instance:IsA("ParticleEmitter") then
            metrics.particleEmitterCount += 1
            if instance.Enabled then
                metrics.particleRate += instance.Rate
            end
        elseif instance:IsA("Light") then
            metrics.lightCount += 1
            if instance.Enabled and instance.Shadows then
                metrics.shadowCastingLightCount += 1
            end
        end

        for _, child in ipairs(instance:GetChildren()) do
            table.insert(pending, child)
        end
        if metrics.instanceCount % YIELD_INTERVAL == 0 then
            task.wait()
        end
    end

    local recommendations = {}
    if metrics.partCount >= 2000 then
        table.insert(
            recommendations,
            "Large part count: consider simplifying static geometry and testing with streaming enabled."
        )
    end
    if metrics.unanchoredPartCount >= 100 then
        table.insert(
            recommendations,
            "Many unanchored parts: anchor static objects and group moving assemblies where appropriate."
        )
    end
    if metrics.collidablePartCount >= 1000 then
        table.insert(
            recommendations,
            "Many collidable parts: review decorative geometry and disable collision only where gameplay allows."
        )
    end
    if metrics.particleEmitterCount >= 40 or metrics.particleRate >= 2500 then
        table.insert(
            recommendations,
            "Review particle emitters and emission rates, especially effects active at the same time."
        )
    end
    if metrics.shadowCastingLightCount >= 30 or metrics.lightCount >= 100 then
        table.insert(
            recommendations,
            "Review light count and shadow settings; profile visual changes on target devices."
        )
    end
    if metrics.scriptCount >= 150 then
        table.insert(
            recommendations,
            "Many scripts found: use Studio's Script Profiler to locate costly work before refactoring."
        )
    end
    if #recommendations == 0 then
        table.insert(
            recommendations,
            "No obvious high-cost patterns found. Use Studio's MicroProfiler during play tests for runtime hotspots."
        )
    end

    return {
        metrics = metrics,
        recommendations = recommendations,
    }
end

return PerformanceAdvisor
