
-- macOS native build: the engine appends this to /lua/ui/game/tabs.lua each time the module
-- loads (the /fafengine-macos hook folder, StartupHelpers.cpp AppendMacosHookFolder). Full
-- screen on a MacBook whose display has a camera housing (the notch), the housing covers the
-- middle of the top edge, where FAF puts this menu. FafDisplayTopInset() is the height of that
-- strip in pixels (src/platform/posix/shell/Panel.cpp; 0 on any other display, in a window, or
-- in a full-screen mode that ends below the housing), and the menu and its collapse arrow hang
-- from a group that starts that far down. The menu's show and hide animations run to its
-- parent's top (InitialAnimation, ToggleTabDisplay), so they follow. The group asks again four
-- times a second, so the menu also follows a switch into or out of full screen during a game.
do
    local function FafTopInset()
        local inset = rawget(_G, "FafDisplayTopInset")
        return inset and inset() or 0
    end

    local FafInsetParent = false
    local FafInset = 0

    local FafCreate = Create
    function Create(parent)
        FafInset = FafTopInset()
        local below = Group(parent)
        below.Left:Set(parent.Left)
        below.Right:Set(parent.Right)
        below.Bottom:Set(parent.Bottom)
        below.Top:Set(parent.Top() + FafInset)
        below:DisableHitTest()
        local sinceAsked = 0
        below.OnFrame = function(self, delta)
            sinceAsked = sinceAsked + delta
            if sinceAsked < 0.25 then
                return
            end
            sinceAsked = 0
            local inset = FafTopInset()
            if inset ~= FafInset then
                local change = inset - FafInset
                FafInset = inset
                self.Top:Set(parent.Top() + inset)
                -- The menu's own top is a number (the animations and SetLayout below set one),
                -- wherever it is: shown, hidden above the edge, or on its way.
                if controls.parent and not IsDestroyed(controls.parent) then
                    controls.parent.Top:Set(controls.parent.Top() + change)
                end
                LOG(string.format("macOS: the top menu starts %d pixels down (the display's camera housing)", inset))
            end
        end
        below:SetNeedsFrameUpdate(true)
        FafInsetParent = below
        if FafInset > 0 then
            LOG(string.format("macOS: the top menu starts %d pixels down (the display's camera housing)", FafInset))
        end
        return FafCreate(below)
    end

    local FafSetLayout = SetLayout
    function SetLayout()
        FafSetLayout()
        -- FAF's layout pins both to the top of the screen (layouts/tabs_mini.lua).
        if FafInsetParent and controls.parent and controls.collapseArrow then
            controls.parent.Top:Set(FafInsetParent.Top())
            controls.collapseArrow.Top:Set(function() return FafInsetParent.Top() - LayoutHelpers.ScaleNumber(3) end)
        end
    end
end
