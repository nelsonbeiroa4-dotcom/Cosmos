local Util = require("Core.Util")

local Icon = {}
Icon.__index = Icon

local function p(...)
    return {...}
end

local function c(x, y, radius, filled)
    return {x, y, radius, filled == true}
end

local function closePath(points)
    local result = {}
    for index, value in ipairs(points) do result[index] = value end
    if #result >= 4 then
        table.insert(result, result[1])
        table.insert(result, result[2])
    end
    return result
end

local function gear()
    local result = {}
    for index = 0, 15 do
        local angle = math.pi * 2 * index / 16 - math.pi / 2
        local radius = index % 2 == 0 and 10 or 8.3
        table.insert(result, 12 + math.cos(angle) * radius)
        table.insert(result, 12 + math.sin(angle) * radius)
    end
    return closePath(result)
end

local Definitions = {
    orbit = {
        Paths = {
            p(2, 12, 4, 8, 8, 5, 12, 4, 16, 5, 20, 8, 22, 12, 20, 16, 16, 19, 12, 20, 8, 19, 4, 16, 2, 12),
            p(5, 5, 9, 8, 12, 12, 15, 16, 19, 19),
            p(19, 5, 15, 8, 12, 12, 9, 16, 5, 19),
            p(12, 2, 12, 6),
        },
        Circles = {c(12, 12, 2, true)},
    },
    users = {
        Paths = {
            p(5, 19, 5, 17, 7, 14, 10, 14, 12, 16, 12, 19),
            p(12, 16, 14, 14, 17, 14, 19, 17, 19, 19),
            p(2, 18, 2, 16, 4, 14, 6, 13),
            p(18, 13, 20, 14, 22, 16, 22, 18),
        },
        Circles = {c(8.5, 7.5, 3.2), c(16.2, 8.4, 2.5)},
    },
    ["users-round"] = {
        Paths = {
            p(3, 20, 4, 17, 7, 15, 12, 14, 17, 15, 20, 17, 21, 20),
        },
        Circles = {c(12, 8, 4.2)},
    },
    settings = {
        Paths = {gear()},
        Circles = {c(12, 12, 3.2)},
    },
    images = {
        Paths = {
            p(4, 4, 20, 4, 20, 20, 4, 20, 4, 4),
            p(4, 17, 9, 12, 12, 15, 15, 11, 20, 16),
        },
        Circles = {c(15.8, 8, 1.5, true)},
    },
    image = {
        Paths = {
            p(3, 4, 21, 4, 21, 20, 3, 20, 3, 4),
            p(3, 17, 8, 12, 11, 15, 15, 10, 21, 16),
        },
        Circles = {c(15.8, 8, 1.6)},
    },
    flag = {
        Paths = {
            p(5, 21, 5, 3),
            p(5, 4, 18, 4, 16, 8, 19, 12, 5, 12),
        },
    },
    ["circle-help"] = {
        Paths = {
            p(9, 9, 9.5, 7, 11, 6, 13, 6, 15, 7.5, 15, 9.5, 13, 11.5, 12, 13, 12, 14),
        },
        Circles = {c(12, 12, 9.5), c(12, 18, 0.8, true)},
    },
    help = {
        Paths = {
            p(9, 9, 9.5, 7, 11, 6, 13, 6, 15, 7.5, 15, 9.5, 13, 11.5, 12, 13, 12, 14),
        },
        Circles = {c(12, 12, 9.5), c(12, 18, 0.8, true)},
    },
    house = {
        Paths = {
            p(3, 11, 12, 4, 21, 11),
            p(5, 10, 5, 20, 19, 20, 19, 10),
            p(10, 20, 10, 14, 14, 14, 14, 20),
        },
    },
    home = {
        Paths = {
            p(3, 11, 12, 4, 21, 11),
            p(5, 10, 5, 20, 19, 20, 19, 10),
            p(10, 20, 10, 14, 14, 14, 14, 20),
        },
    },
    ["gamepad-2"] = {
        Paths = {
            p(6, 8, 18, 8, 20, 10, 21, 16, 20, 18, 18, 18, 15, 15, 9, 15, 6, 18, 4, 18, 3, 16, 4, 10, 6, 8),
            p(7, 10, 7, 14),
            p(5, 12, 9, 12),
        },
        Circles = {c(16, 11, 0.8, true), c(18.5, 13, 0.8, true)},
    },
    search = {
        Paths = {p(15, 15, 21, 21)},
        Circles = {c(10, 10, 6.5)},
    },
    bell = {
        Paths = {
            p(5, 17, 6, 15, 6, 10, 7, 7, 9, 5, 12, 4, 15, 5, 17, 8, 18, 12, 18, 15, 20, 17, 5, 17),
            p(10, 20, 11, 21, 13, 21, 14, 20),
        },
    },
    ["message-square"] = {
        Paths = {
            p(4, 4, 20, 4, 20, 17, 10, 17, 5, 21, 5, 17, 4, 17, 4, 4),
            p(8, 9, 16, 9),
            p(8, 13, 14, 13),
        },
    },
    ["message-circle"] = {
        Paths = {
            p(20, 11, 19, 15, 16, 18, 12, 19, 8, 18, 5, 15, 4, 11, 5, 7, 8, 5, 12, 4, 16, 5, 19, 8, 20, 11),
            p(8, 18, 5, 21, 5, 16),
        },
    },
    discord = {
        Paths = {
            p(6, 6, 9, 5, 10, 7, 14, 7, 15, 5, 18, 6, 20, 9, 21, 16, 17, 19, 15, 17),
            p(6, 6, 4, 9, 3, 16, 7, 19, 9, 17),
            p(8, 16, 10, 17, 14, 17, 16, 16),
        },
        Circles = {c(9, 12, 1, true), c(15, 12, 1, true)},
    },
    menu = {
        Paths = {p(3, 6, 21, 6), p(3, 12, 21, 12), p(3, 18, 21, 18)},
    },
    ["mic-off"] = {
        Paths = {
            p(9, 9, 9, 12, 10, 14, 12, 15, 14, 14, 15, 12, 15, 10),
            p(12, 15, 12, 20),
            p(8, 20, 16, 20),
            p(5, 5, 19, 19),
            p(12, 3, 14, 4, 15, 6),
        },
    },
    minus = {Paths = {p(5, 12, 19, 12)}},
    plus = {Paths = {p(12, 5, 12, 19), p(5, 12, 19, 12)}},
    x = {Paths = {p(6, 6, 18, 18), p(18, 6, 6, 18)}},
    maximize = {
        Paths = {
            p(4, 9, 4, 4, 9, 4),
            p(15, 4, 20, 4, 20, 9),
            p(20, 15, 20, 20, 15, 20),
            p(9, 20, 4, 20, 4, 15),
        },
    },
    ["chevron-down"] = {Paths = {p(6, 9, 12, 15, 18, 9)}},
    ["chevron-right"] = {Paths = {p(9, 6, 15, 12, 9, 18)}},
    ["chevron-left"] = {Paths = {p(15, 6, 9, 12, 15, 18)}},
    play = {Paths = {p(8, 5, 18, 12, 8, 19, 8, 5)}},
    check = {Paths = {p(4, 12, 9, 17, 20, 6)}},
    ["external-link"] = {
        Paths = {
            p(13, 5, 20, 5, 20, 12),
            p(20, 5, 11, 14),
            p(17, 13, 17, 19, 5, 19, 5, 7, 11, 7),
        },
    },
    link = {
        Paths = {
            p(10, 13, 14, 9),
            p(8, 16, 6, 18, 3, 18, 2, 17, 2, 14, 4, 12, 7, 9, 10, 9),
            p(14, 8, 16, 6, 19, 6, 21, 8, 21, 11, 18, 14, 15, 14),
        },
    },
    activity = {Paths = {p(2, 12, 7, 12, 9, 6, 12, 18, 15, 9, 17, 12, 22, 12)}},
    palette = {
        Paths = {p(12, 3, 5, 6, 3, 12, 5, 18, 11, 21, 17, 20, 20, 17, 19, 14, 16, 14, 14, 12, 15, 9, 20, 9, 18, 5, 12, 3)},
        Circles = {c(8, 9, 1, true), c(13, 7, 1, true), c(8, 14, 1, true), c(13, 17, 1, true)},
    },
    ["key-round"] = {Paths = {p(14, 10, 21, 10, 21, 13, 18, 13, 18, 16, 15, 16, 15, 13)}, Circles = {c(8, 10, 5)}},
    monitor = {
        Paths = {p(3, 4, 21, 4, 21, 17, 3, 17, 3, 4), p(8, 21, 16, 21), p(12, 17, 12, 21)},
    },
    ["layout-grid"] = {
        Paths = {
            p(3, 3, 10, 3, 10, 10, 3, 10, 3, 3),
            p(14, 3, 21, 3, 21, 10, 14, 10, 14, 3),
            p(3, 14, 10, 14, 10, 21, 3, 21, 3, 14),
            p(14, 14, 21, 14, 21, 21, 14, 21, 14, 14),
        },
    },
    shield = {Paths = {p(12, 3, 20, 6, 19, 13, 16, 18, 12, 21, 8, 18, 5, 13, 4, 6, 12, 3)}},
    ["shield-check"] = {
        Paths = {
            p(12, 3, 20, 6, 19, 13, 16, 18, 12, 21, 8, 18, 5, 13, 4, 6, 12, 3),
            p(8, 12, 11, 15, 16, 9),
        },
    },
    sparkles = {
        Paths = {
            p(12, 2, 13, 8, 18, 10, 13, 12, 12, 18, 10, 12, 5, 10, 10, 8, 12, 2),
            p(19, 15, 20, 18, 22, 19, 20, 20, 19, 23, 18, 20, 16, 19, 18, 18, 19, 15),
        },
    },
    sun = {
        Paths = {
            p(12, 1, 12, 4), p(12, 20, 12, 23), p(1, 12, 4, 12), p(20, 12, 23, 12),
            p(4, 4, 6, 6), p(18, 18, 20, 20), p(4, 20, 6, 18), p(18, 6, 20, 4),
        },
        Circles = {c(12, 12, 5)},
    },
    moon = {Paths = {p(20, 15, 18, 19, 14, 21, 9, 20, 5, 17, 3, 12, 4, 7, 8, 4, 13, 3, 10, 7, 10, 12, 13, 16, 17, 17, 20, 15)}},
    ["sliders-horizontal"] = {
        Paths = {p(3, 6, 21, 6), p(3, 12, 21, 12), p(3, 18, 21, 18)},
        Circles = {c(8, 6, 2.3), c(15, 12, 2.3), c(10, 18, 2.3)},
    },
    ["user-round"] = {Paths = {p(4, 20, 5, 17, 8, 15, 12, 14, 16, 15, 19, 17, 20, 20)}, Circles = {c(12, 8, 4)}},
    clock = {Paths = {p(12, 6, 12, 12, 16, 14)}, Circles = {c(12, 12, 9)}},
    ["circle-check"] = {Paths = {p(7, 12, 10, 15, 17, 8)}, Circles = {c(12, 12, 9)}},
    ["arrow-right"] = {Paths = {p(4, 12, 20, 12), p(14, 6, 20, 12, 14, 18)}},
    ["arrow-up-right"] = {Paths = {p(7, 17, 17, 7), p(8, 7, 17, 7, 17, 16)}},
    ["map-pin"] = {
        Paths = {
            p(19, 10, 19, 11, 18, 14, 15, 18, 12, 21, 9, 18, 6, 14, 5, 11, 5, 10),
        },
        Circles = {c(12, 10, 7), c(12, 10, 2, true)},
    },
    ["pin"] = {
        Paths = {
            p(19, 10, 19, 11, 18, 14, 15, 18, 12, 21, 9, 18, 6, 14, 5, 11, 5, 10),
        },
        Circles = {c(12, 10, 7), c(12, 10, 2)},
    },

    lock = {
        Paths = {p(5, 10, 19, 10, 19, 21, 5, 21, 5, 10), p(8, 10, 8, 7, 9, 4, 12, 3, 15, 4, 16, 7, 16, 10)},
    },
    eye = {
        Paths = {p(2, 12, 5, 8, 8, 6, 12, 5, 16, 6, 19, 8, 22, 12), p(2, 12, 5, 16, 8, 18, 12, 19, 16, 18, 19, 16, 22, 12)},
        Circles = {c(12, 12, 3)},
    },
    refresh = {
        Paths = {
            p(20, 8, 20, 4, 16, 4), p(20, 4, 15, 9),
            p(4, 16, 4, 20, 8, 20), p(4, 20, 9, 15),
            p(5, 9, 8, 5, 12, 4, 16, 5), p(19, 15, 16, 19, 12, 20, 8, 19),
        },
    },
    trash = {
        Paths = {
            p(4, 7, 20, 7), p(9, 7, 9, 4, 15, 4, 15, 7),
            p(6, 7, 7, 21, 17, 21, 18, 7), p(10, 10, 10, 18), p(14, 10, 14, 18),
        },
    },
    copy = {Paths = {p(8, 8, 19, 8, 19, 20, 8, 20, 8, 8), p(5, 15, 3, 15, 3, 4, 14, 4, 14, 6)}},
    ["book-open"] = {
        Paths = {p(12, 6, 8, 4, 3, 5, 3, 19, 8, 18, 12, 20, 12, 6), p(12, 6, 16, 4, 21, 5, 21, 19, 16, 18, 12, 20, 12, 6)},
    },
    code = {Paths = {p(8, 6, 3, 12, 8, 18), p(16, 6, 21, 12, 16, 18), p(14, 4, 10, 20)}},
    folder = {Paths = {p(3, 6, 9, 6, 11, 8, 21, 8, 21, 19, 3, 19, 3, 6)}},
    camera = {Paths = {p(3, 8, 7, 8, 9, 5, 15, 5, 17, 8, 21, 8, 21, 19, 3, 19, 3, 8)}, Circles = {c(12, 13, 3.5)}},
    globe = {Paths = {p(3, 12, 21, 12), p(12, 3, 12, 21), p(5, 7, 9, 9, 15, 9, 19, 7), p(5, 17, 9, 15, 15, 15, 19, 17)}, Circles = {c(12, 12, 9)}},
    filter = {Paths = {p(3, 5, 21, 5, 14, 12, 14, 19, 10, 21, 10, 12, 3, 5)}},
    ["message-circle-question"] = {
        Paths = {
            p(20, 11, 19, 15, 16, 18, 12, 19, 8, 18, 5, 15, 4, 11, 5, 7, 8, 5, 12, 4, 16, 5, 19, 8, 20, 11),
            p(8, 18, 5, 21, 5, 16),
            p(10, 9, 11, 7, 13, 8, 14, 9, 12, 11, 12, 12),
        },
        Circles = {c(12, 15.5, 0.7, true)},
    },
    ["alert-circle"] = {Paths = {p(12, 7, 12, 13), p(12, 17, 12, 17)}, Circles = {c(12, 12, 9)}},
    info = {Paths = {p(12, 11, 12, 17)}, Circles = {c(12, 12, 9), c(12, 7, 0.8, true)}},
    save = {Paths = {p(4, 3, 18, 3, 21, 6, 21, 20, 3, 20, 3, 3, 4, 3), p(7, 3, 7, 9, 17, 9, 17, 3), p(7, 20, 7, 14, 17, 14, 17, 20)}},
    keyboard = {Paths = {p(2, 6, 22, 6, 22, 18, 2, 18, 2, 6), p(6, 10, 6, 10), p(10, 10, 10, 10), p(14, 10, 14, 10), p(18, 10, 18, 10), p(6, 14, 18, 14)}},
    heart = {Paths = {p(12, 20, 4, 13, 3, 8, 6, 5, 10, 5, 12, 8, 14, 5, 18, 5, 21, 8, 20, 13, 12, 20)}},
    star = {Paths = {p(12, 2, 15, 9, 22, 9, 16, 14, 18, 21, 12, 17, 6, 21, 8, 14, 2, 9, 9, 9, 12, 2)}},
    more = {Circles = {c(5, 12, 1.2, true), c(12, 12, 1.2, true), c(19, 12, 1.2, true)}},
}

