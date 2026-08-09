-- ============================================================
--  RACKZ DEVELOPMENTS - IDENTITY SERVER
--  Watermarked by Rackz Developments
-- ============================================================

-- This is handled by rackz_core createCharacter callback
-- Identity just validates

local function isValidName(name)
    return name:match("^[A-Za-z]+$") and #name >= 2 and #name <= 20
end

lib.callback.register('rackz_identity:validate', function(source, data)
    if not isValidName(data.firstname) then return false, "First name invalid (A-Z only, 2-20 chars)" end
    if not isValidName(data.lastname) then return false, "Last name invalid" end
    if not data.dateofbirth:match("%d%d/%d%d/%d%d%d%d") then return false, "DOB format DD/MM/YYYY" end
    if data.sex ~= "m" and data.sex ~= "f" then return false, "Invalid sex" end
    if data.height < 120 or data.height > 220 then return false, "Height 120-220cm" end
    return true
end)

print("^2[RACKZ IDENTITY] Loaded - Watermarked by Rackz Developments^0")
