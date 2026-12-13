
-- macOS native build: the engine appends this to /lua/system/Localization.lua each time it runs
-- (the /fafengine-macos hook folder, StartupHelpers.cpp AppendMacosHookFolder). The game menu's
-- and the score screen's exit button reads "Exit to Windows" (_Exit_to_Windows, and "Zu
-- Windows", "Salir a Windows", ... in the other languages); on a Mac it names the Mac. A
-- language whose text has no "Windows" in it ("Quitter le jeu") stays as it is. The game
-- reloads the strings when the language changes, so the reload is wrapped too.
do
    local function FafExitToMac()
        local text = loc_table and loc_table._Exit_to_Windows
        if type(text) == 'string' then
            local renamed = string.gsub(text, 'Windows', 'Mac')
            loc_table._Exit_to_Windows = renamed
        end
    end

    local FafLoadLanguage = loadLanguage
    loadLanguage = function(la)
        FafLoadLanguage(la)
        FafExitToMac()
    end

    FafExitToMac()
end