local function makeLine(parent, x1, y1, x2, y2, size, color, thickness, zIndex)
    local scale = size / 24
    local startX, startY = x1 * scale, y1 * scale
    local endX, endY = x2 * scale, y2 * scale
    local dx, dy = endX - startX, endY - startY
    local length = math.sqrt(dx * dx + dy * dy)
    local angle = math.deg(math.atan2(dy, dx))

    local line = Util.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset((startX + endX) / 2, (startY + endY) / 2),
        Size = UDim2.fromOffset(length, thickness),
        Rotation = angle,
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = zIndex,
    }, parent)

    Util.Corner(line, thickness)
    return line
end

local function makeCircle(parent, cx, cy, radius, size, color, thickness, filled, zIndex)
    local scale = size / 24
    local diameter = radius * 2 * scale

    local frame = Util.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(cx * scale, cy * scale),
        Size = UDim2.fromOffset(diameter, diameter),
        BackgroundColor3 = color,
        BackgroundTransparency = filled and 0 or 1,
        BorderSizePixel = 0,
        ZIndex = zIndex,
    }, parent)

    Util.Corner(frame, diameter / 2)
    if not filled then Util.Stroke(frame, color, 0, thickness) end
    return frame
end

function Icon.new()
    return setmetatable({Definitions = Definitions}, Icon)
