local _, private = ...

-- The texts are here and not in RealUI/Locale: this addon is not in the package
-- yet, and that file would ship them, and offer them for translation, without it.
local L = {}
private.L = L

L["Blizzard"] = "The game's own chat settings"
L["Blizzard_Note"] = "RealUI keeps no copy of these two. They are the game's, and change only when you change them."
L["ChannelNames"] = "Channel names"
L["ChannelNames_Desc"] = "How General, Trade and the other numbered channels are written in front of a message. A line that is already shortened stays short. [Guild], [Party] and [Raid] stay as the game has them."
L["ChannelNames_Full"] = "[2. Trade - City]"
L["ChannelNames_Number"] = "[2]"
L["ChannelNames_Short"] = "[2. Trade]"
L["ClassColors"] = "Names in class colors"
L["ClassColors_Always"] = "In all chat"
L["ClassColors_Desc"] = "Colors the names of players in chat by their class."
L["ClassColors_Never"] = "Never"
L["ClassColors_PerType"] = "As set for each kind of chat"
L["CopyBox_Hint"] = "Ctrl+C to copy, Esc to close"
L["CopyBox_Title"] = "Web address"
L["Font_FaceDesc"] = "|cffffcc00default|r follows the Chat Font from the Appearance page."
L["Font_Note"] = "For the chat windows only. The size comes from Display Setup and the font scale, or from the menu of a chat tab."
L["Font_Outline"] = "Outline"
L["Font_OutlineDefault"] = "Default"
L["WebLinks"] = "Web links"
L["WebLinks_Desc"] = "Click a web address in chat to get a small box to copy it from. RealUI never opens an address. Addresses in messages the game keeps secret, as in a boss fight, stay plain text."
