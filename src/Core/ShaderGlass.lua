local Util = require("Core.Util")

local ShaderGlass = {}
ShaderGlass.__index = ShaderGlass

local VERTEX = [[
struct VSOut
{
    float4 position : SV_POSITION;
    float2 uv : TEXCOORD0;
};

VSOut main(uint id : SV_VertexID)
{
    VSOut output;

    float2 positions[3] = {
        float2(-1.0, -1.0),
        float2(-1.0, 3.0),
        float2(3.0, -1.0)
    };

    float2 coordinates[3] = {
        float2(0.0, 1.0),
        float2(0.0, -1.0),
        float2(2.0, 1.0)
    };

    output.position = float4(positions[id], 0.0, 1.0);
    output.uv = coordinates[id];
    return output;
}
]]

local PIXEL = [[
Texture2D SceneTexture : register(t0);
SamplerState SceneSampler : register(s0);

float4 main(float4 position : SV_POSITION, float2 uv : TEXCOORD0) : SV_TARGET
{
    float4 source = SceneTexture.Sample(SceneSampler, uv);
    float3 tint = float3(0.025, 0.035, 0.065);
    float3 glassColor = lerp(source.rgb, tint, 0.24);
    return float4(glassColor, 0.28);
}
]]

function ShaderGlass.new(window)
    return setmetatable({
        Window = window,
        Object = nil,
        Enabled = false,
        Available = type(Drawing) == "table" and type(Drawing.new) == "function",
        LastError = nil,
        ExplicitOptIn = window.Config.EnableShaderGlass == true,
    }, ShaderGlass)
end

function ShaderGlass:Create()
    if not self.ExplicitOptIn then
        return false, "The experimental shader path is disabled by default."
    end

    if not self.Available then
        return false, "Potassium Drawing Shader is unavailable."
    end

    if self.Object then return true end

    local ok, shader = pcall(Drawing.new, "Shader")
    if not ok or not shader then
        self.LastError = tostring(shader)
        return false, self.LastError
    end

    local gui = self.Window.Root
    local position = gui.AbsolutePosition
    local size = gui.AbsoluteSize

    local created, errorMessage = pcall(function()
        shader.Vertex = VERTEX
        shader.Pixel = PIXEL
        shader.Position = Vector2.new(position.X, position.Y)
        shader.Size = Vector2.new(size.X, size.Y)
        shader.Visible = false
        shader:Create()
    end)

    if not created then
        pcall(function()
            if type(shader.Destroy) == "function" then shader:Destroy() else shader:Remove() end
        end)
        self.LastError = tostring(errorMessage)
        return false, self.LastError
    end

    self.Object = shader
    return true
end

function ShaderGlass:SetEnabled(enabled)
    if enabled then
        local ok = self:Create()
        if not ok then return false end
        pcall(function() self.Object.Visible = true end)
        self.Enabled = true
        return true
    end

    self.Enabled = false
    if self.Object then pcall(function() self.Object.Visible = false end) end
    return true
end

function ShaderGlass:Update()
    if not self.Enabled or not self.Object or not self.Window.Root then return end
    local position = self.Window.Root.AbsolutePosition
    local size = self.Window.Root.AbsoluteSize

    pcall(function()
        self.Object.Position = Vector2.new(position.X, position.Y)
        self.Object.Size = Vector2.new(size.X, size.Y)
    end)
end

function ShaderGlass:Destroy()
    if self.Object then
        pcall(function()
            if type(self.Object.Destroy) == "function" then
                self.Object:Destroy()
            else
                self.Object:Remove()
            end
        end)
    end
    self.Object = nil
    self.Enabled = false
end

return ShaderGlass
