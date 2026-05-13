-- ZH-Heists: Core Controller
CreateThread(function()
    print("^2[ZH-Heists]^7 Tactical world events initialized.")
    
    -- Add relationship groups
    AddRelationshipGroup("HATES_PLAYER")
    SetRelationshipBetweenGroups(5, GetHashKey("HATES_PLAYER"), GetHashKey("PLAYER"))
    SetRelationshipBetweenGroups(5, GetHashKey("PLAYER"), GetHashKey("HATES_PLAYER"))
end)