end

function Icon:Create(parent, name, size, color, options)
    local config = options or {}
    local dimension = size or 18
    local tint = color or Color3.fromRGB(220, 228, 241)
    local zIndex = config.ZIndex or 3

    local frame = Util.Create("Frame", {
        Name = "CosmosIcon_" .. tostring(name),
        Position = config.Position or UDim2.new(),
        AnchorPoint = config.AnchorPoint or Vector2.zero,
        Size = config.Size or UDim2.fromOffset(dimension, dimension),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = zIndex,
        Active = false,
    }, parent)

    local definition = Definitions[name] or Definitions["circle-help"]
    local render = {}
    local stroke = config.Stroke or math.max(1.2, dimension * 0.075)

    for _, path in ipairs(definition.Paths or {}) do
        for index = 1, #path - 2, 2 do
            table.insert(render, makeLine(
                frame,
                path[index], path[index + 1],
                path[index + 2], path[index + 3],
                dimension, tint, stroke, zIndex + 1
            ))
        end
    end

    for _, item in ipairs(definition.Circles or {}) do
        table.insert(render, makeCircle(
            frame, item[1], item[2], item[3],
            dimension, tint, stroke, item[4], zIndex + 1
        ))
    end

    local controller = {
        Frame = frame,
        Objects = render,
        Name = name,
        Color = tint,
    }

    function controller:SetColor(nextColor)
        self.Color = nextColor
        for _, object in ipairs(self.Objects) do
            if object and object.Parent then
                object.BackgroundColor3 = nextColor
                for _, child in ipairs(object:GetChildren()) do
                    if child:IsA("UIStroke") then child.Color = nextColor end
                end
            end
        end
    end

    function controller:SetVisible(visible)
        self.Frame.Visible = visible == true
    end

    function controller:SetSize(nextSize)
        self.Frame.Size = UDim2.fromOffset(nextSize, nextSize)
    end

    function controller:Destroy()
        Util.Destroy(self.Frame)
        table.clear(self.Objects)
    end

    return controller
end

function Icon:Names()
    local names = {}
    for name in pairs(Definitions) do table.insert(names, name) end
    table.sort(names)
    return names
end

function Icon:Has(name)
    return Definitions[name] ~= nil
end

return Icon.new()
