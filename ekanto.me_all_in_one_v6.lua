--[[
    EKANTO V2.7 "AURORA"  —  PREMIUM UI BUILD + MOVEMENT HARDENING
    + ADVANCED COMBAT (team check, fov circle, hitbox, prediction)
    + FREECAM / AUTOCLICK / PLAYER LIST / WORLD CONTROLS
    + GATE PREMIUM ANIMATED BACKDROP
    + GAME MODES TAB (MM2 role radar + coin farmer)
    + MM2 SHERIFF GUN DROP RADAR (workspace.GunDrop only + live status card)
    + NOOB SERVER SNIPER: post-join account-age scan + auto re-hop
    + freecam: mouse lock fixed, body frozen, shift hides bottom strip
    + fly: E/Q/Shift vertical removed (Space = up only)
    + AIM HARDENED: Last-priority bind, instant shot on acquire, lead clamp,
      wall check, multi-part fallback (hits actually register)
    + ESP CLICK-TELEPORT: tap the tag above a player to warp to them
]]

-- ============================================================
-- 1. SERVICES
-- ============================================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

while not Players.LocalPlayer do task.wait() end
local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- 2. THEME / CONSTANTS
-- ============================================================
local KEY_LEN, KEY_SALT, KEY_MASK, KEY_HASH = 4, 13, 0x5A5A5A5A, 1580920994
local function checkKey(input)
    if type(input) ~= "string" or #input ~= KEY_LEN then return false end
    local h = 0
    for i = 1, #input do
        h = (h * 257 + string.byte(input, i) + KEY_SALT) % 1000000007
    end
    return bit32.bxor(h, KEY_MASK) == KEY_HASH
end
local KEY_REMEMBER_SECONDS = 0
local GUI_NAME = "EkantoCyberPanel"
local CONFIG_FILE = "EkantoConfig.json"
local GAME_CONFIG_FILE = "EkantoConfig_" .. tostring(game.PlaceId) .. ".json"
local CONFIG_VERSION = 11
local INSTAGRAM_URL = "https://www.instagram.com/ekanto.me/"
local INSTAGRAM_HANDLE = "@ekanto.me"

-- ---------- embedded logo (used for the minimized button) ----------
local EkantoAssets = { logoCache = nil, logoTried = false }
local LOGO_B64 = table.concat({
    "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAQDAwMDAgQDAwMEBAQFBgoGBgUFBgwICQcKDgwPDg4MDQ0PERYTDxAVEQ0NExoTFRcYGRkZDxIbHRsYHRYYGRj/",
    "2wBDAQQEBAYFBgsGBgsYEA0QGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBj/wAARCACgAKADASIAAhEBAxEB/8QA",
    "HQAAAQQDAQEAAAAAAAAAAAAAAAUGBwgDBAkCAf/EAEgQAAIBAwIEAwUEBgUJCQAAAAECAwQFEQAGBxIhMRNBUQgUImGBIzJxkRUzQlKhwSRicoLRFlODkpOi",
    "seHwFxglNENjc6Oy/8QAGQEBAAMBAQAAAAAAAAAAAAAAAAECAwQF/8QAJxEAAgICAgIABgMBAAAAAAAAAAECEQMhEjEEQRMUIlFhsXGh0eH/2gAMAwEAAhED",
    "EQA/AL+aNGjQBo0aNAGjRo0AaNMDilvHaWwrAt/3Fu2p2/O2Y6YUmJpqtgM+GlOQwlPX934c/eUddVS3B7YHEuoepo9rU9opaM4EFdcrfzVeM9S0aTGIE+nx",
    "Y1Ki30C9mfx+g0ZGuTW7uLu+Ny31qvc++r7cqjn5uSmnMEMJ9ESMqq/gB+OnXYfaD4q7f2TVWy2cRK00NQAqz1wFTPS47iGSTLKSOhBz8gD11f4bB06yMZ0a",
    "5UUnFnizUV71dv40by8YHJSSuZ0/1G6Y1Km0Paw4zbbHhbiqbNuumVcD3yE0s3+0iGPzVtQ4MHQPRqoFp9vC13S6wWen4WX2vuk7eHFS2erSraVvRF5FY/QH",
    "Uz7a3Nxl31PDPLsik4e2U4LzXeoFZcpR6R06gJEfLmkLY/cOqtNdgljRrHBF4FNHD4kknIoXnkPMzY8yfM6yagBo0aNAGjRo0AaNGjQBo0aNANncF13paxJJ",
    "ZdqUd+jz8CR3IUkuPQiRCv15voNQBxi4+cbNibfWpbhvYds+8sYaVq+9Q3CqqG6ZMUEZUHlByWYlVHfuAbB753bRbI2JcdyVxXw6SFpAHblBIHmfIfx8gCSA",
    "eZu7913vf/EKs3TfqqWquFYwjjV+gghB+CFFzhFGew8ySST11aMbYMG4Nybl3nuOTcm8LxUXW7zII3nlIARR1EcaKAqID+yoAJ6nJ66Q5kkqw8SOY4exdD8T",
    "euPQa2atJYayWgb4ZY2KSlTnkwcEA+vQ/wDHScKK43auENMGhooBzlgwQuF7nJxhewyf8NdCRJrvt21SEU5pVOF5ixJ5h5Dz/HXhdsUqqY/eJlBOV+Lmx+Of",
    "8dO6m2/VR3Gvku9RDaoKdo4WkqMsS5BYKirkt0OcjpjrnSZV0lRSbqnp5JI5oIokMM8J5o5g/XnU+fbHywdKIGxLa7haKhayn+1SM55k9PQj005YquKeliqR",
    "+pkGQ37vyP8AjrxXVE1JEJ1j8SFf1oH3lHqPX56yUqQGn5qcL4UmWwO3XvoSeBbqL3paqOnWKojYMssWY5EYdiGXBBHqNWQ4R+1lcdnT0tg4qVtRctvswijv",
    "jqZKmh9PGx1mj/rYLr5847ViuIqqECpo2J5enI3UOv7p+Y/ZPfy9NatZX09121NJF0dOVmQ9x1HX5j56hxsHYC23O33m0U90tNbBW0VSgkhqKdw6SKexUjoR",
    "ra1z79lHjbX2G4DYtZJLUEgyUNLnPvqKMvToPKoVQWiP/qBWibr4ZW/duuFHdrTTXO3VMdTSVUSzQzRnKyIwyrD5EEa52qdEGzo0aNQA0aNGgDRo0aANGjXx",
    "2VULMQFAySfIaApf7bfFaOjqLdw3o58xwqlxuKIeskhJ8CI/IYMhHr4eql++1Vvt/vcyMs+Q7SNj73kFGfLy1IW/6KXd9JW8Z9xK7zbw3RPBYYJOyUNKGLTd",
    "e+SkES/JXP7Q1H94pf0hSU0MbZVplywPZcHJ/LW8OgOHw579a5d2UiZjlPiVdIh55YXOAZG82Vj1BAwOx8tFpWOuurWPx4o5ayBnjLnAd42UohPYBmI7+ajT",
    "fqLjUW/cFrit1RLSvHKrh4WKlQOgGR9dL5vlNW7saS7Wegq5RRAc0YanY/aEliUwCegHbWlg07pUXFLqtJdHnU0qIiwzDBjCllIwevTI/hrMsT0FFTWar/8A",
    "P0qF6hCcmPxHZlQ/MDrjyzpbrN51KR0FRTWqjY0BJVqxmqn8MjlZeZuuAOoHy00YN1U1Du+uE9gtDSPGWM0wkfxCBzhzl8Ekc3XQgVYopKmVYYInmkboqRqW",
    "J+g0foGfbNbE9wEQp55FP6O8XE0frnGeQHsM9ckdNfLxuq9wbSdKKqWgXw1ULQRrBnOO5UZP1OsCMtZb0fmP2qBubzyR3/PQseZpInqjSuvwyIWUE9wD2z9R",
    "pnXGne3XeSBWwsi8y4/aU9x+elq7Vhp662VR6FWYOPyDfz0n7owbxCQfuxD+JOoIEuKsqrfWQV9DUTU9VTypNDPASJIZFYMrqR1DKwBHzGumXsp8TV4kcLLj",
    "LIqRVdDX4qII15UiklRZXCDyQyNK6jyVwv7Oua9nuH6K3JbLqOnudbBU9RnpHKrn/wDOr88NNs/9jXt0XnadniMG0d8WuW62ynV8rHLAysygDoFHiy8o78jK",
    "PIayyAtTo0aNZANGjRoA0aNGgDTV4nVFdScE931VsLLWxWWsenZe4kED8p/PGnVrXr6KC5Wupt9UpaCpieGRR5qylT/AnQFKPae2hDtTh1tG02+ILbdm2akj",
    "UKOySO1O7/V1gyfV/nqstCrR2+njlH2ixrzD0JHX+erhe15cKuHZdHY7Vm4XmC2st9kWINBDbWmhKvMT+rZ6iGHkAyTibHQEint4jrdtVNJBeKWalkn8KVhM",
    "MMY5YxJHJ8gyujfIH5a2xvQG7eKjwN1rIwJEfhuAPMam6HhxVx+yXRcSHomE8l4M0s3Ic+5yjwIjn93xEDf6QagLe81KlzpQY5jMyYblj7DPRgfUdf4ase3H",
    "/gVcuFkuw6rhnuOywy0PuUVwWNhhwgVJSsZ6kMFbGD1GoyN6o1xuKTsimklEsciEgtHI0bD65H8CNJElqSq4hWCjh8AT1VbSwoZwTGPtlXDgdSh5gCB1wNbe",
    "3qU19jrdy2yVqihjmhp61ep92kdSI3OevK7K6ZPZuQH7w0s7NsM25PaJ2lZoVzLLI7Q5/wA6kbyR/wC+i6s5WmyIx2rNji7s25bJvl925cKM0ZiU1VKvOHBg",
    "YlkKsO4GGTsD8HUA6Q7XHUUFK9quPJHV0jCORQ4IIKh0YHzBVlIPoRqx/tX7+4KVloo6KqmqX3ktOldCtLRmVSkoDNFPJ2IPoMlSAenUGs8m6bbu/ZVitG2+",
    "GVxrNy2SmNPUVNuo1kjrKUOfDMyKM868wHiYznIOQelIzdJF5xVtroSdxSB7gIc/dywHpzAH/HSdcqlqmQSd2WJV+oXWhUVzvuOrpqmx1FrqKf4ZoKhPDaIg",
    "dQQQCD54xpToLHfbzW1lJbLbLJPRUctynRvhKU8S87v1+WMDuc47605IxSb6NBgZokEatIsgKkIMnBHf6dz8s+mupXBySh4ncL+GPEhpka42igekmOQSsoia",
    "nnX8Syg/gB66oz7JG3aTc3tWWChrZKZae3JUXIwzuoNQFjKrGin9Z8UgJA/ZVs9jq6+xOGu4+A+/7lR7No3vXDS91HvRtqSf0uw1BGCYlP66BgFBAPOvKvQ4",
    "JOeR+iCeNGvinmUNgjIzgjB191mA0aNGgDRo0aANB6jGjRoCGuOGxKS78L6TbVvgWCkvG5bat3mZy0k0L1KByzkksfuqMnoMAYA1Ub23zav+8NS0VsgQGG00",
    "sdYsa/DG32vIp9D4fLgeg+Wui1dTvVW6WCL3fxGHwGoi8VA3cErkZwcHGR21Cm+vZus29tiybTqLm0Zrrib3c9wTxie41NaEKxspOEjRQQvKOgjHhqFzzC0X",
    "TBz42Xtye736y7d3LL+iJa9VS2XGqj8SIGVEaAy/+23PGuc5BceYwbX7P9m+/wAlitDX6mstsuVvqYHqMyz1CS+DLzjlAIAD4ALdGwMEAjqy96Wit4M8HrFR",
    "cQLOz3Hbl8htJnpV5oNwWRzNIrITnEkQeVOQ9QG5WDKwOrnWZqCr29Q1dorPfLfNTxy01QJC4liKgo/Me+VIOdRLJJdHZ48MbVtWyIr/AMIrfaeJn+XMNnt9",
    "VaL3RtaN22ukhaOKSA48OsWMs3MY2ADjvyEsOqnNfuJHBDfXCTiZYt87DpZtwWuguEdZQVEbgtDhgwgmOeobBRZM4bmwep63yVQMD56TLfFWu06VtOI6Vw0Y",
    "gcKV5ckYAHTlI8vQ9dUU2jR4k09lfd0cAtgcbqW2b2spjtyVXi1Dc9OxkfxCpkpp15lZHikVx6jmdcdAdbGy+Ck3Ba83vd9lktVyrK6Pw/cIbfMxljXmYQJE",
    "CcszlTzkjGB1C5zYRaGmhllkp4I4XlIMhReXnIGATjucADPoB6a9iE+us6+rkdUc8vl/l3XH+F++/wCznvcOAvECs9oex3HfEVDDcdy++bhrKeAh4qTwHRmS",
    "VgSGx4iZRSfhAXJJyJm4T8NYts2m83m/2+STcW9RLS01oBBnjo+QpHC2OgblIllc/Cuep6AFX4xcWoaH2nuHfDTbcNtrL01wVKt6wv4VKKlDGqvyEFjjD+Hn",
    "DFUz5EfPY/rNw7t3rxK3rvS4SXC9Q10VkjZ1EaUsURkdooox8MacxX4R5rkknrrXcts4JOOG0tv9f9I/9nTh1Dw246LY98WqnnoLxTNa4KiZeYUV5o5OYwBz",
    "go7pzzQuMF43THXI1e4ABAoyQBjqc6SK3a1guNTWT1tsgmatjSKpDL8MwQ5QsPNlP3W+8vke2lWGJIKdIULlUUKC7lzgepPUn5nVm7OQ96NGjUANGjRoA0aN",
    "GgDRo0aANGjRoCuPtCcIN58aq6kpp5f0Zt60LIaKigcPVXGulAjWWQjKQwRg5JyzFefopI03eEW9p9gU287ddaNKbhZYd01NhtV1aYsbTysoKT83X3YySYVw",
    "T4bNysOTBW2Gqv8AGnY97t/A7cnCjZVA14ve9tyy3GCni+EU9NLOlTPLM5+GONWUpzMevMoGT0070XhNwdosFFLFPBHPBIksUih0kRgyup6ggjoQR5jWCVrn",
    "4riCCj8MMOUySPlhjqei/Cc5Hn6/LVWOAJ3Zw7tV62nb9zw7oorPVw8tNI7LTzRywhm90ZvihCyLKqkjkcANyqGDanyn4s7CelLV9+htFWnSS3XMGCqRv3fD",
    "6l/kU5gfInWbaTpnpwxTnBTirT+w8ozIYlMqKj4+JVbmAPyOBn8tMXf/ABCO3qGstu3IIrjf46d5mVz9hQoqljLUMOwABIQfE3kMZIwXHdV3v0Xg2tKmzUDd",
    "55AFq5V/qr18EH1OX+S6aHuGz6/edNsK7VSxUtVQVM8lBBVPA88hMaqZHVg5JRpSMk8xGTnA1Vu9I2jjWNc8iv8AH+lY+GPDLiBHxVtu+eJNrusc27aOestl",
    "0Kq0yXRmSWlLLzfZuTGrKr8o5Mr5HVsOEVsqNle0Hvu1XK3LQR7sMO4KTwXMlM1SFKVkUUhC83xFJApAYB26YXJcFmstzprfPs/cUEd6svhFaW4SkF2iB+GC",
    "oTvzqMcsi9GC5+Fh1WZ7FRVtlNpuJmraYFTE08hM0RUfCyyj4g6nqsmeYHz1fnZy5PDW3ytkg6NMXZW6Joq4bG3RcEk3DTRGSmnkwputKpAFQo7FxkLKo+6/",
    "XAV10+tXPOaadMNGjRoQGjRo0AaNGjQBo0kX/dO39r0kdRfrrT0QlJWFHJMkxHcRxqCzn5KCdN6q4hTlf/DNp3V1Y4Se6NHbI2+eJmEp+kZ0A+NGQO51Hwvf",
    "EO5MTSwWa3xEdPBpaiuP+vIaZP8AjpsX228VxAZazd9atKTk+4LDThR8wkbOP9p9dWjBydAmWaaKngeeeVIokHM0jkKqj1JPQahffvEzb27Kyj4e7PrBeJbn",
    "OBca2kQyUsVHDmWoXxx8DuVXk5FLY8TrjTOn2fFVTmsvl1uN6k6BUrpnquvovjtIBnt0A0pbFpKBKncW5aSSORKRBtqgdWzh8iSqI9FB8KMY6ARfPW6wNbZF",
    "iFw2201nrrvWSENPXJE9QwUKBKstSGXp5jIHyGAAAANSB7sCyuQCU+6SOq/h6aYkO6p7fvQe7Uoe1VMqpVFgRyk4CzhiRykr8XIA3MgDEqSMyLWVFNbbdU11",
    "dJ4UFNG0sr4J5VUZJwOp7a5M0JRm7Pc8bPGWNcdUYiscMLyyukcSKWd3YKqqOpJJ6AAeZ02KXcm3At5o9y2asm2xdaiOeO8PA/JE4hWMswH2kUIEYZajCgcz",
    "dhhivWGhj3papL1USwtTo7e4WlsOpkjw3PUjs0uMMsR+FQVY85wV1pHeV2kkZndySzP8RYnvnPfWuHx+SbkcfkeZbSh69kixoFhRRIZAFGHZuYsMdDzeee+f",
    "PvrHVVNLQ0M1bW1UNNTQIZJZ53CJGo7szHoAPU6hyn4oWbhdJWWPc1RKu36WmWehqEQyNSu5bkoMDq3NyMYv3R8DEDkOql8Z+O+6OKFf4MgNBt2KXEVohlyq",
    "EdmmYfrJfPP3V/ZHdjT4LUuJb5uPG/ZKfHv2m9rXVKeybCtn6TuFvqlqaTcsrPCtHMvQtTBcO2VJUklVIPZuh0//AGSPaL3Dv/cF02LxFvIuF6cGutlY8UcR",
    "mjUASwYQAZXAcdMkM/7uqEHAZsMWBPc9z/z0oWG/3fau6rfuXb9a1HdbdOtTSzgA8ki9sg9CpGQQehBIPfW3w0lSOGc3N2zs/o1DvCjjpbN7bLs1yvqwW6S4",
    "xgQ1iHFLJLnlaJiT9jKGBXkY4OBys2cCYtZNNdlA0aNGoAaR907hpNq7Rrb9WpJKlMg5II/vzyMQscSerO7Kg+bDSxpgbrhO5OI9msniEUdrb9IzgH785Vlh",
    "H9xTJJ8mMR8tEDHs/a86ySbm3FN7xuGuH9KrYmIKrnPgQt3SnT7qquOflLtktpx2eCliog8VPBHOGeOWREAZmVipJPc9tFFcEkvVfaHVY5aUo8ajoGhZRykf",
    "geZfoNYYJTTbomoz0SoMkqfjyox/mda1QFg9Tk9T668TSrBTyTP91FLn8AM69a0ry6R7frDISFMRXI+fT+erLsEWVcc36Or9zVcRW3USPUTygcqooBZyPwGe",
    "3bTF21WVlJw6tNBNSiS63Txrk1Bnw+Q1MhlYyY+6iq6Bm/q8oyxA1Nm/NrXDcfD47QsctLRw1csUNTJMpZVpgwaReUEFi/KExkfeOTjUZbfpo0t3v7s09bWh",
    "Zqqqlx4kz4/ax0AGSAoAVR0AGuiE+TKNUMKuhk/yeuKSO5qnjatqG8/GRHpqgAeXKxgYAdk5fTT63tXQ7j2Jb7PDMFfckUbEBsHwGQSPnHYEEDPbvqNeMe7J",
    "uH91ttxs9LBU3C4SmpWGWUxrDJCFRpuiklZI38J16ZwrZBXqwuHHEuXdnEBdljbIpa2pjlfm95ElKkajnaMjCuIu7Oq9ZGPKORWbVMkYymr9G2LM8cZJeyfr",
    "dueKzbyF3jmaKy1kaQ1XhqcxQISI7if3VRyEH70fMeoUYW3qo6ehmqq90gSnVmqHPRUCglm/DAz+GsFBaqajoZYJAat6jJqpqgAtUkjB5wOmMfCFHRV6AY0x",
    "7lHVSJTcNZ2laKWYc9W+fitSfH8TebDHgN54AP7Wt1GnZiR7xW2TuTePDmm3daxUPcY2lvVRasZJglCpHyDzljgjX4f2gZAME9avVsH2JuFIVaKRQZkXqvXq",
    "GH9U9wfLXRy3FpYXr2BRqlhKi9uSMDEY+XTr+LHVHeMtz2hbePt8tO06OeOOFmNYip9iKrOZ0jUdRGc5PkH58dDrLIq2SiL5JkRclgNajmeVS75jj8kH3mPk",
    "PlraCRmZplUZYkjHZR6DXhPtpfE/YXovzPmf5fnrMsShwj4z1HCyhqLDdbSt523Xyc89NzANA5GGZAwKsrADKt0PKDkHOrq8M+M9LFtymvVFUVlz2Q45CakM",
    "au1Ed+hJLxLg5Ukso6qWGF1zjSnWpmSnbtIQnX56tJ7NNfGvDC97fqQHla4QxLDIR8QlQo2B6Yicn8NWUVL6WQ/udCEdZI1dGDKwyGByCPXXrTO4X3F67hpQ",
    "008okqraWts58y0J5FY/NkCN/e08dcjVaJPhICkk4A7n01Fu37p75u2gur97p4taM9xHKeWEH/Qxw/mdOfiRXT0vDqtpKKTkrrm0dqpSDgrJUusIYf2Q5f8A",
    "BTpk3GWKg38EpEEcFIFihVeypEUUAfTWuGNthi9vMVFs3DatwUbcjnmpGJ7Fhl0DfIjxVP4jzxrFc7wDujbl5gYikq5lhdGPWKQc0bKf7s3/ANYOlvc8UN4t",
    "9Rt6I8tbNB7zSOfuiVG5o/8AeUfTOokv1fVycP6mpoY3Zo1FclP+0HjBJX5NjnU/MfLWkYckQ2T0M9j30jbopK+usYpqCIyM0gLgEA4GT0z88axWHdFPfOH9",
    "p3ZGMU9dTRVEg/zfOBzf6rE5/A6Xs6onTsk1rfNPLb4ZamnenmAAdH75Hn+B1Ff6Fmt9Te6cqeWjrDIn/wAEpLAj+yxx9RqS73cpLTbo61IhIglVZV8+U57f",
    "PtpNq/dm3Hb7lGVlobnCaGU46EnrGT+RGrwbWyGii/HqanvvHykstVfBaKOlo6WkmuDKXSjE0jSSSso6sFVkJA8h3Gm77OtFTR+1RcIqW9reKWjoq5Ke4pGU",
    "WrQOkayqrdVDKeYA+ukniZcIL5xa3dcKSR5KWe51EdO7HJMUZ8FP92Mfnra9lOIVPtQWm2GbwmrqCtp1Y9uYQ+IM+v6vVeS5cgXVQFmCqCSTgADOdeb1bDHJ",
    "HbZ1+1dQ9WP83Geohz+8/Qt6KMd2GHtFbqfbMMZUR1t5nBECn7kYA+Jz6Io6lvwA76Z7LPW3FhG0tXNK5w2MtIfXH/WNdClyf4IMB7E6pDxHt9qTj9u+voYk",
    "LtcpVMo9SFLj6PzDPy1djcFWm2LbX19yKqtBE80qgg9VXm5fx6Y1QIVVVWRT3CU89XVPJUuW/akdixz9TqMj6JRpXW12iWJpqoCnz0MkTchb5dO/5ab1ULbG",
    "EhtsThF7vISS34eg0tRXOjulGaS4KIZD5/s59QfI/jpEqqWWjqjBKOvdWHZh6jWRJ5iflqYm9HU/x0v1e9tz7G3TBc9q3SW3zrERM0YVgQzEDIYEevXGep9T",
    "pu/dKn0IOs95K1N5q+YcyjERB8wB1/iToC0/sse0puy48bqPZe5ailqqPcM5V5GgWOSOoWAhGUpgHmESqwK9ehB6degA6jOuIG39wXfZe9rbuSyyBLjaKyOq",
    "pZGXmBeNgy8y+YPYjzBOux/DHiFZuJnDO1bqtNbb5XqaaOSqpqOqWo9zmZQWhYjsynI6gHprCfdgrHxR421u0/bko4t6VtYdk7cnRUoqNMrFJNSDlq5F7ylD",
    "M3TuBjlGQeadLhbKa5Wc7vtdyp66iqX8enmpWEkcsMnZ1cdCO2uY9dvy5by3DXXPd9wqrhcLnIXnrqlgWJ6KgwAAqhVUAAADGNSbwO4+3nhDcptrX0VF02ZV",
    "uy1VAvxSUbN3np8+fm0fZu4w3U6wuO0Q0X53RVS0l6tVdA2JEpkcH166b94ip4NwtPAAaG6A10Cnsr5Anj+jEP8A6Q+mt27Xmzbl29YL/t26U9ztdXR5p6un",
    "bKSqCBn1B7gg9QQQQCNJU5lq7DLb4yPeIpBV0JY4CzqCOQnyWRSyH+0DraPSkiGKPCSSKLbFVs2dspD4ohDHPwhzHIPoeRv7+nZte6yN4lkr2/pVMSiE93Ud",
    "MfiP+Gob2xuNIN23K4UPM5o5oLmIezGKaIxzxkeuYZP7wGpL3TF7reqa92+bMdUqzRzJ2LADqPxGDqHHdfcJjuvtN73tqthAyfCLL+I6/wAtRBuTdw2zwl3L",
    "VVLt4FNQTVcDAZMVQqkxkfi/KPrqXbLdorxbBKQolHwzR+h+XyOqt+03Vmx8Mqiwq3K9wucVIB+9EhMzfTEaj66rHSaZLKiVcj0VkcsxMixhSScksehP55Ol",
    "TgRe2257S2yrsgyUuIhIPmJI3jx0/tjTf3FIVooIs9Xck/Qf89a2z639G8SduXHOBT3WklJ9AJ0z/DOsiTqTbY7hd7LUVIHi3S4y+DPMT8NPCuCEB8h1+pz8",
    "tLTUtDtDb8tVEBLVsOQSuOrsewHoo74+WtLYs3LJcKIn7rLIPzKn+Wmtv/c/j1hhpKiKMIGWGSQgJGAMyTtnpyqBnr6Aeet6blx9FetjG3PaG33V11hr5ZUs",
    "yQyRVUiffqKmRCAFz0xGG5j6uyj9k6pVUQtZd4XfalVWQ1NbaquSkllhyElKNyl1B6gHGceR5h5dZb4se0IaWxS2DhvVyU1GqmJr4f1tQeufd89QD1JlPU5J",
    "UD72qxUpqH3FTMlQ4qQSolJLFnKknmz3y3fOoySV6JQs3mk91ubkD7OX41/mPz1o+JJ4YjLsVHUKT0Gl/wAaLcNlPhqEqYz1jPdW9PwP/XbSARjowwR0I1Uk",
    "CRkZPTOvIcys8rd3Yufqc/z0N1GvqjA0AkVUPNcJhkBSqsSegXy6/l31MvsqV26LV7W+0rXaayromraoxVqRNhamlEbyOHHZlwn0IBGDqHpZQl9yT8JCofqP",
    "8cafnDjiBc+HXEqx7otghastspamM4ypVlKSQt58jIxGR1HQjsNUavoH/9k="
})

local function b64decode(data)
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local map = {}
    for i = 1, #chars do map[chars:sub(i, i)] = i - 1 end
    local out, buf, bits = {}, 0, 0
    for i = 1, #data do
        local v = map[data:sub(i, i)]
        if v then
            buf = buf * 64 + v
            bits = bits + 6
            if bits >= 8 then
                bits = bits - 8
                local byte = math.floor(buf / 2 ^ bits)
                buf = buf - byte * 2 ^ bits
                out[#out + 1] = string.char(byte)
            end
        end
    end
    return table.concat(out)
end

-- returns an rbxasset:// style id, or nil if the executor can't load custom files
function EkantoAssets.getLogo()
    if EkantoAssets.logoTried then return EkantoAssets.logoCache end
    EkantoAssets.logoTried = true
    pcall(function()
        local name = "EkantoLogo_v1.jpg"
        local exists = false
        if isfile then exists = isfile(name) end
        if not exists then writefile(name, b64decode(LOGO_B64)) end
        local getAsset = getcustomasset or getsynasset
        if getAsset then EkantoAssets.logoCache = getAsset(name) end
    end)
    return EkantoAssets.logoCache
end

-- ---------- instagram credit ----------
function EkantoAssets.openInstagram(toast)
    local opened = false
    pcall(function()
        game:GetService("GuiService"):OpenBrowserWindow(INSTAGRAM_URL)
        opened = true
    end)
    local copied = pcall(function() setclipboard(INSTAGRAM_URL) end)
    if toast then
        if copied then
            toast("Instagram link copied! Paste it in your browser: " .. INSTAGRAM_HANDLE)
        elseif opened then
            toast("Opening " .. INSTAGRAM_HANDLE)
        else
            toast(INSTAGRAM_URL)
        end
    end
end

local Theme = {
    Bg        = Color3.fromRGB(15, 16, 22),
    Bg2       = Color3.fromRGB(23, 24, 33),
    Surface   = Color3.fromRGB(33, 35, 46),
    Surface2  = Color3.fromRGB(45, 47, 62),
    Hairline  = Color3.fromRGB(68, 71, 92),
    Text      = Color3.fromRGB(246, 248, 253),
    TextDim   = Color3.fromRGB(178, 182, 200),
    TextFaint = Color3.fromRGB(126, 130, 150),
    Accent    = Color3.fromRGB(255, 120, 90),
    Accent2   = Color3.fromRGB(255, 84, 168),
    OnAccent  = Color3.fromRGB(74, 28, 34),
    Green     = Color3.fromRGB(80, 230, 150),
    Red       = Color3.fromRGB(255, 84, 108),
    Amber     = Color3.fromRGB(255, 190, 80),
    Black     = Color3.fromRGB(13, 14, 18),
    Dark      = Color3.fromRGB(26, 27, 36),
    White     = Color3.fromRGB(246, 248, 253),
    Cyan      = Color3.fromRGB(255, 120, 90),
    Track     = Color3.fromRGB(54, 57, 74),
    Off       = Color3.fromRGB(134, 138, 158),
    HoverGrey = Color3.fromRGB(50, 52, 66),
    SubText   = Color3.fromRGB(190, 194, 210),
    Font = Enum.Font.GothamMedium,
}

local THEME_PRESETS = {
    { name = "Aurora",  c1 = Color3.fromRGB(140, 110, 255), c2 = Color3.fromRGB(0, 216, 255),  dark = Color3.fromRGB(40, 28, 78) },
    { name = "Sunset",  c1 = Color3.fromRGB(255, 120, 90),  c2 = Color3.fromRGB(255, 84, 168), dark = Color3.fromRGB(74, 28, 34) },
    { name = "Emerald", c1 = Color3.fromRGB(58, 224, 150),  c2 = Color3.fromRGB(0, 200, 196),  dark = Color3.fromRGB(16, 62, 48) },
    { name = "Royal",   c1 = Color3.fromRGB(122, 116, 255), c2 = Color3.fromRGB(224, 92, 255), dark = Color3.fromRGB(38, 26, 84) },
    { name = "Gold",    c1 = Color3.fromRGB(255, 190, 74),  c2 = Color3.fromRGB(255, 140, 66), dark = Color3.fromRGB(74, 50, 14) },
    { name = "Mono",    c1 = Color3.fromRGB(230, 232, 242), c2 = Color3.fromRGB(150, 162, 205), dark = Color3.fromRGB(46, 48, 60) },
}
Theme.OnDark = THEME_PRESETS[2].dark

local FONT_PRESETS = {}
do
    local function add(name, enumName, sizeOffset)
        local ok, f = pcall(function() return Enum.Font[enumName] end)
        if ok and f then table.insert(FONT_PRESETS, { name = name, font = f, off = sizeOffset }) end
    end
    add("Clean", "GothamSemibold", 0)
    add("Sharp", "SourceSansBold", 2)
    add("Modern", "BuilderSansMedium", 0)
    add("Retro", "Code", 0)
    if #FONT_PRESETS == 0 then table.insert(FONT_PRESETS, { name = "Clean", font = Enum.Font.GothamMedium, off = 0 }) end
end
local function fontPreset(name)
    for _, f in ipairs(FONT_PRESETS) do
        if f.name == name then return f end
    end
    return FONT_PRESETS[1]
end

local function sameColor(a, b)
    return math.abs(a.R - b.R) < 0.004 and math.abs(a.G - b.G) < 0.004 and math.abs(a.B - b.B) < 0.004
end

local function themeMap(c)
    for _, p in ipairs(THEME_PRESETS) do
        if sameColor(c, p.c1) then return Theme.Accent
        elseif sameColor(c, p.c2) then return Theme.Accent2
        elseif sameColor(c, p.dark) then return Theme.OnAccent end
    end
    return nil
end

local function setThemeColors(name)
    for _, p in ipairs(THEME_PRESETS) do
        if p.name == name then
            Theme.Accent, Theme.Accent2, Theme.OnAccent = p.c1, p.c2, p.dark
            Theme.Cyan, Theme.Green, Theme.OnDark = p.c1, p.c2, p.dark
            return true
        end
    end
    return false
end

local HOVER_SCALE = 1
local HOVER_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SPRING_INFO = TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local POP_INFO = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local ENTRY_START_SCALE = 0.97
local ENTRY_INFO = TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local PANEL_SIZE = UDim2.fromOffset(760, 470)
local MINI_SIZE = UDim2.fromOffset(54, 54)
local PanelSize = PANEL_SIZE

local SIDEBAR_W = 150
local PANEL_RADIUS = 16

local SPEED_MIN, SPEED_MAX = 16, 500
local SPEED_BRAKE_DEFAULT = 22
local SWEEP_SUBSTEPS = 14

local FLY_MIN, FLY_MAX, FLY_SMOOTHING = 10, 300, 14
local DEFAULT_WALKSPEED = 16

local MICRO_MIN, MICRO_MAX = 5, 50
local SLEEP_PERIOD = 14

local AURA_RADIUS_DEFAULT = 20
local AURA_PUSH, AURA_LIFT = 300, 120
local AURA_COOLDOWN, AURA_INTERVAL, AURA_SWING_INTERVAL = 0.25, 0.05, 0.12

local TOOLTIP_MAX_W = 250
local TOAST_TEXT_W = 280

local WAYPOINT_SLOTS = 8
local SPARK_SAMPLES = 60

local FREECAM_MIN, FREECAM_MAX = 10, 400

local AIM_FIRE_INTERVAL = 0.055

local SOUND_IDS = {
    hover = { id = "rbxasset://sounds/clickfast.wav", vol = 0.10, pitch = 1.9 },
    click = { id = "rbxasset://sounds/button.wav",    vol = 0.20, pitch = 1.0 },
    on    = { id = "rbxasset://sounds/switch.wav",    vol = 0.26, pitch = 1.25 },
    off   = { id = "rbxasset://sounds/switch.wav",    vol = 0.26, pitch = 0.78 },
}

-- ============================================================
-- 3. CONFIG & RUNTIME STATE
-- ============================================================
local TOGGLE_KEYS = { "motionFx", "fly", "godMode", "invisible", "esp", "aura", "optimizer", "noFog", "fullBright",
    "noclip", "antiAfk", "espInfo", "espUsername", "espBox", "aimLock", "aimHead", "aimNpc", "aimFire",
    "aimPredict", "aimWallCheck", "aimPerfect", "netSleep", "speedLegacy", "smartHop", "auraPlayers", "fallRescue",
    "teamCheck", "fovCircle", "hitbox", "autoClick", "freecam", "autoJump", "antiFling",
    "mm2Roles", "mm2Notify", "mm2Coins", "mm2GunRadar", "espTp", "espTracers", "infJump",
    "waterWalk", "seaBeast", "autoChest", "dangerGuard" }
local PASSIVE_RESTORE = { motionFx = true, godMode = true, invisible = true, esp = true,
    optimizer = true, noFog = true, fullBright = true, antiAfk = true, espInfo = true,
    espUsername = true, espBox = true, aimLock = true, aimHead = true, aimNpc = true, aimFire = true,
    aimWallCheck = true, aimPerfect = true,
    netSleep = true, smartHop = true, auraPlayers = true, fallRescue = true,
    teamCheck = true, fovCircle = true, antiFling = true,
    mm2Roles = true, mm2Notify = true, mm2Coins = true, mm2GunRadar = true,
    espTp = true, espTracers = true, infJump = true }

local DEFAULT_CONFIG = {
    speed = SPEED_MIN, flySpeed = 50,
    fly = false, godMode = false, invisible = false, esp = false,
    aura = false, optimizer = false, noFog = false, fullBright = false,
    noclip = false, antiAfk = false, espInfo = true, motionFx = true,
    espUsername = false, espBox = false, espDistance = 0,
    aimLock = false, aimFov = 30, aimSmooth = 4, aimHead = true, aimNpc = false, aimFire = false,
    aimRange = 200, aimPredict = true, aimWallCheck = false, aimPerfect = true,
    teamCheck = false, fovCircle = true,
    hitbox = false, hitboxScale = 2,
    autoClick = false, autoClickCps = 10,
    freecam = false, freecamSpeed = 60,
    autoJump = false, jumpPower = 0,
    antiFling = true,
    mm2Roles = false, mm2Notify = false, mm2Coins = false,
    mm2CoinRange = 2000, mm2CoinSpeed = 500,
    mm2GunRadar = false, waterWalk = false, seaBeast = false, autoChest = false, chestSpeed = 5,
    dangerGuard = false, dangerRadius = 45,
    espTp = true,
    espTracers = false, infJump = false, aimPriority = "Pointed",
    timeOfDay = 0, camFov = 0, gravity = 0, boatSpeed = 0,
    auraRadius = AURA_RADIUS_DEFAULT,
    microStep = 20, netSleep = true, speedLegacy = false, smartHop = true,
    auraPlayers = false,
    flySpoof = 100,
    speedBrake = SPEED_BRAKE_DEFAULT,
    fallRescue = true,
    version = CONFIG_VERSION, volume = 40, perGame = false, waypoints = {}, recentGames = {},
    theme = "Sunset", themeChosen = false, uiScale = 100, toasts = true, hud = false, hopMax = 8,
    font = "Clean", textBoost = 1,
    renderLevel = 0, fpsCap = 0, animCap = 0, viewDist = 0,
    liteUI = false, perfGuard = false, guardFps = 30,
    panelW = PANEL_SIZE.X.Offset, panelH = PANEL_SIZE.Y.Offset,
    -- noob sniper state
    noobMaxAge = 250, noobRatio = 60, hopMaxTries = 12,
    hopPending = false, hopTries = 0, hopVerify = false, hopBad = {},
    keys = { toggleUI = "RightControl", minimize = "M", fly = "F", noclip = "N", search = "Backquote",
        aimLock = "LeftAlt", freecam = "V", espTp = "T" },
    profiles = {},
}
local DEFAULT_KEYS = { toggleUI = "RightControl", minimize = "M", fly = "F", noclip = "N", search = "Backquote",
    aimLock = "LeftAlt", freecam = "V", espTp = "T" }
local PROFILE_TOGGLES = { "godMode", "invisible", "esp", "optimizer", "noFog", "fullBright" }

local function deepCopy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = type(v) == "table" and deepCopy(v) or v end
    return out
end

local Cfg = deepCopy(DEFAULT_CONFIG)

local function userScale()
    return math.clamp((Cfg.uiScale or 100) / 100, 0.7, 1.4)
end
local function miniDelta()
    return UDim2.fromOffset(
        (MINI_SIZE.X.Offset - PanelSize.X.Offset) / 2 * userScale(),
        (MINI_SIZE.Y.Offset - PanelSize.Y.Offset) / 2 * userScale()
    )
end

local Runtime = { alive = true, mode = "idle", minimized = false }
local MiniState = { frame = nil, bag = nil }

local connections = {}
local animatedGradients = {}
local countups = {}
local ScreenGui

local function track(conn)
    table.insert(connections, conn)
    return conn
end

local UI = { sliders = {}, toggles = {} }

local NotifLog = { entries = {}, listeners = {} }
local Toast = { layer = nil, counter = 0 }

local Loop = { handlers = {}, conn = nil }
local Errors = { active = false, last = {} }

function Loop.register(name, fn, opts)
    opts = opts or {}
    local h = { name = name, fn = fn, interval = opts.interval or 0, feature = opts.feature,
        keep = opts.keep, acc = 0, dead = false }
    table.insert(Loop.handlers, h)
    return h
end

function Loop.remove(h) h.dead = true end

function Loop.dispatch(dt)
    if not Runtime.alive then return end
    local list = Loop.handlers
    for i = #list, 1, -1 do
        if list[i].dead then table.remove(list, i) end
    end
    for i = 1, #list do
        local h = list[i]
        if not h.dead then
            local step, run = dt, true
            if h.interval > 0 then
                h.acc += dt
                if h.acc >= h.interval then step = h.acc; h.acc = 0 else run = false end
            end
            if run then
                local ok, err = pcall(h.fn, step)
                if not ok then
                    if not (h.feature or h.keep) then h.dead = true end
                    Errors.report(h.name, err, h.feature)
                end
            end
        end
    end
end

function Loop.start()
    if Loop.conn then return end
    Loop.conn = track(RunService.Heartbeat:Connect(Loop.dispatch))
end

local function guard(label, featureKey, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then Errors.report(label, err, featureKey) end
    return ok
end

-- ============================================================
-- 4. UTILITIES
-- ============================================================
local TEXT_CLASSES = { TextLabel = true, TextButton = true, TextBox = true }

local function create(className, props, parent)
    local inst = Instance.new(className)
    if TEXT_CLASSES[className] then
        inst.Font = Theme.Font
        inst.TextStrokeTransparency = 1
        inst.TextColor3 = Theme.Text
    end
    for k, v in pairs(props or {}) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end

local function addCorner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function addStroke(parent, color, thickness, transparency)
    return create("UIStroke", {
        Color = color or Theme.Hairline, Thickness = thickness or 1,
        Transparency = transparency or 0.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function addGradient(parent, c1, c2, rotation)
    return create("UIGradient", {
        Color = ColorSequence.new(c1 or Theme.Accent, c2 or Theme.Accent2),
        Rotation = rotation or 90,
    }, parent)
end

local function neonGradient()
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Accent),
        ColorSequenceKeypoint.new(0.5, Theme.Accent2),
        ColorSequenceKeypoint.new(1, Theme.Accent),
    })
end

local function addGradientBorder(parent, thickness)
    local stroke = create("UIStroke", {
        Color = Theme.White, Thickness = thickness or 1.2,
        Transparency = 0.15,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
    table.insert(animatedGradients, create("UIGradient", { Color = neonGradient() }, stroke))
    return stroke
end

local function addPanelShadow(main)
    local parts = {}
    for _, s in ipairs({
        { grow = 3,  off = 6,  t = 0.86 },
        { grow = 8,  off = 12, t = 0.92 },
        { grow = 16, off = 20, t = 0.96 },
    }) do
        local f = create("Frame", {
            ZIndex = 0, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, s.off),
            Size = UDim2.new(1, s.grow * 2, 1, s.grow * 2),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = s.t, BorderSizePixel = 0,
        }, main)
        addCorner(f, PANEL_RADIUS + s.grow)
        table.insert(parts, { f = f, base = s.t })
    end
    local glow = create("Frame", {
        ZIndex = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 2),
        Size = UDim2.new(1, 26, 1, 26),
        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.93,
        BorderSizePixel = 0,
    }, main)
    addCorner(glow, PANEL_RADIUS + 13)
    table.insert(parts, { f = glow, base = 0.93 })
    return parts
end

local function themeRole(c)
    for _, p in ipairs(THEME_PRESETS) do
        if sameColor(c, p.c1) then return "Accent"
        elseif sameColor(c, p.c2) then return "Accent2"
        elseif sameColor(c, p.dark) then return "OnAccent" end
    end
    return nil
end

local ThemeFx = { items = nil, t = 0, dur = 0.5 }

function ThemeFx.collect()
    local items = {}
    local function scan(inst)
        pcall(function()
            if inst:GetAttribute("NoTheme") or (inst.Parent and inst.Parent:GetAttribute("NoTheme")) then return end
            if inst:IsA("GuiObject") then
                local r = themeRole(inst.BackgroundColor3)
                if r then table.insert(items, { inst = inst, prop = "BackgroundColor3", from = inst.BackgroundColor3, role = r }) end
                if TEXT_CLASSES[inst.ClassName] then
                    local tr = themeRole(inst.TextColor3)
                    if tr then table.insert(items, { inst = inst, prop = "TextColor3", from = inst.TextColor3, role = tr }) end
                end
            elseif inst:IsA("UIStroke") then
                local r = themeRole(inst.Color)
                if r then table.insert(items, { inst = inst, prop = "Color", from = inst.Color, role = r }) end
            elseif inst:IsA("UIGradient") then
                local kps, any = {}, false
                for _, kp in ipairs(inst.Color.Keypoints) do
                    local r = themeRole(kp.Value)
                    if r then any = true end
                    table.insert(kps, { time = kp.Time, from = kp.Value, role = r })
                end
                if any then table.insert(items, { inst = inst, kps = kps }) end
            end
        end)
    end
    if ScreenGui then
        for _, d in ipairs(ScreenGui:GetDescendants()) do scan(d) end
    end
    return items
end

function ThemeFx.apply(e)
    for _, it in ipairs(ThemeFx.items) do
        pcall(function()
            if not it.inst.Parent then return end
            if it.kps then
                local out = {}
                for _, k in ipairs(it.kps) do
                    out[#out + 1] = ColorSequenceKeypoint.new(k.time,
                        k.to and (e >= 1 and k.to or k.from:Lerp(k.to, e)) or k.from)
                end
                it.inst.Color = ColorSequence.new(out)
            else
                it.inst[it.prop] = (e >= 1) and it.to or it.from:Lerp(it.to, e)
            end
        end)
    end
end

function ThemeFx.settle()
    for _, it in ipairs(ThemeFx.collect()) do
        pcall(function()
            if it.kps then
                local out = {}
                for _, k in ipairs(it.kps) do
                    out[#out + 1] = ColorSequenceKeypoint.new(k.time, k.role and Theme[k.role] or k.from)
                end
                it.inst.Color = ColorSequence.new(out)
            else
                it.inst[it.prop] = Theme[it.role]
            end
        end)
    end
end

function ThemeFx.finish()
    if not ThemeFx.items then return end
    ThemeFx.apply(1)
    ThemeFx.items = nil
end

function ThemeFx.step(dt)
    if not ThemeFx.items then return end
    ThemeFx.t += dt
    local a = math.clamp(ThemeFx.t / ThemeFx.dur, 0, 1)
    ThemeFx.apply(1 - (1 - a) ^ 3)
    if a >= 1 then
        ThemeFx.items = nil
        task.delay(0.35, function()
            if Runtime.alive and not ThemeFx.items then ThemeFx.settle() end
        end)
    end
end

local function buildArrow(parent, color, size)
    size = size or 24
    local k = size / 24
    local root = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1, ZIndex = 46,
    }, parent)
    local function bar(x, y, w, h, rot)
        create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x * k, y * k),
            Size = UDim2.fromOffset(math.max(2, w * k), h * k), Rotation = rot,
            BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 46,
        }, root)
    end
    bar(12, 12.5, 3, 20, 0)
    bar(8.5, 6.2, 3, 11, 40)
    bar(15.5, 6.2, 3, 11, -40)
    return root
end

local function getCharacterParts()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

local function getGuiParent()
    local target = nil
    pcall(function()
        if typeof(gethui) == "function" then target = gethui() end
    end)
    if not target then
        pcall(function()
            local core = game:GetService("CoreGui")
            local test = Instance.new("Folder")
            test.Parent = core
            test:Destroy()
            target = core
        end)
    end
    return target or LocalPlayer:WaitForChild("PlayerGui")
end

local function measureText(text, size, maxWidth)
    local ok, bounds = pcall(function()
        return TextService:GetTextSize(text, size, Theme.Font, Vector2.new(maxWidth, 10000))
    end)
    if ok and typeof(bounds) == "Vector2" then
        return math.ceil(bounds.X) + 2, math.ceil(bounds.Y) + 2
    end
    local charsPerLine = math.max(1, math.floor(maxWidth / (size * 0.6)))
    return maxWidth, math.max(1, math.ceil(#text / charsPerLine)) * (size + 2)
end

local function ripple(parent, accent)
    do return end -- click flash disabled
    pcall(function()
        local inset = game:GetService("GuiService"):GetGuiInset()
        local rel = UserInputService:GetMouseLocation() - inset - parent.AbsolutePosition
        local abs = parent.AbsoluteSize
        if abs.X <= 0 or abs.Y <= 0 then return end
        local size = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2.2
        local ring = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(rel.X / abs.X, rel.Y / abs.Y),   -- fraction: survives UIScale
            Size = UDim2.fromOffset(8, 8),
            BackgroundColor3 = (accent and (themeMap(accent) or accent)) or Theme.Accent,
            BackgroundTransparency = 0.72,
            BorderSizePixel = 0, Active = false, ZIndex = 30,
        }, parent)
        addCorner(ring, 999)
        TweenService:Create(ring, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
        }):Play()
        task.delay(0.55, function() pcall(function() ring:Destroy() end) end)
    end)
end

local function clampOnScreen(target, margin)
    margin = margin or 70
    pcall(function()
        local parent = target.Parent
        if not (parent and parent:IsA("GuiBase2d")) then return end
        local pv = parent.AbsoluteSize
        local size = target.AbsoluteSize
        local anchor = target.AnchorPoint
        local pos = target.Position
        local left = pos.X.Scale * pv.X + pos.X.Offset - anchor.X * size.X
        local top = pos.Y.Scale * pv.Y + pos.Y.Offset - anchor.Y * size.Y
        local cl = math.clamp(left, margin - size.X, pv.X - margin)
        local ct = math.clamp(top, 0, math.max(0, pv.Y - margin))
        if cl ~= left or ct ~= top then
            target.Position = UDim2.new(pos.X.Scale, pos.X.Offset + (cl - left),
                pos.Y.Scale, pos.Y.Offset + (ct - top))
        end
    end)
end

local function snapToPixel(obj)
    pcall(function()
        local ap = obj.AbsolutePosition
        local fx, fy = ap.X % 1, ap.Y % 1
        if fx < 0.02 and fy < 0.02 then return end
        local dx = fx >= 0.5 and (1 - fx) or -fx
        local dy = fy >= 0.5 and (1 - fy) or -fy
        local pos = obj.Position
        obj.Position = UDim2.new(pos.X.Scale, pos.X.Offset + dx, pos.Y.Scale, pos.Y.Offset + dy)
    end)
end

local function glide(target, vel)
    task.spawn(function()
        local step = 1 / 60
        while vel.Magnitude > 0.6 and target.Parent do
            local pos = target.Position
            target.Position = UDim2.new(pos.X.Scale, pos.X.Offset + vel.X * step * 60, pos.Y.Scale, pos.Y.Offset + vel.Y * step * 60)
            clampOnScreen(target)
            vel = vel * 0.86 ^ (step * 60)
            step = math.min(RunService.Heartbeat:Wait(), 0.05)
        end
        clampOnScreen(target)
        snapToPixel(target)
    end)
end

local function makeDraggable(handle, target, onClick, bag, inertia)
    local function hold(conn)
        if bag then table.insert(bag, conn) else track(conn) end
        return conn
    end
    local dragging, moved = false, false
    local dragStart, startPos
    local lastPos, vel = nil, Vector2.zero

    hold(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            dragStart = input.Position
            startPos = target.Position
            lastPos = Vector2.new(startPos.X.Offset, startPos.Y.Offset)
            vel = Vector2.zero
            local endedConn
            endedConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if endedConn then endedConn:Disconnect() end
                    if not moved and onClick then
                        pcall(onClick)
                    elseif inertia and vel.Magnitude > 2 then
                        glide(target, vel * 1.6)
                    elseif moved then
                        clampOnScreen(target)
                        snapToPixel(target)
                    end
                end
            end)
        end
    end))

    hold(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            pcall(function()
                local delta = input.Position - dragStart
                if delta.Magnitude > 4 then moved = true end
                if moved then
                    local nx = startPos.X.Offset + delta.X
                    local ny = startPos.Y.Offset + delta.Y
                    if lastPos then
                        local newPos = Vector2.new(nx, ny)
                        vel = newPos - lastPos
                        lastPos = newPos
                    end
                    target.Position = UDim2.new(startPos.X.Scale, nx, startPos.Y.Scale, ny)
                    clampOnScreen(target)
                end
            end)
        end
    end))
end

-- ---------- team check helper ----------
local function isFriendly(char)
    if not Cfg.teamCheck then return false end
    if not char then return false end
    local plr = Players:GetPlayerFromCharacter(char)
    if not plr then return false end
    local me, them = LocalPlayer.Team, plr.Team
    if not me or not them then return false end
    return me == them
end

-- ============================================================
-- 5. CONFIG IO
-- ============================================================
local PersistHooks = {}

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_DEC = {}
for i = 1, #B64 do B64_DEC[string.byte(B64, i)] = i - 1 end
local CFG_PREFIX = "EK2:"
local XOR_KEY = "ekanto::cfg::v2::k7Qz"

local function xorStr(str)
    local out, kl = table.create(#str), #XOR_KEY
    for i = 1, #str do
        out[i] = string.char(bit32.bxor(string.byte(str, i), string.byte(XOR_KEY, (i - 1) % kl + 1)))
    end
    return table.concat(out)
end

local function b64enc(data)
    local out = {}
    for i = 1, #data, 3 do
        local a, b, c = string.byte(data, i, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        local c1, c2 = bit32.rshift(n, 18) % 64, bit32.rshift(n, 12) % 64
        local c3, c4 = bit32.rshift(n, 6) % 64, n % 64
        out[#out + 1] = string.sub(B64, c1 + 1, c1 + 1) .. string.sub(B64, c2 + 1, c2 + 1)
            .. (b and string.sub(B64, c3 + 1, c3 + 1) or "=") .. (c and string.sub(B64, c4 + 1, c4 + 1) or "=")
    end
    return table.concat(out)
end

local function b64dec(text)
    text = string.gsub(text, "[^%w%+/=]", "")
    local out = {}
    for i = 1, #text, 4 do
        local a, b, c, d = string.byte(text, i, i + 3)
        local va, vb = B64_DEC[a], B64_DEC[b]
        if not va or not vb then return nil end
        local vc, vd = c and B64_DEC[c], d and B64_DEC[d]
        local n = va * 262144 + vb * 4096 + (vc or 0) * 64 + (vd or 0)
        out[#out + 1] = string.char(bit32.rshift(n, 16) % 256)
        if vc then out[#out + 1] = string.char(bit32.rshift(n, 8) % 256) end
        if vd then out[#out + 1] = string.char(n % 256) end
    end
    return table.concat(out)
end

local function encodeConfig(tbl)
    return CFG_PREFIX .. b64enc(xorStr(HttpService:JSONEncode(tbl)))
end

local function decodeConfig(raw)
    if type(raw) ~= "string" or raw == "" then return nil end
    if string.sub(raw, 1, #CFG_PREFIX) == CFG_PREFIX then
        local bin = b64dec(string.sub(raw, #CFG_PREFIX + 1))
        if not bin then return nil end
        local ok, data = pcall(function() return HttpService:JSONDecode(xorStr(bin)) end)
        if ok and type(data) == "table" then return data, false end
        return nil
    end
    local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if ok and type(data) == "table" then return data, true end
    return nil
end

local function readCfgFile(path)
    local ok, raw = pcall(function()
        if isfile and not isfile(path) then return nil end
        return readfile(path)
    end)
    if not ok or type(raw) ~= "string" then return nil end
    return decodeConfig(raw)
end

local function saveConfig()
    for _, h in ipairs(PersistHooks) do pcall(h) end
    Cfg.version = CONFIG_VERSION
    local okAny = false
    local blob = encodeConfig(Cfg)
    if pcall(function() writefile(CONFIG_FILE, blob) end) then okAny = true end
    if Cfg.perGame then
        if pcall(function() writefile(GAME_CONFIG_FILE, blob) end) then okAny = true end
    end
    return okAny
end

local function migrateConfig(data)
    local v = type(data.version) == "number" and data.version or 1
    if v < 2 then
        if data.volume == nil then data.volume = 40 end
        if data.waypoints == nil then data.waypoints = {} end
        if data.perGame == nil then data.perGame = false end
        if data.espInfo == nil then data.espInfo = true end
        if type(data.keys) == "table" then
            data.keys.noclip = data.keys.noclip or DEFAULT_KEYS.noclip
            data.keys.search = data.keys.search or DEFAULT_KEYS.search
        end
        v = 2
    end
    if v < 3 then
        if data.auraPlayers == nil then data.auraPlayers = false end
        v = 3
    end
    if v < 4 then
        data.flySpoof = 100
        v = 4
    end
    if v < 5 then
        data.speedBrake = SPEED_BRAKE_DEFAULT
        data.fallRescue = true
        if type(data.speed) == "number" then
            data.speed = math.clamp(data.speed, SPEED_MIN, SPEED_MAX)
        end
        v = 5
    end
    if v < 6 then
        data.teamCheck = data.teamCheck == true
        data.fovCircle = data.fovCircle ~= false
        data.hitbox = data.hitbox == true
        data.hitboxScale = 2
        data.autoClick = false
        data.autoClickCps = 10
        data.aimPredict = false
        data.freecam = false
        data.freecamSpeed = 60
        data.autoJump = false
        data.jumpPower = 0
        data.antiFling = true
        data.espBox = false
        data.espDistance = 0
        data.timeOfDay = 0
        data.camFov = 0
        data.gravity = 0
        data.auraRadius = AURA_RADIUS_DEFAULT
        if type(data.keys) == "table" then data.keys.freecam = data.keys.freecam or DEFAULT_KEYS.freecam end
        v = 6
    end
    if v < 7 then
        data.noobMaxAge = 250
        data.noobRatio = 60
        data.hopMaxTries = 12
        data.hopPending = false
        data.hopTries = 0
        data.hopVerify = false
        data.hopBad = {}
        v = 7
    end
    if v < 8 then
        data.mm2GunRadar = data.mm2GunRadar == true
        v = 8
    end
    if v < 9 then
        -- gun radar no longer uses the pull sliders / toggle
        data.mm2GunPull, data.mm2GunRange, data.mm2GunSpeed = nil, nil, nil
        v = 9
    end
    if v < 10 then
        data.aimWallCheck = data.aimWallCheck == true
        data.aimPerfect = data.aimPerfect == true
        if type(data.aimSmooth) == "number" and data.aimSmooth > 8 then data.aimSmooth = 6 end
        if type(data.aimRange) == "number" and data.aimRange < 200 then data.aimRange = 200 end
        v = 10
    end
    if v < 11 then
        data.espTp = data.espTp ~= false
        if type(data.keys) == "table" then
            data.keys.espTp = data.keys.espTp or DEFAULT_KEYS.espTp
        end
        v = 11
    end
    data.version = v
    return data
end

local function applyConfigData(data)
    migrateConfig(data)
    if type(data.speed) == "number" then
        Cfg.speed = math.clamp(math.floor(data.speed + 0.5), SPEED_MIN, SPEED_MAX)
    end
    if type(data.flySpeed) == "number" then
        Cfg.flySpeed = math.clamp(math.floor(data.flySpeed + 0.5), FLY_MIN, FLY_MAX)
    end
    if type(data.freecamSpeed) == "number" then
        Cfg.freecamSpeed = math.clamp(math.floor(data.freecamSpeed + 0.5), FREECAM_MIN, FREECAM_MAX)
    end
    if type(data.speedBrake) == "number" then
        Cfg.speedBrake = math.clamp(math.floor(data.speedBrake + 0.5), 5, 60)
    end
    for _, k in ipairs(TOGGLE_KEYS) do
        if type(data[k]) == "boolean" then Cfg[k] = data[k] end
    end
    if type(data.auraRadius) == "number" then Cfg.auraRadius = math.clamp(math.floor(data.auraRadius + 0.5), 5, 60) end
    if type(data.hitboxScale) == "number" then Cfg.hitboxScale = math.clamp(data.hitboxScale, 1, 6) end
    if type(data.autoClickCps) == "number" then Cfg.autoClickCps = math.clamp(math.floor(data.autoClickCps + 0.5), 1, 60) end
    if type(data.espDistance) == "number" then Cfg.espDistance = math.clamp(math.floor(data.espDistance + 0.5), 0, 2000) end
    if type(data.jumpPower) == "number" then Cfg.jumpPower = math.clamp(math.floor(data.jumpPower + 0.5), 0, 500) end
    if type(data.camFov) == "number" then Cfg.camFov = math.clamp(math.floor(data.camFov + 0.5), 0, 130) end
    if type(data.gravity) == "number" then Cfg.gravity = math.clamp(math.floor(data.gravity + 0.5), 0, 400) end
    if type(data.boatSpeed) == "number" then Cfg.boatSpeed = math.clamp(math.floor(data.boatSpeed + 0.5), 0, 3) end
    if type(data.chestSpeed) == "number" then Cfg.chestSpeed = (data.chestSpeed >= 1 and data.chestSpeed <= 10) and math.floor(data.chestSpeed + 0.5) or 5 end
    if type(data.dangerRadius) == "number" then Cfg.dangerRadius = math.clamp(math.floor(data.dangerRadius + 0.5), 20, 100) end
    if type(data.themeChosen) == "boolean" then Cfg.themeChosen = data.themeChosen end
    if type(data.theme) == "string" and Cfg.themeChosen == true then
        for _, pr in ipairs(THEME_PRESETS) do
            if pr.name == data.theme then Cfg.theme = pr.name end
        end
        if data.theme == "Neon" then Cfg.theme = "Aurora" end
    end
    if type(data.uiScale) == "number" then Cfg.uiScale = math.clamp(math.floor(data.uiScale + 0.5), 70, 140) end
    if type(data.toasts) == "boolean" then Cfg.toasts = data.toasts end
    if type(data.hud) == "boolean" then Cfg.hud = data.hud end
    if data.panelStyle == "Manga" or data.panelStyle == "Comic" then Cfg.panelStyle = data.panelStyle end
    if data.panelStyle == "Lite" then Cfg.panelStyle, Cfg.liteUI = "Lite", true end
    if type(data.font) == "string" then
        for _, f in ipairs(FONT_PRESETS) do
            if f.name == data.font then Cfg.font = f.name end
        end
    end
    if type(data.textBoost) == "number" then Cfg.textBoost = math.clamp(math.floor(data.textBoost + 0.5), 0, 4) end
    if type(data.verifiedAt) == "number" then Cfg.verifiedAt = data.verifiedAt end
    if type(data.aimPriority) == "string" then
        local okp = { Crosshair = true, Distance = true, Health = true, Pointed = true, Nearest = true }
        if okp[data.aimPriority] then Cfg.aimPriority = data.aimPriority end
    end
    if type(data.aimFov) == "number" then Cfg.aimFov = math.clamp(math.floor(data.aimFov + 0.5), 5, 90) end
    if type(data.aimSmooth) == "number" then Cfg.aimSmooth = math.clamp(math.floor(data.aimSmooth + 0.5), 0, 30) end
    if type(data.aimRange) == "number" then Cfg.aimRange = math.clamp(math.floor(data.aimRange + 0.5), 10, 500) end
    if type(data.microStep) == "number" then Cfg.microStep = math.clamp(math.floor(data.microStep + 0.5), MICRO_MIN, MICRO_MAX) end
    if type(data.flySpoof) == "number" then Cfg.flySpoof = math.clamp(math.floor(data.flySpoof + 0.5), 0, 100) end
    -- noob sniper fields
    if type(data.noobMaxAge) == "number" then Cfg.noobMaxAge = math.clamp(math.floor(data.noobMaxAge + 0.5), 7, 3000) end
    if type(data.noobRatio) == "number" then Cfg.noobRatio = math.clamp(math.floor(data.noobRatio + 0.5), 10, 100) end
    if type(data.hopMaxTries) == "number" then Cfg.hopMaxTries = math.clamp(math.floor(data.hopMaxTries + 0.5), 1, 40) end
    if type(data.hopPending) == "boolean" then Cfg.hopPending = data.hopPending end
    if type(data.hopVerify) == "boolean" then Cfg.hopVerify = data.hopVerify end
    if type(data.hopTries) == "number" then Cfg.hopTries = math.clamp(math.floor(data.hopTries + 0.5), 0, 200) end
    if type(data.hopBad) == "table" then
        local clean = {}
        for _, id in ipairs(data.hopBad) do
            if type(id) == "string" and #id > 0 then table.insert(clean, id) end
            if #clean >= 60 then break end
        end
        Cfg.hopBad = clean
    end
    if type(data.recentGames) == "table" then
        local clean = {}
        for _, e in ipairs(data.recentGames) do
            if type(e) == "table" and type(e.id) == "number" and type(e.name) == "string" then
                table.insert(clean, { id = e.id, name = string.sub(e.name, 1, 60), t = type(e.t) == "number" and e.t or 0 })
                if #clean >= 25 then break end
            end
        end
        Cfg.recentGames = clean
    end
    if type(data.hopMax) == "number" then Cfg.hopMax = math.clamp(math.floor(data.hopMax + 0.5), 1, 30) end
    if type(data.panelW) == "number" then Cfg.panelW = math.clamp(math.floor(data.panelW), 680, 1000) end
    if type(data.panelH) == "number" then Cfg.panelH = math.clamp(math.floor(data.panelH), 380, 800) end
    if type(data.posX) == "number" and type(data.posY) == "number" then
        Cfg.posX, Cfg.posY = data.posX, data.posY
    end
    if type(data.volume) == "number" then Cfg.volume = math.clamp(math.floor(data.volume + 0.5), 0, 100) end
    if type(data.perGame) == "boolean" then Cfg.perGame = data.perGame end
    if type(data.keys) == "table" then
        for action in pairs(DEFAULT_KEYS) do
            local name = data.keys[action]
            if type(name) == "string" and name ~= "Unknown" then
                local okk, kc = pcall(function() return Enum.KeyCode[name] end)
                if okk and kc then Cfg.keys[action] = name end
            end
        end
    end
    if type(data.profiles) == "table" then
        for i = 1, 3 do
            local pr = data.profiles[tostring(i)]
            if type(pr) == "table" and type(pr.speed) == "number" and type(pr.flySpeed) == "number" then
                local clean = {
                    speed = math.clamp(math.floor(pr.speed + 0.5), SPEED_MIN, SPEED_MAX),
                    flySpeed = math.clamp(math.floor(pr.flySpeed + 0.5), FLY_MIN, FLY_MAX),
                }
                for _, k in ipairs(PROFILE_TOGGLES) do clean[k] = pr[k] == true end
                Cfg.profiles[tostring(i)] = clean
            end
        end
    end
    if type(data.waypoints) == "table" then
        Cfg.waypoints = {}
        for i = 1, WAYPOINT_SLOTS do
            local w = data.waypoints[tostring(i)]
            if type(w) == "table" and type(w.cf) == "table" and #w.cf == 12 then
                local good = true
                for _, n in ipairs(w.cf) do if type(n) ~= "number" or n ~= n then good = false end end
                if good then
                    Cfg.waypoints[tostring(i)] = { name = tostring(w.name or ("Slot " .. i)):sub(1, 18), cf = w.cf }
                end
            end
        end
    end
end

local function loadConfig()
    local data, wasPlain = readCfgFile(CONFIG_FILE)
    if not data then return false end
    applyConfigData(data)
    if Cfg.perGame then
        local gdata = readCfgFile(GAME_CONFIG_FILE)
        if gdata then
            local keepVerified, keepPerGame, keepRecent = Cfg.verifiedAt, Cfg.perGame, Cfg.recentGames
            applyConfigData(gdata)
            Cfg.verifiedAt, Cfg.perGame = keepVerified or Cfg.verifiedAt, keepPerGame
            Cfg.recentGames = keepRecent
        end
    end
    if wasPlain then task.defer(function() pcall(saveConfig) end) end
    return true
end

local saveToken = 0
local function scheduleSave()
    saveToken += 1
    local mine = saveToken
    task.delay(0.6, function()
        if mine == saveToken and Runtime.alive then pcall(saveConfig) end
    end)
end

local function applyTheme(name)
    if not setThemeColors(name) then return end
    Cfg.theme = name
    Cfg.themeChosen = true
    if ScreenGui then
        ThemeFx.finish()
        local items = ThemeFx.collect()
        local roles = { Accent = Theme.Accent, Accent2 = Theme.Accent2, OnAccent = Theme.OnAccent }
        for _, it in ipairs(items) do
            if it.kps then
                for _, k in ipairs(it.kps) do if k.role then k.to = roles[k.role] end end
            else
                it.to = roles[it.role]
            end
        end
        ThemeFx.items, ThemeFx.t = items, 0
    end
    scheduleSave()
end

local function styleText(inst)
    if not TEXT_CLASSES[inst.ClassName] then return end
    if inst:GetAttribute("NoFont") or inst.Font == Enum.Font.RobotoMono then return end
    local base = inst:GetAttribute("BaseSize")
    if not base then
        base = inst.TextSize
        inst:SetAttribute("BaseSize", base)
    end
    local fp = fontPreset(Cfg.font)
    local boost = inst:GetAttribute("NoBoost") and 0 or (Cfg.textBoost or 0)
    inst.Font = fp.font
    inst.TextSize = base + boost + fp.off
end

local styleToken = 0
local function applyTextStyle(immediate)
    local function run()
        if not ScreenGui then return end
        for _, d in ipairs(ScreenGui:GetDescendants()) do pcall(styleText, d) end
    end
    if immediate then run() return end
    styleToken += 1
    local tok = styleToken
    task.delay(0.12, function()
        if tok == styleToken then run() end
    end)
end

-- ============================================================
-- 6. PHYSICS / CHEAT SYSTEMS
-- ============================================================

-- ---------- 6a. God Mode ----------
local God = {}

function God.revive(hum)
    pcall(function()
        if hum.Health <= 0 then
            hum.Health = hum.MaxHealth
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
end

function God.step(hum)
    if not Cfg.godMode or not hum then return end
    if hum.Health <= 0 then
        God.revive(hum)
    elseif hum.Health < hum.MaxHealth then
        hum.Health = hum.MaxHealth
    end
end

function God.restore() end

-- ---------- 6b. Smart Invisibility ----------
local originalVisual = setmetatable({}, { __mode = "k" })
local originalDisplay = setmetatable({}, { __mode = "k" })

local Invis = {}

function Invis.hide(inst)
    pcall(function()
        if inst:IsA("BasePart") then
            if originalVisual[inst] == nil then
                originalVisual[inst] = { t = inst.Transparency, l = inst.LocalTransparencyModifier, q = inst.CanQuery }
            end
            inst.Transparency = 1
            inst.LocalTransparencyModifier = 1
            inst.CanQuery = false
        elseif inst:IsA("Decal") then
            if originalVisual[inst] == nil then originalVisual[inst] = { t = inst.Transparency } end
            inst.Transparency = 1
        end
    end)
end

function Invis.setNameTag(hum, hidden)
    pcall(function()
        if hidden then
            if originalDisplay[hum] == nil then
                originalDisplay[hum] = hum.DisplayDistanceType
            end
            hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        else
            local orig = originalDisplay[hum]
            if orig ~= nil then
                hum.DisplayDistanceType = orig
                originalDisplay[hum] = nil
            end
        end
    end)
end

function Invis.applyToCharacter(char)
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do Invis.hide(d) end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        Invis.setNameTag(hum, true)
        if hum.Health > 0 and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
    end
end

function Invis.restore()
    for inst, data in pairs(originalVisual) do
        pcall(function()
            if inst:IsA("BasePart") then
                inst.Transparency = data.t
                inst.LocalTransparencyModifier = data.l or 0
                inst.CanQuery = data.q ~= false
            elseif inst:IsA("Decal") then
                inst.Transparency = data.t
            end
        end)
        originalVisual[inst] = nil
    end
    for hum in pairs(originalDisplay) do Invis.setNameTag(hum, false) end
end

function Invis.step(hum)
    if not Cfg.invisible then return end
    for inst in pairs(originalVisual) do
        if inst and inst.Parent and inst:IsA("BasePart") then
            if inst.LocalTransparencyModifier ~= 1 then inst.LocalTransparencyModifier = 1 end
            if inst.Transparency ~= 1 then inst.Transparency = 1 end
            if inst.CanQuery ~= false then inst.CanQuery = false end
        end
    end
    if hum then
        if hum.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
            Invis.setNameTag(hum, true)
        end
        if hum.Health <= 0 then
            God.revive(hum)
        elseif hum.Health < hum.MaxHealth then
            hum.Health = hum.MaxHealth
        end
    end
end

local descendantConn = nil
local healthConn = nil

local function hookCharacter(char)
    if descendantConn then descendantConn:Disconnect(); descendantConn = nil end
    if healthConn then healthConn:Disconnect(); healthConn = nil end
    if not char then return end
    pcall(function()
        if Cfg.invisible then Invis.applyToCharacter(char) end
        if Cfg.godMode then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then hum.Health = hum.MaxHealth end
        end
        descendantConn = char.DescendantAdded:Connect(function(d)
            pcall(function()
                if Cfg.invisible then Invis.hide(d) end
            end)
        end)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            healthConn = hum.HealthChanged:Connect(function(h)
                pcall(function()
                    if (Cfg.godMode or Cfg.invisible) and h > 0 and h < hum.MaxHealth then
                        hum.Health = hum.MaxHealth
                    elseif (Cfg.godMode or Cfg.invisible) and h <= 0 then
                        God.revive(hum)
                    end
                end)
            end)
        end
    end)
end

-- ---------- 6c. Anti-Trip ----------
local AntiTrip = { humanoid = nil, att = nil, align = nil, lastFlatLook = Vector3.new(0, 0, -1) }

local blockedStates = {}
for _, name in ipairs({ "Ragdoll", "FallingDown", "Tripping" }) do
    local ok, item = pcall(function() return Enum.HumanoidStateType[name] end)
    if ok and item then table.insert(blockedStates, item) end
end

local function setBlockedStates(hum, enabled)
    for _, state in ipairs(blockedStates) do
        pcall(function() hum:SetStateEnabled(state, enabled) end)
    end
end

function AntiTrip.destroyAligner()
    if AntiTrip.align then pcall(function() AntiTrip.align:Destroy() end); AntiTrip.align = nil end
    if AntiTrip.att then pcall(function() AntiTrip.att:Destroy() end); AntiTrip.att = nil end
end

function AntiTrip.ensureAligner(hrp)
    if AntiTrip.att and AntiTrip.align
        and AntiTrip.att.Parent == hrp and AntiTrip.align.Parent == hrp then
        return
    end
    AntiTrip.destroyAligner()
    AntiTrip.att = create("Attachment", { Name = "EkantoUprightAtt" }, hrp)
    AntiTrip.align = create("AlignOrientation", {
        Name = "EkantoUpright",
        Mode = Enum.OrientationAlignmentMode.OneAttachment,
        Attachment0 = AntiTrip.att,
        RigidityEnabled = false,
        MaxTorque = 90000,
        Responsiveness = 150,
        ReactionTorqueEnabled = false,
        CFrame = hrp.CFrame.Rotation,
    }, hrp)
end

function AntiTrip.engage(hum)
    if AntiTrip.humanoid ~= hum then
        if AntiTrip.humanoid then setBlockedStates(AntiTrip.humanoid, true) end
        AntiTrip.humanoid = hum
        setBlockedStates(hum, false)
    end
end

function AntiTrip.release()
    if AntiTrip.humanoid then
        setBlockedStates(AntiTrip.humanoid, true)
        AntiTrip.humanoid = nil
    end
    AntiTrip.destroyAligner()
end

function AntiTrip.reset()
    AntiTrip.humanoid = nil
    AntiTrip.destroyAligner()
end

function AntiTrip.step(hrp, hum, moving, moveDir, dt)
    local current = hum:GetState()
    for _, state in ipairs(blockedStates) do
        if current == state then hum:ChangeState(Enum.HumanoidStateType.GettingUp); break end
    end
    if hum.PlatformStand then hum.PlatformStand = false end

    AntiTrip.ensureAligner(hrp)
    local look = hrp.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.1 then flat = AntiTrip.lastFlatLook else flat = flat.Unit end
    if moving and hum.AutoRotate then
        local dirFlat = Vector3.new(moveDir.X, 0, moveDir.Z)
        if dirFlat.Magnitude > 0.01 then
            dirFlat = dirFlat.Unit
            local mix = flat:Lerp(dirFlat, math.clamp(dt * 14, 0, 1))
            if mix.Magnitude < 0.05 then mix = dirFlat end
            flat = mix.Unit
        end
    end
    AntiTrip.lastFlatLook = flat
    AntiTrip.align.CFrame = CFrame.lookAt(Vector3.zero, flat)
    AntiTrip.align.Enabled = true
end

-- ---------- 6d. Fly ----------
local Fly = { vel = Vector3.zero, phase = 0 }

function Fly.ensure(hrp) end
function Fly.destroyInstances() end

function Fly.reset()
    Fly.vel = Vector3.zero
    Fly.phase = 0
    Fly.tilt = 0
    Fly.heading = nil
end

function Fly.enable(hrp, hum)
    Fly.reset()
    hum.PlatformStand = true
    if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
end

function Fly.step(hrp, hum, dt)
    local cam = workspace.CurrentCamera
    if not cam then return end
    hum.PlatformStand = true

    local target = Vector3.zero
    if not UserInputService:GetFocusedTextBox() then
        local look = cam.CFrame.LookVector
        local right = cam.CFrame.RightVector
        local dir = Vector3.zero
        local up = Vector3.new(0, 1, 0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += look end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= look end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += right end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= right end
        -- vertical: ONLY Space (E/Q/Shift removed)
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += up end
        if dir.Magnitude > 0.01 then target = dir.Unit * Cfg.flySpeed end
    end

    local alpha = 1 - math.exp(-FLY_SMOOTHING * dt)
    Fly.vel = Fly.vel:Lerp(target, alpha)
    if target.Magnitude < 0.01 and Fly.vel.Magnitude < 0.4 then Fly.vel = Vector3.zero end

    Fly.phase += dt

    local blend = math.clamp((Cfg.flySpoof or 100) / 100, 0, 1)
    local gravityComp = Vector3.new(0, workspace.Gravity * dt, 0)

    local jitter = Vector3.new(
        math.sin(Fly.phase * 6.1) * 0.10,
        math.sin(Fly.phase * 4.7 + 1.3) * 0.10,
        math.cos(Fly.phase * 5.5) * 0.10)

    hrp.AssemblyLinearVelocity = Fly.vel * blend + gravityComp + jitter

    local move = Fly.vel * (1 - blend) * dt

    local pos = hrp.Position + move
    -- turn with the camera only while moving, so a hovering character can be viewed from any side
    local source = hrp.CFrame.LookVector
    if Vector3.new(target.X, 0, target.Z).Magnitude > 0.01 then
        source = cam.CFrame.LookVector
    elseif Fly.heading then
        source = Fly.heading
    end
    local flat = Vector3.new(source.X, 0, source.Z)
    if flat.Magnitude > 0.01 then Fly.heading = flat.Unit end
    if Fly.heading then
        -- HumanoidRootPart rotation replicates, so other players see the flat dash lean
        Fly.tilt = Cfg.motionFx and math.clamp((Fly.vel.Magnitude - 5) / 25, 0, 1) or 0
        hrp.CFrame = CFrame.lookAt(pos, pos + Fly.heading) * CFrame.Angles(math.rad(-76 * Fly.tilt), 0, 0)
    end
end

function Fly.disable()
    local carry = Fly.vel
    Fly.reset()
    local _, hum, hrp = getCharacterParts()
    if hum then
        hum.PlatformStand = false
        if hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Freefall) end
    end
    if hrp then
        local look = hrp.CFrame.UpVector * Vector3.new(1, 0, 1) + hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
        if look.Magnitude > 0.01 then hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + look.Unit) end
        hrp.AssemblyLinearVelocity = Vector3.zero
        if carry.Magnitude > 0.5 then
            task.spawn(function()
                pcall(function()
                    for i = 1, 8 do
                        if not Runtime.alive or Runtime.mode ~= "idle" or not hrp.Parent then return end
                        local horizontal = Vector3.new(carry.X, 0, carry.Z) * (1 - i / 8)
                        local v = hrp.AssemblyLinearVelocity
                        hrp.AssemblyLinearVelocity = Vector3.new(horizontal.X, math.min(v.Y, 0), horizontal.Z)
                        RunService.Heartbeat:Wait()
                    end
                end)
            end)
        end
    end
end

-- ---------- 6d2. Freecam ----------
local Freecam = { active = false, yaw = 0, pitch = 0, pos = Vector3.zero, savedType = nil, savedWalk = nil,
    savedUseJump = nil, savedJumpPower = nil, savedJumpHeight = nil,
    mouseConn = nil, hud = nil, hudLabel = nil, locked = false, keyConn = nil,
    lookConn = nil, lookDelta = Vector2.zero }
local FREECAM_BIND = "EkantoFreecam"
local FREECAM_LOCK_KEY = Enum.KeyCode.Z   -- toggles the mouse lock while in freecam

function Freecam.ensureHud()
    if Freecam.hud and Freecam.hud.Parent then return end
    local h = create("Frame", {
        Name = "FreecamHud",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -22),
        Size = UDim2.fromOffset(440, 30),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0, Active = false, ZIndex = 70,
    }, ScreenGui)
    addCorner(h, 9)
    addStroke(h, Theme.Hairline, 1, 0.45)
    Freecam.hudLabel = create("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Text = "FREECAM   WASD move   SPACE up   SHIFT down   HOLD RIGHT MOUSE look   Z mouse lock   V exit",
        TextSize = 12, TextColor3 = Theme.Text,
    }, h)
    Freecam.hud = h
end

function Freecam.hideHud()
    if Freecam.hud then pcall(function() Freecam.hud:Destroy() end) end
    Freecam.hud, Freecam.hudLabel = nil, nil
end

-- body freeze: no walking, no jumping while the camera is detached
function Freecam.freeze(hum)
    if not hum then return end
    if Freecam.savedWalk == nil then
        Freecam.savedWalk = hum.WalkSpeed
        Freecam.savedUseJump = hum.UseJumpPower
        Freecam.savedJumpPower = hum.JumpPower
        Freecam.savedJumpHeight = hum.JumpHeight
    end
    if hum.WalkSpeed ~= 0 then hum.WalkSpeed = 0 end
    pcall(function()
        if not hum.UseJumpPower then hum.UseJumpPower = true end
        if hum.JumpPower ~= 0 then hum.JumpPower = 0 end
    end)
end

function Freecam.thaw(hum)
    if not hum then return end
    pcall(function()
        if Freecam.savedWalk ~= nil then hum.WalkSpeed = Freecam.savedWalk end
        if Freecam.savedUseJump ~= nil then hum.UseJumpPower = Freecam.savedUseJump end
        if Freecam.savedJumpPower ~= nil then hum.JumpPower = Freecam.savedJumpPower end
        if Freecam.savedJumpHeight ~= nil then hum.JumpHeight = Freecam.savedJumpHeight end
    end)
    Freecam.savedWalk, Freecam.savedUseJump = nil, nil
    Freecam.savedJumpPower, Freecam.savedJumpHeight = nil, nil
end

-- Mouse lock is OFF by default and only changes when you press the lock key.
-- locked   = cursor hidden, mouse moves the camera directly
-- unlocked = normal cursor, hold the right mouse button to look around
function Freecam.setLock(on)
    Freecam.locked = on and true or false
    pcall(function()
        UserInputService.MouseBehavior = Freecam.locked and Enum.MouseBehavior.LockCenter
            or Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = not Freecam.locked
    end)
end

function Freecam.enable()
    local cam = workspace.CurrentCamera
    if not cam or Freecam.active then return end
    Freecam.active = true
    Freecam.pos = cam.CFrame.Position
    local rx, ry = cam.CFrame:ToEulerAnglesYXZ()
    Freecam.pitch, Freecam.yaw = rx, ry
    Freecam.savedType = cam.CameraType
    cam.CameraType = Enum.CameraType.Scriptable
    local _, hum = getCharacterParts()
    Freecam.freeze(hum)

    -- starts unlocked; the lock key switches it. While locked, the default camera module
    -- keeps resetting MouseBehavior, so it is forced back on every change.
    Freecam.setLock(false)
    if Freecam.mouseConn then pcall(function() Freecam.mouseConn:Disconnect() end) end
    Freecam.mouseConn = UserInputService:GetPropertyChangedSignal("MouseBehavior"):Connect(function()
        if Freecam.active and Freecam.locked
            and UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
            pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter end)
        end
    end)
    if Freecam.keyConn then pcall(function() Freecam.keyConn:Disconnect() end) end
    Freecam.keyConn = UserInputService.InputBegan:Connect(function(input, processed)
        if processed or not Freecam.active then return end
        if input.KeyCode == FREECAM_LOCK_KEY and not UserInputService:GetFocusedTextBox() then
            Freecam.setLock(not Freecam.locked)
            Toast.show(Freecam.locked and "Freecam mouse lock ON" or "Freecam mouse lock OFF",
                Freecam.locked and Theme.Accent2 or Theme.Off, 1.5)
        end
    end)

    -- Mouse look reads the mouse-move EVENT delta. GetMouseDelta() only returns anything while
    -- the mouse is locked, so with the cursor free (hold right mouse to look) it was always
    -- zero — that is why the mouse never turned the freecam.
    if Freecam.lookConn then pcall(function() Freecam.lookConn:Disconnect() end) end
    Freecam.lookDelta = Vector2.zero
    Freecam.lookConn = UserInputService.InputChanged:Connect(function(input)
        if Freecam.active and input.UserInputType == Enum.UserInputType.MouseMovement then
            Freecam.lookDelta += Vector2.new(input.Delta.X, input.Delta.Y)
        end
    end)

    Freecam.ensureHud()
    pcall(function() RunService:UnbindFromRenderStep(FREECAM_BIND) end)
    -- bind AFTER the game camera (Camera.Value + 2) so our CFrame + mouse lock win
    RunService:BindToRenderStep(FREECAM_BIND, Enum.RenderPriority.Camera.Value + 2, function(dt)
        pcall(Freecam.step, dt)
    end)
end

function Freecam.step(dt)
    if not Freecam.active then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    if Freecam.locked and UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
        pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter end)
    end
    if cam.CameraType ~= Enum.CameraType.Scriptable then
        cam.CameraType = Enum.CameraType.Scriptable
    end

    local sens = 0.0026
    local rmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    if not Freecam.locked then
        -- while right mouse is held, pin the cursor in place (like the normal camera does) so
        -- it can't run off the edge of the screen and stop turning
        local want = rmb and Enum.MouseBehavior.LockCurrentPosition or Enum.MouseBehavior.Default
        if UserInputService.MouseBehavior ~= want then
            pcall(function() UserInputService.MouseBehavior = want end)
        end
    end
    local delta = Freecam.lookDelta
    Freecam.lookDelta = Vector2.zero
    if Freecam.locked or rmb then
        Freecam.yaw -= delta.X * sens
        Freecam.pitch = math.clamp(Freecam.pitch - delta.Y * sens, math.rad(-89), math.rad(89))
    end
    local rot = CFrame.fromEulerAnglesYXZ(Freecam.pitch, Freecam.yaw, 0)

    local shiftDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
        or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)

    local move = Vector3.zero
    if not UserInputService:GetFocusedTextBox() then
        local fwd, right, up = rot.LookVector, rot.RightVector, Vector3.new(0, 1, 0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += fwd end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= fwd end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += right end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= right end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += up end
        if shiftDown or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= up end
    end
    if move.Magnitude > 0.01 then move = move.Unit * (Cfg.freecamSpeed or 60) * dt end
    Freecam.pos += move
    cam.CFrame = CFrame.new(Freecam.pos) * rot

    -- SHIFT চাপা থাকলে নিচের নাম/বারটা remove হয়ে যাবে
    if Freecam.hud then
        local want = not shiftDown
        if Freecam.hud.Visible ~= want then Freecam.hud.Visible = want end
    end

    local _, hum = getCharacterParts()
    Freecam.freeze(hum)
end

function Freecam.goto()
    local _, _, hrp = getCharacterParts()
    if hrp then
        hrp.CFrame = CFrame.new(Freecam.pos + Vector3.new(0, 2.5, 0))
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end

function Freecam.disable()
    if not Freecam.active then return end
    Freecam.active = false
    pcall(function() RunService:UnbindFromRenderStep(FREECAM_BIND) end)
    if Freecam.mouseConn then pcall(function() Freecam.mouseConn:Disconnect() end); Freecam.mouseConn = nil end
    if Freecam.keyConn then pcall(function() Freecam.keyConn:Disconnect() end); Freecam.keyConn = nil end
    if Freecam.lookConn then pcall(function() Freecam.lookConn:Disconnect() end); Freecam.lookConn = nil end
    Freecam.hideHud()
    local cam = workspace.CurrentCamera
    if cam and Freecam.savedType then cam.CameraType = Freecam.savedType end
    local _, hum = getCharacterParts()
    Freecam.thaw(hum)
    Freecam.savedType = nil
    Freecam.locked = false
    pcall(function()
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    end)
end

-- ============================================================
-- 6e. SPEED
-- ============================================================
local Speed = {
    acc = 0, phase = 0, tick = 0,
    groundOff = 3, lastSafe = nil, rescueAt = 0, attachReady = false,
}

local sweepParams = RaycastParams.new()
sweepParams.FilterType = Enum.RaycastFilterType.Exclude
sweepParams.IgnoreWater = true
-- coins, map-vote pads and other touch triggers are CanCollide = false: the speed
-- sweep must walk straight through them instead of treating them as a step to climb
sweepParams.RespectCanCollide = true

-- raycast for the speed sweep that also skips small pickups (coins etc.) even if the
-- game left them collidable, so touching them never lifts you up
function Speed.cast(origin, vec)
    local hit
    for _ = 1, 4 do
        hit = workspace:Raycast(origin, vec, sweepParams)
        if not hit then return nil end
        local inst = hit.Instance
        local sz = inst.Size
        local tiny = sz.X < 2.5 and sz.Y < 2.5 and sz.Z < 2.5
        if inst.CanCollide and not tiny then return hit end
        local list = sweepParams.FilterDescendantsInstances
        table.insert(list, inst)
        sweepParams.FilterDescendantsInstances = list
    end
    return nil
end

-- True only when there is genuinely nothing solid below you: a real void. A long fall onto
-- the ground, a roof, or into the sea is a NORMAL fall and must never be "rescued". Cached for
-- 0.25 s so a long fall costs at most four raycasts a second.
function Speed.noGroundBelow(char, hrp)
    local now = os.clock()
    if now - (Speed.voidAt or 0) < 0.25 then return Speed.voidCached == true end
    Speed.voidAt = now
    sweepParams.FilterDescendantsInstances = { char }
    local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -5000, 0), sweepParams)
    Speed.voidCached = (hit == nil)
    return Speed.voidCached
end

function Speed.reset()
    Speed.acc, Speed.phase, Speed.tick = 0, 0, 0
    Speed.lastSafe = nil
    Speed.rescueAt = 0
end

local function speedLegacyStep(hrp, hum, moveDir)
    local dir = moveDir.Unit
    local v = hrp.AssemblyLinearVelocity
    hrp.AssemblyLinearVelocity = Vector3.new(dir.X * Cfg.speed, v.Y, dir.Z * Cfg.speed)
    if hum.WalkSpeed ~= Cfg.speed then hum.WalkSpeed = Cfg.speed end
end

function Speed.calcGroundOff(char, hrp)
    sweepParams.FilterDescendantsInstances = { char }
    local d = Speed.cast(hrp.Position + Vector3.new(0, 2, 0), Vector3.new(0, -16, 0))
    Speed.groundOff = d and math.clamp(hrp.Position.Y - d.Position.Y, 2, 6) or 3
end

function Speed.sweep(char, hrp, dir, dist)
    if dist <= 0.0005 then return end
    sweepParams.FilterDescendantsInstances = { char }

    local base = hrp.Position
    local origin = base + Vector3.new(0, 0.75, 0)
    local hit = Speed.cast(origin, dir * (dist + 0.45))

    if hit and hit.Normal.Y < 0.5 then
        local over = Speed.cast(hit.Position + Vector3.new(0, 2.9, 0), dir * (dist + 0.9))
        if not over then
            local down = Speed.cast(hit.Position + dir * 0.9 + Vector3.new(0, 3.6, 0),
                Vector3.new(0, -9, 0))
            if down and (down.Position.Y - base.Y) < 3.6 then
                local cf = hrp.CFrame
                local targetY = down.Position.Y + Speed.groundOff
                hrp.CFrame = CFrame.new(cf.X + dir.X * 1.0, targetY, cf.Z + dir.Z * 1.0) * (cf - cf.Position)
                return
            end
        end
        local travel = math.max(0, (hit.Position - origin).Magnitude - 0.32)
        local move = math.min(travel, dist)
        hrp.CFrame = hrp.CFrame + dir * move
        local rem = dist - move
        if rem > 0.05 then
            local slide = dir - hit.Normal * dir:Dot(hit.Normal)
            if slide.Magnitude > 0.05 then
                hrp.CFrame = hrp.CFrame + slide.Unit * math.min(rem, dist * 0.7)
            end
        end
        return
    end

    hrp.CFrame = hrp.CFrame + dir * dist
    if hit then
        local down = Speed.cast(hrp.Position + Vector3.new(0, 4.5, 0), Vector3.new(0, -10, 0))
        if down then
            local targetY = down.Position.Y + Speed.groundOff
            if math.abs(targetY - hrp.Position.Y) < 4.5 then
                local cf = hrp.CFrame
                hrp.CFrame = CFrame.new(cf.X, targetY, cf.Z) * (cf - cf.Position)
            end
        end
    end
end

function Speed.step(hrp, hum, dt)
    local char = LocalPlayer.Character
    local moveDir = hum.MoveDirection
    local moving = moveDir.Magnitude > 0

    if Cfg.fallRescue then
        if hum.FloorMaterial ~= Enum.Material.Air then
            Speed.lastSafe = hrp.Position
        elseif Speed.lastSafe and hrp.Position.Y < (Speed.lastSafe.Y - 70)
            and Speed.noGroundBelow(char, hrp) then
            -- (before this check, ANY fall of 70+ studs below the last spot you stood on yanked
            -- you back up there, which is the rubber-band you saw when dropping from the sky)
            if os.clock() - Speed.rescueAt > 1.0 then
                Speed.rescueAt = os.clock()
                hrp.CFrame = CFrame.new(Speed.lastSafe + Vector3.new(0, 3, 0))
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                Speed.acc = 0
            end
        end
    end

    if not moving then
        Speed.acc = 0
        local v = hrp.AssemblyLinearVelocity
        local keep = math.exp(-(Cfg.speedBrake or SPEED_BRAKE_DEFAULT) * dt)
        local nx, nz = v.X * keep, v.Z * keep
        if math.abs(nx) < 0.12 then nx = 0 end
        if math.abs(nz) < 0.12 then nz = 0 end
        hrp.AssemblyLinearVelocity = Vector3.new(nx, v.Y, nz)
        AntiTrip.step(hrp, hum, false, moveDir, dt)
        return
    end

    local dir = moveDir.Unit

    if Cfg.speedLegacy then
        speedLegacyStep(hrp, hum, moveDir)
    else
        local base = (hum.WalkSpeed > 0) and hum.WalkSpeed or DEFAULT_WALKSPEED
        local micro = math.clamp((Cfg.microStep or 20) / 100, MICRO_MIN / 100, MICRO_MAX / 100)

        Speed.acc += math.max(0, Cfg.speed - base) * dt

        local dist = Speed.acc
        Speed.acc = 0
        if dist > 0.0005 then
            local steps = math.clamp(math.ceil(dist / micro), 1, SWEEP_SUBSTEPS)
            local inc = dist / steps
            for _ = 1, steps do
                Speed.sweep(char, hrp, dir, inc)
            end
        end

        Speed.phase += dt
        Speed.tick += 1

        if Cfg.netSleep and Speed.tick % SLEEP_PERIOD ~= 0 then
            local osc = 0.94 + 0.12 * math.sin(Speed.phase * 7.3)
            local v = hrp.AssemblyLinearVelocity
            hrp.AssemblyLinearVelocity = Vector3.new(dir.X * base * osc, v.Y, dir.Z * base * osc)
        end
    end

    AntiTrip.step(hrp, hum, true, moveDir, dt)
end

function Speed.exit()
    Speed.reset()
    pcall(function()
        local _, hum = getCharacterParts()
        if hum and Cfg.speedLegacy and hum.WalkSpeed ~= DEFAULT_WALKSPEED then
            hum.WalkSpeed = DEFAULT_WALKSPEED
        end
    end)
    AntiTrip.release()
end

-- ---------- 6e2. Anti-Fling / Anti-Void ----------
local antiFlingStep
do
    local safeCF, safeAt, lastToast = nil, 0, 0
    antiFlingStep = function()
        if not Cfg.antiFling then return end
        local char, hum, hrp = getCharacterParts()
        if not hrp or not hum then return end
        -- 1) other players cannot push you: their body parts stop colliding with you
        --    (fling exploits work only through collision)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local c = plr.Character
                if c then
                    for _, p in ipairs(c:GetChildren()) do
                        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
                    end
                    local ph = c:FindFirstChild("HumanoidRootPart")
                    if ph and ph.CanCollide then ph.CanCollide = false end
                end
            end
        end
        -- 2) remember the last safe ground spot
        local now = os.clock()
        local v = hrp.AssemblyLinearVelocity
        local w = hrp.AssemblyAngularVelocity
        local scripted = Cfg.fly or Cfg.autoChest or Cfg.freecam
        if not scripted and now - safeAt > 0.25 and hum.FloorMaterial ~= Enum.Material.Air
            and v.Magnitude < 70 and hum.Health > 0 then
            safeCF = hrp.CFrame
            safeAt = now
        end
        -- 3) a fling = huge speed or spin: cancel it, go back to the safe spot
        -- only SIDEWAYS or UPWARD speed counts as a fling. Falling from the sky naturally builds
        -- well past 320 studs/s straight down; counting that is what snapped you back up after a
        -- long drop (and adding run speed on top pushed the total over the limit even sooner)
        local flatSpeed = Vector3.new(v.X, 0, v.Z).Magnitude
        local flung = ((flatSpeed > 320 or v.Y > 320) and not scripted) or w.Magnitude > 90
        if flung then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            for _, p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") then
                    p.AssemblyLinearVelocity = Vector3.zero
                    p.AssemblyAngularVelocity = Vector3.zero
                end
            end
            if safeCF and (hrp.Position - safeCF.Position).Magnitude > 40 then
                hrp.CFrame = safeCF + Vector3.new(0, 3, 0)
            end
            if now - lastToast > 3 then
                lastToast = now
                Toast.show("Anti-Fling: fling blocked", Theme.Accent2, 2)
            end
        end
        -- 4) void: fell under the map -> back to safe ground
        local voidY = workspace.FallenPartsDestroyHeight + 150
        if hrp.Position.Y < voidY or (v.Y < -300 and safeCF and hrp.Position.Y < safeCF.Position.Y - 120
            and Speed.noGroundBelow(char, hrp)) then
            if safeCF then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.CFrame = safeCF + Vector3.new(0, 3, 0)
            else
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.CFrame = CFrame.new(hrp.Position.X, 150, hrp.Position.Z)
            end
        end
    end
end

-- ---------- 6e3. Jump / Auto-jump ----------
local function jumpStep()
    local _, hum, hrp = getCharacterParts()
    if not hum or not hrp then return end
    if Cfg.jumpPower and Cfg.jumpPower > 0 then
        pcall(function()
            hum.UseJumpPower = true
            if hum.JumpPower ~= Cfg.jumpPower then hum.JumpPower = Cfg.jumpPower end
        end)
    end
    if Cfg.autoJump then
        if hum.FloorMaterial ~= Enum.Material.Air and hum.MoveDirection.Magnitude > 0.1 then
            hum.Jump = true
        end
    end
end

-- ---------- 6e4. Auto Clicker ----------
local AutoClick = { acc = 0 }

local function autoClickStep(dt)
    if not Cfg.autoClick then return end
    local cps = math.clamp(Cfg.autoClickCps or 10, 1, 60)
    local interval = 1 / cps
    AutoClick.acc += dt
    if AutoClick.acc < interval then return end
    AutoClick.acc = AutoClick.acc % interval
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
end

-- ---------- 6f. Melee Aura ----------
local Aura = { token = 0, cooldowns = setmetatable({}, { __mode = "k" }), lastSwing = 0 }

local auraParams = OverlapParams.new()
auraParams.FilterType = Enum.RaycastFilterType.Exclude
auraParams.MaxParts = 300

local function findHumanoidModel(part)
    local node = part
    while node and node ~= workspace do
        if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return node end
        node = node.Parent
    end
    return nil
end

local function swingTool(char)
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return false end
    return pcall(function() tool:Activate() end)
end

function Aura.scan()
    if not Cfg.aura then return end
    local char, hum, hrp = getCharacterParts()
    if not (char and hum and hrp) or hum.Health <= 0 then return end

    auraParams.FilterDescendantsInstances = { char }

    local ok, parts = pcall(function()
        return workspace:GetPartBoundsInRadius(hrp.Position, Cfg.auraRadius or AURA_RADIUS_DEFAULT, auraParams)
    end)
    if not ok or not parts then return end

    local handled, now = {}, os.clock()
    local anyTarget = false

    for _, part in ipairs(parts) do
        local model = findHumanoidModel(part)
        if model and model ~= char and not handled[model] then
            handled[model] = true
            local isPlayer = Players:GetPlayerFromCharacter(model) ~= nil
            local friendly = isFriendly(model)
            if ((not isPlayer) or Cfg.auraPlayers) and not friendly then
                local targetHum = model:FindFirstChildOfClass("Humanoid")
                local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                if targetHum and targetHum.Health > 0 and root and not root.Anchored then
                    anyTarget = true
                    local last = Aura.cooldowns[model]
                    if not last or now - last >= AURA_COOLDOWN then
                        Aura.cooldowns[model] = now
                        local offset = root.Position - hrp.Position
                        local flat = Vector3.new(offset.X, 0, offset.Z)
                        if flat.Magnitude < 0.1 then
                            local look = hrp.CFrame.LookVector
                            flat = Vector3.new(look.X, 0, look.Z)
                        end
                        flat = flat.Unit
                        pcall(function()
                            root.AssemblyLinearVelocity = flat * AURA_PUSH + Vector3.new(0, AURA_LIFT, 0)
                            root.AssemblyAngularVelocity = Vector3.new(
                                math.random(-40, 40), math.random(-40, 40), math.random(-40, 40))
                        end)
                    end
                end
            end
        end
    end

    if anyTarget and now - Aura.lastSwing >= AURA_SWING_INTERVAL then
        Aura.lastSwing = now
        swingTool(char)
    end
end

function Aura.stop()
    Aura.token += 1
    if Aura.handle then Loop.remove(Aura.handle); Aura.handle = nil end
    table.clear(Aura.cooldowns)
end

function Aura.start()
    Aura.token += 1
    if Aura.handle then Loop.remove(Aura.handle) end
    Aura.handle = Loop.register("Damage Aura", Aura.scan, { interval = AURA_INTERVAL, feature = "aura" })
end

-- ---------- 6f2. Hitbox Expander ----------
local Hitbox = { orig = setmetatable({}, { __mode = "k" }), handle = nil }
local HITBOX_PARTS = { "HumanoidRootPart", "Head", "UpperTorso", "LowerTorso", "Torso" }

function Hitbox.applyToChar(char)
    if not char then return end
    local scale = Cfg.hitboxScale or 2
    for _, name in ipairs(HITBOX_PARTS) do
        local p = char:FindFirstChild(name)
        if p and p:IsA("BasePart") then
            if Hitbox.orig[p] == nil then Hitbox.orig[p] = p.Size end
            local o = Hitbox.orig[p]
            local want = Vector3.new(o.X * scale, o.Y * scale, o.Z * scale)
            if p.Size ~= want then p.Size = want end
        end
    end
end

function Hitbox.restoreChar(char)
    if not char then return end
    for _, name in ipairs(HITBOX_PARTS) do
        local p = char:FindFirstChild(name)
        if p and Hitbox.orig[p] then
            pcall(function() p.Size = Hitbox.orig[p] end)
            Hitbox.orig[p] = nil
        end
    end
end

function Hitbox.step()
    if not Cfg.hitbox then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then Hitbox.applyToChar(plr.Character) end
    end
end

function Hitbox.start()
    if Hitbox.handle then Loop.remove(Hitbox.handle) end
    Hitbox.handle = Loop.register("Hitbox Expander", Hitbox.step, { interval = 0.4, feature = "hitbox" })
    Hitbox.step()
end

function Hitbox.stop()
    if Hitbox.handle then Loop.remove(Hitbox.handle); Hitbox.handle = nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then Hitbox.restoreChar(plr.Character) end
    end
end

-- forward declarations: ESP asks these about MM2 roles
local RoleColorFor = function() return nil end
local RoleLabelFor = function() return nil end

-- ---------- 6g. ESP ----------
local ESP = { folder = nil, arrowLayer = nil, highlights = {}, tags = {}, charConns = {},
    playerAdded = nil, playerRemoving = nil, handle = nil }
local HP_LOW, HP_HIGH = Color3.fromRGB(255, 84, 108), Color3.fromRGB(80, 230, 150)

function ESP.nameOf(player)
    if Cfg.espUsername then return player.Name end
    return player.DisplayName
end

function ESP.colorFor(player)
    local roleColor = RoleColorFor(player)
    if roleColor then return roleColor end
    if Cfg.teamCheck and LocalPlayer.Team and player.Team and LocalPlayer.Team == player.Team then
        return Theme.Green
    end
    return Theme.Red
end
-- tap an ESP tag -> warp right behind that player
function UI.tpFx(from, to)
    if Cfg.liteUI then return end
    local cam = workspace.CurrentCamera
    local function part(shape, cf, size, color, goal, secs)
        local o = create("Part", { Shape = shape, Material = Enum.Material.Neon, Color = color, Size = size,
            CFrame = cf, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
            CastShadow = false, Transparency = 0.25 }, cam)
        goal.Transparency = 1
        TweenService:Create(o, TweenInfo.new(secs, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), goal):Play()
        task.delay(secs + 0.05, function() o:Destroy() end)
    end
    local upright = CFrame.Angles(0, 0, math.rad(90))
    for i, at in ipairs({ from, to }) do
        local color = i == 1 and Theme.Accent or Theme.Accent2
        part(Enum.PartType.Ball, CFrame.new(at), Vector3.new(2, 2, 2), color, { Size = Vector3.new(15, 15, 15) }, 0.5)
        part(Enum.PartType.Cylinder, CFrame.new(at) * upright, Vector3.new(70, 2.6, 2.6), color,
            { Size = Vector3.new(120, 0.1, 0.1) }, 0.65)
        for r = 0, 2 do
            task.delay(r * 0.11, function()
                part(Enum.PartType.Cylinder, CFrame.new(at - Vector3.new(0, 2.6 - r * 1.8, 0)) * upright,
                    Vector3.new(0.15, 3, 3), color, { Size = Vector3.new(0.05, 22 - r * 4, 22 - r * 4) }, 0.55)
            end)
        end
    end
    local span = (to - from).Magnitude
    if span > 1 then
        part(Enum.PartType.Block, CFrame.lookAt((from + to) / 2, to), Vector3.new(0.7, 0.7, span), Theme.Accent,
            { Size = Vector3.new(0.02, 0.02, span) }, 0.6)
    end
    local veil = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent2,
        BackgroundTransparency = 0.6, BorderSizePixel = 0, Active = false, ZIndex = 300 }, ScreenGui)
    TweenService:Create(veil, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
    task.delay(0.45, function() veil:Destroy() end)
end

function ESP.teleportTo(player, silent)
    local _, _, myHrp = getCharacterParts()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not myHrp then
        Toast.show("You have no character right now", Theme.Red, 2)
        return
    end
    if not hrp then
        Toast.show(player.DisplayName .. " has no character", Theme.Red, 2)
        return
    end
    -- lead a moving target a little, land behind them and face them
    local aimed = hrp.CFrame + hrp.AssemblyLinearVelocity * 0.12
    local spot = (aimed * CFrame.new(0, 2.4, 3.6)).Position
    local target = CFrame.lookAt(spot, Vector3.new(aimed.Position.X, spot.Y, aimed.Position.Z))
    local from = myHrp.Position
    if not silent then task.spawn(pcall, UI.tpFx, from, spot) end
    pcall(function() myHrp:SetNetworkOwner(LocalPlayer) end)
    myHrp.CFrame = target
    myHrp.AssemblyLinearVelocity = Vector3.zero
    myHrp.AssemblyAngularVelocity = Vector3.zero
    Speed.lastSafe = myHrp.Position
    if not silent then
        Toast.show("Teleported to " .. player.DisplayName, Theme.Accent2, 1.6)
    end
end

function ESP.refreshTpButtons()
    for _, t in pairs(ESP.tags) do
        if t.tpBtn then t.tpBtn.Visible = Cfg.espTp == true end
    end
end

function ESP.removeTag(player)
    local t = ESP.tags[player]
    if t then
        pcall(function() t.gui:Destroy() end)
        pcall(function() t.arrow:Destroy() end)
        pcall(function() t.box:Destroy() end)
        pcall(function() t.tracer:Destroy() end)
        ESP.tags[player] = nil
    end
end

ESP.invBoxes = {}
function ESP.removeHighlight(player)
    local ib = ESP.invBoxes[player]
    if ib then pcall(function() ib:Destroy() end); ESP.invBoxes[player] = nil end
    local h = ESP.highlights[player]
    if h then
        pcall(function() h:Destroy() end)
        ESP.highlights[player] = nil
    end
    ESP.removeTag(player)
end

function ESP.buildTag(player, char)
    local head = char:FindFirstChild("Head") or char:WaitForChild("HumanoidRootPart", 5)
    if not head or not ESP.folder then return end
    local gui = create("BillboardGui", {
        Name = "EkantoTag", Adornee = head, Size = UDim2.fromOffset(130, 70),
        StudsOffset = Vector3.new(0, 3.0, 0), AlwaysOnTop = true,
        MaxDistance = math.huge,
        LightInfluence = 0, ResetOnSpawn = false, Enabled = Cfg.espInfo ~= false,
        Active = true,
    }, ESP.folder)
    local function lbl(y, h, size, text, color)
        local l = create("TextLabel", {
            Position = UDim2.fromOffset(0, y + 22), Size = UDim2.new(1, 0, 0, h),
            BackgroundTransparency = 1, Text = text, TextSize = size, TextColor3 = color,
            TextStrokeTransparency = 0.35, TextStrokeColor3 = Theme.Black,
        }, gui)
        l:SetAttribute("NoTheme", true); l:SetAttribute("NoFont", true); l:SetAttribute("NoBoost", true)
        return l
    end
    local nameLbl = lbl(0, 16, 14, ESP.nameOf(player), Theme.White)
    local distL = lbl(16, 14, 12, "", Theme.SubText)
    local bg = create("Frame", {
        Position = UDim2.new(0.1, 0, 0, 56), Size = UDim2.new(0.8, 0, 0, 5),
        BackgroundColor3 = Theme.Black, BackgroundTransparency = 0.25, BorderSizePixel = 0,
    }, gui)
    bg:SetAttribute("NoTheme", true)
    local fill = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = HP_HIGH, BorderSizePixel = 0 }, bg)
    fill:SetAttribute("NoTheme", true)
    local arrow = buildArrow(ESP.arrowLayer, HP_LOW, 22)
    arrow.Visible = false
    local box = create("Frame", {
        Name = "Box", BackgroundTransparency = 1, Visible = false, ZIndex = 44,
        BorderSizePixel = 0,
    }, ESP.folder)
    local boxStroke = addStroke(box, ESP.colorFor(player), 1.5, 0.15)
    local tracer = create("Frame", {
        Name = "Tracer", AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0,
        BackgroundColor3 = ESP.colorFor(player), BackgroundTransparency = 0.15,
        Size = UDim2.fromOffset(0, 1.5), Visible = false, Active = false, ZIndex = 43,
    }, ESP.folder)
    tracer:SetAttribute("NoTheme", true)

    -- TP button above the tag: ONLY this teleports (visible only while ESP TP is on).
    -- Premium pill: horizontal accent gradient, glass gloss on the top half, white hairline,
    -- chevron + label, and hover / press animation through a UIScale so the layout never shifts.
    local TP_TWEEN = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local WHITE = Color3.new(1, 1, 1)
    local tpBtn = create("TextButton", {
        Name = "TpButton", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0),
        Size = UDim2.fromOffset(92, 22), BackgroundColor3 = WHITE, BackgroundTransparency = 0,
        BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 20,
        Visible = Cfg.espTp == true,
    })
    tpBtn:SetAttribute("NoTheme", true); tpBtn:SetAttribute("NoFont", true); tpBtn:SetAttribute("NoBoost", true)
    addCorner(tpBtn, 11)
    local tpFill = addGradient(tpBtn, Theme.Accent, Theme.Accent2, 0)
    local tpStroke = addStroke(tpBtn, WHITE, 1.2, 0.55)
    tpStroke:SetAttribute("NoTheme", true)
    local tpScale = create("UIScale", { Scale = 1 }, tpBtn)
    local gloss = create("Frame", {
        Name = "Gloss", Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 0.5, -2),
        BackgroundColor3 = WHITE, BackgroundTransparency = 0.6, BorderSizePixel = 0,
        Active = false, ZIndex = 21,
    }, tpBtn)
    gloss:SetAttribute("NoTheme", true)
    addCorner(gloss, 9)
    create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 1) }, gloss)
    local tpIcon = create("TextLabel", {
        Position = UDim2.fromOffset(9, 0), Size = UDim2.fromOffset(14, 22), BackgroundTransparency = 1,
        Text = "\194\187", Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = WHITE,
        TextStrokeTransparency = 0.75, TextStrokeColor3 = Theme.Black, Active = false, ZIndex = 22,
    }, tpBtn)
    local tpText = create("TextLabel", {
        Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1,
        Text = "TELEPORT", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = WHITE,
        TextStrokeTransparency = 0.7, TextStrokeColor3 = Theme.Black,
        TextXAlignment = Enum.TextXAlignment.Center, Active = false, ZIndex = 22,
    }, tpBtn)
    for _, l in ipairs({ tpIcon, tpText }) do
        l:SetAttribute("NoTheme", true); l:SetAttribute("NoFont", true); l:SetAttribute("NoBoost", true)
    end

    local hovering = false
    local function tpTween(inst, props)
        pcall(function() TweenService:Create(inst, TP_TWEEN, props):Play() end)
    end
    tpBtn.MouseEnter:Connect(function()
        hovering = true
        tpTween(tpScale, { Scale = 1.07 })
        tpTween(tpStroke, { Transparency = 0.1 })
        tpTween(tpFill, { Rotation = 180 })
        tpTween(gloss, { BackgroundTransparency = 0.45 })
    end)
    tpBtn.MouseLeave:Connect(function()
        hovering = false
        tpTween(tpScale, { Scale = 1 })
        tpTween(tpStroke, { Transparency = 0.55 })
        tpTween(tpFill, { Rotation = 0 })
        tpTween(gloss, { BackgroundTransparency = 0.6 })
    end)
    tpBtn.MouseButton1Down:Connect(function() tpTween(tpScale, { Scale = 0.93 }) end)
    tpBtn.MouseButton1Up:Connect(function() tpTween(tpScale, { Scale = hovering and 1.07 or 1 }) end)

    tpBtn.Size = UDim2.fromOffset(116, 22)
    tpText.TextSize = 10
    tpStroke.Thickness = 2
    tpStroke.Transparency = 0
    local rimGrad = create("UIGradient", { Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.5, Theme.Accent),
        ColorSequenceKeypoint.new(1, WHITE) }) }, tpStroke)
    if not Cfg.liteUI then
        TweenService:Create(rimGrad, TweenInfo.new(1.4, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
            { Rotation = 360 }):Play()
        TweenService:Create(tpStroke, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            { Thickness = 3.4 }):Play()
    end
    local shine = create("UIGradient", { Rotation = 20, Offset = Vector2.new(-1, 0),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 1),
            NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(0.65, 1),
            NumberSequenceKeypoint.new(1, 1) }) },
        create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0,
            Active = false, ZIndex = 21 }, tpBtn))
    addCorner(shine.Parent, 11)
    if not Cfg.liteUI then
        TweenService:Create(shine, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 0.7),
            { Offset = Vector2.new(1, 0) }):Play()
    end

    tpBtn.Parent = gui
    task.spawn(function()
        while tpBtn.Parent do
            local _, _, mine = getCharacterParts()
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            tpText.Text = (mine and root) and ("TELEPORT " .. math.floor((root.Position - mine.Position).Magnitude) .. "m")
                or "TELEPORT"
            task.wait(0.25)
        end
    end)

    tpBtn.MouseButton1Click:Connect(function()
        if not Cfg.espTp then return end
        guard("ESP teleport", nil, ESP.teleportTo, player)
    end)

    ESP.tags[player] = { gui = gui, distL = distL, fill = fill, arrow = arrow, char = char, box = box,
        hum = char:FindFirstChildOfClass("Humanoid"), nameLbl = nameLbl, player = player, boxStroke = boxStroke,
        tpBtn = tpBtn, tracer = tracer }
end

function ESP.update()
    local cam = workspace.CurrentCamera
    if not cam or not ESP.folder then return end
    local _, _, myHrp = getCharacterParts()
    local vp = cam.ViewportSize
    local center = vp / 2
    local distLimit = Cfg.espDistance or 0
    for player, t in pairs(ESP.tags) do
        local char = t.char
        local wanted = ESP.nameOf(player)
        if t.nameLbl.Text ~= wanted then t.nameLbl.Text = wanted end
        local root = char and char.Parent and char:FindFirstChild("HumanoidRootPart")
        if not root then
            t.arrow.Visible = false
            if t.box then t.box.Visible = false end
            if t.tracer then t.tracer.Visible = false end
        else
            local from = myHrp and myHrp.Position or cam.CFrame.Position
            local dist = (root.Position - from).Magnitude
            local roleTag = RoleLabelFor(player)
            -- invisible players: every body part transparent, so a normal highlight shows nothing.
            -- Re-checked 3x per second; they get a solid always-on-top box around the root part.
            -- Skipped entirely on a dead body: Roblox fades a corpse's own transparency toward 1
            -- right before it's removed, which this used to misread as "went invisible" and pop
            -- the box up on a fresh kill — that's the box you saw right after killing someone.
            local nowT = os.clock()
            local deadForInv = t.hum and t.hum.Health <= 0
            if deadForInv then
                t.invisible = false
                local ib = ESP.invBoxes[player]
                if ib then pcall(function() ib:Destroy() end); ESP.invBoxes[player] = nil end
            elseif nowT - (t.invAt or 0) > 0.3 then
                t.invAt = nowT
                local seen = false
                for _, p in ipairs(char:GetChildren()) do
                    if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart"
                        and p.Transparency < 0.9 and p.LocalTransparencyModifier < 0.9 then
                        seen = true
                        break
                    end
                end
                t.invisible = not seen
                local ib = ESP.invBoxes[player]
                if t.invisible then
                    if not ib or not ib.Parent or ib.Adornee ~= root then
                        if ib then pcall(function() ib:Destroy() end) end
                        ib = create("BoxHandleAdornment", {
                            Name = "EkantoInvisible", Adornee = root, Size = Vector3.new(4, 6, 2),
                            AlwaysOnTop = true, ZIndex = 10, Transparency = 0.45,
                            Color3 = ESP.colorFor(player),
                        }, ESP.folder)
                        ESP.invBoxes[player] = ib
                    end
                    ib.Color3 = ESP.colorFor(player)
                elseif ib then
                    pcall(function() ib:Destroy() end)
                    ESP.invBoxes[player] = nil
                end
            end
            if t.invisible then roleTag = "INVISIBLE" .. (roleTag and (" • " .. roleTag) or "") end
            t.distL.Text = math.floor(dist) .. " studs" .. (roleTag and ("  •  " .. roleTag) or "")
            local visible = (distLimit <= 0) or (dist <= distLimit)
            local hum = t.hum
            local frac = (hum and hum.MaxHealth > 0) and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 0
            t.fill.Size = UDim2.new(frac, 0, 1, 0)
            t.fill.BackgroundColor3 = HP_LOW:Lerp(HP_HIGH, frac)
            local roleHl = ESP.highlights[player]
            if roleHl and roleHl.Parent then
                local col = ESP.colorFor(player)
                if roleHl.FillColor ~= col then roleHl.FillColor = col end
            end
            t.gui.Enabled = visible and Cfg.espInfo ~= false
            if t.tpBtn and t.tpBtn.Visible ~= (Cfg.espTp == true) then t.tpBtn.Visible = Cfg.espTp == true end
            if t.boxStroke then
                local col = ESP.colorFor(player)
                if t.boxStroke.Color ~= col then t.boxStroke.Color = col end
            end

            -- box esp
            -- Skipped on a dead body: Blox Fruits ragdolls on death, flinging the Head far
            -- from the HumanoidRootPart for a few seconds, and the box math below uses exactly
            -- those two points — that mismatch is what made a stretched/glitched box appear
            -- right after a kill. A corpse has nothing left to box around anyway.
            local isDead = hum and hum.Health <= 0
            if (Cfg.espBox or t.invisible) and visible and t.box and not isDead then
                local head = char:FindFirstChild("Head")
                local topPos = head and head.Position or (root.Position + Vector3.new(0, 2, 0))
                local botPos = root.Position - Vector3.new(0, 3, 0)
                local v1, on1 = cam:WorldToViewportPoint(topPos)
                local v2, on2 = cam:WorldToViewportPoint(botPos)
                if on1 and on2 then
                    local bh = math.abs(v2.Y - v1.Y)
                    local bw = bh * 0.62
                    t.box.Size = UDim2.fromOffset(bw, bh)
                    t.box.Position = UDim2.fromOffset(v1.X - bw / 2, math.min(v1.Y, v2.Y))
                    t.box.Visible = true
                else
                    t.box.Visible = false
                end
            elseif t.box then
                t.box.Visible = false
            end

            local v, onScreen = cam:WorldToViewportPoint(root.Position)
            if t.tracer then
                if Cfg.espTracers and visible and v.Z > 0 then
                    local origin2 = Vector2.new(vp.X / 2, vp.Y)
                    local to = Vector2.new(v.X, v.Y)
                    local d = to - origin2
                    t.tracer.Size = UDim2.fromOffset(d.Magnitude, 1.5)
                    t.tracer.Position = UDim2.fromOffset((origin2.X + to.X) / 2, (origin2.Y + to.Y) / 2)
                    t.tracer.Rotation = math.deg(math.atan2(d.Y, d.X))
                    t.tracer.BackgroundColor3 = ESP.colorFor(player)
                    t.tracer.Visible = true
                else
                    t.tracer.Visible = false
                end
            end
            if not visible or Cfg.espInfo == false or (onScreen and v.Z > 0) then
                t.arrow.Visible = false
            else
                local rel = cam.CFrame:PointToObjectSpace(root.Position)
                local dir = Vector2.new(rel.X, -rel.Y)
                if dir.Magnitude < 1e-3 then dir = Vector2.new(0, 1) end
                dir = dir.Unit
                local mx, my = center.X - 34, center.Y - 34
                local k = math.min(math.abs(dir.X) > 1e-4 and mx / math.abs(dir.X) or math.huge,
                    math.abs(dir.Y) > 1e-4 and my / math.abs(dir.Y) or math.huge)
                local p = center + dir * k
                t.arrow.Position = UDim2.fromOffset(p.X, p.Y)
                t.arrow.Rotation = math.deg(math.atan2(dir.X, -dir.Y))
                t.arrow.Visible = true
            end
        end
    end
end

function ESP.attach(player)
    if player == LocalPlayer or ESP.charConns[player] then return end
    local function onChar(char)
        pcall(function()
            ESP.removeHighlight(player)
            if not ESP.folder then return end
            ESP.highlights[player] = create("Highlight", {
                Name = "EkantoESP",
                Adornee = char,
                FillColor = ESP.colorFor(player),
                FillTransparency = 0.65,
                OutlineColor = Theme.White,
                OutlineTransparency = 0,
                DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
            }, ESP.folder)
            task.spawn(function() pcall(ESP.buildTag, player, char) end)
        end)
    end
    if player.Character then onChar(player.Character) end
    ESP.charConns[player] = player.CharacterAdded:Connect(onChar)
end

function ESP.detach(player)
    local c = ESP.charConns[player]
    if c then pcall(function() c:Disconnect() end); ESP.charConns[player] = nil end
    ESP.removeHighlight(player)
end

function ESP.enable()
    if ESP.folder then return end
    ESP.folder = create("Folder", { Name = "EkantoESPFolder" }, ScreenGui)
    ESP.arrowLayer = create("Frame", {
        Name = "EdgeArrows", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Active = false, ZIndex = 45,
    }, ESP.folder)
    for _, p in ipairs(Players:GetPlayers()) do pcall(ESP.attach, p) end
    ESP.playerAdded = Players.PlayerAdded:Connect(function(p) pcall(ESP.attach, p) end)
    ESP.playerRemoving = Players.PlayerRemoving:Connect(function(p) pcall(ESP.detach, p) end)
    ESP.handle = Loop.register("Player ESP", ESP.update, { interval = 0.03, feature = "esp" })
end

function ESP.disable()
    if ESP.handle then Loop.remove(ESP.handle); ESP.handle = nil end
    if ESP.playerAdded then pcall(function() ESP.playerAdded:Disconnect() end); ESP.playerAdded = nil end
    if ESP.playerRemoving then pcall(function() ESP.playerRemoving:Disconnect() end); ESP.playerRemoving = nil end
    for p in pairs(ESP.charConns) do ESP.detach(p) end
    for p in pairs(ESP.highlights) do ESP.removeHighlight(p) end
    for p in pairs(ESP.tags) do ESP.removeTag(p) end
    if ESP.folder then pcall(function() ESP.folder:Destroy() end); ESP.folder = nil end
    ESP.arrowLayer = nil
end

-- ============================================================
-- 6g-bis. GAME MODES  (MM2 role radar + coin farmer + gun drop radar)
-- ============================================================
local ROLE_COLORS = {
    murderer = Color3.fromRGB(255, 62, 74),
    sheriff  = Color3.fromRGB(64, 150, 255),
    hero     = Color3.fromRGB(255, 200, 70),
    innocent = Color3.fromRGB(236, 240, 255),
}
local ROLE_LABELS = { murderer = "MURDERER", sheriff = "SHERIFF", hero = "HERO" }

local GameMode = {
    roles = setmetatable({}, { __mode = "k" }),
    ownHighlights = setmetatable({}, { __mode = "k" }),
    coins = {},
    coinScanAt = 0,
    deepAt = 0,
    armed = false,
}

local function dropOwnHighlight(player)
    local h = GameMode.ownHighlights[player]
    if h then pcall(function() h:Destroy() end) end
    GameMode.ownHighlights[player] = nil
end

function GameMode.roleOf(player, char)
    if not char or not char.Parent then return nil end
    local sources = {}
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then sources[#sources + 1] = tool.Name end
    local bp = player:FindFirstChildOfClass("Backpack")
    if bp then
        for _, c in ipairs(bp:GetChildren()) do
            if c:IsA("Tool") then sources[#sources + 1] = c.Name end
        end
    end
    for _, n in ipairs(sources) do
        local l = string.lower(n)
        if string.find(l, "knife", 1, true) then return "murderer" end
        if string.find(l, "gun", 1, true) or string.find(l, "revolver", 1, true)
            or string.find(l, "pistol", 1, true) then return "sheriff" end
    end
    return "innocent"
end

function GameMode.syncHighlight(player, char, role)
    if not (Cfg.mm2Roles and GameMode.armed) or not char or not role then
        dropOwnHighlight(player)
        return
    end
    if Cfg.esp then
        dropOwnHighlight(player)
        return
    end
    local h = GameMode.ownHighlights[player]
    if not h or not h.Parent then
        h = create("Highlight", {
            Name = "EkantoRole",
            Adornee = char,
            FillColor = ROLE_COLORS[role] or ROLE_COLORS.innocent,
            FillTransparency = 0.55,
            OutlineColor = Color3.fromRGB(255, 255, 255),
            OutlineTransparency = 0,
            DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        }, ScreenGui)
        GameMode.ownHighlights[player] = h
    end
    if h.Adornee ~= char then h.Adornee = char end
    local col = ROLE_COLORS[role] or ROLE_COLORS.innocent
    if h.FillColor ~= col then h.FillColor = col end
end

function GameMode.refresh()
    -- the gun radar also needs the round state, so it keeps this alive too
    if not (Cfg.mm2Roles or Cfg.mm2Notify or Cfg.mm2GunRadar) then
        if GameMode.armed then
            GameMode.armed = false
            for _, plr in ipairs(Players:GetPlayers()) do dropOwnHighlight(plr) end
            table.clear(GameMode.roles)
        end
        return
    end

    local armed = false
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local role = GameMode.roleOf(plr, plr.Character)
            if role and role ~= "innocent" then
                armed = true
                break
            end
        end
    end
    GameMode.armed = armed

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local role = GameMode.roleOf(plr, char)
            local prev = GameMode.roles[plr]
            if role ~= prev then
                GameMode.roles[plr] = role
                if role == "sheriff" then GameMode.trackSheriff(plr, char) end
                if Cfg.mm2Notify and prev then
                    if role == "murderer" then
                        Toast.show(plr.DisplayName .. " picked up the KNIFE", ROLE_COLORS.murderer, 3.5)
                    elseif role == "sheriff" and prev ~= "sheriff" then
                        Toast.show(plr.DisplayName .. " picked up the GUN", ROLE_COLORS.sheriff, 3.5)
                    end
                end
            end
            GameMode.syncHighlight(plr, char, role)
        end
    end
end

local COIN_NAMES = { coin = true, coins = true, cash = true, money = true, gem = true, gems = true,
    token = true, tokens = true, star = true, stars = true, candy = true }

local function isCoin(inst)
    if not inst:IsA("BasePart") then return false end
    local l = string.lower(inst.Name)
    if COIN_NAMES[l] then return true end
    -- MM2 names its coins things like "Coin_Server", so match on the word itself
    if string.find(l, "coin", 1, true) and not string.find(l, "container", 1, true) then
        local m = inst:FindFirstAncestorOfClass("Model")
        if m and Players:GetPlayerFromCharacter(m) then return false end
        return true
    end
    return false
end

GameMode.coinBox = nil
GameMode.boxAt = 0

-- MM2 keeps every coin of the round inside one "CoinContainer", sitting directly in
-- the workspace or inside the map model. Only two levels are checked, so finding it
-- costs next to nothing (no walk over the whole map).
function GameMode.findCoinBox()
    if GameMode.coinBox and GameMode.coinBox.Parent then return GameMode.coinBox end
    GameMode.coinBox = nil
    local now = os.clock()
    if now - GameMode.boxAt < 1.5 then return nil end
    GameMode.boxAt = now
    local direct = workspace:FindFirstChild("CoinContainer")
    if direct then GameMode.coinBox = direct return direct end
    for _, c in ipairs(workspace:GetChildren()) do
        if c:IsA("Model") or c:IsA("Folder") then
            local box = c:FindFirstChild("CoinContainer")
            if box then GameMode.coinBox = box return box end
        end
    end
    return nil
end

-- force = the "Scan For Coins Now" button: allowed to do the slow whole-map search once
function GameMode.scanCoins(force)
    if force then GameMode.boxAt = 0 end
    local box = GameMode.findCoinBox()
    if box then
        local out = {}
        for _, c in ipairs(box:GetChildren()) do
            if c:IsA("BasePart") then out[#out + 1] = c end
        end
        GameMode.coins = out
        return #out
    end
    if force then
        local out = {}
        for _, d in ipairs(workspace:GetDescendants()) do
            if isCoin(d) then out[#out + 1] = d end
        end
        GameMode.coins = out
        return #out
    end
    return #GameMode.coins
end

GameMode.coinTouched = setmetatable({}, { __mode = "k" })

function GameMode.coinStep(dt)
    if not Cfg.mm2Coins then return end
    local _, hum, hrp = getCharacterParts()
    if not hrp or not hum or hum.Health <= 0 then return end
    local now = os.clock()
    if now - GameMode.coinScanAt > 0.5 then
        GameMode.coinScanAt = now
        GameMode.scanCoins()
    end
    local coins = GameMode.coins
    if #coins == 0 then return end
    local range = Cfg.mm2CoinRange or 60
    local speed = Cfg.mm2CoinSpeed or 200
    local origin = hrp.Position
    local fti = (typeof(firetouchinterest) == "function") and firetouchinterest or nil

    local near, n = {}, 0
    for _, coin in ipairs(coins) do
        if coin.Parent then
            local dist = (origin - coin.Position).Magnitude
            if dist <= range then
                n += 1
                near[n] = { coin = coin, dist = dist }
            end
        end
    end
    if n == 0 then return end
    table.sort(near, function(x, y) return x.dist < y.dist end)

    local fired = 0
    for i = 1, n do
        local e = near[i]
        local coin, dist = e.coin, e.dist
        -- pull the closest few toward you (cheap: only a handful of CFrame writes)
        if i <= 6 and dist > 0.01 then
            if dist < 4.5 then
                coin.CFrame = CFrame.new(origin)
            else
                local dir = (origin - coin.Position).Unit
                coin.CFrame = CFrame.new(coin.Position + dir * math.min(speed * dt, dist - 3))
            end
        end
        -- tell the server about the touch, nearest first, from any distance in range
        if fti and fired < 6 and (GameMode.coinTouched[coin] or 0) + 0.35 < now then
            GameMode.coinTouched[coin] = now
            fired += 1
            pcall(fti, hrp, coin, 0)
            pcall(fti, hrp, coin, 1)
        end
    end
end

-- ---------- Boat speed (Blox Fruits and any game with VehicleSeat boats) ----------
-- While you sit in a boat's VehicleSeat, MaxSpeed and Torque are multiplied. The
-- original values are remembered and put back when you get off, change boat or set 0.
GameMode.boatSeat = nil
GameMode.boatBase = nil

function GameMode.boatRestore()
    local seat, base = GameMode.boatSeat, GameMode.boatBase
    GameMode.boatSeat, GameMode.boatBase = nil, nil
    if seat and base and seat.Parent then
        pcall(function()
            seat.MaxSpeed = base.speed
            seat.Torque = base.torque
        end)
    end
end

function GameMode.boatStep(dt)
    local mult = Cfg.boatSpeed or 0
    local _, hum = getCharacterParts()
    local seat = hum and hum.SeatPart
    if mult <= 1 or not seat or not seat:IsA("VehicleSeat") or not seat.Parent then
        if GameMode.boatSeat then GameMode.boatRestore() end
        return
    end
    if GameMode.boatSeat ~= seat then
        GameMode.boatRestore()
        GameMode.boatSeat = seat
        GameMode.boatBase = { speed = seat.MaxSpeed, torque = seat.Torque }
    end
    local base = GameMode.boatBase
    pcall(function()
        local wantSpeed, wantTorque = base.speed * mult, base.torque * mult
        if seat.MaxSpeed ~= wantSpeed then seat.MaxSpeed = wantSpeed end
        if seat.Torque ~= wantTorque then seat.Torque = wantTorque end
    end)
end

-- ---------- Auto Chest (Blox Fruits) ----------
-- Chests anywhere on the map are collected, nearest first: the ones around you, then
-- the next closest, and so on across the map. You fly to each at the speed from the
-- slider, touch it, then go to the next. A chest that is still there after 3 visits
-- is skipped for 30 seconds.
GameMode.CHEST_AREA = math.huge   -- whole map, nearest chest first
GameMode.chests = {}
GameMode.chestSkip = {}
GameMode.chestTries = {}
GameMode.chestScanAt = 0
GameMode.chestTarget = nil
GameMode.chestWaitUntil = 0
GameMode.chestLastT = 0
GameMode.chestEmptyToast = false
GameMode.chestCollide = {}   -- parts whose CanCollide was switched off while flying

function GameMode.chestScan()
    local out = {}
    local function consider(inst)
        if (inst:IsA("Model") or inst:IsA("BasePart"))
            and string.find(string.lower(inst.Name), "chest", 1, true)
            and not (inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid")) then
            out[#out + 1] = inst
        end
    end
    for _, c in ipairs(workspace:GetChildren()) do consider(c) end
    local folder = workspace:FindFirstChild("ChestModels")
    if folder then
        for _, c in ipairs(folder:GetChildren()) do consider(c) end
    end
    return out
end

-- walk through walls / rocks while flying to a chest, put collision back afterwards
function GameMode.chestSolid(char, solid)
    if solid then
        for part in pairs(GameMode.chestCollide) do
            if part.Parent then pcall(function() part.CanCollide = true end) end
            GameMode.chestCollide[part] = nil
        end
    elseif char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                GameMode.chestCollide[p] = true
                p.CanCollide = false
            end
        end
    end
end

function GameMode.chestStop()
    local char = getCharacterParts()
    GameMode.chestSolid(char, true)
    GameMode.chestTarget = nil
end

-- Same instant jump as the first version (no flying, so the server never pulls you back).
-- Speed level 1 - 10 only sets how quickly it moves on to the next chest.
GameMode.chestAt = 0

function GameMode.chestStep(dt)
    if not Cfg.autoChest then return end
    local now = os.clock()
    local level = math.clamp(Cfg.chestSpeed or 5, 1, 10)
    if now - GameMode.chestAt < 0.12 + (10 - level) * 0.14 then return end

    local char, hum, hrp = getCharacterParts()
    if not (char and hum and hrp) or hum.Health <= 0 or hum.SeatPart then return end

    if now - GameMode.chestScanAt > 2 then
        GameMode.chestScanAt = now
        GameMode.chests = GameMode.chestScan()
    end

    -- nearest chest anywhere on the map
    local best, bestPart, bestD = nil, nil, math.huge
    for _, chest in ipairs(GameMode.chests) do
        if chest.Parent and (GameMode.chestSkip[chest] or 0) < now then
            local part = GameMode.beastPart(chest)
            if part then
                local d = (part.Position - hrp.Position).Magnitude
                if d < bestD then best, bestPart, bestD = chest, part, d end
            end
        end
    end

    if not best then
        if not GameMode.chestEmptyToast then
            GameMode.chestEmptyToast = true
            Toast.show("Auto Chest: no chests left to collect", Theme.Off, 2.5)
        end
        return
    end
    GameMode.chestEmptyToast = false
    GameMode.chestAt = now

    local tries = (GameMode.chestTries[best] or 0) + 1
    GameMode.chestTries[best] = tries
    if tries >= 3 then
        GameMode.chestSkip[best] = now + 30
        GameMode.chestTries[best] = 0
    end

    hrp.CFrame = CFrame.new(bestPart.Position + Vector3.new(0, 3, 0))
    hrp.AssemblyLinearVelocity = Vector3.zero
    pcall(function() Speed.lastSafe = hrp.Position end)
    if typeof(firetouchinterest) == "function" then
        pcall(firetouchinterest, hrp, bestPart, 0)
        pcall(firetouchinterest, hrp, bestPart, 1)
    end
end

-- ---------- Sea Beast tracker (Blox Fruits) ----------
-- Every sea beast gets a marker (glow + name + distance) that shows through walls and
-- fog, and the nearest one is also listed at the top of the screen with its X/Y/Z so
-- you can sail straight to it. A notification appears the moment a new one spawns.
GameMode.beasts = {}      -- model -> { part, hl, gui, dist }
GameMode.beastScanAt = 0
GameMode.beastHud = nil
GameMode.BEAST_COLOR = Color3.fromRGB(255, 90, 90)

function GameMode.beastPart(model)
    if not model or not model.Parent then return nil end
    if model:IsA("BasePart") then return model end
    return model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChildWhichIsA("BasePart", true)
end

function GameMode.beastClear()
    for model, d in pairs(GameMode.beasts) do
        pcall(function() d.hl:Destroy() end)
        pcall(function() d.gui:Destroy() end)
        GameMode.beasts[model] = nil
    end
    if GameMode.beastHud then
        pcall(function() GameMode.beastHud:Destroy() end)
        GameMode.beastHud, GameMode.beastHudUI = nil, nil
    end
end

function GameMode.beastScan()
    local found = {}
    local folder = workspace:FindFirstChild("SeaBeasts")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            if m:IsA("Model") or m:IsA("BasePart") then found[m] = true end
        end
    end
    -- other games / renamed folder: look at workspace's direct children by name
    if not next(found) then
        for _, m in ipairs(workspace:GetChildren()) do
            if (m:IsA("Model") or m:IsA("BasePart"))
                and string.find(string.lower(m.Name), "seabeast", 1, true) then
                found[m] = true
            end
        end
    end
    return found
end

function GameMode.beastStep(dt)
    if not Cfg.seaBeast then return end
    local now = os.clock()
    if now - GameMode.beastScanAt > 1 then
        GameMode.beastScanAt = now
        local found = GameMode.beastScan()
        for model, d in pairs(GameMode.beasts) do
            if not found[model] or not model.Parent then
                pcall(function() d.hl:Destroy() end)
                pcall(function() d.gui:Destroy() end)
                GameMode.beasts[model] = nil
            end
        end
        for model in pairs(found) do
            local part = GameMode.beastPart(model)
            if part and not GameMode.beasts[model] then
                local hl = create("Highlight", {
                    Name = "EkantoSeaBeast", Adornee = model,
                    FillColor = GameMode.BEAST_COLOR, FillTransparency = 0.55,
                    OutlineColor = Color3.fromRGB(255, 255, 255), OutlineTransparency = 0,
                    DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                }, ScreenGui)
                local gui = create("BillboardGui", {
                    Name = "EkantoSeaBeastTag", Adornee = part,
                    Size = UDim2.fromOffset(170, 42), StudsOffset = Vector3.new(0, 14, 0),
                    AlwaysOnTop = true, MaxDistance = math.huge, LightInfluence = 0, ResetOnSpawn = false,
                }, ScreenGui)
                local title = create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "SEA BEAST",
                    TextSize = 16, TextColor3 = GameMode.BEAST_COLOR,
                    TextStrokeTransparency = 0.3, TextStrokeColor3 = Theme.Black,
                }, gui)
                local dist = create("TextLabel", {
                    Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 18),
                    BackgroundTransparency = 1, Text = "", TextSize = 13, TextColor3 = Theme.White,
                    TextStrokeTransparency = 0.3, TextStrokeColor3 = Theme.Black,
                }, gui)
                for _, l in ipairs({ title, dist }) do
                    l:SetAttribute("NoTheme", true); l:SetAttribute("NoFont", true); l:SetAttribute("NoBoost", true)
                end
                GameMode.beasts[model] = { part = part, hl = hl, gui = gui, dist = dist }
                local _, _, hrp = getCharacterParts()
                local p = part.Position
                local d = hrp and math.floor((p - hrp.Position).Magnitude) or 0
                Toast.show(string.format("Sea Beast spotted  •  %d studs away", d), GameMode.BEAST_COLOR, 4)
            end
        end
    end

    -- live distance on every marker + the nearest one in the top bar
    local _, _, hrp = getCharacterParts()
    local nearest, nearestD, count = nil, math.huge, 0
    for model, d in pairs(GameMode.beasts) do
        if d.part and d.part.Parent then
            count += 1
            local dd = hrp and (d.part.Position - hrp.Position).Magnitude or 0
            d.dist.Text = math.floor(dd) .. " studs"
            if dd < nearestD then nearest, nearestD = d, dd end
        end
    end

    if count == 0 then
        if GameMode.beastHud then
            pcall(function() GameMode.beastHud:Destroy() end)
            GameMode.beastHud, GameMode.beastHudUI = nil, nil
        end
        return
    end

    -- clean pill:  ● SEA BEAST   432 studs   ➤   (arrow points toward the beast)
    if not (GameMode.beastHud and GameMode.beastHud.Parent) then
        local h = create("Frame", {
            Name = "SeaBeastHud", AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 30), Size = UDim2.fromOffset(268, 46),
            BackgroundColor3 = Theme.Surface, BackgroundTransparency = 1,
            BorderSizePixel = 0, Active = false, ZIndex = 70,
        }, ScreenGui)
        addCorner(h, 23)
        local stroke = addStroke(h, GameMode.BEAST_COLOR, 1, 1)
        local dot = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 0),
            Size = UDim2.fromOffset(9, 9), BackgroundColor3 = GameMode.BEAST_COLOR,
            BorderSizePixel = 0, ZIndex = 72,
        }, h)
        addCorner(dot, 5)
        local title = create("TextLabel", {
            Position = UDim2.fromOffset(36, 7), Size = UDim2.fromOffset(120, 18),
            BackgroundTransparency = 1, Text = "SEA BEAST", TextSize = 14,
            TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 1, ZIndex = 72,
        }, h)
        local sub = create("TextLabel", {
            Position = UDim2.fromOffset(36, 25), Size = UDim2.fromOffset(120, 14),
            BackgroundTransparency = 1, Text = "", TextSize = 11,
            TextColor3 = Theme.TextDim, TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 1, ZIndex = 72,
        }, h)
        local distL = create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0),
            Size = UDim2.fromOffset(78, 24), BackgroundTransparency = 1, Text = "",
            TextSize = 18, TextColor3 = GameMode.BEAST_COLOR,
            TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 1, ZIndex = 72,
        }, h)
        local arrow = create("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -24, 0.5, 0),
            Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, Text = "▲",
            TextSize = 20, TextColor3 = Theme.Text, TextTransparency = 1, ZIndex = 72,
        }, h)
        for _, o in ipairs({ title, sub, distL, arrow }) do
            o:SetAttribute("NoTheme", true); o:SetAttribute("NoBoost", true)
        end
        GameMode.beastHud = h
        GameMode.beastHudUI = { dot = dot, sub = sub, dist = distL, arrow = arrow }
        -- slide down and fade in
        local info = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        TweenService:Create(h, info, { Position = UDim2.new(0.5, 0, 0, 64), BackgroundTransparency = 0.08 }):Play()
        TweenService:Create(stroke, info, { Transparency = 0.45 }):Play()
        for _, o in ipairs({ title, sub, distL, arrow }) do
            TweenService:Create(o, info, { TextTransparency = 0 }):Play()
        end
    end

    local ui = GameMode.beastHudUI
    local p = nearest.part.Position
    ui.dist.Text = math.floor(nearestD) .. " studs"
    ui.sub.Text = count > 1 and (count .. " nearby") or "tracking"
    ui.dot.BackgroundTransparency = 0.15 + 0.5 * (math.sin(now * 4.5) + 1) / 2
    -- arrow: angle between where the camera looks and where the beast is (flat)
    local cam = workspace.CurrentCamera
    if cam and hrp then
        local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        local to = Vector3.new(p.X - hrp.Position.X, 0, p.Z - hrp.Position.Z)
        if look.Magnitude > 0.01 and to.Magnitude > 0.01 then
            look, to = look.Unit, to.Unit
            local ang = math.deg(math.atan2(look.X * to.Z - look.Z * to.X, look.X * to.X + look.Z * to.Z))
            ui.arrow.Rotation = -ang
        end
    end
end

-- ---------- Walk on water ----------
-- A hidden solid pad is kept under your feet at the water surface, so you walk on the
-- sea like ground. The surface is found with a ray straight down: it counts as water if
-- it hits terrain water, a Water material, or a part with "water" in its name (Blox
-- Fruits' sea is such a part). Nothing is changed on the water itself, and the pad
-- exists only on your screen's physics.
GameMode.waterPad = nil
GameMode.waterPlane = nil   -- { part, size, cc, pos } of the sea part, so it can be put back
GameMode.waterPlaneAt = 0
GameMode.waterParams = RaycastParams.new()
GameMode.waterParams.FilterType = Enum.RaycastFilterType.Exclude
GameMode.waterParams.IgnoreWater = false

-- Blox Fruits keeps its sea as one huge part "WaterBase-Plane" inside workspace.Map.
-- Making that part thick (down to just below the surface) turns the sea into floor.
function GameMode.waterFindPlane()
    local map = workspace:FindFirstChild("Map")
    if not map then return nil end
    local p = map:FindFirstChild("WaterBase-Plane")
    if p and p:IsA("BasePart") then return p end
    for _, c in ipairs(map:GetChildren()) do
        if c:IsA("BasePart") and string.find(string.lower(c.Name), "waterbase", 1, true) then return c end
    end
    return nil
end

function GameMode.waterPlaneRestore()
    local d = GameMode.waterPlane
    GameMode.waterPlane = nil
    if d and d.part and d.part.Parent then
        pcall(function()
            d.part.Size = d.size
            d.part.CFrame = d.cf
            d.part.CanCollide = d.cc
        end)
    end
end

function GameMode.waterPlaneApply()
    if GameMode.waterPlane and GameMode.waterPlane.part.Parent then return true end
    GameMode.waterPlane = nil
    local p = GameMode.waterFindPlane()
    if not p then return false end
    local d = { part = p, size = p.Size, cf = p.CFrame, cc = p.CanCollide }
    GameMode.waterPlane = d
    pcall(function()
        -- keep the TOP of the part where it was, make it 112 studs thick downward
        local topY = p.Position.Y + d.size.Y / 2
        p.Size = Vector3.new(d.size.X, 112, d.size.Z)
        p.CFrame = CFrame.new(p.Position.X, topY - 56, p.Position.Z) * (d.cf - d.cf.Position)
        p.CanCollide = true
    end)
    return true
end

function GameMode.waterRestore()
    GameMode.waterPlaneRestore()
    if GameMode.waterPad then
        pcall(function() GameMode.waterPad:Destroy() end)
        GameMode.waterPad = nil
    end
end

function GameMode.waterStep(dt)
    if not Cfg.waterWalk then return end
    local char, hum, hrp = getCharacterParts()
    if not (char and hum and hrp) or hum.Health <= 0 or hum.SeatPart then
        GameMode.waterRestore()   -- boats float on the normal sea, so put it back while you drive
        return
    end
    -- Blox Fruits sea part (re-checked every 2s in case the map reloaded)
    local now = os.clock()
    if not GameMode.waterPlane and now - GameMode.waterPlaneAt > 2 then
        GameMode.waterPlaneAt = now
        GameMode.waterPlaneApply()
    end
    local pad = GameMode.waterPad
    if not (pad and pad.Parent) then
        pad = Instance.new("Part")
        pad.Name = "EkantoWaterPad"
        pad.Anchored = true
        pad.CanCollide = true
        pad.CanQuery = false
        pad.CanTouch = false
        pad.Transparency = 1
        pad.Size = Vector3.new(40, 3, 40)
        pad.Parent = workspace
        GameMode.waterPad = pad
    end
    GameMode.waterParams.FilterDescendantsInstances = { char, pad }

    local pos = hrp.Position
    local hit = workspace:Raycast(pos + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0), GameMode.waterParams)
    local isWater = false
    if hit and hit.Instance then
        local inst = hit.Instance
        isWater = hit.Material == Enum.Material.Water
            or (inst:IsA("BasePart") and (inst.Material == Enum.Material.Water
                or string.find(string.lower(inst.Name), "water", 1, true) ~= nil))
    end
    -- only act while you are at or just above the surface (not when swimming deep)
    if isWater and pos.Y > hit.Position.Y - 3.5 then
        pad.CFrame = CFrame.new(pos.X, hit.Position.Y - 1.5, pos.Z)
        -- standing on the pad but the humanoid still thinks it is swimming: make it walk
        if hum:GetState() == Enum.HumanoidStateType.Swimming and pos.Y > hit.Position.Y + 1 then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
        end
    else
        pad.CFrame = CFrame.new(pos.X, -5000, pos.Z)   -- parked far away, out of the way
    end
end

-- ---------- Sheriff death gun drop radar ----------
-- Murder Mystery 2 spawns exactly ONE BasePart called "GunDrop" into workspace the
-- moment the sheriff dies. That part IS the gun you can pick up. So we track that
-- one part instead of guessing by name, which is why the radar no longer paints
-- every gun-ish thing on the map (and never the gun somebody is holding).
--
-- Everything lives on GameMode so the main chunk stays under the 200 local limit.
GameMode.GUN_COLOR = Color3.fromRGB(255, 196, 74)
GameMode.GUN_KEYWORDS = { "gun", "revolver", "pistol" }

GameMode.gunDrop = nil
GameMode.gunMark = nil
GameMode.gunLayer = nil
GameMode.gunPin = nil
GameMode.gunPinLabel = nil
GameMode.gunIdle = 0
GameMode.gunRoundClosed = false
GameMode.gunUseFallback = true
GameMode.gunChildConn = nil

-- ---------- gun holder tracking ----------
-- Whoever holds the gun (the sheriff, or a hero who picked it up) is a "holder".
-- A dropped gun is only marked when a HOLDER dies right around when it appears,
-- so other players dying never marks anything.
GameMode.realSheriff = nil
GameMode.holders = {}
GameMode.lastDeath = nil
GameMode.dropTime = 0
GameMode.gunAlerted = false
GameMode.alertDrop = nil
GameMode.alertTime = 0
GameMode.markActive = false
GameMode.gunGone = 0

function GameMode.resetSheriff()
    GameMode.markActive = false
    GameMode.gunGone = 0
    GameMode.alertDrop = nil
    GameMode.alertTime = 0
    GameMode.realSheriff = nil
    GameMode.lastDeath = nil
    GameMode.gunAlerted = false
    for _, c in pairs(GameMode.holders) do
        pcall(function() c:Disconnect() end)
    end
    GameMode.holders = {}
end

function GameMode.trackSheriff(plr, char)
    if not GameMode.realSheriff then GameMode.realSheriff = plr end
    if GameMode.holders[plr] then return end
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    GameMode.holders[plr] = track(hum.Died:Connect(function()
        GameMode.lastDeath = { player = plr, time = os.clock() }
        GameMode.holders[plr] = nil
        GameMode.tryAlert()
    end))
end

-- Marks the REAL dropped gun, permanently, for as long as it lies on the ground — including
-- a second, third, etc. holder: whoever picks it up gets tracked the same as the original
-- sheriff (trackSheriff fires for anyone whose role becomes "sheriff"), so when THEY die, this
-- fires again and re-marks it. My previous pass over-corrected this: it dropped the "who died"
-- requirement entirely, so ANY unheld gun-keyword-named part anywhere — including some other,
-- unrelated player's own weapon falling out of their backpack when THEY died — got marked too,
-- which is the "a gun mark shows up whenever literally anyone dies" bug. Fixed by requiring
-- either the game's own trusted "GunDrop"-named part (that name alone only ever appears from
-- the real event, so it needs no correlation), or an actual tracked gun-holder's death — just
-- without the old 5-second time-window, which is what caused the original "doesn't re-mark"
-- gap by rejecting a correlation that arrived a little late.
function GameMode.tryAlert()
    if not Cfg.mm2GunRadar then return end
    local drop = GameMode.gunDrop
    if not (drop and drop.Parent) then return end
    if drop == GameMode.alertDrop and GameMode.markActive then return end

    local d = GameMode.lastDeath
    if not d then
        -- fallback: a holder that left or whose character vanished without a Died event
        for plr in pairs(GameMode.holders) do
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if plr.Parent == nil or not char or not char.Parent or (hum and hum.Health <= 0) then
                d = { player = plr, time = os.clock() }
                break
            end
        end
    end
    -- the game's own "GunDrop" part only ever exists after a real gun holder died, so it's
    -- trusted on its own; anything else (a fallback-matched, generically gun-named part) needs
    -- an actual tracked holder death behind it, or it's just someone else's unrelated weapon
    local nm = string.lower(drop.Name)
    local pn = drop.Parent and string.lower(drop.Parent.Name) or ""
    local strict = string.find(nm, "gundrop", 1, true) or string.find(pn, "gundrop", 1, true)
    if not d and not strict then return end

    GameMode.lastDeath = nil
    GameMode.alertDrop = drop
    GameMode.alertTime = os.clock()
    GameMode.markActive = true
    GameMode.gunGone = 0
    local isSheriff = d and (d.player == GameMode.realSheriff) and not GameMode.gunAlerted
    GameMode.gunAlerted = true
    local head
    if d then
        head = (isSheriff and "SHERIFF " or "HERO ") .. string.upper(d.player.DisplayName or d.player.Name) .. " DIED"
    else
        head = "GUN DROPPED"
    end
    local _, _, hrp = getCharacterParts()
    local p = drop.Position
    local dist = hrp and math.floor((p - hrp.Position).Magnitude) or 0
    Toast.show(string.format("%s  •  GUN DROPPED  •  %d studs  •  X %d  Y %d  Z %d",
        head, dist, math.floor(p.X), math.floor(p.Y), math.floor(p.Z)), GameMode.GUN_COLOR, 6)
end

function GameMode.gunNamed(name)
    if type(name) ~= "string" then return false end
    local l = string.lower(name)
    for _, kw in ipairs(GameMode.GUN_KEYWORDS) do
        if string.find(l, kw, 1, true) then return true end
    end
    return false
end

function GameMode.gunHeld(inst)
    if inst:FindFirstAncestorOfClass("Player") then return true end
    local model = inst:FindFirstAncestorOfClass("Model")
    if model and Players:GetPlayerFromCharacter(model) then return true end
    return false
end

-- extra safety for games that keep tools in workspace: is this part glued to a hand?
function GameMode.gunInHand(part)
    for _, plr in ipairs(Players:GetPlayers()) do
        local char = plr.Character
        if char then
            for _, hn in ipairs({ "RightHand", "LeftHand", "Right Arm", "Left Arm" }) do
                local h = char:FindFirstChild(hn)
                if h and h:IsA("BasePart") and (h.Position - part.Position).Magnitude < 4.5 then
                    return true
                end
            end
        end
    end
    return false
end

function GameMode.gunPart(inst)
    if not inst or not inst.Parent then return nil end
    if inst:IsA("BasePart") then return inst end
    local h = inst:FindFirstChild("Handle")
    if h and h:IsA("BasePart") then return h end
    if inst:IsA("Model") and inst.PrimaryPart then return inst.PrimaryPart end
    return nil
end

-- ---------- real vs fake gun ----------
-- When the gun drops, a fake copy falls far down while the real one stays up.
-- A gun is fake once it sank well below the spot where it first appeared.
-- (The real gun also drops a little out of the hand, so a small fall is fine.)
GameMode.gunSpawnY = setmetatable({}, { __mode = "k" })
GameMode.fellParts = setmetatable({}, { __mode = "k" })
GameMode.FAKE_FALL = 15

function GameMode.gunFake(part)
    if not part or not part.Parent then return true end
    if GameMode.fellParts[part] then return true end
    local y = part.Position.Y
    local sy = GameMode.gunSpawnY[part]
    if not sy then
        GameMode.gunSpawnY[part] = y
        return false
    end
    if y < sy - GameMode.FAKE_FALL then
        GameMode.fellParts[part] = true
        return true
    end
    return false
end

-- of two candidates, the real one is the non-fake one, then the higher one
function GameMode.gunPick(a, b)
    if not a then return b end
    if not b then return a end
    local fa, fb = GameMode.gunFake(a), GameMode.gunFake(b)
    if fa ~= fb then return fa and b or a end
    return (b.Position.Y > a.Position.Y + 1) and b or a
end

function GameMode.findGunDrop()
    local now = os.clock()
    if now - (GameMode.gdScanAt or 0) > 0.2 then
        GameMode.gdScanAt = now
        local best = nil
        for _, c in ipairs(workspace:GetChildren()) do
            if type(c.Name) == "string" and string.find(string.lower(c.Name), "gundrop", 1, true) then
                local part = GameMode.gunPart(c)
                if part then
                    GameMode.gunUseFallback = false
                    best = GameMode.gunPick(best, part)
                end
            end
        end
        GameMode.gdCache = best
    end
    local cached = GameMode.gdCache
    if cached and cached.Parent and not GameMode.gunHeld(cached) and not GameMode.gunFake(cached) then return cached end
    return nil
end

-- Fallback for MM2-style games without a GunDrop part: the nearest gun-named part
-- that nobody is holding.
function GameMode.findFallbackGun()
    local _, _, hrp = getCharacterParts()
    local origin = hrp and hrp.Position
    local best, bestD = nil, math.huge
    local function consider(inst)
        if not inst.Parent or GameMode.gunHeld(inst) then return end
        local body = inst:FindFirstAncestorOfClass("Model")
        if (inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid"))
            or (body and body:FindFirstChildOfClass("Humanoid")) then return end
        if not GameMode.gunNamed(inst.Name) then return end
        local part = GameMode.gunPart(inst)
        if not part or GameMode.gunInHand(part) or GameMode.gunFake(part) then return end
        local d = origin and (part.Position - origin).Magnitude or 0
        if d < bestD then best, bestD = part, d end
    end
    for _, c in ipairs(workspace:GetChildren()) do
        consider(c)
        if c:IsA("Folder") or c:IsA("Model") then
            for _, d in ipairs(c:GetChildren()) do consider(d) end
        end
    end
    return best
end

-- destroys the highlight + billboard of the current mark (the leak that used to
-- leave ghost "SHERIFF GUN" labels behind when the target changed)
function GameMode.gunDropMark()
    local mark = GameMode.gunMark
    if mark then
        pcall(function() if mark.highlight then mark.highlight:Destroy() end end)
        pcall(function() if mark.tag then mark.tag:Destroy() end end)
    end
    GameMode.gunMark = nil
end

function GameMode.gunMarkFor(part)
    local mark = GameMode.gunMark
    if mark and mark.adornee == part and mark.tag and mark.tag.Parent
        and mark.highlight and mark.highlight.Parent then
        return mark
    end
    GameMode.gunDropMark()
    mark = { adornee = part }
    mark.highlight = create("Highlight", {
        Name = "EkantoGunDrop",
        Adornee = part,
        FillColor = GameMode.GUN_COLOR,
        FillTransparency = 0.45,
        OutlineColor = Color3.fromRGB(255, 255, 255),
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
    }, ScreenGui)
    local gui = create("BillboardGui", {
        Name = "EkantoGunTag",
        Adornee = part,
        Size = UDim2.fromOffset(150, 42),
        StudsOffset = Vector3.new(0, 2.6, 0),
        AlwaysOnTop = true,
        MaxDistance = math.huge,
        LightInfluence = 0,
        ResetOnSpawn = false,
    }, ScreenGui)
    mark.title = create("TextLabel", {
        Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1, Text = "SHERIFF GUN",
        TextSize = 14, TextColor3 = GameMode.GUN_COLOR,
        TextStrokeTransparency = 0.3, TextStrokeColor3 = Theme.Black,
    }, gui)
    mark.dist = create("TextLabel", {
        Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1, Text = "", TextSize = 12, TextColor3 = Theme.White,
        TextStrokeTransparency = 0.3, TextStrokeColor3 = Theme.Black,
    }, gui)
    for _, l in ipairs({ mark.title, mark.dist }) do
        l:SetAttribute("NoTheme", true)
        l:SetAttribute("NoFont", true)
        l:SetAttribute("NoBoost", true)
    end
    mark.tag = gui
    GameMode.gunMark = mark
    return mark
end

function GameMode.gunIndicator()
    if GameMode.gunLayer and GameMode.gunLayer.Parent then return end
    local layer = create("Frame", {
        Name = "EkantoGunLayer", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, Active = false, ZIndex = 43,
    }, ScreenGui)
    local pin = create("TextButton", {
        Name = "GunPin", AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(108, 26), BackgroundColor3 = Theme.Bg,
        BackgroundTransparency = 0.12, BorderSizePixel = 0, Text = "",
        AutoButtonColor = false, Visible = false, ZIndex = 44,
    }, layer)
    addCorner(pin, 8)
    local st = addStroke(pin, GameMode.GUN_COLOR, 1.4, 0.05)
    st:SetAttribute("NoTheme", true)
    local lbl = create("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Text = "GUN", TextSize = 12, TextColor3 = GameMode.GUN_COLOR, ZIndex = 45,
    }, pin)
    lbl:SetAttribute("NoTheme", true)
    lbl:SetAttribute("NoFont", true)
    lbl:SetAttribute("NoBoost", true)
    track(pin.MouseButton1Click:Connect(function()
        guard("Gun teleport", nil, GameMode.gotoGun)
    end))
    GameMode.gunLayer, GameMode.gunPin, GameMode.gunPinLabel = layer, pin, lbl
end

function GameMode.gotoGun()
    local drop = GameMode.gunDrop or GameMode.alertDrop
    if not (drop and drop.Parent) or GameMode.gunHeld(drop) or GameMode.gunFake(drop) then drop = nil end
    if not drop then
        Toast.show("No dropped gun on the ground right now", Theme.Red, 2.2)
        return
    end
    local _, _, hrp = getCharacterParts()
    if not hrp then Toast.show("Can't teleport right now", Theme.Red, 2) return end
    hrp.CFrame = CFrame.new(drop.Position + Vector3.new(0, 3, 0))
    hrp.AssemblyLinearVelocity = Vector3.zero
    Speed.lastSafe = hrp.Position
    Toast.show("Teleported to the dropped gun", GameMode.GUN_COLOR, 2)
end

function GameMode.gunClear()
    GameMode.resetSheriff()
    GameMode.gunDropMark()
    GameMode.gunDrop = nil
    GameMode.gunIdle = 0
    GameMode.gunRoundClosed = false
    if GameMode.gunChildConn then
        pcall(function() GameMode.gunChildConn:Disconnect() end)
        GameMode.gunChildConn = nil
    end
    if GameMode.gunLayer then pcall(function() GameMode.gunLayer:Destroy() end) end
    GameMode.gunLayer, GameMode.gunPin, GameMode.gunPinLabel = nil, nil, nil
end

function GameMode.gunStep(dt)
    if not Cfg.mm2GunRadar then return end

    local found = GameMode.findGunDrop()
    if not found and GameMode.gunUseFallback and (GameMode.armed or GameMode.markActive) then
        local nowc = os.clock()
        if nowc - (GameMode.fbAt or 0) > 0.4 then
            GameMode.fbAt = nowc
            GameMode.fbPart = GameMode.findFallbackGun()
        end
        found = GameMode.fbPart
        if found and not found.Parent then found = nil; GameMode.fbPart = nil end
    end
    -- never switch the mark onto a fake / lower copy while the real one is still there
    do
        local ad = GameMode.alertDrop
        if found and GameMode.gunFake(found) then found = nil end
        if GameMode.markActive and ad and ad.Parent and not GameMode.gunHeld(ad)
            and not GameMode.gunFake(ad) and found and found ~= ad
            and found.Position.Y < ad.Position.Y - 3 then
            found = ad
        end
    end
    -- a marked gun that still lies on the ground stays tracked even if a scan misses it;
    -- it only ends when the part is destroyed or somebody picks it up
    if not found and GameMode.markActive then
        local ad = GameMode.alertDrop
        if ad and ad.Parent and not GameMode.gunHeld(ad) and not GameMode.gunFake(ad) then found = ad end
    end

    -- Between rounds the game removes GunDrop, so after a few quiet seconds we drop
    -- everything. That is what stops the toasts from firing after the round is over.
    if GameMode.armed or found then
        GameMode.gunIdle = 0
        GameMode.gunRoundClosed = false
    else
        GameMode.gunIdle += dt
        if GameMode.gunIdle > 5 then
            GameMode.gunRoundClosed = true
            GameMode.resetSheriff()
        end
    end

    -- notify exactly once per drop: only when the tracked instance really changes
    if found ~= GameMode.gunDrop then
        GameMode.gunDrop = found
        GameMode.dropTime = os.clock()
        GameMode.gunDropMark()
        if found then GameMode.tryAlert() end
    end
    -- the drop can appear a moment before the death registers, so keep checking
    if found then GameMode.tryAlert() end

    -- The mark stays for as long as the gun lies on the ground, even if the game swaps
    -- the part. It only ends once the gun has been gone for a moment (picked up).
    if found and GameMode.markActive then GameMode.alertDrop = found end
    if found then
        GameMode.gunGone = 0
    elseif GameMode.markActive then
        GameMode.gunGone += dt
        if GameMode.gunGone > 1.5 then
            -- picked up: forget where the real gun first fell, so if the game reuses
            -- the same part for the next drop it is judged fresh (the fake stays fake)
            local ad = GameMode.alertDrop
            if ad then GameMode.gunSpawnY[ad] = nil end
            GameMode.markActive = false
            GameMode.alertDrop = nil
        end
    end

    local drop = GameMode.gunDrop
    if not (drop and drop.Parent) then
        GameMode.gunDrop = nil
        GameMode.gunDropMark()
        if GameMode.gunPin then GameMode.gunPin.Visible = false end
        return
    end
    -- only the gun that fell when the REAL sheriff died is ever shown
    if not GameMode.markActive then
        GameMode.gunDropMark()
        if GameMode.gunPin then GameMode.gunPin.Visible = false end
        return
    end

    local _, _, hrp = getCharacterParts()
    local origin = hrp and hrp.Position
    local dist = origin and (drop.Position - origin).Magnitude or 0

    local mark = GameMode.gunMarkFor(drop)
    if mark and mark.dist then
        mark.dist.Text = math.floor(dist) .. " studs away"
    end

    -- on-screen location pin (clamps to the screen edge when the gun is off screen)
    GameMode.gunIndicator()
    local pin, lbl = GameMode.gunPin, GameMode.gunPinLabel
    local cam = workspace.CurrentCamera
    if pin and lbl and cam then
        local vp = cam.ViewportSize
        local sp, onScreen = cam:WorldToViewportPoint(drop.Position)
        local x, y
        if onScreen and sp.Z > 0 then
            x = math.clamp(sp.X, 74, vp.X - 74)
            y = math.clamp(sp.Y, 56, vp.Y - 56)
        else
            local rel = cam.CFrame:PointToObjectSpace(drop.Position)
            local dir = Vector2.new(rel.X, -rel.Y)
            if dir.Magnitude < 1e-3 then dir = Vector2.new(0, 1) end
            dir = dir.Unit
            local cx, cy = vp.X / 2 - 74, vp.Y / 2 - 56
            local k = math.min(
                math.abs(dir.X) > 1e-4 and cx / math.abs(dir.X) or math.huge,
                math.abs(dir.Y) > 1e-4 and cy / math.abs(dir.Y) or math.huge)
            x, y = vp.X / 2 + dir.X * k, vp.Y / 2 + dir.Y * k
        end
        pin.Position = UDim2.fromOffset(x, y)
        lbl.Text = "GUN  " .. math.floor(dist) .. " studs"
        if not pin.Visible then pin.Visible = true end
    end
end

function GameMode.stop()
    for _, plr in ipairs(Players:GetPlayers()) do dropOwnHighlight(plr) end
    table.clear(GameMode.roles)
    GameMode.coins = {}
    GameMode.armed = false
    pcall(GameMode.gunClear)
end

RoleColorFor = function(player)
    if not (Cfg.mm2Roles and GameMode.armed) then return nil end
    local role = GameMode.roles[player]
    if not role then return nil end
    return ROLE_COLORS[role]
end

RoleLabelFor = function(player)
    if not (Cfg.mm2Roles and GameMode.armed) then return nil end
    local role = GameMode.roles[player]
    return role and ROLE_LABELS[role] or nil
end

-- ---------- 6g2. Noclip ----------
local Noclip = { orig = setmetatable({}, { __mode = "k" }), parts = {}, char = nil, refreshAt = 0, handle = nil }

function Noclip.step()
    if not Cfg.noclip then return end
    local char = LocalPlayer.Character
    if not char then return end
    local now = os.clock()
    if Noclip.char ~= char or now >= Noclip.refreshAt then
        Noclip.char, Noclip.refreshAt = char, now + 0.5
        Noclip.parts = {}
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(Noclip.parts, d) end
        end
    end
    for _, p in ipairs(Noclip.parts) do
        if p.Parent and p.CanCollide then
            Noclip.orig[p] = true
            p.CanCollide = false
        end
    end
end

function Noclip.restore()
    for p in pairs(Noclip.orig) do
        pcall(function() p.CanCollide = true end)
        Noclip.orig[p] = nil
    end
    Noclip.parts, Noclip.char = {}, nil
end

function Noclip.start()
    if Noclip.handle then Loop.remove(Noclip.handle) end
    Noclip.handle = Loop.register("Noclip", Noclip.step, { feature = "noclip" })
end

function Noclip.stop()
    if Noclip.handle then Loop.remove(Noclip.handle); Noclip.handle = nil end
    Noclip.restore()
end

-- ---------- 6g3. Anti-AFK ----------
local AntiAFK = { conn = nil, handle = nil }

function AntiAFK.pulse()
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new(0, 0))
    end)
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then cam.CFrame = cam.CFrame * CFrame.Angles(0, math.rad(0.05), 0) end
    end)
end

function AntiAFK.start()
    AntiAFK.stop()
    AntiAFK.conn = LocalPlayer.Idled:Connect(AntiAFK.pulse)
    AntiAFK.handle = Loop.register("Anti-AFK", AntiAFK.pulse, { interval = 240, feature = "antiAfk" })
end

function AntiAFK.stop()
    if AntiAFK.conn then pcall(function() AntiAFK.conn:Disconnect() end); AntiAFK.conn = nil end
    if AntiAFK.handle then Loop.remove(AntiAFK.handle); AntiAFK.handle = nil end
end

-- ---------- 6g4. Aim Lock  (hardened) ----------
local Aim = { bound = false, target = nil, pinned = nil, pinnedPlayer = nil,
    highlight = nil, lastFire = 0, lastPin = 0, firedFor = nil }

local function aimRange()
    return Cfg.aimRange or 200
end

local AIM_BODY_PARTS = { "UpperTorso", "Torso", "HumanoidRootPart" }

local aimSweep = RaycastParams.new()
aimSweep.FilterType = Enum.RaycastFilterType.Exclude
aimSweep.IgnoreWater = true
local aimPartCache = setmetatable({}, { __mode = "k" })

local function aimPartList(char)
    local list = {}
    if Cfg.aimHead then
        local head = char:FindFirstChild("Head")
        if head then table.insert(list, head) end
    end
    for _, n in ipairs(AIM_BODY_PARTS) do
        local p = char:FindFirstChild(n)
        if p then table.insert(list, p) end
    end
    if #list == 0 and char.PrimaryPart then table.insert(list, char.PrimaryPart) end
    return list
end

-- Always aim at a REAL damage part. Head first, then the fattest torso piece so a
-- late frame / tiny aim error still lands inside the hitbox.
-- Perfect Aim + Wall Check together: if the head is covered but the torso is open, switch to
-- the open part instead of locking onto a spot you can't actually hit (cached ~50ms so the
-- extra raycasts stay cheap).
local function aimPart(char)
    if not char then return nil end
    local list = aimPartList(char)
    local first = list[1]
    if not (Cfg.aimPerfect and Cfg.aimWallCheck) or #list < 2 then return first end
    local cam = workspace.CurrentCamera
    if not cam then return first end
    local now = os.clock()
    local cached = aimPartCache[char]
    if cached and now - cached.t < 0.05 and cached.part.Parent then return cached.part end
    local origin = cam.CFrame.Position
    aimSweep.FilterDescendantsInstances = { LocalPlayer.Character }
    local chosen = first
    for _, part in ipairs(list) do
        local hit = workspace:Raycast(origin, part.Position - origin, aimSweep)
        if not hit or hit.Instance:IsDescendantOf(char) then chosen = part break end
    end
    aimPartCache[char] = { part = chosen, t = now }
    return chosen
end

-- lead the target by ping + a fixed reaction constant, clamped so a flinging
-- player can never push the aim point into orbit
local function aimPos(part)
    if not Cfg.aimPredict then return part.Position end
    local v = part.AssemblyLinearVelocity
    if v.Magnitude < 0.5 then return part.Position end
    local ping = 0
    pcall(function() ping = LocalPlayer:GetNetworkPing() end)
    local lead = math.clamp(ping + 0.045, 0.045, 0.35)
    local offset = v * lead
    -- raised from 24: Blox Fruits movement (dashes, flight, fast fruits) regularly outruns
    -- that old cap, so the lead point used to fall short and the lock would sit visibly
    -- behind a fast-moving target
    if offset.Magnitude > 36 then offset = offset.Unit * 36 end
    return part.Position + offset
end

local function aimAngle(cam, char)
    local part = aimPart(char)
    if not part then return nil end
    local dir = aimPos(part) - cam.CFrame.Position
    if dir.Magnitude < 0.1 then return nil end
    return math.deg(math.acos(math.clamp(dir.Unit:Dot(cam.CFrame.LookVector), -1, 1))), part
end

local function aimVisible(origin, char, part)
    if not Cfg.aimWallCheck then return true end
    aimSweep.FilterDescendantsInstances = { LocalPlayer.Character }
    local hit = workspace:Raycast(origin, part.Position - origin, aimSweep)
    if not hit then return true end
    return hit.Instance:IsDescendantOf(char)
end

local function aimValid(char, maxDist)
    if not char or not char.Parent then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local part = aimPart(char)
    if not part then return false end
    local cam = workspace.CurrentCamera
    if cam and maxDist and (part.Position - cam.CFrame.Position).Magnitude > maxDist then return false end
    return true
end

-- Pointed mode: a target counts as "under the crosshair" when the crosshair ray hits it, or its
-- aim part is within this many pixels of the crosshair (uncalibrated, same radius as the pin pick)
local AIM_POINT_PIXELS = 70
-- Nearest mode: a different player only steals the lock when clearly closer than the current one
local AIM_SWITCH_RATIO = 0.8

-- Where the crosshair is on screen: viewport centre with a locked/centred mouse (shift lock,
-- first person), otherwise the free cursor
local function aimCrosshairPoint(cam)
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
        or not UserInputService.MouseEnabled then
        return cam.ViewportSize * 0.5
    end
    local ok, loc = pcall(function() return UserInputService:GetMouseLocation() end)
    if ok and typeof(loc) == "Vector2" then return loc end
    return cam.ViewportSize * 0.5
end

local function aimCharUnderPoint(cam, pt, range)
    local myChar = LocalPlayer.Character
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = myChar and { myChar } or {}
    local ray = cam:ViewportPointToRay(pt.X, pt.Y)
    local hit = workspace:Raycast(ray.Origin, ray.Direction * range, params)
    local node = hit and hit.Instance
    while node and node ~= workspace do
        if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return node end
        node = node.Parent
    end
    return nil
end

local function aimCandidates(cam, fov, range)
    local myChar = LocalPlayer.Character
    local origin = cam.CFrame.Position
    local best, bestScore = nil, nil
    local mode = Cfg.aimPriority
    local pointed, nearest = mode == "Pointed", mode == "Nearest"
    local pt, hitChar
    if pointed then
        pt = aimCrosshairPoint(cam)
        hitChar = aimCharUnderPoint(cam, pt, range)
    end
    local function consider(char)
        if not char or char == myChar or not char.Parent then return end
        if isFriendly(char) then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local part = aimPart(char)
        if not part then return end
        if (part.Position - origin).Magnitude > range then return end
        local score
        if pointed then
            local sp, onScreen = cam:WorldToViewportPoint(part.Position)
            local d = math.huge
            if onScreen and sp.Z > 0 then d = (Vector2.new(sp.X, sp.Y) - pt).Magnitude end
            if char ~= hitChar and d > AIM_POINT_PIXELS then return end
            score = (char == hitChar) and -1 or d
        elseif nearest then
            score = (part.Position - origin).Magnitude
        else
            local ang = aimAngle(cam, char)
            if not ang or ang > fov then return end
            score = ang
            if mode == "Distance" then
                score = (part.Position - origin).Magnitude
            elseif mode == "Health" then
                score = hum.Health
            end
        end
        if not aimVisible(origin, char, part) then return end
        if not bestScore or score < bestScore then bestScore, best = score, char end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then consider(plr.Character) end
    end
    if Cfg.aimNpc then
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid")
                and Players:GetPlayerFromCharacter(obj) == nil then
                consider(obj)
            end
        end
    end
    return best
end

local function aimResolvePin()
    if aimValid(Aim.pinned, aimRange() * 1.25) then return Aim.pinned end
    local plr = Aim.pinnedPlayer
    if plr and plr.Parent then
        local char = plr.Character
        if aimValid(char, aimRange() * 1.25) then
            Aim.pinned = char
            return char
        end
    end
    if Aim.pinned or Aim.pinnedPlayer then
        Aim.pinned = nil
        if not (plr and plr.Parent) then Aim.pinnedPlayer = nil end
    end
    return nil
end

function Aim.clearPin(silent)
    local had = (Aim.pinned ~= nil) or (Aim.pinnedPlayer ~= nil)
    Aim.pinned, Aim.pinnedPlayer = nil, nil
    if had and not silent then Toast.show("Pin released", Theme.Off, 1.5) end
end

local function aimPickUnderMouse()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local range = aimRange()
    local myChar = LocalPlayer.Character
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = myChar and { myChar } or {}
    local m = UserInputService:GetMouseLocation()
    local ray = cam:ViewportPointToRay(m.X, m.Y)
    local hit = workspace:Raycast(ray.Origin, ray.Direction * range, params)
    if hit then
        local node = hit.Instance
        while node and node ~= workspace do
            if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return node end
            node = node.Parent
        end
    end
    local best, bestD = nil, 70
    local function consider(char)
        if not aimValid(char, range) then return end
        local part = aimPart(char)
        local sp, onScreen = cam:WorldToViewportPoint(part.Position)
        if not onScreen or sp.Z <= 0 then return end
        local d = (Vector2.new(sp.X, sp.Y) - m).Magnitude
        if d < bestD then bestD, best = d, char end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then consider(plr.Character) end
    end
    if Cfg.aimNpc then
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid")
                and Players:GetPlayerFromCharacter(obj) == nil then
                consider(obj)
            end
        end
    end
    return best
end

function Aim.pinUnderMouse()
    local now = os.clock()
    if now - Aim.lastPin < 0.15 then return end
    Aim.lastPin = now
    if Aim.pinned or Aim.pinnedPlayer then
        Aim.clearPin()
        return
    end
    local char = aimPickUnderMouse()
    if not char then
        Toast.show("No target under the crosshair to pin", Theme.Off, 1.8)
        return
    end
    local plr = Players:GetPlayerFromCharacter(char)
    Aim.pinned, Aim.pinnedPlayer = char, plr
    Aim.target = char
    Toast.show("Target pinned: " .. (plr and plr.DisplayName or char.Name) .. " (middle click to unpin)", Theme.Accent, 2.5)
end

local function aimHighlight(char, pinned)
    if not char then
        if Aim.highlight then pcall(function() Aim.highlight.Adornee = nil end) end
        return
    end
    if not Aim.highlight or not Aim.highlight.Parent then
        Aim.highlight = create("Highlight", {
            Name = "EkantoAimTarget",
            FillColor = Theme.Accent2, FillTransparency = 0.75,
            OutlineColor = Theme.White, OutlineTransparency = 0,
            DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        }, ScreenGui)
    end
    pcall(function()
        Aim.highlight.FillColor = pinned and Theme.Accent or Theme.Accent2
        Aim.highlight.OutlineColor = pinned and Theme.Accent or Theme.White
    end)
    if Aim.highlight.Adornee ~= char then Aim.highlight.Adornee = char end
end

local function aimFireOnce()
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
end

-- Direction the game will actually use for the next hit. With a locked/centred mouse (shift
-- lock, first person) that's the camera look vector. With a free cursor (normal third person)
-- it's the cursor's own ray, so snapping the CAMERA toward the target isn't enough if the
-- cursor itself is pointed somewhere else — Perfect Aim rotates by cursor-ray -> target instead.
local function aimCursorDir(cam)
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
        or not UserInputService.MouseEnabled then
        return cam.CFrame.LookVector
    end
    local ok, dir = pcall(function()
        local loc = UserInputService:GetMouseLocation()
        return cam:ViewportPointToRay(loc.X, loc.Y).Direction.Unit
    end)
    if ok and typeof(dir) == "Vector3" and dir.Magnitude > 0.5 then return dir end
    return cam.CFrame.LookVector
end

local function aimDesiredCFrame(cam, lookAt)
    local pos = cam.CFrame.Position
    local plain = CFrame.lookAt(pos, lookAt)
    if not Cfg.aimPerfect then return plain end
    local from = aimCursorDir(cam)
    local to = (lookAt - pos).Unit
    local dot = math.clamp(from:Dot(to), -1, 1)
    if dot > 0.9999999 then return cam.CFrame end
    local axis = from:Cross(to)
    if axis.Magnitude < 1e-6 then return plain end
    return CFrame.new(pos) * CFrame.fromAxisAngle(axis.Unit, math.acos(dot)) * cam.CFrame.Rotation
end

local function aimIsShooting()
    if Cfg.aimFire then return true end
    local ok, down = pcall(function()
        return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
    end)
    return ok and down == true
end

local function aimStep(dt)
    local cam = workspace.CurrentCamera
    if not cam then return end
    if Freecam.active then return end
    local char, hum = getCharacterParts()
    if not char or not hum or hum.Health <= 0 then return end
    -- our CFrame must actually be the one the game reads
    if cam.CameraType == Enum.CameraType.Scriptable then
        cam.CameraType = Enum.CameraType.Custom
    end

    local fov = Cfg.aimFov or 30
    local range = aimRange()
    local target = nil
    local pinned = false

    if Aim.pinned or Aim.pinnedPlayer then
        target = aimResolvePin()
        pinned = target ~= nil
    end

    if not target then
        local mode = Cfg.aimPriority
        local keep, keepDist = false, nil
        if Aim.target and Aim.target.Parent then
            local hum2 = Aim.target:FindFirstChildOfClass("Humanoid")
            local part = hum2 and aimPart(Aim.target)
            if hum2 and hum2.Health > 0 and part and not isFriendly(Aim.target) then
                local dist = (part.Position - cam.CFrame.Position).Magnitude
                local ang = aimAngle(cam, Aim.target)
                local inCone = mode == "Nearest" or (ang and ang <= fov * 1.4)
                if dist <= range * 1.15 and inCone
                    and aimVisible(cam.CFrame.Position, Aim.target, part) then
                    keep, keepDist = true, dist
                end
            end
        end
        if mode == "Pointed" then
            -- only whoever is under the crosshair; the old lock only bridges the moment the
            -- lead offset slides the crosshair off the pixel radius
            target = aimCandidates(cam, fov, range) or (keep and Aim.target or nil)
        elseif mode == "Nearest" then
            local cand = aimCandidates(cam, fov, range)
            if keep and cand and cand ~= Aim.target then
                local cpart = aimPart(cand)
                local cdist = cpart and (cpart.Position - cam.CFrame.Position).Magnitude
                if not cdist or cdist >= keepDist * AIM_SWITCH_RATIO then cand = Aim.target end
            end
            target = cand or (keep and Aim.target or nil)
        elseif keep then
            target = Aim.target
        else
            target = aimCandidates(cam, fov, range)
        end
    end

    if target ~= Aim.target then Aim.firedFor = nil end
    Aim.target = target
    if not target then aimHighlight(nil) return end
    local part = aimPart(target)
    if not part then Aim.target = nil; aimHighlight(nil); return end
    aimHighlight(target, pinned)

    local lookAt = aimPos(part)
    local delta = lookAt - cam.CFrame.Position
    if delta.Magnitude < 0.05 then return end
    local desired = aimDesiredCFrame(cam, lookAt)

    local smooth = Cfg.aimSmooth or 0
    -- Perfect Aim: never glide while you're actually attacking (manual click or Auto Fire),
    -- so the hit leaves on the real target instead of partway through a smoothed turn
    if Cfg.aimPerfect and aimIsShooting() then smooth = 0 end
    if smooth <= 0 then
        cam.CFrame = desired
    else
        -- floor the alpha so the crosshair always converges, even at low fps
        local alpha = math.clamp(1 - math.exp(-smooth * dt * 1.7), 0.28, 1)
        cam.CFrame = cam.CFrame:Lerp(desired, alpha)
    end

    -- fire AFTER the camera write, otherwise the shot leaves on the old angle
    if Cfg.aimFire then
        local now = os.clock()
        local fresh = Aim.firedFor ~= target
        -- Perfect Aim: only let Auto Fire fire once the real shot direction (cursor ray, not
        -- just the camera) is actually within ~2 degrees of the aim point
        local onTarget = true
        if Cfg.aimPerfect then
            local toAim = (lookAt - cam.CFrame.Position).Unit
            local err = math.deg(math.acos(math.clamp(aimCursorDir(cam):Dot(toAim), -1, 1)))
            onTarget = err <= 2
        end
        if onTarget and (fresh or now - Aim.lastFire >= AIM_FIRE_INTERVAL) then
            Aim.lastFire = now
            Aim.firedFor = target
            aimFireOnce()
        end
    end
end

local AIM_BIND = "EkantoAimLock"

function Aim.start()
    if Aim.bound then return end
    Aim.bound = true
    pcall(function() RunService:UnbindFromRenderStep(AIM_BIND) end)
    -- Last priority = runs after the game camera, so our CFrame is the final word
    local ok, err = pcall(function()
        RunService:BindToRenderStep(AIM_BIND, Enum.RenderPriority.Last.Value, function(dt)
            local ok2, err2 = pcall(aimStep, dt)
            if not ok2 then
                Aim.bound = false
                pcall(function() RunService:UnbindFromRenderStep(AIM_BIND) end)
                Errors.report("Aim Lock", err2, "aimLock")
            end
        end)
    end)
    if not ok then
        Errors.report("Aim Lock", err, "aimLock")
        Aim.bound = false
    end
end

function Aim.stop()
    Aim.bound = false
    Aim.firedFor = nil
    pcall(function() RunService:UnbindFromRenderStep(AIM_BIND) end)
    Aim.target = nil
    Aim.clearPin(true)
    aimHighlight(nil)
end

-- ---------- 6g5. FOV circle ----------
local FovCircle = { frame = nil }

function FovCircle.ensure()
    if FovCircle.frame and FovCircle.frame.Parent then return end
    local f = create("Frame", {
        Name = "FovCircle", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(200, 200),
        BackgroundTransparency = 1, Active = false, Visible = false, ZIndex = 40,
    }, ScreenGui)
    addCorner(f, 999)
    local st = addStroke(f, Theme.Accent2, 1.5, 0.25)
    st:SetAttribute("NoTheme", true)
    FovCircle.frame = f
end

function FovCircle.refresh()
    local f = FovCircle.frame
    if not f then return end
    if not (Cfg.fovCircle and Cfg.aimLock) then f.Visible = false return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local halfV = math.rad(math.max(cam.FieldOfView, 1) / 2)
    local r = (vp.Y / 2) * math.tan(math.rad(Cfg.aimFov or 30)) / math.tan(halfV)
    r = math.clamp(r, 10, vp.Y)
    f.Size = UDim2.fromOffset(r * 2, r * 2)
    f.Visible = true
end

-- ---------- 6h. Environment ----------
local Optimizer = {
    saved = setmetatable({}, { __mode = "k" }),
    conn = nil, token = 0, lighting = nil, mesh = nil, terrain = nil,
}

local function optimizeInstance(inst)
    pcall(function()
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam")
            or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles")
            or inst:IsA("PostEffect") then
            if Optimizer.saved[inst] == nil then Optimizer.saved[inst] = { enabled = inst.Enabled } end
            inst.Enabled = false
        elseif inst:IsA("Terrain") then
            return
        elseif inst:IsA("BasePart") then
            if LocalPlayer.Character and inst:IsDescendantOf(LocalPlayer.Character) then return end
            if Optimizer.saved[inst] == nil then
                Optimizer.saved[inst] = { mat = inst.Material, refl = inst.Reflectance, shadow = inst.CastShadow,
                    fid = inst:IsA("MeshPart") and inst.RenderFidelity or nil }
            end
            inst.Material = Enum.Material.SmoothPlastic
            inst.Reflectance = 0
            inst.CastShadow = false
            if inst:IsA("MeshPart") then inst.RenderFidelity = Enum.RenderFidelity.Performance end
        elseif inst:IsA("Decal") or inst:IsA("Texture") then
            if LocalPlayer.Character and inst:IsDescendantOf(LocalPlayer.Character) then return end
            if Optimizer.saved[inst] == nil then Optimizer.saved[inst] = { t = inst.Transparency } end
            inst.Transparency = 1
        elseif inst:IsA("Light") then
            if Optimizer.saved[inst] == nil then Optimizer.saved[inst] = { lightShadows = inst.Shadows } end
            inst.Shadows = false
        end
    end)
end

function Optimizer.enable()
    Optimizer.token += 1
    local myToken = Optimizer.token
    pcall(function()
        Optimizer.lighting = Optimizer.lighting or { shadows = Lighting.GlobalShadows }
        Lighting.GlobalShadows = false
    end)
    pcall(function()
        local r = settings().Rendering
        if Optimizer.mesh == nil then Optimizer.mesh = r.MeshPartDetailLevel end
        r.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
    end)
    pcall(function()
        local t = workspace:FindFirstChildOfClass("Terrain")
        if not t then return end
        Optimizer.terrain = Optimizer.terrain or {}
        local saved = Optimizer.terrain
        local function put(prop, value)
            pcall(function()
                if saved[prop] == nil then saved[prop] = t[prop] end
                t[prop] = value
            end)
        end
        put("WaterWaveSize", 0)
        put("WaterReflectance", 0)
        put("Decoration", false)
    end)
    if Optimizer.conn then pcall(function() Optimizer.conn:Disconnect() end) end
    Optimizer.conn = workspace.DescendantAdded:Connect(optimizeInstance)
    task.spawn(function()
        pcall(function()
            for _, d in ipairs(Lighting:GetDescendants()) do optimizeInstance(d) end
            local t0 = os.clock()
            for _, d in ipairs(workspace:GetDescendants()) do
                if not Runtime.alive or Optimizer.token ~= myToken then return end
                optimizeInstance(d)
                if os.clock() - t0 > 0.0025 then task.wait(); t0 = os.clock() end
            end
        end)
    end)
end

function Optimizer.disable()
    Optimizer.token += 1
    if Optimizer.conn then pcall(function() Optimizer.conn:Disconnect() end); Optimizer.conn = nil end
    local t0 = os.clock()
    for inst, data in pairs(Optimizer.saved) do
        pcall(function()
            if data.enabled ~= nil then inst.Enabled = data.enabled
            elseif data.mat ~= nil then
                inst.Material = data.mat
                inst.Reflectance = data.refl
                inst.CastShadow = data.shadow
                if data.fid ~= nil then inst.RenderFidelity = data.fid end
            elseif data.lightShadows ~= nil then inst.Shadows = data.lightShadows
            elseif data.t ~= nil then inst.Transparency = data.t end
        end)
        Optimizer.saved[inst] = nil
        if os.clock() - t0 > 0.0025 then task.wait(); t0 = os.clock() end
    end
    pcall(function()
        if Optimizer.lighting then Lighting.GlobalShadows = Optimizer.lighting.shadows; Optimizer.lighting = nil end
    end)
    pcall(function()
        if Optimizer.mesh ~= nil then
            settings().Rendering.MeshPartDetailLevel = Optimizer.mesh
            Optimizer.mesh = nil
        end
    end)
    pcall(function()
        local t = workspace:FindFirstChildOfClass("Terrain")
        if t and Optimizer.terrain then
            for prop, value in pairs(Optimizer.terrain) do pcall(function() t[prop] = value end) end
        end
        Optimizer.terrain = nil
    end)
end

local Env = { fog = nil, bright = nil, far = nil, viewHandle = nil, time = nil, grav = nil, fov = nil }

local function getAtmosphere() return Lighting:FindFirstChildOfClass("Atmosphere") end

-- Danger Level 6 / Deep Sea darkness in Blox Fruits isn't only plain fog: games in general
-- (and this one, as far as what's visible from the client) can also darken the screen with
-- an Atmosphere's Color/Decay/Glare, with a ColorCorrectionEffect, or with more than one
-- Atmosphere if the event spawns its own. This sweeps everything currently under Lighting,
-- not just the first Atmosphere, so a second one added for the event is caught too. I don't
-- have confirmation of which of these this build's Deep Sea actually uses, nuu~ if it is still
-- dark after this, open Explorer during the event and tell me what's inside Lighting so I can
-- target the real one.
local function assertFog()
    pcall(function()
        Lighting.FogStart = 1e8
        Lighting.FogEnd = 1e9
        for _, inst in ipairs(Lighting:GetChildren()) do
            if inst:IsA("Atmosphere") then
                pcall(function()
                    inst.Density = 0
                    inst.Haze = 0
                    inst.Glare = 0
                    inst.Color = Color3.new(1, 1, 1)
                    inst.Decay = Color3.new(1, 1, 1)
                end)
            end
        end
    end)
end

local function assertBright()
    pcall(function()
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.Brightness = 3
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1
        if (Cfg.timeOfDay or 0) <= 0 then Lighting.ClockTime = 14 end
        for _, inst in ipairs(Lighting:GetChildren()) do
            if inst:IsA("ColorCorrectionEffect") then
                pcall(function()
                    inst.Contrast = 0
                    inst.Saturation = 0
                    inst.Brightness = 0
                    inst.TintColor = Color3.new(1, 1, 1)
                end)
            end
        end
    end)
end

function Env.setFog(on)
    pcall(function()
        if on then
            if not Env.fog then
                local atmo = getAtmosphere()
                local far = Env.far
                Env.fog = {
                    fogStart = far and far.fogStart or Lighting.FogStart,
                    fogEnd = far and far.fogEnd or Lighting.FogEnd,
                    density = far and far.density or (atmo and atmo.Density),
                    haze = far and far.haze or (atmo and atmo.Haze),
                }
            end
            assertFog()
        elseif Env.fog then
            Lighting.FogStart = Env.fog.fogStart
            Lighting.FogEnd = Env.fog.fogEnd
            local atmo = getAtmosphere()
            if atmo and Env.fog.density ~= nil then
                atmo.Density = Env.fog.density
                atmo.Haze = Env.fog.haze
            end
            Env.fog = nil
        end
    end)
end

function Env.setBright(on)
    pcall(function()
        if on then
            if not Env.bright then
                Env.bright = {
                    ambient = Lighting.Ambient, outdoor = Lighting.OutdoorAmbient,
                    brightness = Lighting.Brightness,
                }
            end
            assertBright()
        elseif Env.bright then
            Lighting.Ambient = Env.bright.ambient
            Lighting.OutdoorAmbient = Env.bright.outdoor
            Lighting.Brightness = Env.bright.brightness
            Env.bright = nil
        end
    end)
end

function Env.setTime(v)
    pcall(function()
        if v and v > 0 then
            if Env.time == nil then Env.time = Lighting.ClockTime end
            Lighting.ClockTime = v
        elseif Env.time ~= nil then
            Lighting.ClockTime = Env.time
            Env.time = nil
        end
    end)
end

function Env.setGravity(v)
    pcall(function()
        if v and v > 0 then
            if Env.grav == nil then Env.grav = workspace.Gravity end
            workspace.Gravity = v
        elseif Env.grav ~= nil then
            workspace.Gravity = Env.grav
            Env.grav = nil
        end
    end)
end

function Env.setFov(v)
    pcall(function()
        local cam = workspace.CurrentCamera
        if not cam then return end
        if v and v > 0 then
            if Env.fov == nil then Env.fov = cam.FieldOfView end
            cam.FieldOfView = v
        elseif Env.fov ~= nil then
            cam.FieldOfView = Env.fov
            Env.fov = nil
        end
    end)
end

function Env.assertView()
    local far, v = Env.far, Cfg.viewDist or 0
    if not far or v <= 0 then return end
    pcall(function()
        Lighting.FogEnd = math.max(far.fogEnd, v)
        Lighting.FogStart = math.max(far.fogStart, v * 0.6)
        local atmo = getAtmosphere()
        if atmo and far.density then
            local k = math.clamp(1500 / v, 0.02, 1)
            atmo.Density = far.density * k
            atmo.Haze = (far.haze or 0) * k
        end
    end)
end

function Env.setView(v)
    pcall(function()
        if v > 0 then
            if not Env.far then
                local atmo = getAtmosphere()
                Env.far = {
                    fogStart = Lighting.FogStart, fogEnd = Lighting.FogEnd,
                    density = atmo and atmo.Density, haze = atmo and atmo.Haze,
                }
            end
            if not Cfg.noFog then Env.assertView() end
            if not Env.viewHandle then
                Env.viewHandle = Loop.register("View Distance", function()
                    if (Cfg.viewDist or 0) > 0 and not Cfg.noFog then Env.assertView() end
                end, { interval = 0.1, keep = true })
            end
        elseif Env.far then
            local far = Env.far
            Env.far = nil
            if Env.viewHandle then Loop.remove(Env.viewHandle); Env.viewHandle = nil end
            if not Cfg.noFog then
                Lighting.FogStart = far.fogStart
                Lighting.FogEnd = far.fogEnd
                local atmo = getAtmosphere()
                if atmo and far.density ~= nil then
                    atmo.Density = far.density
                    atmo.Haze = far.haze
                end
            end
        end
    end)
end

function Env.startLoop()
    Loop.register("Environment", function()
        if (Cfg.viewDist or 0) > 0 and not Cfg.noFog then Env.assertView() end
        if (Cfg.timeOfDay or 0) > 0 then Lighting.ClockTime = Cfg.timeOfDay end
    end, { interval = 0.5, keep = true })

    -- No Fog and Full Bright get their own every-frame pass instead of the 0.5 s one above.
    -- A scripted event like Deep Sea / Danger Level 6 can darken Lighting on its own every
    -- frame, and half a second was enough for it to win in between our checks, which is the
    -- flicker-back-to-black you saw. This exits in one cheap boolean check on every other
    -- frame, so it costs nothing while both are off.
    if not Env.fastConn then
        Env.fastConn = RunService.Heartbeat:Connect(function()
            if Cfg.noFog then assertFog() end
            if Cfg.fullBright then assertBright() end
        end)
    end
end

-- ---------- 6h-b. Performance caps ----------
local Perf = {
    origQuality = nil, origFps = nil, fpsWarned = false, notify = nil,
    anim = { animators = setmetatable({}, { __mode = "k" }), frozen = setmetatable({}, { __mode = "k" }),
        handle = nil, conn = nil, token = 0 },
}

function Perf.applyQuality()
    pcall(function()
        local rendering = settings().Rendering
        local want = ((Cfg.renderLevel or 0) > 0) and Cfg.renderLevel or nil
        if want then
            if Perf.origQuality == nil then Perf.origQuality = rendering.QualityLevel end
            rendering.QualityLevel = Enum.QualityLevel[string.format("Level%02d", want)]
        elseif Perf.origQuality ~= nil then
            rendering.QualityLevel = Perf.origQuality
            Perf.origQuality = nil
        end
    end)
end

function Perf.applyFpsCap()
    local v = Cfg.fpsCap or 0
    if typeof(setfpscap) ~= "function" then
        if v > 0 and not Perf.fpsWarned then
            Perf.fpsWarned = true
            if Perf.notify then Perf.notify("FPS cap isn't supported by this executor") end
        end
        return
    end
    if v > 0 then
        if Perf.origFps == nil then
            local cur = 60
            if typeof(getfpscap) == "function" then
                local ok, r = pcall(getfpscap)
                if ok and type(r) == "number" then cur = r end
            end
            Perf.origFps = cur
        end
        pcall(setfpscap, math.max(20, v))
    elseif Perf.origFps ~= nil then
        pcall(setfpscap, Perf.origFps)
        Perf.origFps = nil
    end
end

local function trackAnimator(inst)
    if inst:IsA("Animator") then Perf.anim.animators[inst] = true end
end

function Perf.animThaw(animator)
    local list = Perf.anim.frozen[animator]
    if not list then return end
    for track, spd in pairs(list) do pcall(function() track:AdjustSpeed(spd) end) end
    Perf.anim.frozen[animator] = nil
end

function Perf.animStep()
    local dist = Cfg.animCap or 0
    if dist <= 0 then return end
    local char, _, hrp = getCharacterParts()
    if not hrp then return end
    local origin = hrp.Position
    for animator in pairs(Perf.anim.animators) do
        if not animator.Parent then
            Perf.anim.animators[animator] = nil
            Perf.anim.frozen[animator] = nil
        else
            pcall(function()
                local model = animator:FindFirstAncestorOfClass("Model")
                if not model or model == char then return end
                local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                if not root then return end
                if (root.Position - origin).Magnitude > dist then
                    local list = Perf.anim.frozen[animator]
                    if not list then list = {}; Perf.anim.frozen[animator] = list end
                    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                        if list[track] == nil then list[track] = track.Speed end
                        if track.Speed ~= 0 then track:AdjustSpeed(0) end
                    end
                else
                    Perf.animThaw(animator)
                end
            end)
        end
    end
end

function Perf.animStart()
    local a = Perf.anim
    if a.handle then return end
    a.token += 1
    local tok = a.token
    a.conn = workspace.DescendantAdded:Connect(function(d) pcall(trackAnimator, d) end)
    task.spawn(function()
        local n = 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if not Runtime.alive or a.token ~= tok then return end
            pcall(trackAnimator, d)
            n += 1
            if n % 500 == 0 then task.wait() end
        end
    end)
    a.handle = Loop.register("Animation Cap", Perf.animStep, { interval = 0.4, keep = true })
end

function Perf.animStop()
    local a = Perf.anim
    a.token += 1
    if a.conn then pcall(function() a.conn:Disconnect() end); a.conn = nil end
    if a.handle then Loop.remove(a.handle); a.handle = nil end
    for animator in pairs(a.frozen) do Perf.animThaw(animator) end
    table.clear(a.frozen)
end

function Perf.applyAnim()
    if (Cfg.animCap or 0) > 0 then Perf.animStart() else Perf.animStop() end
end

function Perf.restoreAll()
    pcall(function()
        if Perf.origQuality ~= nil then
            settings().Rendering.QualityLevel = Perf.origQuality
            Perf.origQuality = nil
        end
    end)
    if Perf.origFps ~= nil and typeof(setfpscap) == "function" then
        pcall(setfpscap, Perf.origFps)
        Perf.origFps = nil
    end
    pcall(Perf.animStop)
    pcall(Env.setView, 0)
end

-- ---------- 6i. Feature setters ----------
local Features = {}

function Features.fly(on) Cfg.fly = on end
function Features.motionFx(on) Cfg.motionFx = on end

function Features.godMode(on)
    Cfg.godMode = on
    pcall(function()
        if on then
            local _, hum = getCharacterParts()
            if hum and hum.Health > 0 then hum.Health = hum.MaxHealth end
        end
    end)
end

function Features.invisible(on)
    Cfg.invisible = on
    pcall(function()
        if on then Invis.applyToCharacter(LocalPlayer.Character) else Invis.restore() end
    end)
end

function Features.esp(on)
    Cfg.esp = on
    if on then ESP.enable() else ESP.disable() end
end

function Features.aura(on)
    Cfg.aura = on
    if on then Aura.start() else Aura.stop() end
end

function Features.optimizer(on)
    Cfg.optimizer = on
    if on then Optimizer.enable() else task.spawn(Optimizer.disable) end
    Perf.applyQuality()
end

function Features.noFog(on)
    Cfg.noFog = on
    Env.setFog(on)
end

function Features.fullBright(on)
    Cfg.fullBright = on
    Env.setBright(on)
end

function Features.noclip(on)
    Cfg.noclip = on
    if on then Noclip.start() else Noclip.stop() end
end

function Features.antiAfk(on)
    Cfg.antiAfk = on
    if on then AntiAFK.start() else AntiAFK.stop() end
end

function Features.espInfo(on) Cfg.espInfo = on end

function Features.espUsername(on)
    Cfg.espUsername = on
    for player, t in pairs(ESP.tags) do
        if t.nameLbl then t.nameLbl.Text = ESP.nameOf(player) end
    end
end

function Features.espBox(on)
    Cfg.espBox = on
    if not on then
        for _, t in pairs(ESP.tags) do if t.box then t.box.Visible = false end end
    end
end

function Features.espTracers(on)
    Cfg.espTracers = on
    if not on then
        for _, t in pairs(ESP.tags) do if t.tracer then t.tracer.Visible = false end end
    end
end

function Features.infJump(on)
    Cfg.infJump = on
    if on then
        if Runtime.infJumpConn then return end
        Runtime.infJumpConn = UserInputService.JumpRequest:Connect(function()
            if not Cfg.infJump or UserInputService:GetFocusedTextBox() then return end
            local _, hum = getCharacterParts()
            if hum and hum.Health > 0 then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    elseif Runtime.infJumpConn then
        pcall(function() Runtime.infJumpConn:Disconnect() end)
        Runtime.infJumpConn = nil
    end
end

function Features.aimLock(on)
    Cfg.aimLock = on
    if on then Aim.start() else Aim.stop() end
    FovCircle.refresh()
end

function Features.aimPredict(on) Cfg.aimPredict = on end

function Features.aimWallCheck(on) Cfg.aimWallCheck = on end

function Features.teamCheck(on)
    Cfg.teamCheck = on
    for player in pairs(ESP.highlights) do
        local h = ESP.highlights[player]
        if h then h.FillColor = ESP.colorFor(player) end
    end
end

function Features.fovCircle(on)
    Cfg.fovCircle = on
    FovCircle.ensure()
    FovCircle.refresh()
end

function Features.hitbox(on)
    Cfg.hitbox = on
    if on then Hitbox.start() else Hitbox.stop() end
end

function Features.autoClick(on)
    Cfg.autoClick = on
    AutoClick.acc = 0
end

function Features.freecam(on)
    Cfg.freecam = on
    if on then Freecam.enable() else Freecam.disable() end
end

function Features.antiFling(on) Cfg.antiFling = on end

function Features.autoJump(on) Cfg.autoJump = on end

function Features.mm2Roles(on)
    Cfg.mm2Roles = on
    if on then
        guard("Role radar", "mm2Roles", GameMode.refresh)
    else
        for _, plr in ipairs(Players:GetPlayers()) do dropOwnHighlight(plr) end
        for player, h in pairs(ESP.highlights) do
            if h and h.Parent then h.FillColor = ESP.colorFor(player) end
        end
    end
end

function Features.mm2Notify(on) Cfg.mm2Notify = on end

-- ---------- Danger Guard: keep away from a murderer / sheriff that could auto-kill ----------
GameMode.dangerAt = 0
GameMode.dangerDone = {}
GameMode.dangerOutAt = 0
GameMode.mapBAt = 0
function GameMode.dangerFarSpot(myPos, threats, fixedDist)
    local best, bestScore = nil, -1
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    pcall(function() params.RespectCanCollide = true end)
    local away = Vector3.zero
    for _, tp in ipairs(threats) do
        local d = Vector3.new(myPos.X - tp.X, 0, myPos.Z - tp.Z)
        if d.Magnitude > 0.1 then away = away + d.Unit end
    end
    if away.Magnitude < 0.1 then away = Vector3.new(1, 0, 0) end
    away = away.Unit
    local dist = fixedDist or math.max(90, (Cfg.dangerRadius or 45) * 2.4)
    for k = 0, 11 do
        local ang = math.rad(k * 30)
        local dir = CFrame.Angles(0, ang, 0):VectorToWorldSpace(away)
        local pos = myPos + dir * dist
        local hit = workspace:Raycast(Vector3.new(pos.X, myPos.Y + 4, pos.Z), Vector3.new(0, -14, 0), params)
        local free = false
        if hit and hit.Instance and math.abs(hit.Position.Y - (myPos.Y - 3)) < 7 then
            -- no wall / barrier between here and there
            local mid = Vector3.new(myPos.X, myPos.Y, myPos.Z)
            local dest = hit.Position + Vector3.new(0, 3, 0)
            local wall = workspace:Raycast(mid, dest - mid, params)
            local wall2 = workspace:Raycast(mid - Vector3.new(0, 2, 0), (dest - Vector3.new(0, 2, 0)) - (mid - Vector3.new(0, 2, 0)), params)
            -- the body must fit: nothing solid inside a 4 x 5 x 4 box standing on that spot
            local op = OverlapParams.new()
            op.FilterType = Enum.RaycastFilterType.Exclude
            local ex = {}
            for _, p in ipairs(Players:GetPlayers()) do if p.Character then ex[#ex + 1] = p.Character end end
            op.FilterDescendantsInstances = ex
            local blocked = workspace:GetPartBoundsInBox(CFrame.new(hit.Position + Vector3.new(0, 3.2, 0)),
                Vector3.new(5, 4.6, 5), op)
            for _, bp in ipairs(blocked) do
                if bp.CanCollide then free = false; blocked = nil; break end
            end
            if blocked and not wall and not wall2 then free = true end
        end
        if free then
            local minD = math.huge
            for _, tp in ipairs(threats) do
                minD = math.min(minD, (hit.Position - tp).Magnitude)
            end
            if minD > bestScore then bestScore = minD; best = hit.Position end
        end
    end
    return best
end

-- map size, measured from the parts of the map (cached, re-measured every 30 s)
function GameMode.mapBounds()
    local now = os.clock()
    if GameMode.mapB and now - GameMode.mapBAt < 30 then return GameMode.mapB end
    local minX, maxX, minZ, maxZ, maxY = math.huge, -math.huge, math.huge, -math.huge, -math.huge
    local floorY = workspace.FallenPartsDestroyHeight + 50
    local chars = {}
    for _, p in ipairs(Players:GetPlayers()) do if p.Character then chars[p.Character] = true end end
    local root = workspace:FindFirstChild("Map") or workspace
    local n = 0
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("BasePart") and d.CanCollide and d.Position.Y > floorY then
            local m = d:FindFirstAncestorOfClass("Model")
            local top = m
            while m do top = m; m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model") end
            if not (top and chars[top]) then
                local pz = d.Position
                if pz.X < minX then minX = pz.X end
                if pz.X > maxX then maxX = pz.X end
                if pz.Z < minZ then minZ = pz.Z end
                if pz.Z > maxZ then maxZ = pz.Z end
                if pz.Y > maxY then maxY = pz.Y end
            end
            n = n + 1
            if n % 2000 == 0 then task.wait() end
        end
    end
    if minX == math.huge then GameMode.mapB = nil; GameMode.mapBAt = now; return nil end
    GameMode.mapB = { minX = minX, maxX = maxX, minZ = minZ, maxZ = maxZ, maxY = maxY,
        size = math.max(maxX - minX, maxZ - minZ) }
    GameMode.mapBAt = now
    return GameMode.mapB
end

function GameMode.dangerOutside(b, from, threats)
    -- a point outside the map edge, on the side opposite the threats, on a small invisible pad
    local cx, cz = (b.minX + b.maxX) / 2, (b.minZ + b.maxZ) / 2
    local away = Vector3.zero
    for _, tp in ipairs(threats) do
        away = away + Vector3.new(from.X - tp.X, 0, from.Z - tp.Z)
    end
    local dir = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
    local half = math.max(b.maxX - b.minX, b.maxZ - b.minZ) / 2
    local pos = Vector3.new(cx, 0, cz) + dir * (half + 150)
    local y = math.max(b.maxY, from.Y) + 40
    local pad = GameMode.dangerPad
    if not pad or not pad.Parent then
        pad = Instance.new("Part")
        pad.Name = "EkantoSafePad"
        pad.Anchored = true; pad.CanCollide = true; pad.CanQuery = false; pad.CanTouch = false
        pad.Size = Vector3.new(30, 2, 30); pad.Transparency = 1
        pad.Parent = workspace
        GameMode.dangerPad = pad
    end
    pad.CFrame = CFrame.new(pos.X, y, pos.Z)
    return Vector3.new(pos.X, y + 4, pos.Z)
end

function GameMode.dangerStep()
    if not Cfg.dangerGuard then return end
    local char, hum, hrp = getCharacterParts()
    if not hrp or not hum or hum.Health <= 0 then return end
    -- you are armed yourself: nothing to hide from
    local mine = GameMode.roleOf(LocalPlayer, char)
    if mine == "murderer" or mine == "sheriff" then return end
    local radius = Cfg.dangerRadius or 45
    local threats, names, fresh = {}, {}, {}
    GameMode.dangerDone = GameMode.dangerDone or {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local c = plr.Character
            local r = GameMode.roleOf(plr, c)
            local ph = c:FindFirstChild("HumanoidRootPart")
            local ch = c:FindFirstChildOfClass("Humanoid")
            if (r == "murderer" or r == "sheriff") and ph and ch and ch.Health > 0 then
                local dd = (ph.Position - hrp.Position).Magnitude
                if dd > radius * 1.3 then GameMode.dangerDone[plr] = nil end
                if dd <= radius and not GameMode.dangerDone[plr] then
                    fresh[#fresh + 1] = plr
                    threats[#threats + 1] = ph.Position
                    names[#names + 1] = plr.DisplayName .. " (" .. (r == "murderer" and "Murderer" or "Sheriff") .. ")"
                end
            end
        end
    end
    local now = os.clock()
    -- hiding outside the map: come back once every threat is far from the spot we left
    if GameMode.dangerHome then
        local clear = true
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local r = GameMode.roleOf(plr, plr.Character)
                local ph = plr.Character:FindFirstChild("HumanoidRootPart")
                if (r == "murderer" or r == "sheriff") and ph
                    and (ph.Position - GameMode.dangerHome.Position).Magnitude < radius * 1.6 then
                    clear = false
                end
            end
        end
        if clear and now - GameMode.dangerOutAt > 3 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = GameMode.dangerHome + Vector3.new(0, 3, 0)
            GameMode.dangerHome = nil
            Toast.show("Danger Guard: back, it is clear", Theme.Accent2, 2)
        end
        return
    end
    if #threats == 0 then return end
    GameMode.dangerAt = now
    for _, fp in ipairs(fresh) do GameMode.dangerDone[fp] = true end
    local spot = GameMode.dangerFarSpot(hrp.Position, threats, 15 + math.random() * 7)
    if not spot then spot = GameMode.dangerFarSpot(hrp.Position, threats, 9) end
    if spot then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = CFrame.new(spot + Vector3.new(0, 4, 0))
        Toast.show("Danger Guard: dodged " .. names[1], Theme.Off, 2)
    else
        Toast.show("Danger Guard: " .. names[1] .. " is close", Theme.Off, 2)
    end
end

function Features.dangerGuard(on)
    Cfg.dangerGuard = on; GameMode.dangerAt = 0; GameMode.dangerDone = {}
    if not on then
        local _, _, h = getCharacterParts()
        if GameMode.dangerHome and h then h.CFrame = GameMode.dangerHome + Vector3.new(0, 3, 0) end
        GameMode.dangerHome = nil
        if GameMode.dangerPad then pcall(function() GameMode.dangerPad:Destroy() end); GameMode.dangerPad = nil end
    end
end

function Features.autoChest(on)
    Cfg.autoChest = on
    GameMode.chestSkip = {}
    GameMode.chestTries = {}
    GameMode.chestEmptyToast = false
    GameMode.chestScanAt = 0
    GameMode.chestLastT = os.clock()
    if not on then
        GameMode.chestStop()
    else
        -- say right away what was found, so it is clear whether chests were detected
        GameMode.chests = GameMode.chestScan()
        GameMode.chestScanAt = os.clock()
        local n = #GameMode.chests
        Toast.show(n > 0 and ("Auto Chest: " .. n .. " chest(s) found on the map")
            or "Auto Chest: no chest parts found on this map", n > 0 and Theme.Accent2 or Theme.Off, 3)
    end
end

function Features.seaBeast(on)
    Cfg.seaBeast = on
    if not on then GameMode.beastClear() end
end

function Features.waterWalk(on)
    Cfg.waterWalk = on
    if on then
        local found = GameMode.waterFindPlane() ~= nil
        Toast.show(found and "Walk On Water: sea part found, using it"
            or "Walk On Water: no Blox Fruits sea part, using the surface pad only",
            found and Theme.Accent2 or Theme.Off, 3)
    else
        GameMode.waterRestore()
    end
end

function Features.mm2Coins(on)
    Cfg.mm2Coins = on
    if on then GameMode.scanCoins(true) else GameMode.coins = {} end
end

function Features.mm2GunRadar(on)
    Cfg.mm2GunRadar = on
    if on then
        GameMode.gunUseFallback = true
        GameMode.gunIdle = 0
        GameMode.gunRoundClosed = false
        guard("Gun radar", "mm2GunRadar", GameMode.refresh)
        -- instant reaction the moment MM2 spawns workspace.GunDrop
        if GameMode.gunChildConn then pcall(function() GameMode.gunChildConn:Disconnect() end) end
        GameMode.gunChildConn = workspace.ChildAdded:Connect(function(c)
            if Cfg.mm2GunRadar and type(c.Name) == "string"
                and string.find(string.lower(c.Name), "gundrop", 1, true) then
                guard("Gun radar", "mm2GunRadar", GameMode.gunStep, 0)
            end
        end)
    else
        GameMode.gunClear()
    end
end

for name, fn in pairs(Features) do
    Features[name] = function(on)
        guard(name, name, fn, on)
    end
end

-- ============================================================
-- 7. LIFECYCLE, MAIN LOOP, CLEANUP
-- ============================================================
local function transition(from, to)
    if from == "fly" then Fly.disable()
    elseif from == "boost" then Speed.exit() end
    if to == "fly" then
        local _, hum, hrp = getCharacterParts()
        if hum and hrp then Fly.enable(hrp, hum) end
    elseif to == "boost" then
        local char, hum, hrp = getCharacterParts()
        if hum then AntiTrip.engage(hum) end
        if char and hrp then Speed.calcGroundOff(char, hrp) end
    end
end

local function movementStep(dt)
    do
        local char, hum, hrp = getCharacterParts()
        if not (char and hum and hrp) then return end
        local alive = hum.Health > 0
        local desired = "idle"
        if Freecam.active then
            desired = "idle"
        elseif Cfg.fly and alive then
            desired = "fly"
        elseif Cfg.speed > SPEED_MIN and alive and hum.SeatPart == nil then
            desired = "boost"
        end
        if desired ~= Runtime.mode then
            local from = Runtime.mode
            Runtime.mode = desired
            transition(from, desired)
        end
        if desired == "fly" then Fly.step(hrp, hum, dt)
        elseif desired == "boost" then Speed.step(hrp, hum, dt) end
    end
end

local function registerGameplayLoops()
    Loop.register("Movement", function(dt)
        local ok, err = pcall(movementStep, dt)
        if ok then return end
        local mode = Runtime.mode
        if mode == "fly" then
            Errors.report("Fly", err, "fly")
        elseif mode == "boost" then
            Errors.report("WalkSpeed", err)
            pcall(function() UI.sliders.speed.Set(SPEED_MIN) end)
        else
            Errors.report("Movement", err)
        end
    end, { keep = true })
    Loop.register("God Mode", function()
        local _, hum = getCharacterParts()
        if hum then God.step(hum) end
    end, { feature = "godMode" })
    Loop.register("Invisible Mode", function()
        local _, hum = getCharacterParts()
        if hum then Invis.step(hum) end
    end, { feature = "invisible" })
    Loop.register("Anti-Fling", antiFlingStep, { feature = "antiFling" })
    Loop.register("Danger Guard", GameMode.dangerStep, { feature = "dangerGuard" })
    Loop.register("Jump", jumpStep, { keep = true })
    Loop.register("Auto Clicker", autoClickStep, { feature = "autoClick" })
    Loop.register("Game Mode Roles", GameMode.refresh, { interval = 0.15, keep = true })
    Loop.register("Coin Farmer", GameMode.coinStep, { keep = true, interval = 0.05 })
    Loop.register("Boat Speed", GameMode.boatStep, { keep = true, interval = 0.1 })
    Loop.register("Walk On Water", GameMode.waterStep, { keep = true, interval = 0.03 })
    Loop.register("Auto Chest", GameMode.chestStep, { keep = true, interval = 0.02 })
    Loop.register("Sea Beast Tracker", GameMode.beastStep, { keep = true, interval = 0.05 })
    Loop.register("Gun Drop Radar", GameMode.gunStep, { keep = true })
end

local function onCharacterAdded(char)
    table.clear(originalVisual)
    table.clear(originalDisplay)
    table.clear(Noclip.orig); Noclip.char = nil
    Runtime.mode = "idle"
    AntiTrip.reset()
    Fly.reset()
    Speed.reset()
    Freecam.savedWalk, Freecam.savedUseJump = nil, nil
    Freecam.savedJumpPower, Freecam.savedJumpHeight = nil, nil
    task.spawn(function()
        pcall(function()
            char:WaitForChild("HumanoidRootPart", 10)
            char:WaitForChild("Humanoid", 10)
            task.wait(0.1)
            hookCharacter(char)
        end)
    end)
end

local function fullCleanup()
    if not Runtime.alive then return end
    local lastMode = Runtime.mode
    Runtime.alive = false
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    table.clear(connections)
    if MiniState.bag then
        for _, c in ipairs(MiniState.bag) do pcall(function() c:Disconnect() end) end
        MiniState.bag = nil
    end
    for _, c in ipairs({ descendantConn, healthConn }) do
        pcall(function() c:Disconnect() end)
    end
    descendantConn, healthConn = nil, nil
    pcall(Aura.stop)
    pcall(Hitbox.stop)
    pcall(ESP.disable)
    pcall(Noclip.stop)
    pcall(AntiAFK.stop)
    if Env.fastConn then pcall(function() Env.fastConn:Disconnect() end); Env.fastConn = nil end
    pcall(Aim.stop)
    pcall(function()
        if Runtime.infJumpConn then Runtime.infJumpConn:Disconnect(); Runtime.infJumpConn = nil end
    end)
    pcall(Freecam.disable)
    pcall(GameMode.stop)
    ThemeFx.items = nil
    pcall(function() if Loop.conn then Loop.conn:Disconnect(); Loop.conn = nil end end)
    table.clear(Loop.handlers)
    if lastMode == "fly" then pcall(Fly.disable) else pcall(Fly.destroyInstances) end
    pcall(Speed.exit)
    Runtime.mode = "idle"
    pcall(God.restore)
    pcall(Invis.restore)
    pcall(Env.setFog, false)
    pcall(Env.setBright, false)
    pcall(Env.setTime, 0)
    pcall(Env.setGravity, 0)
    pcall(Env.setFov, 0)
    pcall(Perf.restoreAll)
    task.spawn(function() pcall(Optimizer.disable) end)
    for _, k in ipairs(TOGGLE_KEYS) do Cfg[k] = false end
end

-- ============================================================
-- 8. UI FRAMEWORK
-- ============================================================
local function staggerIn(holder)
    local items = {}
    for _, c in ipairs(holder:GetChildren()) do
        if c:IsA("GuiObject") then table.insert(items, c) end
    end
    table.sort(items, function(a, b) return (a.LayoutOrder or 0) < (b.LayoutOrder or 0) end)
    for i, card in ipairs(items) do
        local sc = card:FindFirstChildOfClass("UIScale")
        if not sc then sc = create("UIScale", { Scale = 1 }, card) end
        if Cfg.liteUI then
            sc.Scale = 1
        else
            sc.Scale = 0.82
            task.delay(math.min(i - 1, 14) * 0.045, function()
                if not card.Parent then return end
                TweenService:Create(sc, SPRING_INFO, { Scale = 1 }):Play()
                local st = card:FindFirstChildOfClass("UIStroke")
                if st then
                    st.Color, st.Transparency, st.Thickness = Theme.Accent, 0, 2.5
                    TweenService:Create(st, TweenInfo.new(0.7, Enum.EasingStyle.Quad),
                        { Color = Theme.Hairline, Transparency = 0.55, Thickness = 1 }):Play()
                end
            end)
        end
    end
end

-- ---------- iOS-style scrolling ----------
-- Adds to any ScrollingFrame (touch scrolling stays native, with its own rubber band):
--   * mouse wheel glides with momentum instead of jumping in steps
--   * the scroll bar only shows while you scroll and fades out after
--   * soft fade masks at the top / bottom edge when there is more content
-- Put on UI (not a new local) to stay clear of the 200-locals limit.
function UI.attachScroll(frame)
    local host = frame.Parent
    if not host then return end

    -- edge masks ------------------------------------------------------------
    local function makeMask(top)
        local p, sz = frame.Position, frame.Size
        local m = create("Frame", {
            AnchorPoint = Vector2.new(0, top and 0 or 1),
            Position = top and p or UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale + sz.Y.Scale, p.Y.Offset + sz.Y.Offset),
            Size = UDim2.new(sz.X.Scale, sz.X.Offset, 0, 20),
            BackgroundColor3 = Theme.Bg, BackgroundTransparency = 1,
            BorderSizePixel = 0, Active = false, ZIndex = 5, Visible = frame.Visible,
        }, host)
        create("UIGradient", {
            Rotation = 90,
            Transparency = top
                and NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
                or NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.1) }),
        }, m)
        return m
    end
    local topMask, botMask = makeMask(true), makeMask(false)
    local topOn, botOn = false, false
    local fadeInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local function updateMasks()
        local y = frame.CanvasPosition.Y
        local hi = frame.AbsoluteCanvasSize.Y - frame.AbsoluteWindowSize.Y
        local wantTop, wantBot = y > 3, y < hi - 3
        if wantTop ~= topOn then
            topOn = wantTop
            TweenService:Create(topMask, fadeInfo, { BackgroundTransparency = topOn and 0 or 1 }):Play()
        end
        if wantBot ~= botOn then
            botOn = wantBot
            TweenService:Create(botMask, fadeInfo, { BackgroundTransparency = botOn and 0 or 1 }):Play()
        end
    end
    track(frame:GetPropertyChangedSignal("Visible"):Connect(function()
        topMask.Visible, botMask.Visible = frame.Visible, frame.Visible
    end))
    track(frame:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(updateMasks))
    track(frame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(updateMasks))

    -- auto-hiding scroll bar ---------------------------------------------------
    frame.ScrollBarImageTransparency = 1
    local barToken = 0
    local function showBar()
        barToken += 1
        local mine = barToken
        TweenService:Create(frame, TweenInfo.new(0.12), { ScrollBarImageTransparency = 0.3 }):Play()
        task.delay(0.9, function()
            if mine == barToken and frame.Parent then
                TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { ScrollBarImageTransparency = 1 }):Play()
            end
        end)
    end

    -- momentum mouse wheel -----------------------------------------------------
    local stable = frame.CanvasPosition.Y   -- last position that was not a native wheel step
    local ourLast = nil                      -- last value this module wrote
    local hist = { prev = stable, t = -1 }
    local lastWheel = -1
    local vel = 0
    local glide = nil

    local function setPos(y)
        ourLast = y
        frame.CanvasPosition = Vector2.new(0, y)
    end
    local function maxY()
        return math.max(0, frame.AbsoluteCanvasSize.Y - frame.AbsoluteWindowSize.Y)
    end
    local function stopGlide()
        vel = 0
        if glide then glide:Disconnect(); glide = nil end
    end

    track(frame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        updateMasks()
        showBar()
        local y = frame.CanvasPosition.Y
        if ourLast and math.abs(y - ourLast) < 0.5 then return end
        local now = os.clock()
        if now - lastWheel < 0.03 then
            -- the engine's own wheel step arrived after the wheel event: undo it
            setPos(stable)
            return
        end
        hist.prev, hist.t = stable, now
        stable = y
    end))

    local function startGlide()
        if glide then return end
        glide = RunService.Heartbeat:Connect(function(dt)
            if not (frame.Parent and frame.Visible) then stopGlide() return end
            local now = os.clock()
            if ourLast and math.abs(frame.CanvasPosition.Y - ourLast) > 3 and now - lastWheel > 0.15 then
                stopGlide()   -- a finger or the scroll bar took over
                return
            end
            stable += vel * dt
            vel *= math.exp(-dt * 6)
            local hi = maxY()
            if stable < 0 then stable, vel = 0, 0 elseif stable > hi then stable, vel = hi, 0 end
            setPos(stable)
            if math.abs(vel) < 5 then stopGlide() end
        end)
    end

    track(UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
        if not (frame.Parent and frame.Visible) then return end
        local m = UserInputService:GetMouseLocation()
        local p, sz = frame.AbsolutePosition, frame.AbsoluteSize
        if m.X < p.X or m.X > p.X + sz.X or m.Y < p.Y or m.Y > p.Y + sz.Y then return end
        local now = os.clock()
        lastWheel = now
        if hist.t > 0 and now - hist.t < 0.03 then
            -- the engine's own wheel step came first: undo it
            stable = hist.prev
            hist.t = -1
        end
        setPos(stable)
        vel = math.clamp(vel - input.Position.Z * 760, -3200, 3200)
        startGlide()
    end))

    updateMasks()
end

function Toast.init(gui)
    Toast.layer = create("Frame", {
        Name = "Toasts",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.fromOffset(310, 330),
        BackgroundTransparency = 1, Active = false, ZIndex = 90,
    }, gui)
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 7),
    }, Toast.layer)
end

function Toast.show(text, accent, duration)
    pcall(function()
        table.insert(NotifLog.entries, 1, { t = os.date("%H:%M:%S"), text = tostring(text) })
        while #NotifLog.entries > 40 do table.remove(NotifLog.entries) end
        for _, fn in ipairs(NotifLog.listeners) do pcall(fn) end
    end)
    if Cfg.toasts == false then return end
    if not Toast.layer or not Runtime.alive then return end
    task.spawn(function()
        pcall(function()
            Toast.counter += 1
            local _, textH = measureText(text, 14, TOAST_TEXT_W)
            duration = duration or 2.5
            local frame = create("Frame", {
                LayoutOrder = Toast.counter,
                Size = UDim2.fromOffset(TOAST_TEXT_W + 18, textH + 18),
                BackgroundColor3 = Theme.Surface,
                BackgroundTransparency = 0.06,
                BorderSizePixel = 0,
                ZIndex = 91,
            }, Toast.layer)
            addCorner(frame, 10)
            addGradientBorder(frame, 1.6)
            local bar = create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0),
                Size = UDim2.new(0, 3, 1, -16),
                BackgroundColor3 = accent or Theme.Accent,
                BorderSizePixel = 0, ZIndex = 92,
            }, frame)
            addCorner(bar, 2)
            local label = create("TextLabel", {
                Size = UDim2.new(1, -22, 1, 0),
                Position = UDim2.fromOffset(14, 0),
                BackgroundTransparency = 1,
                Text = text, TextTransparency = 1,
                TextSize = 14, TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 92,
            }, frame)

            local tScale = create("UIScale", { Scale = 0.86 }, frame)
            TweenService:Create(tScale, SPRING_INFO, { Scale = 1 }):Play()
            local prog = create("Frame", {
                AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -4),
                Size = UDim2.new(1, -20, 0, 2), BackgroundColor3 = accent or Theme.Accent,
                BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 92,
            }, frame)
            addCorner(prog, 1)
            TweenService:Create(prog, TweenInfo.new(duration, Enum.EasingStyle.Linear),
                { Size = UDim2.new(0, 0, 0, 2) }):Play()
            local tin = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            TweenService:Create(frame, tin, { BackgroundTransparency = 0.06 }):Play()
            TweenService:Create(label, tin, { TextTransparency = 0 }):Play()

            task.wait(duration)
            if not frame.Parent then return end
            local tout = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            TweenService:Create(frame, tout, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(label, tout, { TextTransparency = 1 }):Play()
            task.wait(0.3)
            frame:Destroy()
        end)
    end)
end

function Errors.disable(featureKey)
    if not featureKey or Errors.busy then return end
    Errors.busy = true
    pcall(function()
        local t = UI.toggles[featureKey]
        if t and t.Get() then t.Set(false, true) end
    end)
    pcall(function() Cfg[featureKey] = false end)
    Errors.busy = false
end

function Errors.report(label, err, featureKey)
    local msg = tostring(err):gsub("^.-:%d+:%s*", "")
    local now = os.clock()
    if Errors.last[label] and now - Errors.last[label] < 3 then
        Errors.disable(featureKey)
        return
    end
    Errors.last[label] = now
    Errors.disable(featureKey)
    pcall(Toast.show, "[" .. tostring(label) .. "] error: " .. msg, Theme.Red, 4)
end

local Sfx = { folder = nil, sounds = {}, lastHover = 0 }

function Sfx.init(gui)
    Sfx.folder = create("Folder", { Name = "EkantoSfx" }, gui)
    for name, def in pairs(SOUND_IDS) do
        pcall(function()
            Sfx.sounds[name] = create("Sound", {
                Name = name, SoundId = def.id, Volume = 0, PlaybackSpeed = def.pitch or 1,
            }, Sfx.folder)
        end)
    end
end

function Sfx.play(name)
    local snd, def = Sfx.sounds[name], SOUND_IDS[name]
    if not snd or not def then return end
    local master = (Cfg.volume or 40) / 100
    if master <= 0 then return end
    if name == "hover" then
        local now = os.clock()
        if now - Sfx.lastHover < 0.06 then return end
        Sfx.lastHover = now
    end
    pcall(function()
        snd.Volume = def.vol * master
        snd.TimePosition = 0
        snd:Play()
    end)
end

local Tooltip = { frame = nil, label = nil, size = Vector2.new(0, 0), token = 0 }

function Tooltip.init(gui)
    Tooltip.frame = create("Frame", {
        Name = "Tooltip",
        Visible = false,
        Size = UDim2.fromOffset(120, 30),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0, Active = false, ZIndex = 100,
    }, gui)
    addCorner(Tooltip.frame, 9)
    addStroke(Tooltip.frame, Theme.Hairline, 1, 0.35)
    Tooltip.label = create("TextLabel", {
        Position = UDim2.fromOffset(11, 8),
        Size = UDim2.fromOffset(100, 20),
        BackgroundTransparency = 1,
        Text = "", TextTransparency = 1,
        TextSize = 14, TextWrapped = true, TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 101,
    }, Tooltip.frame)
end

function Tooltip.set(text)
    text = text or ""
    local w, h = measureText(text, 14, TOOLTIP_MAX_W)
    Tooltip.label.Text = text
    Tooltip.label.Size = UDim2.fromOffset(w, h)
    Tooltip.frame.Size = UDim2.fromOffset(w + 22, h + 16)
    Tooltip.size = Vector2.new(w + 22, h + 16)
end

function Tooltip.move()
    pcall(function()
        local m = UserInputService:GetMouseLocation()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
        local x = math.min(m.X + 16, vp.X - Tooltip.size.X - 8)
        local y = math.min(m.Y + 18, vp.Y - Tooltip.size.Y - 8)
        Tooltip.frame.Position = UDim2.fromOffset(math.max(x, 4), math.max(y, 4))
    end)
end

function Tooltip.show()
    if not Tooltip.frame then return end
    Tooltip.token += 1
    Tooltip.frame.Visible = true
    local info = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(Tooltip.frame, info, { BackgroundTransparency = 0.04 }):Play()
    TweenService:Create(Tooltip.label, info, { TextTransparency = 0 }):Play()
end

function Tooltip.hide()
    Tooltip.token += 1
    local tok = Tooltip.token
    local f, l = Tooltip.frame, Tooltip.label
    if not f then return end
    local info = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    TweenService:Create(f, info, { BackgroundTransparency = 1 }):Play()
    TweenService:Create(l, info, { TextTransparency = 1 }):Play()
    task.delay(0.14, function()
        if tok == Tooltip.token and f.Parent then f.Visible = false end
    end)
end

function Tooltip.attach(obj, text)
    track(obj.MouseEnter:Connect(function()
        Tooltip.set(text)
        Tooltip.show()
        Tooltip.move()
    end))
    track(obj.MouseMoved:Connect(Tooltip.move))
    track(obj.MouseLeave:Connect(Tooltip.hide))
end

function UI.navIntro(main)
    local side = not Cfg.liteUI and main and main:FindFirstChild("Sidebar", true)
    local list = side and side:FindFirstChildOfClass("ScrollingFrame")
    if not list then return end
    local items = {}
    for _, c in ipairs(list:GetChildren()) do
        if c:IsA("GuiObject") then table.insert(items, c) end
    end
    table.sort(items, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
    for i, item in ipairs(items) do
        local sc = item:FindFirstChildOfClass("UIScale") or create("UIScale", { Scale = 1 }, item)
        sc.Scale = 0
        task.delay(0.15 + i * 0.07, function()
            if item.Parent then TweenService:Create(sc, SPRING_INFO, { Scale = 1 }):Play() end
        end)
    end
end

function UI.sheen(obj)
    if Cfg.liteUI or obj:FindFirstChildOfClass("UIListLayout") or obj:FindFirstChildOfClass("UIGridLayout") then return end
    local band = create("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.White,
        BackgroundTransparency = 0.86, BorderSizePixel = 0, Active = false, ZIndex = 2,
    }, obj)
    addCorner(band, 11)
    local grad = create("UIGradient", {
        Rotation = 18, Offset = Vector2.new(-1, 0),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 1),
            NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.65, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, band)
    TweenService:Create(grad, TweenInfo.new(0.6, Enum.EasingStyle.Sine), { Offset = Vector2.new(1, 0) }):Play()
    task.delay(0.65, function() band:Destroy() end)
end

local function addHoverFX(obj, stroke, restTransparency)
    local base = obj.BackgroundColor3
    local baseStroke = stroke and stroke.Color or nil
    track(obj.MouseEnter:Connect(function()
        Sfx.play("hover")
        TweenService:Create(obj, HOVER_INFO, { BackgroundColor3 = Theme.Surface2 }):Play()
        UI.sheen(obj)
        if not Cfg.liteUI then
            local sc = obj:FindFirstChildOfClass("UIScale") or create("UIScale", { Scale = 1 }, obj)
            TweenService:Create(sc, SPRING_INFO, { Scale = 1.018 }):Play()
        end
        if stroke then
            TweenService:Create(stroke, HOVER_INFO, { Transparency = 0, Color = Theme.Accent, Thickness = 2.2 }):Play()
        end
    end))
    track(obj.MouseLeave:Connect(function()
        TweenService:Create(obj, HOVER_INFO, { BackgroundColor3 = base }):Play()
        local sc = obj:FindFirstChildOfClass("UIScale")
        if sc then TweenService:Create(sc, HOVER_INFO, { Scale = 1 }):Play() end
        if stroke then
            TweenService:Create(stroke, HOVER_INFO, {
                Transparency = restTransparency or 0.55, Thickness = 1,
                Color = baseStroke or Theme.Hairline }):Play()
        end
    end))
end

local CardContext = { open = nil, t = 0 }
local function createCard(page, name, height, accent)
    page.order += 1
    local card = create("Frame", {
        Name = name .. "Card",
        LayoutOrder = page.order,
        Size = UDim2.new(1, -10, 0, height),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    }, page.frame)
    addCorner(card, 11)
    local stroke = addStroke(card, Theme.Hairline, 1, 0.55)
    track(card.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 and CardContext.open then
            guard("Context menu", nil, CardContext.open, card)
        end
    end))
    return card, stroke
end

local function createSlider(page, spec)
    local card, cardStroke = createCard(page, spec.name, 80, spec.accent)
    card:SetAttribute("desc", spec.desc or spec.name)
    card:SetAttribute("search", string.lower(spec.name .. " " .. (spec.desc or "") .. " " .. (spec.tip or "")))

    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 9), Size = UDim2.new(0.65, 0, 0, 22),
        BackgroundTransparency = 1, Text = spec.name, TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 31), Size = UDim2.new(1, -28, 0, 18),
        BackgroundTransparency = 1, Text = spec.desc, TextSize = 13, TextColor3 = Theme.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)
    local valueLabel = create("TextBox", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8),
        Size = UDim2.new(0, 62, 0, 24), BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.2, BorderSizePixel = 0,
        Text = tostring(spec.value), TextSize = 15,
        TextColor3 = Theme.Accent2, ClearTextOnFocus = true,
        PlaceholderText = tostring(spec.value), PlaceholderColor3 = Theme.TextFaint,
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6,
    }, card)
    addCorner(valueLabel, 7)
    local valueStroke = addStroke(valueLabel, Theme.Hairline, 1, 0.5)

    local sliderTrack = create("Frame", {
        Name = "Track",
        Position = UDim2.new(0, 14, 0, 64),
        Size = UDim2.new(1, -28, 0, 8),
        BackgroundColor3 = Theme.Track, BorderSizePixel = 0,
    }, card)
    addCorner(sliderTrack, 4)
    local fill = create("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
    }, sliderTrack)
    addCorner(fill, 4)
    addGradient(fill, Theme.Accent, Theme.Accent2, 0)
    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(0, 18, 0, 18), BackgroundColor3 = Theme.White,
        BorderSizePixel = 0, ZIndex = 3,
    }, sliderTrack)
    addCorner(knob, 99)
    addStroke(knob, Theme.Accent2, 2, 0)

    local popup = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 0, -10),
        Size = UDim2.fromOffset(46, 20),
        BackgroundColor3 = Theme.Bg, BackgroundTransparency = 1,
        Text = tostring(spec.value), TextSize = 12, TextColor3 = Theme.Text,
        TextTransparency = 1, Visible = false, ZIndex = 8,
    }, knob)
    addCorner(popup, 6)
    addStroke(popup, Theme.Accent, 1, 0.1)

    local hit = create("TextButton", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = 4,
    }, sliderTrack)

    local value = spec.value
    local displayValue = value
    local knobInfo = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local popInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local function render(animate)
        local alpha = (value - spec.min) / (spec.max - spec.min)
        if animate then
            TweenService:Create(fill, knobInfo, { Size = UDim2.new(alpha, 0, 1, 0) }):Play()
            TweenService:Create(knob, knobInfo, { Position = UDim2.new(alpha, 0, 0.5, 0) }):Play()
        else
            fill.Size = UDim2.new(alpha, 0, 1, 0)
            knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        end
        popup.Text = tostring(value)
    end
    render(false)

    countups[spec.key] = function(dt)
        if displayValue ~= value then
            displayValue = displayValue + (value - displayValue) * math.clamp(dt * 18, 0, 1)
            if math.abs(displayValue - value) < 0.6 then displayValue = value end
            valueLabel.Text = tostring(math.floor(displayValue + 0.5))
        end
    end

    local function setFromX(x)
        local w = sliderTrack.AbsoluteSize.X
        if w <= 0 then return end
        local alpha = math.clamp((x - sliderTrack.AbsolutePosition.X) / w, 0, 1)
        value = math.floor(spec.min + (spec.max - spec.min) * alpha + 0.5)
        render(true)
        pcall(spec.onChange, value)
    end

    -- type an exact number into the value box
    track(valueLabel.Focused:Connect(function()
        TweenService:Create(valueStroke, HOVER_INFO, { Color = (spec.accent and themeMap(spec.accent)) or spec.accent or Theme.Accent, Transparency = 0 }):Play()
    end))
    track(valueLabel.FocusLost:Connect(function()
        TweenService:Create(valueStroke, HOVER_INFO, { Color = Theme.Hairline, Transparency = 0.5 }):Play()
        local n = tonumber((valueLabel.Text:gsub("[^%d%.%-]", "")))
        if n then
            value = math.clamp(math.floor(n + 0.5), spec.min, spec.max)
            displayValue = value
            render(true)
            pcall(spec.onChange, value)
        end
        valueLabel.Text = tostring(value)
    end))

    local sliding = false
    local function setPopup(visible)
        popup.Visible = visible
        TweenService:Create(knob, SPRING_INFO, {
            Size = visible and UDim2.new(0, 23, 0, 23) or UDim2.new(0, 18, 0, 18) }):Play()
        TweenService:Create(popup, popInfo, { TextTransparency = visible and 0 or 1,
            BackgroundTransparency = visible and 0 or 1 }):Play()
    end
    track(hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            setPopup(true)
            setFromX(input.Position.X)
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if sliding then setPopup(false) end
            sliding = false
        end
    end))

    addHoverFX(card, cardStroke)
    Tooltip.attach(card, spec.tip)

    local obj = {}
    function obj.Set(v)
        value = math.clamp(math.floor(v + 0.5), spec.min, spec.max)
        render(false)
        pcall(spec.onChange, value)
    end
    UI.sliders[spec.key] = obj
    return obj
end

local function createToggle(page, spec)
    local card, cardStroke = createCard(page, spec.name, 60, spec.accent)
    card:SetAttribute("search", string.lower(spec.name .. " " .. (spec.desc or "") .. " " .. (spec.tip or "")))
    card:SetAttribute("desc", spec.name .. " - " .. (spec.desc or ""))
    if spec.rebind then card:SetAttribute("rebind", spec.rebind) end

    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 9), Size = UDim2.new(1, -96, 0, 22),
        BackgroundTransparency = 1, Text = spec.name, TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)
    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 32), Size = UDim2.new(1, -96, 0, 18),
        BackgroundTransparency = 1, Text = spec.desc, TextSize = 13, TextColor3 = Theme.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)

    local switch = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.new(0, 50, 0, 28), BackgroundColor3 = Theme.Track,
        Text = "", AutoButtonColor = false, ZIndex = 5,
    }, card)
    addCorner(switch, 14)
    local swStroke = addStroke(switch, Theme.Off, 1.2, 0.4)
    local sKnob = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0),
        Size = UDim2.new(0, 20, 0, 20), BackgroundColor3 = Theme.Off,
        BorderSizePixel = 0, ZIndex = 6,
    }, switch)
    addCorner(sKnob, 10)
    local sGrad = create("UIGradient", { Color = ColorSequence.new(Theme.Accent, Theme.Accent2), Rotation = 0 }, sKnob)
    sGrad.Enabled = false
    local glowBar = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(3, 0), BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0, ZIndex = 3,
    }, card)
    addCorner(glowBar, 2)
    addGradient(glowBar, Theme.Accent, Theme.Accent2, 90)

    local on = false
    local pulseToken = 0

    local function render()
        if not Cfg.liteUI then
            TweenService:Create(sKnob, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true),
                { Size = UDim2.new(0, 28, 0, 17) }):Play()
        end
        if on then
            TweenService:Create(sKnob, SPRING_INFO, { Position = UDim2.new(1, -24, 0.5, 0), BackgroundColor3 = Theme.White }):Play()
            TweenService:Create(switch, SPRING_INFO, { BackgroundColor3 = Theme.OnAccent }):Play()
            TweenService:Create(swStroke, SPRING_INFO, { Color = Theme.Accent, Transparency = 0 }):Play()
            sGrad.Enabled = true
            TweenService:Create(glowBar, SPRING_INFO, { Size = UDim2.fromOffset(3, 32) }):Play()
            pulseToken += 1
            local tok = pulseToken
            task.spawn(function()
                while on and card.Parent and tok == pulseToken do
                    TweenService:Create(swStroke, TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Thickness = 2 }):Play()
                    task.wait(0.75)
                    if not (on and tok == pulseToken) then break end
                    TweenService:Create(swStroke, TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Thickness = 1.2 }):Play()
                    task.wait(0.75)
                end
            end)
        else
            pulseToken += 1
            TweenService:Create(glowBar, HOVER_INFO, { Size = UDim2.fromOffset(3, 0) }):Play()
            sGrad.Enabled = false
            TweenService:Create(sKnob, SPRING_INFO, { Position = UDim2.new(0, 4, 0.5, 0), BackgroundColor3 = Theme.Off }):Play()
            TweenService:Create(switch, SPRING_INFO, { BackgroundColor3 = Theme.Track }):Play()
            TweenService:Create(swStroke, SPRING_INFO, { Color = Theme.Off, Transparency = 0.4, Thickness = 1.2 }):Play()
        end
    end

    local obj = {}
    obj.card = card
    function obj.Set(v, silent)
        local changed = (v and true or false) ~= on
        on = v and true or false
        render()
        if not silent and changed then Sfx.play(on and "on" or "off") end
        guard(spec.name, nil, spec.callback, on, silent)
    end
    function obj.Toggle() obj.Set(not on, false) end
    function obj.Get() return on end

    track(switch.MouseButton1Click:Connect(function()
        ripple(card, spec.accent)
        obj.Toggle()
    end))
    addHoverFX(card, cardStroke)
    Tooltip.attach(card, spec.tip)

    UI.toggles[spec.key] = obj
    return obj
end

local function createButton(page, text, accent, tip, callback)
    local card, cardStroke = createCard(page, text, 46, accent)
    card:SetAttribute("search", string.lower(text .. " " .. (tip or "")))
    card:SetAttribute("desc", text .. (tip and (" - " .. tip) or ""))
    local btn = create("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = text, TextSize = 15, AutoButtonColor = false, ZIndex = 5,
    }, card)
    track(btn.MouseButton1Click:Connect(function()
        ripple(card, accent)
        Sfx.play("click")
        guard(text, nil, callback)
    end))
    track(btn.MouseButton2Click:Connect(function()
        if CardContext.open then guard("Context menu", nil, CardContext.open, card) end
    end))
    addHoverFX(card, cardStroke)
    if tip then Tooltip.attach(card, tip) end
    return card
end

local function createInfo(page, text, accent)
    local _, h = measureText(text, 14, 400)
    local card = createCard(page, "Info" .. tostring(page.order + 1), h + 34, accent or Theme.Off)
    create("TextLabel", {
        Position = UDim2.fromOffset(14, 11),
        Size = UDim2.new(1, -28, 1, -22),
        BackgroundTransparency = 1, Text = text, TextSize = 13, TextColor3 = Theme.TextDim,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, card)
    return card
end

-- ============================================================
-- 9. MAIN PANEL
-- ============================================================
local Main
local mainShown = true

local function featureCallback(label, fn)
    return function(on, silent)
        fn(on)
        scheduleSave()
        if not silent then
            Toast.show(label .. (on and " enabled" or " disabled"), on and Theme.Accent2 or Theme.Off)
        end
    end
end

local function applyConfigToUI()
    local missing = {}
    local function slider(key, v)
        local s = UI.sliders[key]
        if s and v ~= nil then s.Set(v) else table.insert(missing, "slider:" .. key) end
    end
    local function toggle(key, v)
        local t = UI.toggles[key]
        if t then t.Set(v, true) else table.insert(missing, "toggle:" .. key) end
    end
    slider("speed", Cfg.speed)
    slider("flySpeed", Cfg.flySpeed)
    slider("freecamSpeed", Cfg.freecamSpeed)
    slider("auraRadius", Cfg.auraRadius)
    slider("hitboxScale", Cfg.hitboxScale)
    slider("autoClickCps", Cfg.autoClickCps)
    slider("espDistance", Cfg.espDistance)
    slider("jumpPower", Cfg.jumpPower)
    slider("camFov", Cfg.camFov)
    slider("gravity", Cfg.gravity)
    slider("boatSpeed", Cfg.boatSpeed)
    slider("chestSpeed", Cfg.chestSpeed)
    slider("dangerRadius", Cfg.dangerRadius)
    for _, key in ipairs({ "microStep", "flySpoof",
        "aimFov", "aimSmooth", "aimRange", "speedBrake" }) do
        slider(key, Cfg[key])
    end
    slider("hopMax", Cfg.hopMax)
    slider("noobMaxAge", Cfg.noobMaxAge)
    slider("noobRatio", Cfg.noobRatio)
    slider("hopMaxTries", Cfg.hopMaxTries)
    for _, k in ipairs(TOGGLE_KEYS) do toggle(k, Cfg[k] and PASSIVE_RESTORE[k] == true) end
    if #missing > 0 then
        Toast.show("Config restore: missing " .. table.concat(missing, ", "), Theme.Red, 5)
    end
end

-- ---------- Panel FX: halo, comets, sparks, shine sweep, click shockwaves ----------
-- A separate function so buildMain gains no extra locals. Everything hides when Cfg.liteUI is on.
function UI.panelFx(main, body, uiScale, loopName)
    local rng = Random.new()
    local function box(parent, props)
        props.BorderSizePixel = 0
        props.Active = false
        return create("Frame", props, parent)
    end

    local halo = {}
    for i, spec in ipairs({ { 4, 3, 0.55 }, { 12, 6, 0.82 }, { 24, 10, 0.93 } }) do
        local f = box(main, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, spec[1], 1, spec[1]), BackgroundTransparency = 1, ZIndex = 1,
        })
        addCorner(f, 14 + i * 5)
        local st = addStroke(f, Theme.White, spec[2], spec[3])
        table.insert(animatedGradients, create("UIGradient", { Color = neonGradient() }, st))
        halo[i] = { frame = f, stroke = st, rest = spec[3] }
    end

    local comets = {}
    for c = 0, 1 do
        for i = 0, 9 do
            local d = box(main, {
                AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(8 - i * 0.6, 8 - i * 0.6),
                BackgroundColor3 = c == 0 and Theme.Accent or Theme.Accent2,
                BackgroundTransparency = i * 0.095, ZIndex = 30,
            })
            addCorner(d, 999)
            comets[#comets + 1] = { dot = d, offset = c * 0.5 - i * 0.008 }
        end
    end

    local sparks = {}
    for i = 1, 36 do
        local size = rng:NextInteger(2, 5)
        local d = box(body, {
            Size = UDim2.fromOffset(size, size),
            BackgroundColor3 = i % 2 == 0 and Theme.Accent or Theme.Accent2, ZIndex = 2,
        })
        addCorner(d, 999)
        sparks[i] = { dot = d, x = rng:NextNumber(), y = rng:NextNumber(),
            v = rng:NextNumber(0.04, 0.14), phase = rng:NextNumber(0, 6.28) }
    end

    local shine = box(body, {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.White,
        BackgroundTransparency = 0.88, ZIndex = 40,
    })
    local shineGrad = create("UIGradient", {
        Rotation = 20, Offset = Vector2.new(-1, 0),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1),
            NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.58, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, shine)

    local function shockwave(x, y, size, color)
        local ring = box(body, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y),
            Size = UDim2.fromOffset(6, 6), BackgroundTransparency = 1, ZIndex = 41,
        })
        addCorner(ring, 999)
        local st = addStroke(ring, color, 3, 0.1)
        local info = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        local tw = TweenService:Create(ring, info, { Size = UDim2.fromOffset(size, size) })
        TweenService:Create(st, info, { Transparency = 1, Thickness = 0.5 }):Play()
        tw.Completed:Connect(function() ring:Destroy() end)
        tw:Play()
    end

    -- point at fraction u (0..1) around the panel edge
    local function edge(u, w, h)
        local d = (u % 1) * 2 * (w + h)
        if d < w then return d, 0 end
        d -= w
        if d < h then return w, d end
        d -= h
        if d < w then return w - d, h end
        return 0, h - (d - w)
    end

    local t, wasVisible = 0, false
    Loop.register(loopName or "Panel FX", function(dt)
        if not main.Parent then return end
        local on = not Cfg.liteUI and not Runtime.minimized and main.Visible
        for _, h in ipairs(halo) do h.frame.Visible = on end
        for _, c in ipairs(comets) do c.dot.Visible = on end
        for _, p in ipairs(sparks) do p.dot.Visible = on end
        shine.Visible = on
        if on and not wasVisible then
            shockwave(0.5, 0.5, 700, Theme.Accent)
            shockwave(0.5, 0.5, 460, Theme.Accent2)
        end
        wasVisible = on
        if not on then return end
        t += dt
        local beat = 0.5 + 0.5 * math.sin(t * 3.2)
        for i, h in ipairs(halo) do
            h.stroke.Transparency = math.clamp(h.rest - 0.12 * beat * i / 2, 0, 1)
        end
        local w, ht = main.Size.X.Offset, main.Size.Y.Offset
        for _, c in ipairs(comets) do
            local x, y = edge(t * 0.16 + c.offset, w, ht)
            c.dot.Position = UDim2.fromOffset(x, y)
        end
        for _, p in ipairs(sparks) do
            p.y -= p.v * dt
            if p.y < -0.02 then p.y, p.x = 1.02, rng:NextNumber() end
            p.dot.Position = UDim2.fromScale(p.x + 0.02 * math.sin(t * 1.4 + p.phase), p.y)
            p.dot.BackgroundTransparency = 0.35 + 0.5 * math.abs(math.sin(t * 2 + p.phase))
        end
        shineGrad.Offset = Vector2.new(math.min((t % 3.5) / 1.1, 1) * 2 - 1, 0)
    end, { keep = true })
end

-- Tab title "decodes" into place
function UI.scramble(label, final)
    if Cfg.liteUI then return end
    UI.scrambleToken = (UI.scrambleToken or 0) + 1
    local mine = UI.scrambleToken
    local glyphs = "#%&*+=?<>/0123456789"
    task.spawn(function()
        for shown = 0, #final do
            if mine ~= UI.scrambleToken or not label.Parent then return end
            local out = string.sub(final, 1, shown)
            for _ = shown + 1, #final do
                local k = math.random(1, #glyphs)
                out = out .. string.sub(glyphs, k, k)
            end
            label.Text = out
            task.wait(0.035)
        end
    end)
end

-- ---------- Key panel extras: glyph rain, title glitch ----------
function UI.gateFx(frame, title)
    if Cfg.liteUI then return end
    local rng = Random.new()
    local function tag(o)
        o:SetAttribute("NoTheme", true); o:SetAttribute("NoFont", true); o:SetAttribute("NoBoost", true)
        return o
    end
    local clip = create("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ClipsDescendants = true, Active = false, ZIndex = 1,
    }, frame)
    local glyphs = "01ABCDEF#$%&*<>"
    local function column()
        local out = {}
        for i = 1, 14 do
            local k = rng:NextInteger(1, #glyphs)
            out[i] = string.sub(glyphs, k, k)
        end
        return table.concat(out, "\n")
    end
    local rain = {}
    for i = 1, 18 do
        local l = tag(create("TextLabel", {
            Size = UDim2.fromOffset(16, 190), BackgroundTransparency = 1, Text = column(),
            Font = Enum.Font.Code, TextSize = 12, TextColor3 = Theme.Accent,
            TextTransparency = 0.45, ZIndex = 1,
        }, clip))
        create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.2) }, l)
        rain[i] = { label = l, x = (i - 0.5) / 18, y = rng:NextNumber(-0.5, 1), v = rng:NextNumber(0.15, 0.45) }
    end
    local ghosts = {}
    for i, color in ipairs({ Color3.fromRGB(255, 40, 80), Color3.fromRGB(40, 230, 255) }) do
        ghosts[i] = tag(create("TextLabel", {
            Position = title.Position, Size = title.Size, BackgroundTransparency = 1, Text = title.Text,
            Font = title.Font, TextSize = title.TextSize, TextColor3 = color,
            TextTransparency = 1, ZIndex = 2,
        }, frame))
    end
    local base, t = title.Position, 0
    Loop.register("Gate Rain", function(dt)
        if not frame.Parent then return end
        t += dt
        for _, c in ipairs(rain) do
            c.y += c.v * dt
            if c.y > 1 then c.y = -0.45; c.label.Text = column() end
            c.label.Position = UDim2.new(c.x, -8, c.y, 0)
        end
        local glitch = (t % 2.2) < 0.16
        for i, g in ipairs(ghosts) do
            local dir = i == 1 and -1 or 1
            g.TextTransparency = glitch and 0.25 or 1
            g.Position = base + UDim2.fromOffset(dir * rng:NextInteger(2, 6), rng:NextInteger(-2, 2))
        end
        title.Position = glitch and (base + UDim2.fromOffset(rng:NextInteger(-3, 3), 0)) or base
    end, { keep = true })
end

-- Full-screen flash with rings and a big caption (verify success / failure)
function UI.flash(color, caption)
    if Cfg.liteUI or not ScreenGui then return end
    local veil = create("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BackgroundTransparency = 0.55,
        BorderSizePixel = 0, Active = false, ZIndex = 200,
    }, ScreenGui)
    local out = TweenInfo.new(0.8, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    TweenService:Create(veil, out, { BackgroundTransparency = 1 }):Play()
    for i = 1, 3 do
        local ring = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 201,
        }, veil)
        addCorner(ring, 999)
        local st = addStroke(ring, color, 8 - i * 2, 0)
        TweenService:Create(ring, out, { Size = UDim2.fromOffset(i * 420, i * 420) }):Play()
        TweenService:Create(st, out, { Transparency = 1 }):Play()
    end
    local text = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, Text = caption,
        TextSize = 40, TextColor3 = Theme.White, TextStrokeTransparency = 0.2, ZIndex = 202,
    }, veil)
    TweenService:Create(text, out, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
    task.delay(0.85, function() veil:Destroy() end)
end

-- ---------- Motion FX: fly / run poses, trails, sparks, speed lines, FOV kick ----------
-- All of it is client-side: poses are procedural Motor6D.Transform writes (no animation asset IDs),
-- so other players do not see them. Works with R6 and R15 joint names.
function UI.motionFx()
    if UI.motionReady then return end
    UI.motionReady = true
    local rad = math.rad
    local JOINTS = {
        Root = "root", RootJoint = "root", Neck = "neck",
        RightShoulder = "ra", ["Right Shoulder"] = "ra", LeftShoulder = "la", ["Left Shoulder"] = "la",
        RightHip = "rl", ["Right Hip"] = "rl", LeftHip = "ll", ["Left Hip"] = "ll",
        RightElbow = "re", LeftElbow = "le", RightKnee = "rk", LeftKnee = "lk", Waist = "waist",
    }
    local LIMBS = { "RightHand", "LeftHand", "RightFoot", "LeftFoot",
        "Right Arm", "Left Arm", "Right Leg", "Left Leg" }
    local char, joints, made, trails, sparks = nil, {}, {}, {}, nil
    local flyW, runW, dashW, t, fovAdd, wasFly = 0, 0, 0, 0, 0, false
    local fovSet = nil   -- last FOV written here; if someone else changed it, our offset is already gone

    local watch, dirtyAt, stride = {}, nil, 0
    local airW, airT, land, bank, lastYaw = 0, 0, 0, 0, nil
    -- one leg over one stride: { hip, knee } in degrees, evenly spaced, looping
    local STRIDE = { { 52, -18 }, { 14, -40 }, { -42, -16 }, { -30, -118 }, { 22, -125 }, { 70, -55 } }
    local function sample(p, i)
        local n = #STRIDE
        local f = (p % 1) * n
        local k = math.floor(f)
        local u = f - k
        local function at(o) return STRIDE[(k + o) % n + 1][i] end
        local a, b, c, d = at(-1), at(0), at(1), at(2)
        -- Catmull-Rom keeps the speed continuous through every key
        return 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u
            + (3 * b - a - 3 * c + d) * u * u * u)
    end
    local function clear()
        for _, con in ipairs(watch) do con:Disconnect() end
        watch = {}
        for _, o in ipairs(made) do pcall(function() o:Destroy() end) end
        made, trails, sparks, joints = {}, {}, nil, {}
    end

    local function keep(o) made[#made + 1] = o return o end

    local burst, deathShow   -- defined below

    local function setup(c)
        clear()
        dirtyAt = nil
        char = c
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        if not hrp then char = nil return end
        -- an avatar change can swap limbs, joints or the Humanoid inside the SAME character model
        local function changed(d)
            if d:IsA("Motor6D") or d:IsA("AnimationConstraint") or d:IsA("BasePart") or d:IsA("Humanoid") then dirtyAt = os.clock() end
        end
        watch[#watch + 1] = c.DescendantAdded:Connect(changed)
        watch[#watch + 1] = c.DescendantRemoving:Connect(function(d)
            local h = c:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 then changed(d) end
        end)
        local hum = c:FindFirstChildOfClass("Humanoid")
        if hum then
            watch[#watch + 1] = hum.Died:Connect(function() deathShow(c) end)
        end
        for _, d in ipairs(c:GetDescendants()) do
            if (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) and JOINTS[d.Name] then joints[JOINTS[d.Name]] = d end
        end
        for _, name in ipairs(LIMBS) do
            local limb = c:FindFirstChild(name)
            if limb then
                local tip = -limb.Size.Y / 2
                local a0 = keep(create("Attachment", { Position = Vector3.new(0, tip + 0.45, 0) }, limb))
                local a1 = keep(create("Attachment", { Position = Vector3.new(0, tip - 0.15, 0) }, limb))
                trails[#trails + 1] = keep(create("Trail", {
                    Attachment0 = a0, Attachment1 = a1, Color = neonGradient(), Lifetime = 0.45,
                    LightEmission = 1, FaceCamera = true, Enabled = false,
                    Transparency = NumberSequence.new(0.1, 1), WidthScale = NumberSequence.new(1, 0),
                }, limb))
            end
        end
        sparks = keep(create("ParticleEmitter", {
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(Theme.Accent, Theme.Accent2), LightEmission = 1,
            Lifetime = NumberRange.new(0.3, 0.7), Speed = NumberRange.new(1, 4),
            SpreadAngle = Vector2.new(180, 180), Rate = 70, Enabled = false,
            Size = NumberSequence.new(0.7, 0), Transparency = NumberSequence.new(0, 1),
        }, hrp))
    end

    function burst(pos, color)
        local ball = create("Part", {
            Shape = Enum.PartType.Ball, Material = Enum.Material.ForceField, Color = color,
            Size = Vector3.new(2, 2, 2), Anchored = true, CanCollide = false, CanQuery = false,
            CanTouch = false, CastShadow = false, CFrame = CFrame.new(pos),
        }, workspace.CurrentCamera)
        local info = TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        TweenService:Create(ball, info, { Size = Vector3.new(20, 20, 20), Transparency = 1 }):Play()
        task.delay(0.6, function() ball:Destroy() end)
    end

    -- Death show. Your client usually still simulates your own parts when you die, so this launch
    -- and spin is physics that CAN replicate to other players (joint poses and effects cannot).
    function deathShow(c)
        if not Cfg.motionFx then return end
        local hrp = c:FindFirstChild("HumanoidRootPart")
        if hrp then
            local at = hrp.Position
            for i = 0, 2 do
                task.delay(i * 0.14, function() burst(at, i == 1 and Theme.Accent2 or Theme.Accent) end)
            end
        end
        local rng = Random.new()
        local function spread(r) return Vector3.new(rng:NextNumber(-r, r), rng:NextNumber(-r, r), rng:NextNumber(-r, r)) end
        task.spawn(function()
            for step = 1, 5 do
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("BasePart") and not d.Anchored then
                        if step == 1 then
                            d.AssemblyLinearVelocity = Vector3.new(rng:NextNumber(-14, 14),
                                rng:NextNumber(45, 60), rng:NextNumber(-14, 14))
                        end
                        d.AssemblyAngularVelocity = spread(22)
                    end
                end
                task.wait(0.09)
            end
        end)
    end

    local layer = create("Frame", {
        Name = "SpeedLines", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, Active = false, ZIndex = 1,
    }, ScreenGui)
    local lines = {}
    for i = 1, 36 do
        local a = (i / 36) * math.pi * 2
        local f = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = i % 2 == 0 and Theme.Accent2 or Theme.White,
            BorderSizePixel = 0, Rotation = math.deg(a), Visible = false, Active = false,
        }, layer)
        create("UIGradient", { Transparency = NumberSequence.new(1, 0.25) }, f)
        lines[i] = { f = f, a = a, phase = math.random() }
    end

    -- rotation expressed in the parent part's space, converted into the joint's own space (R6 and R15)
    local function pose(key, rot, w)
        local m = joints[key]
        if not (m and m.Parent) then return end
        local base
        if m:IsA("Motor6D") then
            base = m.C0
        elseif m.Attachment0 then
            base = m.Attachment0.CFrame -- AnimationConstraint has no C0
        else
            return
        end
        local frame = base - base.Position
        m.Transform = m.Transform:Lerp(frame:Inverse() * rot * frame, w)
    end

    local conn
    local function stop()
        if conn then conn:Disconnect() conn = nil end
        clear()
        local cam = workspace.CurrentCamera
        if cam and fovAdd ~= 0 then cam.FieldOfView -= fovAdd end
        fovAdd = 0
        UI.motionReady = false
    end
    ScreenGui.Destroying:Connect(stop)

    -- Stepped runs after the Animator has written the joints, so these writes win for this frame
    conn = RunService.Stepped:Connect(function(_, dt)
        if not Runtime.alive then stop() return end
        local c = LocalPlayer.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        if hrp and (c ~= char or (dirtyAt and os.clock() - dirtyAt > 0.4)) then setup(c) end
        local on = Cfg.motionFx and hum and hrp and hum.Health > 0 and not hum.SeatPart
        local vel = on and hrp.AssemblyLinearVelocity or Vector3.zero
        local speed = vel.Magnitude
        local flying = on and Cfg.fly or false
        local state = on and hum:GetState()
        local airborne = not flying and (state == Enum.HumanoidStateType.Jumping
            or state == Enum.HumanoidStateType.Freefall)
        local running = on and not flying and not airborne and hum.MoveDirection.Magnitude > 0.1
            and Vector3.new(vel.X, 0, vel.Z).Magnitude > 8
        local k = 1 - math.exp(-9 * dt)
        flyW += ((flying and 1 or 0) - flyW) * k
        runW += ((running and 1 or 0) - runW) * k
        dashW += ((flying and math.clamp((speed - 5) / 25, 0, 1) or 0) - dashW) * k
        t += dt

        if on and flying and not wasFly then
            burst(hrp.Position, Theme.Accent)
            task.delay(0.12, function() burst(hrp.Position, Theme.Accent2) end)
        end
        wasFly = flying

        if flyW > 0.02 then
            local d, wave, flutter = dashW, math.sin(t * 2.6), math.sin(t * 14)
            -- hover: arms spread and floating; dash: body flat, one fist forward
            local function mix(hover, dash) return hover + (dash - hover) * d end
            pose("root", CFrame.Angles(rad(mix(-4 + wave * 3, -76) + 76 * (Fly.tilt or 0)), 0, rad(d * math.sin(t * 3) * 7)), flyW)
            pose("neck", CFrame.Angles(rad(mix(6, 55)), 0, 0), flyW)
            pose("ra", CFrame.Angles(rad(mix(10, 176)), 0, rad(mix(48 + wave * 9, 6))), flyW)
            pose("la", CFrame.Angles(rad(mix(10, -18 + flutter * 3)), 0, rad(mix(-48 - wave * 9, -16))), flyW)
            pose("rl", CFrame.Angles(rad(mix(22 + wave * 6, -4 + flutter * 7 * d)), 0, rad(3)), flyW)
            pose("ll", CFrame.Angles(rad(mix(-8 - wave * 6, -10 - flutter * 7 * d)), 0, rad(-3)), flyW)
        end
        local function x(deg) return CFrame.Angles(rad(deg), 0, 0) end
        -- lean into turns
        local yaw = on and math.atan2(-hrp.CFrame.LookVector.X, -hrp.CFrame.LookVector.Z) or nil
        local turn = 0
        if yaw and lastYaw and dt > 0 then
            turn = ((yaw - lastYaw + math.pi) % (math.pi * 2) - math.pi) / dt
        end
        lastYaw = yaw
        bank += (math.clamp(turn * 0.06, -0.3, 0.3) - bank) * (1 - math.exp(-8 * dt))

        if runW > 0.02 then
            -- ninja sprint: deep lean, head up, both arms straight out behind, very fast legs
            local flat = Vector3.new(vel.X, 0, vel.Z).Magnitude
            stride += dt * math.clamp(flat * 0.14, 2.2, 3.6) -- strides per second
            local beat = math.cos(stride * math.pi * 4)
            local sw = math.sin(stride * math.pi * 2)
            pose("root", CFrame.new(0, -0.35 - beat * 0.12, 0)
                * CFrame.Angles(rad(-38), rad(sw * 3), bank), runW)
            pose("waist", CFrame.Angles(rad(-16), rad(-sw * 4), bank * 0.4), runW)
            pose("neck", CFrame.Angles(rad(48), 0, -bank * 0.6), runW)
            -- hips are offset forward to cancel the root lean, so the feet stay under the body
            pose("rl", x(32 + sample(stride, 1)), runW)
            pose("rk", x(sample(stride, 2)), runW)
            pose("ll", x(32 + sample(stride + 0.5, 1)), runW)
            pose("lk", x(sample(stride + 0.5, 2)), runW)
            pose("ra", CFrame.Angles(rad(-36 + beat * 3), 0, rad(3)), runW)
            pose("la", CFrame.Angles(rad(-36 + beat * 3), 0, rad(-3)), runW)
            pose("re", x(4), runW)
            pose("le", x(4), runW)
        end

        -- short airtime (stairs, bumps) must not trigger the jump pose
        if not airborne and airT > 0.25 then land = 1 end
        airT = airborne and airT + dt or 0
        airW += ((airT > 0.08 and 1 or 0) - airW) * (1 - math.exp(-16 * dt))
        if airW > 0.02 then
            -- ninja leap: arms stay swept back; knee tucked while rising, legs reach to land
            local rise = math.clamp((vel.Y + 20) / 50, 0, 1)
            local function mix(fall, up) return fall + (up - fall) * rise end
            pose("root", x(mix(-18, -32)), airW)
            pose("waist", x(mix(-6, -12)), airW)
            pose("neck", x(mix(20, 38)), airW)
            pose("rl", x(mix(62, 98)), airW); pose("rk", x(mix(-45, -125)), airW)
            pose("ll", x(mix(28, 4)), airW); pose("lk", x(mix(-35, -70)), airW)
            pose("ra", CFrame.Angles(rad(mix(-55, -42)), 0, rad(mix(8, 4))), airW)
            pose("la", CFrame.Angles(rad(mix(-55, -42)), 0, rad(mix(-8, -4))), airW)
            pose("re", x(mix(14, 4)), airW); pose("le", x(mix(14, 4)), airW)
        end

        -- landing: a quick crouch that springs back
        land = math.max(0, land - dt / 0.22)
        if on and not flying and not airborne and land > 0 then
            local w = math.sin(land * math.pi)
            pose("root", CFrame.new(0, -0.7, 0) * x(-30), w)
            pose("neck", x(24), w)
            pose("rl", x(62), w); pose("rk", x(-88), w)
            pose("ll", x(18), w); pose("lk", x(-72), w)
        end

        local lively = Cfg.motionFx and not Cfg.liteUI and (flying or running or airW > 0.5)
        for _, tr in ipairs(trails) do tr.Enabled = lively and speed > 6 end
        if sparks then sparks.Enabled = lively and speed > 12 end

        local rush = (Cfg.motionFx and not Cfg.liteUI) and math.clamp((speed - 24) / 80, 0, 1) or 0
        local cam = workspace.CurrentCamera
        if cam then
            local want = (Cfg.motionFx and not Cfg.liteUI) and (dashW * 14 + runW * 7 + rush * 8) or 0
            if math.abs(want) < 0.05 then want = 0 end
            if fovSet and math.abs(cam.FieldOfView - fovSet) > 0.05 then fovAdd, fovSet = 0, nil end
            if want ~= fovAdd then
                local before = cam.FieldOfView
                cam.FieldOfView = math.clamp(before - fovAdd + want, 1, 120)
                fovAdd = cam.FieldOfView - (before - fovAdd)
                fovSet = cam.FieldOfView
            end
            local half = cam.ViewportSize * 0.5
            for _, l in ipairs(lines) do
                l.f.Visible = rush > 0.02
                if l.f.Visible then
                    local q = (t * 2.4 + l.phase) % 1
                    local reach = 0.62 + q * 0.4
                    l.f.Position = UDim2.new(0.5, math.cos(l.a) * half.X * reach, 0.5, math.sin(l.a) * half.Y * reach)
                    l.f.Size = UDim2.fromOffset(60 + 190 * rush * q, 2)
                    l.f.BackgroundTransparency = 1 - rush * (1 - q * 0.6)
                end
            end
        end
    end)
end

-- Extra motion. All on UI.* so the main chunk gains no locals. Cfg.liteUI turns it off.
function UI.fxDot(parent, size, color, pos, z)
    local d = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = UDim2.fromOffset(size, size),
        BackgroundColor3 = color, BorderSizePixel = 0, Active = false, ZIndex = z,
    }, parent)
    addCorner(d, 999)
    return d
end

function UI.fxTween(inst, secs, style, props, dir, delay)
    local t = TweenService:Create(inst, TweenInfo.new(secs, style,
        dir or Enum.EasingDirection.Out, 0, false, delay or 0), props)
    t:Play()
    return t
end

-- embers that drift up through a panel for as long as it exists
function UI.embers(frame)
    if not frame then return end
    local rng = Random.new()
    for i = 1, 22 do
        local d = UI.fxDot(frame, rng:NextInteger(2, 4), i % 2 == 0 and Theme.Accent or Theme.Accent2,
            UDim2.fromScale(rng:NextNumber(), 1), 2)
        d.BackgroundTransparency = 1
        task.spawn(function()
            task.wait(rng:NextNumber(0, 3))
            while d.Parent and frame.Parent and Runtime.alive do
                while Cfg.liteUI and d.Parent do d.BackgroundTransparency = 1 task.wait(1) end
                local x, secs = rng:NextNumber(0.03, 0.97), rng:NextNumber(2.2, 4.5)
                d.Position, d.BackgroundTransparency = UDim2.fromScale(x, 0.98), 0.25
                UI.fxTween(d, secs, Enum.EasingStyle.Sine, {
                    Position = UDim2.fromScale(math.clamp(x + rng:NextNumber(-0.12, 0.12), 0.02, 0.98), 0.04),
                    BackgroundTransparency = 1 })
                task.wait(secs)
            end
        end)
    end
end

-- diagonal light bar that wipes across the page on every tab change
function UI.sweep(host)
    if Cfg.liteUI or not host then return end
    for i, w in ipairs({ 46, 12 }) do
        local bar = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(-0.2, 0.5),
            Size = UDim2.new(0, w, 1.6, 0), Rotation = 18, BackgroundColor3 = i == 1 and Theme.Accent or Theme.White,
            BackgroundTransparency = 0.7, BorderSizePixel = 0, Active = false, ZIndex = 40,
        }, host)
        UI.fxTween(bar, 0.55, Enum.EasingStyle.Quart,
            { Position = UDim2.fromScale(1.2, 0.5), BackgroundTransparency = 1 },
            Enum.EasingDirection.InOut, (i - 1) * 0.07)
        task.delay(0.75, function() bar:Destroy() end)
    end
end

-- key-accepted overlay: dots gather into a spinning circle, burst outward, then the title rises
function UI.unlockBoom()
    if Cfg.liteUI or not ScreenGui then return end
    local mid = UDim2.fromScale(0.5, 0.5)
    local layer = create("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = 500,
    }, ScreenGui)

    -- arcs: a stroke with a see-through gradient, turned every frame
    local arcs = {}
    for i = 1, 3 do
        local ring = UI.fxDot(layer, 10, Theme.White, mid, 501)
        ring.BackgroundTransparency = 1
        local stroke = addStroke(ring, Theme.White, 5 - i, 0)
        local grad = addGradient(stroke, i == 2 and Theme.Accent2 or Theme.Accent, Theme.Accent2, 0)
        grad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0.15),
            NumberSequenceKeypoint.new(0.7, 1), NumberSequenceKeypoint.new(1, 1),
        })
        arcs[i] = { ring = ring, stroke = stroke, grad = grad, offset = (i - 2) * 24, dir = i == 2 and -1 or 1 }
    end

    local orbit = {}
    for ringNo, count in ipairs({ 24, 14 }) do
        for i = 1, count do
            local d = UI.fxDot(layer, ringNo == 1 and 7 or 4,
                i % 2 == 0 and Theme.Accent or Theme.Accent2, mid, 502)
            d.BackgroundTransparency = 1
            table.insert(orbit, { dot = d, i = i, count = count, scale = ringNo == 1 and 1 or 0.62,
                dir = ringNo == 1 and 1 or -1 })
        end
    end

    local core = UI.fxDot(layer, 20, Theme.Accent, mid, 503)

    local word, letters = "UNLOCKED", {}
    for i = 1, #word do
        local ch = create("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = mid, Size = UDim2.fromOffset(40, 56),
            BackgroundTransparency = 1, Text = string.sub(word, i, i), Font = Enum.Font.GothamBlack,
            TextSize = 44, TextColor3 = Theme.White, TextTransparency = 1, ZIndex = 505,
        }, layer)
        ch:SetAttribute("NoBoost", true)
        letters[i] = ch
    end
    local line = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 30),
        Size = UDim2.fromOffset(0, 3), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 505,
    }, layer)
    addCorner(line, 999)

    local function ease(v) return 1 - (1 - math.clamp(v, 0, 1)) ^ 3 end
    task.spawn(function()
        local start = os.clock()
        while layer.Parent do
            local t = os.clock() - start
            if t > 2.6 then break end
            local grow, burst, out = ease(t / 0.8), ease((t - 1) / 0.8), ease((t - 2.1) / 0.5)
            layer.BackgroundTransparency = 1 - 0.55 * ease(t / 0.3) * (1 - out)
            local radius = 30 + 110 * grow + 240 * burst

            for _, a in ipairs(arcs) do
                local size = math.max(10, (radius + a.offset) * 2)
                a.ring.Size = UDim2.fromOffset(size, size)
                a.grad.Rotation = (t * 320 * a.dir + a.offset * 5) % 360
                a.stroke.Transparency = math.max(burst, 1 - grow)
            end
            for _, o in ipairs(orbit) do
                local angle = o.i / o.count * math.pi * 2 + o.dir * (t * 2.4 + burst * 1.6)
                local r = radius * o.scale * (1 + 0.04 * math.sin(t * 9 + o.i))
                o.dot.Position = UDim2.new(0.5, math.cos(angle) * r, 0.5, math.sin(angle) * r)
                o.dot.BackgroundTransparency = 1 - ease((t - o.i * 0.022) / 0.2) * (1 - burst)
            end

            -- the centre pulses, then flares as the circle breaks open
            local flare = ease((t - 0.95) / 0.5)
            local coreSize = 18 + 8 * math.sin(t * 12) * (1 - flare) + 260 * flare
            core.Size = UDim2.fromOffset(coreSize, coreSize)
            core.BackgroundTransparency = 0.15 + 0.85 * flare

            for i, ch in ipairs(letters) do
                local k = ease((t - 1.05 - i * 0.05) / 0.35)
                ch.Position = UDim2.new(0.5, (i - (#letters + 1) / 2) * 36, 0.5, 28 * (1 - k) - 20 * out)
                ch.TextTransparency = 1 - k * (1 - out)
            end
            line.Size = UDim2.fromOffset(300 * ease((t - 1.5) / 0.4) * (1 - out), 3)
            task.wait()
        end
        layer:Destroy()
    end)
end


-- ---------- Hyper FX: warp starfield, vortex assemble, edge lightning, cursor comet ----------
function UI.hyper(frame, loopName)
    if not ScreenGui or not frame then return end
    local rng = Random.new()
    local function bar(parent, color, z)
        return create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = color,
            BorderSizePixel = 0, Active = false, ZIndex = z }, parent)
    end
    local sky = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, Active = false, ZIndex = 0 }, ScreenGui)

    local stars = {}
    for i = 1, 70 do
        stars[i] = { f = bar(sky, i % 3 == 0 and Theme.White or (i % 3 == 1 and Theme.Accent or Theme.Accent2), 0),
            a = rng:NextNumber(0, math.pi * 2), r = rng:NextNumber(), v = rng:NextNumber(0.25, 0.8) }
    end

    local bolts = {}
    for b = 1, 4 do
        bolts[b] = { segs = {}, nextAt = rng:NextNumber(0, 1), offAt = 0 }
        for i = 1, 7 do
            local f = bar(frame, b % 2 == 0 and Theme.Accent2 or Theme.White, 45)
            f.Visible = false
            bolts[b].segs[i] = f
        end
    end

    local trail = {}
    for i = 1, 14 do
        local d = bar(frame, i % 2 == 0 and Theme.Accent or Theme.Accent2, 46)
        d.Size = UDim2.fromOffset(16 - i, 16 - i)
        d.BackgroundTransparency = 0.15 + i * 0.055
        addCorner(d, 999)
        trail[i] = { f = d, at = Vector2.new(0.5, 0.5) }
    end

    -- Vortex assemble: comet shards spiral in from far away, lock onto the outline, then it shockpulses
    local top = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, Active = false, ZIndex = 100 }, ScreenGui)
    local shards = {}
    for i = 1, 90 do
        local f = bar(top, i % 3 == 0 and Theme.White or (i % 3 == 1 and Theme.Accent or Theme.Accent2), 101)
        f.Visible = false
        addCorner(f, 999)
        shards[i] = { f = f, u = (i - 1) / 90, a = rng:NextNumber(0, math.pi * 2),
            far = rng:NextNumber(0.45, 0.9), wait = rng:NextNumber(0, 0.3) }
    end
    local pulses = {}
    for i = 1, 2 do
        local f = bar(top, Theme.White, 100)
        f.BackgroundTransparency = 1
        f.Visible = false
        addCorner(f, 18)
        pulses[i] = { f = f, stroke = addStroke(f, i == 1 and Theme.Accent or Theme.Accent2, 4, 1) }
    end
    local built = nil

    -- point at fraction u around a w x h rectangle
    local function edge(u, w, h)
        local d = (u % 1) * 2 * (w + h)
        if d < w then return Vector2.new(d, 0) end
        d = d - w
        if d < h then return Vector2.new(w, d) end
        d = d - h
        if d < w then return Vector2.new(w - d, h) end
        return Vector2.new(0, h - (d - w))
    end

    local t, was = 0, false
    Loop.register(loopName, function(dt)
        if not sky.Parent then return end
        if not frame.Parent then sky:Destroy() top:Destroy() return end
        local on = frame.Visible and not Cfg.liteUI and not Runtime.minimized
        sky.Visible = on
        top.Visible = on
        if on and not was then built = 0 end
        was = on
        if not on then
            for _, b in ipairs(bolts) do for _, f in ipairs(b.segs) do f.Visible = false end end
            for _, d in ipairs(trail) do d.f.Visible = false end
            return
        end
        t = t + dt
        local mid = frame.AbsolutePosition + frame.AbsoluteSize * 0.5 - sky.AbsolutePosition
        local reach = sky.AbsoluteSize.Magnitude * 0.6
        for _, st in ipairs(stars) do
            st.r = st.r + st.v * dt * (0.25 + st.r)
            if st.r > 1 then st.r, st.a = 0.05, rng:NextNumber(0, math.pi * 2) end
            st.f.Position = UDim2.fromOffset(mid.X + math.cos(st.a) * reach * st.r, mid.Y + math.sin(st.a) * reach * st.r)
            st.f.Size = UDim2.fromOffset(2 + 60 * st.r * st.r * st.v, 1 + 2 * st.r)
            st.f.Rotation = math.deg(st.a)
            st.f.BackgroundTransparency = 1 - math.min(st.r * 1.8, 0.9)
        end

        if built then
            built = built + dt
            local size = frame.AbsoluteSize
            for _, sh in ipairs(shards) do
                local k = math.clamp((built - sh.wait) / 0.65, 0, 1)
                local e = 1 - (1 - k) ^ 3
                local target = mid - size * 0.5 + edge(sh.u, size.X, size.Y)
                -- the start point swirls around the window while the shard closes in
                local a = sh.a + e * 2.6
                local from = mid + Vector2.new(math.cos(a), math.sin(a)) * reach * sh.far
                local at = from:Lerp(target, e)
                local d = target - from
                local fade = math.clamp((built - sh.wait - 0.65) / 0.4, 0, 1)
                sh.f.Visible = k > 0 and fade < 1
                sh.f.Position = UDim2.fromOffset(at.X, at.Y)
                sh.f.Size = UDim2.fromOffset(5 + 42 * (1 - e), 5 - 2 * (1 - e))
                sh.f.Rotation = math.deg(math.atan2(d.Y, d.X))
                sh.f.BackgroundTransparency = fade
            end
            for i, pl in ipairs(pulses) do
                local q = math.clamp((built - 0.85 - (i - 1) * 0.14) / 0.55, 0, 1)
                pl.f.Visible = q > 0 and q < 1
                pl.f.Position = UDim2.fromOffset(mid.X, mid.Y)
                pl.f.Size = UDim2.fromOffset(size.X + 90 * q * i, size.Y + 90 * q * i)
                pl.stroke.Transparency = q
                pl.stroke.Thickness = 1 + 7 * (1 - q)
            end
            if built > 1.6 then
                built = nil
                for _, sh in ipairs(shards) do sh.f.Visible = false end
                for _, pl in ipairs(pulses) do pl.f.Visible = false end
            end
        end

        local w, h = frame.Size.X.Offset, frame.Size.Y.Offset
        for _, b in ipairs(bolts) do
            if t >= b.nextAt then
                b.nextAt, b.offAt = t + rng:NextNumber(0.35, 1.1), t + 0.14
                b.u = rng:NextNumber()
            end
            local lit = t < b.offAt
            local prev = lit and edge(b.u, w, h)
            for i, f in ipairs(b.segs) do
                f.Visible = lit
                if lit then
                    local nxt = edge(b.u + i * 0.028, w, h) + Vector2.new(rng:NextNumber(-11, 11), rng:NextNumber(-11, 11))
                    local d, c = nxt - prev, (nxt + prev) * 0.5
                    f.Position = UDim2.fromOffset(c.X, c.Y)
                    f.Size = UDim2.fromOffset(d.Magnitude, rng:NextInteger(1, 3))
                    f.Rotation = math.deg(math.atan2(d.Y, d.X))
                    prev = nxt
                end
            end
        end

        local abs = frame.AbsoluteSize
        local inset = game:GetService("GuiService"):GetGuiInset()
        local m = UserInputService:GetMouseLocation() - inset - frame.AbsolutePosition
        local goal = Vector2.new(m.X / math.max(abs.X, 1), m.Y / math.max(abs.Y, 1))
        local inside = goal.X >= 0 and goal.X <= 1 and goal.Y >= 0 and goal.Y <= 1
        for _, d in ipairs(trail) do
            d.at = d.at:Lerp(goal, 1 - math.exp(-28 * dt))
            goal = d.at
            d.f.Visible = inside
            d.f.Position = UDim2.fromScale(d.at.X, d.at.Y)
        end
    end, { keep = true })
end

-- ---------- Panel styles: Neon (original), Manga, 3D Comic ----------
function UI.panelStyle(main, name)
    local st = UI.style
    if not st then
        st = { saved = {}, extras = {} }
        UI.style = st
    end
    -- put every changed property back before painting the next style
    for o, props in pairs(st.saved) do
        for k, v in pairs(props) do pcall(function() o[k] = v end) end
    end
    for _, e in ipairs(st.extras) do e:Destroy() end
    if st.layer then st.layer:Destroy() end
    if st.theme and st.theme ~= Cfg.theme then pcall(applyTheme, Cfg.theme) end
    st.saved, st.extras, st.deep, st.layer, st.lines, st.theme = {}, {}, {}, nil, {}, nil
    st.main, st.name = main, name
    if name == "Neon" or name == "Lite" or not main then return end
    st.theme = Cfg.theme

    local manga = name == "Manga"
    local rgb = Color3.fromRGB
    local S = manga and { big = rgb(242, 238, 226), card = rgb(255, 255, 255), accent = rgb(18, 18, 18),
            ink = rgb(10, 10, 10), pop = rgb(255, 255, 255), line = 2.2, words = { "BAM!", "ZOOM!", "SLASH!", "DOKI!" } }
        or { big = rgb(66, 160, 255), card = rgb(255, 231, 76), accent = rgb(255, 48, 92),
            ink = rgb(24, 10, 36), pop = rgb(255, 231, 76), line = 3.2, words = { "BOOM!", "POW!", "ZAP!", "WHAM!" } }

    local layer = create("Frame", { Name = "StyleLayer", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ClipsDescendants = true, Active = false, ZIndex = 80 }, main)
    st.layer = layer

    -- halftone dots fading out from the bottom right corner
    for i = 0, 13 do
        for j = 0, 9 do
            local size = 9 - i * 0.7 - j * 0.8
            if size > 1.2 then
                addCorner(create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
                    Position = UDim2.new(1, -8 - i * 11, 1, -8 - j * 11), BackgroundColor3 = S.ink,
                    BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 81 }, layer), 9)
            end
        end
    end
    -- focus lines around the edge (they flicker like a drawn action frame)
    for i = 1, 44 do
        local a = i / 44 * math.pi * 2
        st.lines[i] = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5 + math.cos(a) * 0.52, 0.5 + math.sin(a) * 0.52), Rotation = math.deg(a),
            BackgroundColor3 = manga and S.ink or rgb(255, 255, 255), BorderSizePixel = 0, ZIndex = 82 }, layer)
    end

    st.pop = function(x, y)
        if Cfg.liteUI or not layer.Parent then return end
        local l = create("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y),
            Size = UDim2.fromOffset(130, 48), BackgroundTransparency = 1, Text = S.words[math.random(#S.words)],
            Font = Enum.Font.Bangers, TextSize = 40, TextColor3 = S.pop, Rotation = math.random(-20, 20),
            ZIndex = 90 }, layer)
        local edge = create("UIStroke", { Color = S.ink, Thickness = 4 }, l)
        local sc = create("UIScale", { Scale = 0 }, l)
        TweenService:Create(sc, SPRING_INFO, { Scale = 1 }):Play()
        task.delay(0.8, function()
            TweenService:Create(l, TweenInfo.new(0.3), { TextTransparency = 1, Rotation = l.Rotation + 12 }):Play()
            TweenService:Create(edge, TweenInfo.new(0.3), { Transparency = 1 }):Play()
            task.wait(0.35)
            l:Destroy()
        end)
    end

    local function set(o, k, v)
        local props = st.saved[o]
        if not props then props = {} st.saved[o] = props end
        if props[k] == nil then props[k] = o[k] end
        if o[k] ~= v then o[k] = v end
    end

    st.paint = function(o)
        if o == layer or o:IsDescendantOf(layer) or o.Name == "StyleDepth" then return end
        if o:IsA("UIGradient") then set(o, "Enabled", false) return end
        if o:IsA("UIStroke") then
            local par = o.Parent
            if not ((par:IsA("TextLabel") or par:IsA("TextButton") or par:IsA("TextBox"))
                and o.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual) then
                set(o, "Color", S.ink)
                set(o, "Thickness", S.line)
            end
            return
        end
        if not o:IsA("GuiObject") then return end
        local size = o.AbsoluteSize
        if o.BackgroundTransparency < 0.95 then
            local props = st.saved[o]
            local _, sat, val = ((props and props.BackgroundColor3) or o.BackgroundColor3):ToHSV()
            set(o, "BackgroundColor3", (sat > 0.45 and val > 0.45) and S.accent
                or (size.X * size.Y > 90000 and S.big or S.card))
        end
        if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
            local p, fill = o, nil
            while p and p ~= main do
                if p:IsA("GuiObject") and p.BackgroundTransparency < 0.5 then fill = p.BackgroundColor3 break end
                p = p.Parent
            end
            set(o, "TextColor3", fill == S.accent and rgb(255, 255, 255) or S.ink)
            set(o, "Font", o.TextSize >= 14 and Enum.Font.Bangers or Enum.Font.Cartoon)
            set(o, "TextStrokeTransparency", 1)
        end
        -- 3D Comic: thick extruded bottom and right edges on every card
        if not manga and o:IsA("Frame") and not st.deep[o] and size.Y >= 30 and size.Y <= 220 and size.X > 120
            and o:FindFirstChildOfClass("UIStroke") and not o:FindFirstChildOfClass("UIListLayout")
            and not o:FindFirstChildOfClass("UIGridLayout") then
            st.deep[o] = true
            for _, e in ipairs({ { UDim2.new(0, 0, 1, -6), UDim2.new(1, 0, 0, 6) },
                    { UDim2.new(1, -6, 0, 0), UDim2.new(0, 6, 1, 0) } }) do
                st.extras[#st.extras + 1] = create("Frame", { Name = "StyleDepth", Position = e[1], Size = e[2],
                    BackgroundColor3 = S.ink, BorderSizePixel = 0, Active = false, ZIndex = o.ZIndex }, o)
            end
        end
    end

    st.paintAll = function()
        st.paint(main)
        for _, o in ipairs(main:GetDescendants()) do st.paint(o) end
    end
    st.paintAll()

    if not st.running then
        st.running = true
        local paintT, lineT, popT = 0, 0, 0
        Loop.register("Panel Style", function(dt)
            local m = st.main
            if st.name == "Neon" or not (m and m.Parent and st.layer) then return end
            st.layer.Visible = m.Visible and not Runtime.minimized
            if not st.layer.Visible then return end
            paintT, lineT, popT = paintT + dt, lineT + dt, popT + dt
            -- repaint so hover tweens and new rows keep the chosen style
            if paintT >= 0.2 then paintT = 0 st.paintAll() end
            if lineT >= 0.09 then
                lineT = 0
                for _, line in ipairs(st.lines) do
                    line.Size = UDim2.fromOffset(math.random(14, 70), math.random(1, 3))
                    line.Visible = not Cfg.liteUI
                end
            end
            if popT >= 2.6 then
                popT = 0
                st.pop(math.random(8, 92) / 100, math.random() < 0.5 and 0.07 or 0.93)
            end
        end, { keep = true })
        track(UserInputService.InputBegan:Connect(function(input)
            local m = st.main
            if st.name == "Neon" or not (m and m.Visible) then return end
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local x = (input.Position.X - m.AbsolutePosition.X) / math.max(m.AbsoluteSize.X, 1)
            local y = (input.Position.Y - m.AbsolutePosition.Y) / math.max(m.AbsoluteSize.Y, 1)
            if x >= 0 and x <= 1 and y >= 0 and y <= 1 then st.pop(x, y) end
        end))
    end
end

-- switch with a full-screen caption flash and a bounce
function UI.switchStyle(main, name)
    Cfg.panelStyle = name
    Cfg.liteUI = name == "Lite"
    scheduleSave()
    if Cfg.liteUI then
        UI.panelStyle(main, name)
        Toast.show("Lite mode on: effects off for better FPS", Theme.Green, 2.2)
        return
    end
    pcall(UI.flash, name == "Manga" and Color3.new(1, 1, 1) or (name == "Comic" and Color3.fromRGB(255, 48, 92) or Theme.Accent),
        name == "Manga" and "MANGA MODE!" or (name == "Comic" and "3D COMIC!" or "NEON"))
    UI.panelStyle(main, name)
    local sc = main and main:FindFirstChildOfClass("UIScale")
    if sc then
        sc.Scale = userScale() * 0.86
        TweenService:Create(sc, SPRING_INFO, { Scale = userScale() }):Play()
    end
end

-- ---------- Close animation: the panel cracks like glass, bursts from your cursor and falls ----------
-- Draws in its own ScreenGui, so it still plays after the close button destroys the panel.
function UI.shatter(frame)
    if Cfg.liteUI or not (frame and frame.Parent and frame.Visible) then return false end
    local pos, size = frame.AbsolutePosition, frame.AbsoluteSize
    if size.X < 100 or size.Y < 100 then return false end
    local gui = create("ScreenGui", { Name = "EkantoShatter", ResetOnSpawn = false,
        IgnoreGuiInset = ScreenGui.IgnoreGuiInset, DisplayOrder = ScreenGui.DisplayOrder + 1,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, ScreenGui.Parent)
    pos = pos - ScreenGui.AbsolutePosition
    local rng = Random.new()
    local impact = UserInputService:GetMouseLocation() - game:GetService("GuiService"):GetGuiInset()
        - ScreenGui.AbsolutePosition
    if impact.X < pos.X or impact.Y < pos.Y or impact.X > pos.X + size.X or impact.Y > pos.Y + size.Y then
        impact = pos + size * 0.5
    end
    local base, alt = Theme.Surface, Theme.Bg
    if Cfg.panelStyle == "Manga" then base, alt = Color3.new(1, 1, 1), Color3.fromRGB(30, 30, 30) end
    if Cfg.panelStyle == "Comic" then base, alt = Color3.fromRGB(66, 160, 255), Color3.fromRGB(255, 231, 76) end

    local bits = {}
    local function bit(at, w, h, color, speed, rim)
        local f = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(at.X, at.Y),
            Size = UDim2.fromOffset(w, h), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            Rotation = 0, ZIndex = rim and 2 or 3 }, gui)
        local stroke = rim and addStroke(f, rng:NextInteger(1, 2) == 1 and Theme.Accent or Theme.Accent2, 2, 0)
        local away = at - impact
        away = away.Magnitude > 1 and away.Unit or Vector2.new(0, -1)
        bits[#bits + 1] = { f = f, stroke = stroke, at = at, w = w, h = h, color = color,
            v = away * speed + Vector2.new(rng:NextNumber(-90, 90), rng:NextNumber(-380, -90)),
            turn = rng:NextNumber(-520, 520) }
    end
    local cw, ch = size.X / 9, size.Y / 6
    for i = 0, 8 do
        for j = 0, 5 do
            bit(pos + Vector2.new((i + 0.5) * cw, (j + 0.5) * ch), cw * rng:NextNumber(0.85, 1.04),
                ch * rng:NextNumber(0.85, 1.04), (i + j) % 4 == 0 and alt or base, rng:NextNumber(140, 520), true)
        end
    end
    for i = 1, 40 do
        local n = rng:NextInteger(3, 8)
        bit(impact + Vector2.new(rng:NextNumber(-6, 6), rng:NextNumber(-6, 6)), n, n,
            i % 2 == 0 and Theme.Accent or Theme.Accent2, rng:NextNumber(400, 1100), false)
    end

    local ring = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(impact.X, impact.Y),
        Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 4 }, gui)
    addCorner(ring, 999)
    local edge = addStroke(ring, Color3.new(1, 1, 1), 10, 0)
    local out = TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    TweenService:Create(ring, out, { Size = UDim2.fromOffset(size.X * 1.3, size.X * 1.3) }):Play()
    TweenService:Create(edge, out, { Transparency = 1, Thickness = 1 }):Play()

    local t, conn = 0, nil
    conn = game:GetService("RunService").RenderStepped:Connect(function(dt)
        t = t + dt
        local flying = t > 0.16                      -- first the cracks open, then everything lets go
        local fade = math.clamp((t - 0.75) / 0.55, 0, 1)
        for _, b in ipairs(bits) do
            if flying then
                b.v = b.v + Vector2.new(0, 1900 * dt)
                b.at = b.at + b.v * dt
                b.f.Rotation = b.f.Rotation + b.turn * dt
            end
            local k = flying and 0.93 or (1 - 0.07 * t / 0.16)
            b.f.Position = UDim2.fromOffset(b.at.X, b.at.Y)
            b.f.Size = UDim2.fromOffset(b.w * k, b.h * k)
            b.f.BackgroundColor3 = Color3.new(1, 1, 1):Lerp(b.color, math.clamp(t / 0.22, 0, 1))
            b.f.BackgroundTransparency = fade
            if b.stroke then b.stroke.Transparency = fade end
        end
        if t > 1.35 then conn:Disconnect() gui:Destroy() end
    end)
    return true
end

local function buildMain()
    PanelSize = UDim2.fromOffset(Cfg.panelW or PANEL_SIZE.X.Offset, Cfg.panelH or PANEL_SIZE.Y.Offset)
    Main = create("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = PanelSize,
        BackgroundTransparency = 1,
        Active = true,
    }, ScreenGui)

    local shadowParts = addPanelShadow(Main)

    local bgFill = create("Frame", {
        Name = "BgFill", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, ZIndex = 2,
    }, Main)
    addCorner(bgFill, PANEL_RADIUS)
    create("UIGradient", { Color = ColorSequence.new(Theme.Bg2, Theme.Bg), Rotation = 90 }, bgFill)
    local bgStroke = addStroke(bgFill, Theme.Hairline, 1, 0.4)
    local bgBorder = addGradientBorder(bgFill, 1.2)

    local body = create("CanvasGroup", {
        Name = "Panel", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3,
        GroupTransparency = 0,
    }, Main)

    local scale = create("UIScale", { Scale = ENTRY_START_SCALE * userScale() }, Main)
    guard("Panel FX", nil, UI.panelFx, Main, body, scale)
    guard("Hyper FX", nil, UI.hyper, Main, "Panel Hyper")
    guard("Motion FX", nil, UI.motionFx)
    local settle = TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    scale.Scale = 0.92 * userScale()
    body.GroupTransparency = 1
    TweenService:Create(scale, settle, { Scale = userScale() }):Play()
    TweenService:Create(body, settle, { GroupTransparency = 0 }):Play()
    task.delay(ENTRY_INFO.Time + 0.2, function()
        if Main and Main.Parent then snapToPixel(Main) end
    end)

    -- ==================== SIDEBAR ====================
    local sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.new(0, 10, 0, 10),
        Size = UDim2.new(0, SIDEBAR_W, 1, -20),
        BackgroundColor3 = Theme.Bg2, BackgroundTransparency = 0.35,
        BorderSizePixel = 0, ZIndex = 3,
    }, body)
    addCorner(sidebar, 12)
    addStroke(sidebar, Theme.Hairline, 1, 0.55)

    local logo = create("Frame", {
        Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1, ZIndex = 4,
    }, sidebar)
    local logoText = create("TextLabel", {
        Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 22),
        BackgroundTransparency = 1, Text = "EKANTO", TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, logo)
    logoText:SetAttribute("NoBoost", true)
    table.insert(animatedGradients, create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Accent),
            ColorSequenceKeypoint.new(0.5, Theme.Accent2),
            ColorSequenceKeypoint.new(1, Theme.Accent),
        }), Rotation = 0 }, logoText))
    local verLabel = create("TextLabel", {
        Position = UDim2.fromOffset(16, 36), Size = UDim2.new(1, -32, 0, 14),
        BackgroundTransparency = 1, Text = "v2.7  •  PRO", TextSize = 10,
        TextColor3 = Theme.TextFaint, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, logo)
    verLabel:SetAttribute("NoBoost", true)
    local dot = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 2),
        Size = UDim2.fromOffset(8, 8), BackgroundColor3 = Theme.Green,
        BorderSizePixel = 0, ZIndex = 5,
    }, logo)
    addCorner(dot, 4)
    if not Cfg.liteUI then
        local halo = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, ZIndex = 5,
        }, dot)
        addCorner(halo, 999)
        local st = addStroke(halo, Theme.Green, 1.5, 0.1)
        local pulse = TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1)
        TweenService:Create(halo, pulse, { Size = UDim2.fromOffset(22, 22) }):Play()
        TweenService:Create(st, pulse, { Transparency = 1 }):Play()
    end

    local navList = create("ScrollingFrame", {
        Position = UDim2.new(0, 8, 0, 68),
        Size = UDim2.new(1, -16, 1, -140),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
    }, sidebar)
    create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, navList)

    local sbFooter = create("Frame", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -10),
        Size = UDim2.new(1, -16, 0, 54),
        BackgroundColor3 = Theme.Surface, BackgroundTransparency = 0.15,
        BorderSizePixel = 0, ZIndex = 5,
    }, sidebar)
    addCorner(sbFooter, 10)
    addStroke(sbFooter, Theme.Hairline, 1, 0.5)

    local avWrap = create("Frame", {
        Position = UDim2.fromOffset(8, 10), Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, ZIndex = 6,
    }, sbFooter)
    addCorner(avWrap, 17)
    addStroke(avWrap, Theme.Accent, 1.5, 0.25)
    local avatar = create("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ZIndex = 7,
    }, avWrap)
    addCorner(avatar, 17)
    local avDot = create("Frame", {
        Position = UDim2.fromOffset(31, 33), Size = UDim2.fromOffset(9, 9),
        BackgroundColor3 = Theme.Green, BorderSizePixel = 0, ZIndex = 9,
    }, sbFooter)
    addCorner(avDot, 5)
    addStroke(avDot, Theme.Surface, 2, 0)

    local nameLbl = create("TextLabel", {
        Position = UDim2.fromOffset(50, 11), Size = UDim2.new(1, -58, 0, 14),
        BackgroundTransparency = 1, Text = LocalPlayer.DisplayName, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7,
    }, sbFooter)
    nameLbl:SetAttribute("NoBoost", true)
    local handleLbl = create("TextLabel", {
        Position = UDim2.fromOffset(50, 27), Size = UDim2.new(1, -58, 0, 12),
        BackgroundTransparency = 1, Text = "@" .. LocalPlayer.Name, TextSize = 10,
        TextColor3 = Theme.TextFaint, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7,
    }, sbFooter)
    handleLbl:SetAttribute("NoBoost", true)

    task.spawn(function()
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId,
                Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and url and avatar.Parent then avatar.Image = url end
    end)

    -- ==================== CONTENT ====================
    local content = create("Frame", {
        Name = "Content",
        Position = UDim2.new(0, SIDEBAR_W + 20, 0, 0),
        Size = UDim2.new(1, -(SIDEBAR_W + 20), 1, 0),
        BackgroundTransparency = 1, ZIndex = 3,
    }, body)

    local header = create("Frame", {
        Position = UDim2.new(0, 12, 0, 12),
        Size = UDim2.new(1, -24, 0, 38),
        BackgroundTransparency = 1, Active = true, ZIndex = 4,
    }, content)

    local pageTitle = create("TextLabel", {
        Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0, 118, 1, 0),
        BackgroundTransparency = 1, Text = "Movement", TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, header)

    do
        addCorner(body, PANEL_RADIUS)
        local function glowOrb(color, size, px, py)
            local orb = create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(px, py),
                Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = 1,
            }, body)
            for _, k in ipairs({ 1, 0.74, 0.5, 0.3 }) do
                local ring = create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromScale(k, k), BackgroundColor3 = color,
                    BackgroundTransparency = 0.955, BorderSizePixel = 0, ZIndex = 1,
                }, orb)
                addCorner(ring, 999)
            end
            return orb
        end
        local orbA = glowOrb(Theme.Accent, 320, 0.78, 0.18)
        local orbB = glowOrb(Theme.Accent2, 280, 0.38, 0.9)
        local orbC = glowOrb(Theme.Accent, 220, 0.12, 0.5)

        local hLine = create("Frame", {
            Position = UDim2.new(0, 14, 0, 53), Size = UDim2.new(1, -28, 0, 2),
            BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 4,
        }, content)
        addCorner(hLine, 1)
        local hGrad = create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Theme.Accent),
                ColorSequenceKeypoint.new(0.5, Theme.Accent2),
                ColorSequenceKeypoint.new(1, Theme.Accent),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.15),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Offset = Vector2.new(-0.5, 0),
        }, hLine)

        local ambT = 0
        Loop.register("Panel Ambient", function(dt)
            if Cfg.liteUI then return end
            ambT += dt
            orbA.Position = UDim2.fromScale(0.78 + 0.10 * math.sin(ambT * 0.33), 0.18 + 0.12 * math.cos(ambT * 0.27))
            orbB.Position = UDim2.fromScale(0.38 + 0.12 * math.cos(ambT * 0.29), 0.9 + 0.08 * math.sin(ambT * 0.36))
            orbC.Position = UDim2.fromScale(0.12 + 0.07 * math.sin(ambT * 0.41), 0.5 + 0.2 * math.cos(ambT * 0.23))
            hGrad.Offset = Vector2.new(math.sin(ambT * 0.9) * 0.5, 0)
        end, { keep = true })
    end

    local function makeHeaderButton(name, text, xOffset, hoverColor)
        local btn = create("TextButton", {
            Name = name, AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, xOffset, 0.5, 0),
            Size = UDim2.new(0, 30, 0, 30),
            BackgroundColor3 = Theme.Surface, Text = text, TextSize = 16,
            AutoButtonColor = false, ZIndex = 6,
        }, header)
        addCorner(btn, 9)
        addStroke(btn, Theme.Hairline, 1, 0.5)
        track(btn.MouseEnter:Connect(function()
            TweenService:Create(btn, HOVER_INFO, { BackgroundColor3 = hoverColor }):Play()
        end))
        track(btn.MouseLeave:Connect(function()
            TweenService:Create(btn, HOVER_INFO, { BackgroundColor3 = Theme.Surface }):Play()
        end))
        return btn
    end

    local closeBtn = makeHeaderButton("Close", "×", -2, Theme.Red)
    local minBtn = makeHeaderButton("Minimize", "–", -38, Theme.HoverGrey)

    -- ---------- Instagram credit button (header) ----------
    local igBtn = create("TextButton", {
        Name = "Instagram", AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -74, 0.5, 0), Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255), Text = "",
        AutoButtonColor = false, ZIndex = 6,
    }, header)
    addCorner(igBtn, 9)
    local igGrad = create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(254, 218, 117)),
            ColorSequenceKeypoint.new(0.35, Color3.fromRGB(250, 126, 30)),
            ColorSequenceKeypoint.new(0.65, Color3.fromRGB(214, 41, 118)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(79, 91, 213)),
        }), Rotation = 315 }, igBtn)
    local igLens = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 7,
    }, igBtn)
    addCorner(igLens, 5)
    addStroke(igLens, Color3.fromRGB(255, 255, 255), 1.8, 0)
    local igDot = create("Frame", {
        Position = UDim2.fromOffset(19, 8), Size = UDim2.fromOffset(2, 2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 7,
    }, igBtn)
    addCorner(igDot, 2)
    local igOuter = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 7,
    }, igBtn)
    addCorner(igOuter, 6)
    addStroke(igOuter, Color3.fromRGB(255, 255, 255), 1.8, 0)
    track(igBtn.MouseEnter:Connect(function()
        TweenService:Create(igBtn, HOVER_INFO, { Size = UDim2.fromOffset(34, 34) }):Play()
        TweenService:Create(igGrad, TweenInfo.new(0.5), { Rotation = 360 }):Play()
    end))
    track(igBtn.MouseLeave:Connect(function()
        TweenService:Create(igBtn, HOVER_INFO, { Size = UDim2.fromOffset(30, 30) }):Play()
        TweenService:Create(igGrad, TweenInfo.new(0.5), { Rotation = 315 }):Play()
    end))
    track(igBtn.MouseButton1Click:Connect(function()
        ripple(body, Theme.Accent2)
        EkantoAssets.openInstagram(function(msg) Toast.show(msg, Theme.Accent2, 4) end)
    end))
    Tooltip.attach(igBtn, "Panel by " .. INSTAGRAM_HANDLE .. " - click to get the Instagram link")

    track(closeBtn.MouseButton1Click:Connect(function()
        pcall(saveConfig)
        pcall(UI.shatter, Main)
        pcall(function() ScreenGui:Destroy() end)
    end))
    track(minBtn.MouseButton1Click:Connect(function()
        ripple(body, Theme.Accent)
    end))

    local searchBox = create("TextBox", {
        Name = "Search", Position = UDim2.new(0, 130, 0.5, 0),
        Size = UDim2.new(1, -130 - 116, 0, 32),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Theme.Surface, Text = "", PlaceholderText = "Search or run a command...",
        PlaceholderColor3 = Theme.TextFaint, ClearTextOnFocus = false,
        TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, header)
    addCorner(searchBox, 9)
    local searchStroke = addStroke(searchBox, Theme.Hairline, 1, 0.5)
    create("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 28) }, searchBox)
    track(searchBox.Focused:Connect(function()
        TweenService:Create(searchStroke, HOVER_INFO, { Color = Theme.Accent, Transparency = 0 }):Play()
    end))
    track(searchBox.FocusLost:Connect(function()
        TweenService:Create(searchStroke, HOVER_INFO, { Color = Theme.Hairline, Transparency = 0.5 }):Play()
    end))
    local clearBtn = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Text = "×",
        TextSize = 16, TextColor3 = Theme.TextDim, Visible = false, AutoButtonColor = false, ZIndex = 8,
    }, searchBox)

    makeDraggable(header, Main, nil, nil, true)
    makeDraggable(logo, Main, nil, nil, true)

    local tabs = {}
    local tabNames = {}
    local currentTab = "Movement"
    local tabOrder = 0

    local function selectTab(name)
        if not tabs[name] then return end
        currentTab = name
        pageTitle.Text = name
        UI.scramble(pageTitle, name)
        pageTitle.TextTransparency = 1
        pageTitle.Position = UDim2.fromOffset(16, 0)
        TweenService:Create(pageTitle, TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { TextTransparency = 0, Position = UDim2.fromOffset(2, 0) }):Play()
        for n, t in pairs(tabs) do
            local active = (n == name)
            t.page.frame.Visible = active
            t.label.TextColor3 = active and Theme.Text or Theme.TextDim
            t.item.BackgroundTransparency = active and 0.15 or 1
            TweenService:Create(t.label, HOVER_INFO, { Position = UDim2.fromOffset(active and 22 or 17, 0) }):Play()
            t.bar.Visible = active
            t.hl.Visible = active
            if active then
                t.bar.Size = UDim2.fromOffset(3, 0)
                TweenService:Create(t.bar, SPRING_INFO, { Size = UDim2.fromOffset(3, 20) }):Play()
                t.hl.BackgroundTransparency = 1
                TweenService:Create(t.hl, POP_INFO, { BackgroundTransparency = 0.88 }):Play()
            end
        end
        staggerIn(tabs[name].page.frame)
        ripple(tabs[name].item, Theme.Accent2)
    end

    local function createTab(name)
        tabOrder += 1
        local item = create("TextButton", {
            LayoutOrder = tabOrder, Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = Theme.Surface, BackgroundTransparency = 1,
            Text = "", AutoButtonColor = false, ZIndex = 5,
        }, navList)
        addCorner(item, 9)

        local hl = create("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 5, Visible = false,
        }, item)
        addCorner(hl, 9)

        local bar = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(3, 18), BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0, ZIndex = 6, Visible = false,
        }, item)
        addCorner(bar, 2)
        addGradient(bar, Theme.Accent, Theme.Accent2, 90)

        local label = create("TextLabel", {
            Position = UDim2.fromOffset(17, 0), Size = UDim2.new(1, -22, 1, 0),
            BackgroundTransparency = 1, Text = name, TextSize = 14,
            TextColor3 = Theme.TextDim, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
        }, item)

        local frame = create("ScrollingFrame", {
            Position = UDim2.new(0, 12, 0, 58),
            Size = UDim2.new(1, -24, 1, -70),
            BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Hairline,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Visible = false, ZIndex = 4,
        }, content)
        create("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) }, frame)
        local layout = create("UIListLayout", {
            Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder,
        }, frame)
        track(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            pcall(function()
                frame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
            end)
        end))

        UI.attachScroll(frame)
        local page = { frame = frame, order = 0 }
        tabs[name] = { button = item, item = item, hl = hl, bar = bar, label = label, page = page, index = tabOrder }
        table.insert(tabNames, name)

        track(item.MouseEnter:Connect(function()
            if currentTab ~= name then
                TweenService:Create(item, HOVER_INFO, { BackgroundTransparency = 0.55 }):Play()
                label.TextColor3 = Theme.Text
                TweenService:Create(label, HOVER_INFO, { Position = UDim2.fromOffset(21, 0) }):Play()
            end
        end))
        track(item.MouseLeave:Connect(function()
            if currentTab ~= name then
                TweenService:Create(item, HOVER_INFO, { BackgroundTransparency = 1 }):Play()
                label.TextColor3 = Theme.TextDim
                TweenService:Create(label, HOVER_INFO, { Position = UDim2.fromOffset(17, 0) }):Play()
            end
        end))
        track(item.MouseButton1Click:Connect(function()
            ripple(item, Theme.Accent)
            Sfx.play("click")
            selectTab(name)
        end))
        return page
    end

    local movePage = createTab("Movement")
    local combatPage = createTab("Combat")
    local gamePage = createTab("Game Modes")
    local perfPage = createTab("Performance")
    local toolsPage = createTab("Tools")
    local gamesPage = createTab("Games")
    local settingsPage = createTab("Settings")

    local function createSection(page, text)
        page.order += 1
        local label = create("TextLabel", {
            Name = "Section" .. page.order, LayoutOrder = page.order,
            Size = UDim2.new(1, -10, 0, 22), BackgroundTransparency = 1,
            Text = string.upper(text), TextSize = 11, TextColor3 = Theme.Accent2,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, page.frame)
        if not Cfg.liteUI then
            local dim = Color3.fromRGB(120, 120, 120)
            local grad = create("UIGradient", {
                Offset = Vector2.new(-0.6, 0),
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, dim), ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
                    ColorSequenceKeypoint.new(1, dim),
                }),
            }, label)
            TweenService:Create(grad, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                { Offset = Vector2.new(0.6, 0) }):Play()
        end
        return label
    end

    local function cardLabels(card, title, desc, rightPad)
        create("TextLabel", {
            Position = UDim2.new(0, 14, 0, 9), Size = UDim2.new(1, -(rightPad or 28), 0, 22),
            BackgroundTransparency = 1, Text = title, TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, card)
        return create("TextLabel", {
            Position = UDim2.new(0, 14, 0, 32), Size = UDim2.new(1, -(rightPad or 28), 0, 18),
            BackgroundTransparency = 1, Text = desc, TextSize = 13, TextColor3 = Theme.TextDim,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, card)
    end

    -- ---------- Movement ----------
    createSection(movePage, "Speed")
    createSlider(movePage, {
        key = "speed", name = "Speed Boost (Swept Micro-Teleport)",
        desc = "16 - 500 • WalkSpeed stays untouched",
        tip = "The extra distance is delivered as a SWEPT micro-move: a raycast sweep clamps you at walls, slides you along them, steps up small ledges and hugs slopes.",
        min = SPEED_MIN, max = SPEED_MAX, value = Cfg.speed, accent = Theme.Accent,
        onChange = function(v) Cfg.speed = v; scheduleSave() end,
    })
    createSlider(movePage, {
        key = "speedBrake", name = "Stop Brake (Inertia Fix)",
        desc = "Higher = stops faster • 5 - 60",
        tip = "How hard the leftover engine velocity is killed the instant you let go of the keys.",
        min = 5, max = 60, value = Cfg.speedBrake, accent = Theme.Accent2,
        onChange = function(v) Cfg.speedBrake = v; scheduleSave() end,
    })
    createSlider(movePage, {
        key = "microStep", name = "Sweep Granularity (x0.01 studs)",
        desc = "20 = 0.20 studs per swept step • 5 - 50",
        tip = "How finely the frame distance is chopped before each collision sweep.",
        min = MICRO_MIN, max = MICRO_MAX, value = Cfg.microStep, accent = Theme.Accent2,
        onChange = function(v) Cfg.microStep = v; scheduleSave() end,
    })
    createToggle(movePage, {
        key = "speedLegacy", name = "Legacy Body-Force Speed",
        desc = "Fallback: pushes root part + sets WalkSpeed",
        tip = "The old method. Use it for the rare game where the swept movement fights with a custom controller.",
        accent = Theme.Accent2,
        callback = function(on) Cfg.speedLegacy = on and true or false; scheduleSave() end,
    })

    createSection(movePage, "Flight")
    createToggle(movePage, {
        key = "fly", name = "Fly Hack Mode",
        desc = "F • WASD move • Space = up (look down + W to descend)",
        tip = "Flight is driven by real engine velocity with gravity cancelled every frame, so the hover is dead still and you collide properly with the world.",
        accent = Theme.Accent, rebind = "fly",
        callback = featureCallback("Fly Hack Mode", Features.fly),
    })
    createSlider(movePage, {
        key = "flySpeed", name = "Fly Speed Control",
        desc = "Live flight speed • 10 - 300",
        tip = "Changes flight speed in real time, even mid-flight.",
        min = FLY_MIN, max = FLY_MAX, value = Cfg.flySpeed, accent = Theme.Accent2,
        onChange = function(v) Cfg.flySpeed = v; scheduleSave() end,
    })
    createSlider(movePage, {
        key = "flySpoof", name = "Fly Collision Blend",
        desc = "100 = full engine physics (collides, admin-like) • 0 - 100",
        tip = "How much of the flight is delivered through real engine velocity. 100 = pure physics: you stop at walls and rest on the ground.",
        min = 0, max = 100, value = Cfg.flySpoof, accent = Theme.Accent,
        onChange = function(v) Cfg.flySpoof = v; scheduleSave() end,
    })
    createToggle(movePage, {
        key = "motionFx", name = "Fly / Run Animations",
        desc = "Flying, ninja run and jump poses, trails, speed lines, FOV kick",
        tip = "Visual only and only on your screen: a floating hover and flat dash pose while flying, a ninja sprint and jump on the ground, neon trails, sparks, speed lines and a wider view at speed.",
        accent = Theme.Accent2,
        callback = featureCallback("Fly / Run Animations", Features.motionFx),
    })

    createSection(movePage, "Freecam")
    createToggle(movePage, {
        key = "freecam", name = "Freecam (Detached Camera)",
        desc = "V • WASD + Space up / Shift down • mouse look",
        tip = "Frees the camera from your character. Your body stays frozen (no walking, no jumping) while you fly the camera around. Shift hides the bottom strip. Use Teleport To Camera to snap your body over.",
        accent = Theme.Accent2, rebind = "freecam",
        callback = featureCallback("Freecam", Features.freecam),
    })
    createSlider(movePage, {
        key = "freecamSpeed", name = "Freecam Speed", desc = "Camera travel speed • 10 - 400",
        tip = "How fast the free camera moves with WASD.",
        min = FREECAM_MIN, max = FREECAM_MAX, value = Cfg.freecamSpeed, accent = Theme.Accent2,
        onChange = function(v) Cfg.freecamSpeed = v; scheduleSave() end,
    })
    createButton(movePage, "Teleport To Camera", Theme.Accent,
        "Snaps your character to the freecam position.", function() Freecam.goto() end)

    createSection(movePage, "Jump")
    createSlider(movePage, {
        key = "jumpPower", name = "Jump Power", desc = "0 = game default • 50 - 500",
        tip = "Sets your jump power. Turn off if a game uses JumpHeight instead.",
        min = 0, max = 500, value = Cfg.jumpPower, accent = Theme.Accent,
        onChange = function(v) Cfg.jumpPower = v; scheduleSave() end,
    })
    createToggle(movePage, {
        key = "autoJump", name = "Auto Jump (Bhop)", desc = "Jumps automatically while moving",
        tip = "Hops the instant you land while moving forward.",
        accent = Theme.Accent2,
        callback = function(on) Cfg.autoJump = on and true or false; scheduleSave() end,
    })

    createToggle(movePage, {
        key = "infJump", name = "Infinite Jump",
        desc = "Jump again while in the air",
        tip = "Every jump press re-triggers the Jumping state, even mid-air.",
        accent = Theme.Accent2,
        callback = featureCallback("Infinite Jump", Features.infJump),
    })
    createSection(movePage, "Misc")
    createToggle(movePage, {
        key = "noclip", name = "Noclip",
        desc = "N • walk through walls",
        tip = "Loops CanCollide off on every character part while enabled.",
        accent = Theme.Accent2, rebind = "noclip",
        callback = featureCallback("Noclip", Features.noclip),
    })
    createToggle(movePage, {
        key = "antiFling", name = "Anti-Fling / Anti-Void",
        desc = "Kills absurd velocity, rescues you from the void",
        tip = "If something launches you with insane velocity it is damped. If you drop below Y -500 you are warped back up.",
        accent = Theme.Accent,
        callback = function(on) Cfg.antiFling = on and true or false; scheduleSave() end,
    })
    createToggle(movePage, {
        key = "fallRescue", name = "Fall Rescue",
        desc = "Warps you back up if you fall below the map",
        tip = "Remembers the last solid ground you stood on. If you somehow end up 70 studs below it, you are placed back on top.",
        accent = Theme.Accent,
        callback = function(on) Cfg.fallRescue = on and true or false; scheduleSave() end,
    })
    createToggle(movePage, {
        key = "netSleep", name = "Network Sleep Emulation",
        desc = "Periodic velocity write gaps",
        tip = "On most ticks your reported velocity is a small organic oscillation. Every 14th tick the write is skipped entirely.",
        accent = Theme.Accent,
        callback = function(on) Cfg.netSleep = on and true or false; scheduleSave() end,
    })

    -- ---------- Combat ----------
    createSection(combatPage, "Targeting")
    createToggle(combatPage, {
        key = "teamCheck", name = "Team Check",
        desc = "Ignore teammates (aim / aura / ESP color)",
        tip = "Uses your Team and the target's Team. Teammates are skipped by aim and aura and shown green in ESP.",
        accent = Theme.Accent,
        callback = function(on) Cfg.teamCheck = on and true or false; scheduleSave() end,
    })

    createSection(combatPage, "ESP")
    createToggle(combatPage, {
        key = "esp", name = "Universal Player ESP",
        desc = "Highlights other players through walls",
        tip = "Flat highlight with white outline on every other player, always visible through walls.",
        accent = Theme.Accent,
        callback = featureCallback("Player ESP", Features.esp),
    })
    createToggle(combatPage, {
        key = "espBox", name = "Box ESP",
        desc = "Draws a box around every player",
        tip = "Projected 2D box around each player. Colored by team when Team Check is on.",
        accent = Theme.Accent2,
        callback = featureCallback("Box ESP", Features.espBox),
    })
    createToggle(combatPage, {
        key = "espInfo", name = "ESP Info Tags + Arrows",
        desc = "Name • distance • health bar • edge arrows",
        tip = "Needs Player ESP on. Shows a tag above each player plus an arrow at the screen edge. Tap a tag to teleport to that player.",
        accent = Theme.Accent2,
        callback = featureCallback("ESP Info", Features.espInfo),
    })
    createToggle(combatPage, {
        key = "espUsername", name = "ESP Show Username",
        desc = "Off = display name • On = @username",
        tip = "Switches the name above every player between display name and real username.",
        accent = Theme.Accent,
        callback = featureCallback("ESP Username", Features.espUsername),
    })
    createToggle(combatPage, {
        key = "espTracers", name = "Tracer ESP",
        desc = "Line from the bottom of the screen to each player",
        tip = "Draws a coloured line to every player in range. Uses the same colour rules as the highlight (team / role).",
        accent = Theme.Accent2,
        callback = featureCallback("Tracer ESP", Features.espTracers),
    })
    createToggle(combatPage, {
        key = "espTp", name = "ESP Tag Teleport",
        desc = "Shows the TP button above each tag",
        tip = "Same switch as the hotkey. Off hides the TP button on every ESP tag.",
        accent = Theme.Accent,
        callback = function(on)
            Cfg.espTp = on and true or false
            ESP.refreshTpButtons()
            scheduleSave()
        end,
    })
    createSlider(combatPage, {
        key = "espDistance", name = "ESP Max Distance", desc = "0 = unlimited • 100 - 2000 studs",
        tip = "Hide ESP for players farther than this.",
        min = 0, max = 2000, value = Cfg.espDistance, accent = Theme.Accent,
        onChange = function(v) Cfg.espDistance = v; scheduleSave() end,
    })

    createSection(combatPage, "Aim")
    createToggle(combatPage, {
        key = "aimLock", name = "Aim Lock (Auto-Aim)",
        desc = "Hotkey: " .. (Cfg.keys.aimLock or "LeftAlt") .. " • camera locks onto the crosshair target",
        tip = "Picks the player closest to the centre of your screen inside the FOV cone AND Aim Range. Middle click pins a target. Fire is applied AFTER the camera write, so every shot leaves on the correct angle.",
        accent = Theme.Accent2, rebind = "aimLock",
        callback = featureCallback("Aim Lock", Features.aimLock),
    })
    createToggle(combatPage, {
        key = "fovCircle", name = "Aim FOV Circle",
        desc = "Draws the aim cone on screen",
        tip = "A ring showing exactly where the aim can grab targets.",
        accent = Theme.Accent,
        callback = featureCallback("FOV Circle", Features.fovCircle),
    })
    createSlider(combatPage, {
        key = "aimFov", name = "Aim FOV", desc = "How far from the crosshair it grabs • 5 - 90 degrees",
        tip = "The aim only engages when a target is inside this cone.",
        min = 5, max = 90, value = Cfg.aimFov, accent = Theme.Accent,
        onChange = function(v) Cfg.aimFov = v; FovCircle.refresh(); scheduleSave() end,
    })
    createSlider(combatPage, {
        key = "aimRange", name = "Aim Range Control", desc = "Hard stud limit • 10 - 500",
        tip = "The engine strictly ignores any player or NPC farther than this.",
        min = 10, max = 500, value = Cfg.aimRange, accent = Theme.Accent2,
        onChange = function(v) Cfg.aimRange = v; scheduleSave() end,
    })
    createSlider(combatPage, {
        key = "aimSmooth", name = "Aim Smoothness", desc = "0 = instant snap • higher = smoother",
        tip = "0 snaps the camera straight onto the target. Higher values glide the camera over. The glide has a minimum speed so it always converges.",
        min = 0, max = 30, value = Cfg.aimSmooth, accent = Theme.Accent,
        onChange = function(v) Cfg.aimSmooth = v; scheduleSave() end,
    })
    createToggle(combatPage, {
        key = "aimHead", name = "Aim at Head", desc = "Head instead of torso",
        tip = "On: locks onto the Head. Off: locks onto the torso / root part.",
        accent = Theme.Accent2,
        callback = function(on) Cfg.aimHead = on and true or false; scheduleSave() end,
    })
    createToggle(combatPage, {
        key = "aimPredict", name = "Aim Prediction (Lead)",
        desc = "Leads moving targets using their velocity",
        tip = "Aims at where the target will be, compensating for ping and their movement. The lead is clamped so flinging targets don't break the aim.",
        accent = Theme.Accent,
        callback = featureCallback("Aim Prediction", Features.aimPredict),
    })
    createToggle(combatPage, {
        key = "aimWallCheck", name = "Aim Wall Check",
        desc = "Only lock targets you can actually see",
        tip = "Raycasts to the target's part first, so the aim never wastes a shot on somebody behind a wall.",
        accent = Theme.Accent2,
        callback = featureCallback("Aim Wall Check", Features.aimWallCheck),
    })
    createToggle(combatPage, {
        key = "aimPerfect", name = "Perfect Aim",
        desc = "Cursor-aware • zero glide while attacking • won't fire off-target",
        tip = "Rotates by where your cursor actually points (not just the camera centre), which matters in third person. While you're attacking — manual click or Auto Fire — smoothing is forced off so the hit leaves on the real target. With Wall Check on, it also switches from a covered part to an open one instead of locking somewhere you can't hit. Auto Fire only fires once the real aim direction is within about 2 degrees of the target.",
        accent = Theme.Accent2,
        callback = function(on) Cfg.aimPerfect = on and true or false; scheduleSave() end,
    })
    createToggle(combatPage, {
        key = "aimNpc", name = "Aim at NPCs too", desc = "Include non-player humanoids",
        tip = "Also locks onto NPCs / dummies / mobs, not just real players.",
        accent = Theme.Accent,
        callback = function(on) Cfg.aimNpc = on and true or false; scheduleSave() end,
    })
    createToggle(combatPage, {
        key = "aimFire", name = "Auto Fire (Trigger)", desc = "Activates your tool while locked",
        tip = "Fires the instant a target is acquired and then keeps firing about 18 times a second while the lock holds.",
        accent = Theme.Accent2,
        callback = function(on) Cfg.aimFire = on and true or false; scheduleSave() end,
    })
    createButton(combatPage, "Cycle Aim Priority", Theme.Accent2,
        "Pointed = only the player under your crosshair. Nearest = closest player in range, no cone. Crosshair = closest to crosshair inside the FOV cone, Distance = nearest inside the cone, Health = lowest health inside the cone. A toast shows the new mode.",
        function()
            local order = { "Pointed", "Nearest", "Crosshair", "Distance", "Health" }
            local idx = 1
            for i, n in ipairs(order) do if n == Cfg.aimPriority then idx = i end end
            Cfg.aimPriority = order[idx % #order + 1]
            scheduleSave()
            Toast.show("Aim priority: " .. Cfg.aimPriority, Theme.Accent2, 2)
        end)
    createButton(combatPage, "Clear Pinned Target", Theme.Off,
        "Releases a middle-click pin.",
        function() Aim.clearPin() end)

    createSection(combatPage, "Melee")
    createToggle(combatPage, {
        key = "hitbox", name = "Hitbox Expander",
        desc = "Enlarges other players' hit parts",
        tip = "Scales HumanoidRootPart / Head / torso of every other player so your weapon hits from farther. Pairs well with aim.",
        accent = Theme.Accent2,
        callback = featureCallback("Hitbox Expander", Features.hitbox),
    })
    createSlider(combatPage, {
        key = "hitboxScale", name = "Hitbox Size Multiplier", desc = "1 = normal • up to 6x",
        tip = "How much bigger the target's hit parts become.",
        min = 1, max = 6, value = Cfg.hitboxScale, accent = Theme.Accent,
        onChange = function(v) Cfg.hitboxScale = v; scheduleSave() end,
    })
    createToggle(combatPage, {
        key = "aura", name = "Auto-Hit / M1 Damage Aura",
        desc = "Force-fires your tool + flings NPCs in range",
        tip = "Scans every 0.05s and force-activates your equipped Tool so its real hit registration and damage land.",
        accent = Theme.Accent2,
        callback = featureCallback("Damage Aura", Features.aura),
    })
    createSlider(combatPage, {
        key = "auraRadius", name = "Aura Radius", desc = "5 - 60 studs",
        tip = "How far the damage aura reaches.",
        min = 5, max = 60, value = Cfg.auraRadius, accent = Theme.Accent,
        onChange = function(v) Cfg.auraRadius = v; scheduleSave() end,
    })
    createToggle(combatPage, {
        key = "auraPlayers", name = "Aura Hits Players Too",
        desc = "Include real players, not just NPCs",
        tip = "Off (default): only NPCs / dummies are targeted. On: real players in range are also swung at and flung.",
        accent = Theme.Accent,
        callback = function(on) Cfg.auraPlayers = on and true or false; scheduleSave() end,
    })

    createSection(combatPage, "Survivability")
    createToggle(combatPage, {
        key = "godMode", name = "100% God Mode",
        desc = "Health locked to max • CanTouch stays ON (pickups work)",
        tip = "Immunity WITHOUT touching CanTouch, so TouchTransmitter signals survive and pickups keep working.",
        accent = Theme.Accent,
        callback = featureCallback("God Mode", Features.godMode),
    })
    createToggle(combatPage, {
        key = "invisible", name = "Smart Invisibility",
        desc = "Sever tracking + full immunity, still hits back",
        tip = "Hides your character, name tag and query box and force-locks health. Your tool's own hit registration is untouched.",
        accent = Theme.Accent2,
        callback = featureCallback("Smart Invisibility", Features.invisible),
    })

    -- ---------- Game Modes ----------
    createSection(gamePage, "Detected Game")
    do
        local detected = createInfo(gamePage,
            "Current game: " .. tostring(game.Name) .. "  •  PlaceId " .. tostring(game.PlaceId)
            .. "\nRoles are auto-detected from the tool a player is holding, so this works in Murder Mystery 2 and any MM2-style game.",
            Theme.Off)
        detected:SetAttribute("search", "game modes mm2 murder mystery detect place")
    end

    createSection(gamePage, "Murder Mystery 2")
    createToggle(gamePage, {
        key = "mm2Roles", name = "Role Radar (Murderer / Sheriff)",
        desc = "Murderer = red • Sheriff = blue • Innocent = white",
        tip = "Reads the tool each player holds (Knife = murderer, Gun = sheriff) and paints them through walls. Auto-detects from tools so it also works in other role games.",
        accent = Theme.Accent,
        callback = featureCallback("Role Radar", Features.mm2Roles),
    })
    createToggle(gamePage, {
        key = "mm2Notify", name = "Role Change Alerts",
        desc = "Toast the moment someone picks up the knife or gun",
        tip = "Fires a notification the instant a player's role changes during a round.",
        accent = Theme.Accent2,
        callback = featureCallback("Role Alerts", Features.mm2Notify),
    })
    createInfo(gamePage,
        "Tip: with Player ESP on, Role Radar recolors the ESP highlight instead of adding a second outline.",
        Theme.Off)

    createSection(gamePage, "Safety")
    createToggle(gamePage, {
        key = "dangerGuard", name = "Danger Guard (Anti Auto-Kill)",
        desc = "Steps a bit away when a murderer or sheriff comes close",
        tip = "Hackers who turn murderer or sheriff can kill everyone around them. While this is on, as soon as a murderer or sheriff gets inside the radius below you are moved about 15 - 22 studs away to open ground (never inside a wall or object) and get a warning. It is paused while you hold a knife or gun yourself.",
        accent = Theme.Off,
        callback = featureCallback("Danger Guard", Features.dangerGuard),
    })
    createSlider(gamePage, {
        key = "dangerRadius", name = "Danger Guard Radius", desc = "Distance that triggers the escape • 20 - 100",
        tip = "A bigger number makes you run earlier, a smaller number lets them come closer first.",
        min = 20, max = 100, value = Cfg.dangerRadius, accent = Theme.Off,
        onChange = function(v) Cfg.dangerRadius = v; scheduleSave() end,
    })

    createSection(gamePage, "Sheriff Gun Tracker")
    createToggle(gamePage, {
        key = "mm2GunRadar", name = "Dropped Gun Radar",
        desc = "Sheriff dies -> gun drops -> shows its exact location",
        tip = "Tracks the REAL dropped gun only: MM2 spawns one part called GunDrop the instant the sheriff dies, and nothing else is ever tagged. Through-wall highlight, live distance tag, on-screen pin with the world coordinates, and exactly one toast per drop. Everything clears when the round ends.",
        accent = Theme.Accent,
        callback = featureCallback("Gun Radar", Features.mm2GunRadar),
    })
    createButton(gamePage, "Teleport To Dropped Gun", Theme.Accent,
        "Snaps you onto the dropped gun.",
        function() GameMode.gotoGun() end)

    local gunDbgCard = createCard(gamePage, "GunDebug", 74, Theme.Off)
    gunDbgCard:SetAttribute("search", "gun radar debug gundrop status state readout")
    cardLabels(gunDbgCard, "Gun Radar Status", "Live readout - if this says NONE the gun is not on the ground")
    local gunDbg = create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 50), Size = UDim2.new(1, -28, 1, -58),
        BackgroundTransparency = 1, Text = "-", TextSize = 12, TextColor3 = Theme.TextDim,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, gunDbgCard)
    Loop.register("Gun Debug", function()
        if not gunDbg.Parent then return end
        local d = workspace:FindFirstChild("GunDrop")
        local _, _, hrp = getCharacterParts()
        local dist = "-"
        if d and d:IsA("BasePart") and hrp then
            dist = math.floor((d.Position - hrp.Position).Magnitude) .. "s"
        end
        gunDbg.Text = string.format("GunDrop: %s   dist %s   tracked %s   round %s   fallback %s",
            d and d.ClassName or "NONE", dist, GameMode.gunDrop and "YES" or "no",
            GameMode.armed and "live" or "idle", tostring(GameMode.gunUseFallback))
    end, { interval = 0.25, keep = true })

    createButton(gamePage, "Rescan For Dropped Gun", Theme.Accent2,
        "Force-checks workspace right now and reports what it sees.", function()
            GameMode.gunUseFallback = true
            local d = workspace:FindFirstChild("GunDrop")
            if d and d:IsA("BasePart") then
                Toast.show(string.format("GunDrop found at X %d Y %d Z %d", math.floor(d.Position.X),
                    math.floor(d.Position.Y), math.floor(d.Position.Z)), GameMode.GUN_COLOR, 4)
            else
                Toast.show("No GunDrop in workspace right now (sheriff alive / round over)", Theme.Off, 3.5)
            end
        end)

    createSection(gamePage, "Coins")
    createToggle(gamePage, {
        key = "mm2Coins", name = "Coin Farmer (Auto Pull)",
        desc = "Drags nearby coins into you and collects them",
        tip = "Scans the map for coin parts, pulls them toward you at high speed and snaps them onto your body so the touch collect fires.",
        accent = Theme.Accent2,
        callback = featureCallback("Coin Farmer", Features.mm2Coins),
    })
    createButton(gamePage, "Scan For Coins Now", Theme.Accent,
        "Refreshes the tracked coin list immediately.", function()
            local n = GameMode.scanCoins(true)
            Toast.show(n .. " coin(s) tracked", Theme.Accent2, 2)
        end)

    createSection(gamePage, "Blox Fruits")
    createToggle(gamePage, {
        key = "autoChest", name = "Auto Chest",
        desc = "Jumps to the nearest chest, then the next, across the whole map",
        tip = "Finds every chest on the map, jumps to the nearest one and touches it, then the next closest, so it ends up crossing the whole map. Turn it off to stop.",
        accent = Theme.Accent,
        callback = featureCallback("Auto Chest", Features.autoChest),
    })
    createSlider(gamePage, {
        key = "chestSpeed", name = "Auto Chest Speed", desc = "How fast it moves to the next chest • 1 - 10",
        tip = "1 waits a while between chests, 10 jumps to the next one almost at once. Higher is faster but looks more suspicious.",
        min = 1, max = 10, value = Cfg.chestSpeed, accent = Theme.Accent2,
        onChange = function(v) Cfg.chestSpeed = v; scheduleSave() end,
    })
    createToggle(gamePage, {
        key = "seaBeast", name = "Sea Beast Tracker",
        desc = "Marks every sea beast and shows where it is",
        tip = "Every sea beast gets a glowing marker with its distance that shows through walls, the nearest one is listed at the top of the screen with its X / Y / Z, and you get a notification when a new one spawns.",
        accent = Theme.Accent2,
        callback = featureCallback("Sea Beast Tracker", Features.seaBeast),
    })
    createToggle(gamePage, {
        key = "waterWalk", name = "Walk On Water",
        desc = "The sea turns solid, you walk on it like ground",
        tip = "Keeps an invisible solid pad under your feet at the water surface so you do not sink. Works for the sea part used by Blox Fruits and for normal terrain water. Turn it off and you swim again.",
        accent = Theme.Accent,
        callback = featureCallback("Walk On Water", Features.waterWalk),
    })
    createSlider(gamePage, {
        key = "boatSpeed", name = "Boat Speed", desc = "0 / 1 = game default • 2 - 3 times faster",
        tip = "While you are driving a boat, its top speed and engine force are multiplied by this number. Your boat goes back to normal when you get off, or set this to 0.",
        min = 0, max = 3, value = Cfg.boatSpeed, accent = Theme.Accent2,
        onChange = function(v)
            Cfg.boatSpeed = v
            if v <= 1 then GameMode.boatRestore() end
            scheduleSave()
        end,
    })

    -- ---------- Performance ----------
    createSection(perfPage, "Graphics")
    createToggle(perfPage, {
        key = "optimizer", name = "Graphics & Animation Optimizer",
        desc = "Less effects, flat materials, cheaper meshes",
        tip = "Disables particles/trails/beams/post effects, flattens materials, hides decals, turns off light shadows, lowers mesh detail and terrain water/grass.",
        accent = Theme.Accent2,
        callback = featureCallback("FPS Optimizer", Features.optimizer),
    })
    createToggle(perfPage, {
        key = "noFog", name = "Remove Fog",
        desc = "Pushes fog out to infinity • re-asserted every frame",
        tip = "FogStart/FogEnd huge, every Atmosphere under Lighting zeroed (density, haze, glare, color, decay), re-applied every frame instead of every half second so a scripted darkness event like Danger Level 6 / Deep Sea can't win in between checks. Originals restored when off.",
        accent = Theme.Accent,
        callback = featureCallback("Remove Fog", Features.noFog),
    })
    createToggle(perfPage, {
        key = "fullBright", name = "Full Bright Mode",
        desc = "Pure white ambient light • re-asserted every frame",
        tip = "Forces Ambient/OutdoorAmbient to white, raises brightness, sets a daytime ClockTime (unless you've set Time of Day yourself), and neutralizes any ColorCorrectionEffect under Lighting. Re-applied every frame for the same reason as Remove Fog above. Good for Sea Beast hunting at Danger Level 6, where the screen can otherwise go mostly black.",
        accent = Theme.Accent2,
        callback = featureCallback("Full Bright", Features.fullBright),
    })
    Perf.notify = function(msg) Toast.show(msg, Theme.Red, 3) end
    createSection(perfPage, "World")
    createSlider(perfPage, {
        key = "camFov", name = "Camera FOV", desc = "0 = game default • 70 - 130",
        tip = "Wider field of view sees more around you.",
        min = 0, max = 130, value = Cfg.camFov, accent = Theme.Accent2,
        onChange = function(v) Cfg.camFov = v; Env.setFov(v); scheduleSave() end,
    })
    createSlider(perfPage, {
        key = "gravity", name = "Gravity", desc = "0 = game default • 1 - 400",
        tip = "Lower gravity for floaty movement, higher to slam down.",
        min = 0, max = 400, value = Cfg.gravity, accent = Theme.Accent,
        onChange = function(v) Cfg.gravity = v; Env.setGravity(v); scheduleSave() end,
    })

    local Guard = { acc = 0, frames = 0, low = 0, ok = 0, engaged = false }
    Loop.register("Performance Guard", function(dt)
        if dt > 0.5 then Guard.acc, Guard.frames = 0, 0 return end
        Guard.acc += dt
        Guard.frames += 1
        if Guard.acc < 1 then return end
        local fps = Guard.frames / Guard.acc
        Guard.acc, Guard.frames = 0, 0
        if not Cfg.perfGuard then Guard.low, Guard.ok, Guard.engaged = 0, 0, false return end
        local thr = Cfg.guardFps or 30
        if Guard.engaged and not Cfg.optimizer then Guard.engaged = false end
        if not Guard.engaged then
            Guard.ok = 0
            if fps < thr then Guard.low += 1 else Guard.low = 0 end
            if Guard.low >= 5 then
                Guard.low = 0
                if not Cfg.optimizer then
                    Guard.engaged = true
                    UI.toggles.optimizer.Set(true, false)
                    Toast.show("Performance Guard: FPS stayed under " .. thr .. ", optimizer turned on", Theme.Accent, 4)
                end
            end
        else
            Guard.low = 0
            if fps > thr + 15 then Guard.ok += 1 else Guard.ok = 0 end
            if Guard.ok >= 20 then
                Guard.ok, Guard.engaged = 0, false
                UI.toggles.optimizer.Set(false, false)
                Toast.show("Performance Guard: FPS recovered, optimizer turned off", Theme.Accent, 4)
            end
        end
    end, { keep = true })

    local scaleToken = 0
    local function applyUiScale()
        scaleToken += 1
        local tok = scaleToken
        task.delay(0.35, function()
            if tok ~= scaleToken or not (Main and Main.Parent) then return end
            TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Scale = userScale() }):Play()
        end)
    end

    local RESERVED = { W = true, A = true, S = true, D = true, E = true, Q = true,
        Space = true, LeftShift = true, Return = true, Tab = true }
    local NON_TYPING = { RightControl = true, LeftControl = true, RightShift = true, Insert = true,
        Home = true, End = true, Delete = true, PageUp = true, PageDown = true,
        LeftAlt = true, RightAlt = true }
    local Rebind = { action = nil, token = 0, refreshers = {} }

    function Rebind.codeOf(action)
        local ok, kc = pcall(function() return Enum.KeyCode[Cfg.keys[action]] end)
        if ok and kc then return kc end
        return Enum.KeyCode[DEFAULT_KEYS[action]]
    end
    function Rebind.safeWhileTyping(code)
        return NON_TYPING[code.Name] == true or string.match(code.Name, "^F%d+$") ~= nil
    end
    function Rebind.refresh()
        for _, fn in ipairs(Rebind.refreshers) do pcall(fn) end
    end
    function Rebind.cancel()
        Rebind.action = nil
        Rebind.token += 1
        Rebind.refresh()
    end
    function Rebind.begin(action)
        Rebind.action = action
        Rebind.token += 1
        local tok = Rebind.token
        Rebind.refresh()
        task.delay(6, function()
            if Rebind.action == action and Rebind.token == tok then Rebind.cancel() end
        end)
    end
    function Rebind.capture(code)
        local action = Rebind.action
        if code == Enum.KeyCode.Escape then
            Rebind.cancel()
            Toast.show("Rebind cancelled", Theme.Off, 1.5)
            return
        end
        if code == Enum.KeyCode.Unknown then return end
        if RESERVED[code.Name] then
            Toast.show(code.Name .. " is reserved (flight / typing)", Theme.Red, 2.5)
            return
        end
        for other, name in pairs(Cfg.keys) do
            if other ~= action and name == code.Name then
                Toast.show(code.Name .. " is already used by another action", Theme.Red, 2.5)
                return
            end
        end
        Cfg.keys[action] = code.Name
        Rebind.action = nil
        Rebind.token += 1
        Rebind.refresh()
        scheduleSave()
        Toast.show("Key set to " .. code.Name, Theme.Accent2, 2)
    end

    local function createKeybindRow(page, spec)
        local card, cardStroke = createCard(page, "Key" .. spec.id, 60, Theme.Accent)
        card:SetAttribute("search", string.lower("keybind hotkey key " .. spec.name .. " " .. spec.desc))
        cardLabels(card, spec.name, spec.desc, 172)
        local btn = create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
            Size = UDim2.fromOffset(130, 32), BackgroundColor3 = Theme.Bg,
            Text = "", TextSize = 13, AutoButtonColor = false, ZIndex = 5,
        }, card)
        addCorner(btn, 9)
        local bStroke = addStroke(btn, Theme.Hairline, 1, 0.5)
        local function refresh()
            if Rebind.action == spec.id then
                btn.Text = "Press a key..."
                btn.TextColor3 = Theme.Accent2
                bStroke.Color = Theme.Accent2
            else
                btn.Text = Cfg.keys[spec.id] or DEFAULT_KEYS[spec.id]
                btn.TextColor3 = Theme.Text
                bStroke.Color = Theme.Hairline
            end
        end
        table.insert(Rebind.refreshers, refresh)
        refresh()
        track(btn.MouseButton1Click:Connect(function()
            ripple(card, Theme.Accent)
            if Rebind.action == spec.id then Rebind.cancel() else Rebind.begin(spec.id) end
        end))
        addHoverFX(card, cardStroke)
        Tooltip.attach(card, "Click, then press the new key. Esc cancels.")
    end

    local function profileSummary(pr)
        if not pr then return "Empty slot" end
        local n = 0
        for _, k in ipairs(PROFILE_TOGGLES) do if pr[k] then n += 1 end end
        return "Speed " .. tostring(pr.speed) .. " • Fly " .. tostring(pr.flySpeed)
            .. " • " .. n .. (n == 1 and " toggle" or " toggles") .. " on"
    end

    local ProfileApi = { descs = {} }
    function ProfileApi.save(i)
        local key = tostring(i)
        local snap = { speed = Cfg.speed, flySpeed = Cfg.flySpeed }
        for _, k in ipairs(PROFILE_TOGGLES) do
            snap[k] = UI.toggles[k] and UI.toggles[k].Get() == true
        end
        Cfg.profiles[key] = snap
        if ProfileApi.descs[key] then ProfileApi.descs[key].Text = profileSummary(snap) end
        scheduleSave()
        Toast.show("Profile " .. i .. " saved", Theme.Accent2)
    end
    function ProfileApi.load(i)
        local pr = Cfg.profiles[tostring(i)]
        if not pr then
            Toast.show("Profile " .. i .. " is empty", Theme.Red)
            return false
        end
        pcall(function() UI.sliders.speed.Set(pr.speed) end)
        pcall(function() UI.sliders.flySpeed.Set(pr.flySpeed) end)
        for _, k in ipairs(PROFILE_TOGGLES) do
            pcall(function() UI.toggles[k].Set(pr[k] == true, true) end)
        end
        Toast.show("Profile " .. i .. " loaded", Theme.Accent2)
        return true
    end

    local function createProfileCard(page, i)
        local key = tostring(i)
        local card, cardStroke = createCard(page, "Profile" .. i, 60, Theme.Accent)
        card:SetAttribute("search", string.lower("profile preset slot " .. i .. " save load"))
        local desc = cardLabels(card, "Profile " .. i, profileSummary(Cfg.profiles[key]), 172)

        local function miniBtn(text, xOff, color)
            local b = create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0),
                Size = UDim2.fromOffset(68, 30), BackgroundColor3 = Theme.Bg,
                Text = text, TextSize = 13, AutoButtonColor = false, ZIndex = 5,
            }, card)
            addCorner(b, 8)
            addStroke(b, color, 1, 0.35)
            track(b.MouseEnter:Connect(function()
                TweenService:Create(b, HOVER_INFO, { BackgroundColor3 = Theme.Surface2 }):Play()
            end))
            track(b.MouseLeave:Connect(function()
                TweenService:Create(b, HOVER_INFO, { BackgroundColor3 = Theme.Bg }):Play()
            end))
            return b
        end
        local saveB = miniBtn("Save", -86, Theme.Accent)
        local loadB = miniBtn("Load", -12, Theme.Accent2)

        ProfileApi.descs[key] = desc
        track(saveB.MouseButton1Click:Connect(function()
            ripple(card, Theme.Accent); Sfx.play("click"); ProfileApi.save(i)
        end))
        track(loadB.MouseButton1Click:Connect(function()
            ripple(card, Theme.Accent2); Sfx.play("click"); ProfileApi.load(i)
        end))
        addHoverFX(card, cardStroke)
    end

    -- ---------- Stats HUD ----------
    local HUD = { frame = nil }
    local HUD_NAMES = { fly = "Fly", godMode = "God", invisible = "Invis", esp = "ESP",
        aura = "Aura", optimizer = "Opt", noFog = "NoFog", fullBright = "Bright",
        noclip = "Clip", antiAfk = "AFK", espUsername = "User", aimLock = "Aim",
        aimHead = "Head", aimNpc = "NPC", aimFire = "Fire", netSleep = "Sleep",
        speedLegacy = "Legacy", smartHop = "Smart", auraPlayers = "AuraP", fallRescue = "Rescue",
        teamCheck = "Team", fovCircle = "FOV", hitbox = "Hitbox", autoClick = "Click",
        aimPredict = "Lead", freecam = "Cam", autoJump = "Jump", antiFling = "Fling",
        espBox = "Box", mm2Roles = "Roles", mm2Notify = "Alerts", mm2Coins = "Coins",
        mm2GunRadar = "Gun", aimWallCheck = "Wall", aimPerfect = "Perfect", waterWalk = "Water", seaBeast = "Beast", autoChest = "Chest", dangerGuard = "Guard" }

    local function getPing()
        local ok, v = pcall(function()
            return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and type(v) == "number" then return math.floor(v + 0.5) end
        local ok2, p = pcall(function() return LocalPlayer:GetNetworkPing() * 2000 end)
        if ok2 and type(p) == "number" then return math.floor(p + 0.5) end
        return 0
    end

    do
        local f = create("Frame", {
            Name = "StatsHUD", Position = UDim2.new(0, 14, 0, 14), Size = UDim2.fromOffset(176, 66),
            BackgroundColor3 = Theme.Bg, BackgroundTransparency = 0.08, BorderSizePixel = 0,
            Active = true, Visible = false, ZIndex = 60,
        }, ScreenGui)
        addCorner(f, 33)
        local rim = addStroke(f, Theme.White, 2.5, 0)
        table.insert(animatedGradients, create("UIGradient", { Color = neonGradient() }, rim))
        makeDraggable(f, f, nil, nil, true)
        HUD.frame = f

        local function text(x, y, w, h, size, color)
            local l = create("TextLabel", {
                Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1,
                Text = "", TextSize = size, Font = Enum.Font.GothamBlack, TextColor3 = color,
                TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 63,
            }, f)
            l:SetAttribute("NoFont", true); l:SetAttribute("NoBoost", true)
            return l
        end
        local function dot(w, h, z)
            return create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(w, h),
                BackgroundColor3 = Theme.Accent2, BorderSizePixel = 0, ZIndex = z }, f)
        end
        local ticks = {}
        for i = 1, 30 do
            local a = (i - 1) / 30 * math.pi * 2 - math.pi / 2
            local tk = dot(7, 2, 62)
            tk.Position = UDim2.fromOffset(33 + math.cos(a) * 25, 33 + math.sin(a) * 25)
            tk.Rotation = math.deg(a)
            ticks[i] = tk
        end
        local comet = dot(6, 6, 63)
        addCorner(comet, 3)
        local fpsLbl = text(13, 19, 40, 20, 18, Theme.White)
        text(13, 37, 40, 10, 8, Theme.Accent2).Text = "FPS"
        local pingLbl = text(68, 11, 96, 24, 20, Theme.White)
        local infoLbl = text(68, 37, 96, 16, 11, Theme.Accent2)

        local acc, frames, startT, spin, shown, goal = 0, 0, os.clock(), 0, 0, 0
        Loop.register("Stats HUD", function(dt)
            acc += dt
            frames += 1
            spin += dt
            shown += (goal - shown) * math.min(dt * 8, 1)
            local lit = math.floor(shown * 30 + 0.5)
            for i, tk in ipairs(ticks) do
                tk.BackgroundTransparency = i <= lit and 0 or 0.82
                tk.BackgroundColor3 = goal >= 0.8 and Theme.Accent2 or (goal >= 0.5 and Theme.Amber or Theme.Red)
            end
            local a = spin * 4
            comet.Position = UDim2.fromOffset(33 + math.cos(a) * 31, 33 + math.sin(a) * 31)
            if acc >= 0.25 then
                local fps = frames / acc
                acc, frames = 0, 0
                goal = math.clamp(fps / 60, 0, 1)
                fpsLbl.Text = tostring(math.floor(fps + 0.5))
                pingLbl.Text = getPing() .. " ms"
                local up = math.floor(os.clock() - startT)
                infoLbl.Text = string.format("%d PLR  %02d:%02d", #Players:GetPlayers(), math.floor(up / 60), up % 60)
            end
        end, { feature = "hud" })
    end

    -- ======================= TOOLS TAB =======================
    createSection(toolsPage, "Monitoring")
    createToggle(toolsPage, {
        key = "hud", name = "Stats HUD", desc = "Gauge capsule: FPS • ping • players • time",
        tip = "Small draggable overlay with live FPS, ping, your position, session time and which toggles are on.",
        accent = Theme.Accent,
        callback = function(on)
            Cfg.hud = on and true or false
            if HUD.frame then HUD.frame.Visible = Cfg.hud end
            scheduleSave()
        end,
    })

    createSection(toolsPage, "Automation")
    createToggle(toolsPage, {
        key = "autoClick", name = "Auto Clicker",
        desc = "Auto-activates your equipped tool",
        tip = "Fires your tool at the set CPS while enabled. Great for farming clicks and m1 games.",
        accent = Theme.Accent2,
        callback = featureCallback("Auto Clicker", Features.autoClick),
    })
    createSlider(toolsPage, {
        key = "autoClickCps", name = "Auto Clicker CPS", desc = "Clicks per second • 1 - 60",
        tip = "How many tool activations per second.",
        min = 1, max = 60, value = Cfg.autoClickCps, accent = Theme.Accent2,
        onChange = function(v) Cfg.autoClickCps = v; scheduleSave() end,
    })
    createToggle(toolsPage, {
        key = "antiAfk", name = "Anti-AFK",
        desc = "Dodges the 20-minute idle kick",
        tip = "Every ~4 minutes sends a harmless right-click and a microscopic camera nudge.",
        accent = Theme.Accent2,
        callback = featureCallback("Anti-AFK", Features.antiAfk),
    })

    createSection(toolsPage, "Players")
    local PlayerList = { card = nil, list = nil, spectating = nil, refreshAt = 0 }

    local plCard = createCard(toolsPage, "PlayerList", 240, Theme.Accent)
    plCard:SetAttribute("search", "player list goto teleport spectate follow names")
    cardLabels(plCard, "Player List", "Go = teleport to player • Spec = follow with camera")
    PlayerList.card = plCard
    local plList = create("ScrollingFrame", {
        Position = UDim2.new(0, 12, 0, 58), Size = UDim2.new(1, -24, 1, -70),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Hairline, CanvasSize = UDim2.new(), ZIndex = 4,
    }, plCard)
    local plLayout = create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, plList)
    track(plLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        plList.CanvasSize = UDim2.new(0, 0, 0, plLayout.AbsoluteContentSize.Y + 4)
    end))
    UI.attachScroll(plList)
    PlayerList.list = plList

    local function spectate(plr)
        local cam = workspace.CurrentCamera
        if not cam then return end
        if PlayerList.spectating == plr then
            PlayerList.spectating = nil
            local _, hum = getCharacterParts()
            if hum then cam.CameraSubject = hum end
            Toast.show("Spectate off", Theme.Off, 1.5)
            return
        end
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then Toast.show("Player has no character", Theme.Red, 1.8) return end
        PlayerList.spectating = plr
        cam.CameraSubject = hum
        Toast.show("Spectating " .. plr.DisplayName, Theme.Accent2, 1.8)
    end

    local function gotoPlayer(plr)
        local _, _, myHrp = getCharacterParts()
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not (myHrp and hrp) then Toast.show("Can't teleport right now", Theme.Red, 1.8) return end
        myHrp.CFrame = hrp.CFrame * CFrame.new(0, 2.4, 3.6)
        myHrp.AssemblyLinearVelocity = Vector3.zero
        Speed.lastSafe = myHrp.Position
    end

    local function refreshPlayerList()
        if not plList.Parent then return end
        for _, c in ipairs(plList:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        local _, _, myHrp = getCharacterParts()
        local others = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then table.insert(others, plr) end
        end
        table.sort(others, function(a, b) return a.Name < b.Name end)
        if #others == 0 then
            create("TextLabel", {
                Size = UDim2.new(1, -6, 0, 24), BackgroundTransparency = 1,
                Text = "No other players.", TextSize = 12, TextColor3 = Theme.TextDim,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, plList)
            return
        end
        for i, plr in ipairs(others) do
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local dist = (myHrp and hrp) and math.floor((hrp.Position - myHrp.Position).Magnitude) or 0
            local row = create("TextButton", {
                LayoutOrder = i, Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = Theme.Bg,
                Text = "", AutoButtonColor = false, ZIndex = 5,
            }, plList)
            addCorner(row, 7)
            local friendly = Cfg.teamCheck and LocalPlayer.Team and plr.Team and LocalPlayer.Team == plr.Team
            local role = GameMode.armed and GameMode.roles[plr]
            local tag = role and ("  [" .. string.upper(role) .. "]") or ""
            create("TextLabel", {
                Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -150, 1, 0),
                BackgroundTransparency = 1, Text = plr.DisplayName .. "  (" .. dist .. "m)" .. tag,
                TextSize = 12, TextColor3 = friendly and Theme.Green or Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6,
            }, row)
            local function rowBtn(text, xOff, color, fn)
                local b = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0),
                    Size = UDim2.fromOffset(52, 22), BackgroundColor3 = Theme.Surface,
                    Text = text, TextSize = 11, AutoButtonColor = false, ZIndex = 6,
                }, row)
                addCorner(b, 6)
                addStroke(b, color, 1, 0.4)
                track(b.MouseButton1Click:Connect(function() Sfx.play("click"); guard("PlayerList " .. text, nil, fn) end))
            end
            rowBtn("Spec", -9, Theme.Accent2, function() spectate(plr) end)
            rowBtn("Go", -65, Theme.Accent, function() gotoPlayer(plr) end)
        end
    end
    PlayerList.refresh = refreshPlayerList

    Loop.register("Player List", function()
        refreshPlayerList()
    end, { interval = 1.2, keep = true })
    refreshPlayerList()

    createSection(toolsPage, "Profiles")
    for i = 1, 3 do createProfileCard(toolsPage, i) end

    createSection(toolsPage, "Waypoints")
    local Waypoints = { refreshers = {} }
    function Waypoints.go(i)
        local w = Cfg.waypoints[tostring(i)]
        if not w then
            Toast.show("Waypoint " .. tostring(i) .. " is empty", Theme.Red)
            return false
        end
        local _, _, hrp = getCharacterParts()
        if not hrp then return false end
        hrp.CFrame = CFrame.new(table.unpack(w.cf)) + Vector3.new(0, 3, 0)
        hrp.AssemblyLinearVelocity = Vector3.zero
        Speed.lastSafe = hrp.Position
        Toast.show("Teleported to " .. w.name, Theme.Accent2, 1.8)
        return true
    end
    function Waypoints.set(i)
        local _, _, hrp = getCharacterParts()
        if not hrp then return false end
        local key = tostring(i)
        local old = Cfg.waypoints[key]
        Cfg.waypoints[key] = { name = old and old.name or ("Slot " .. i), cf = { hrp.CFrame:GetComponents() } }
        scheduleSave()
        for _, fn in ipairs(Waypoints.refreshers) do pcall(fn) end
        Toast.show("Saved " .. Cfg.waypoints[key].name, Theme.Accent2, 1.8)
        return true
    end
    function Waypoints.delete(i)
        Cfg.waypoints[tostring(i)] = nil
        scheduleSave()
        for _, fn in ipairs(Waypoints.refreshers) do pcall(fn) end
        Toast.show("Cleared slot " .. i, Theme.Off, 1.5)
    end

    for i = 1, WAYPOINT_SLOTS do
        local card, cardStroke = createCard(toolsPage, "Waypoint" .. i, 60, Theme.Accent)
        card:SetAttribute("search", "waypoint teleport position slot save " .. i)
        card:SetAttribute("desc", "Waypoint slot " .. i)
        local title = create("TextBox", {
            Position = UDim2.new(0, 14, 0, 9), Size = UDim2.new(1, -180, 0, 22),
            BackgroundTransparency = 1, Text = "", TextSize = 15, ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            PlaceholderText = "Slot " .. i, PlaceholderColor3 = Theme.TextFaint,
        }, card)
        local desc = create("TextLabel", {
            Position = UDim2.new(0, 14, 0, 32), Size = UDim2.new(1, -180, 0, 18),
            BackgroundTransparency = 1, Text = "", TextSize = 13, TextColor3 = Theme.TextDim,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, card)
        local function refresh()
            local w = Cfg.waypoints[tostring(i)]
            if w then
                title.Text = w.name
                desc.Text = string.format("%d, %d, %d", math.floor(w.cf[1]), math.floor(w.cf[2]), math.floor(w.cf[3]))
            else
                title.Text = ""
                desc.Text = "Empty • press Set to store your position"
            end
        end
        table.insert(Waypoints.refreshers, refresh)
        refresh()
        track(title.FocusLost:Connect(function()
            local w = Cfg.waypoints[tostring(i)]
            if not w then title.Text = "" return end
            local txt = string.gsub(title.Text, "^%s+", "")
            txt = string.sub(txt, 1, 18)
            if txt == "" then txt = "Slot " .. i end
            w.name = txt
            title.Text = txt
            scheduleSave()
        end))
        local function wpBtn(text, xOff, color, fn)
            local b = create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0),
                Size = UDim2.fromOffset(48, 30), BackgroundColor3 = Theme.Bg,
                Text = text, TextSize = 13, AutoButtonColor = false, ZIndex = 5,
            }, card)
            b:SetAttribute("NoBoost", true)
            addCorner(b, 8)
            addStroke(b, color, 1, 0.35)
            track(b.MouseEnter:Connect(function()
                Sfx.play("hover")
                TweenService:Create(b, HOVER_INFO, { BackgroundColor3 = Theme.Surface2 }):Play()
            end))
            track(b.MouseLeave:Connect(function()
                TweenService:Create(b, HOVER_INFO, { BackgroundColor3 = Theme.Bg }):Play()
            end))
            track(b.MouseButton1Click:Connect(function()
                ripple(card, color); Sfx.play("click"); guard("Waypoint " .. text, nil, fn)
            end))
        end
        wpBtn("Del", -14, Theme.Red, function() Waypoints.delete(i) end)
        wpBtn("Go", -66, Theme.Accent2, function() Waypoints.go(i) end)
        wpBtn("Set", -118, Theme.Accent, function() Waypoints.set(i) end)
        addHoverFX(card, cardStroke)
        Tooltip.attach(card, "Set stores your current position. Go teleports you there. Click the name to rename it. Del clears the slot.")
    end

    -- ---------- Servers ----------
    createSection(toolsPage, "Servers")
    local TeleportService = game:GetService("TeleportService")
    local Hop = { busy = false, list = nil, idx = 0, pending = nil, fails = 0, mode = nil }

    local function httpGet(url)
        local body
        local reqFn = (syn and syn.request) or (http and http.request) or http_request or request
            or (fluxus and fluxus.request)
        if reqFn then
            local ok, res = pcall(reqFn, { Url = url, Method = "GET" })
            if ok and type(res) == "table" and type(res.Body) == "string" then body = res.Body end
        end
        if not body then
            local ok, res = pcall(function() return game:HttpGet(url) end)
            if ok and type(res) == "string" then body = res end
        end
        return body
    end

    function Hop.fetch(sortOrder, maxPages)
        sortOrder = (sortOrder == "Desc") and "Desc" or "Asc"
        maxPages = math.clamp(math.floor(tonumber(maxPages) or 5), 1, 10)
        local servers, cursor = {}, nil
        for _ = 1, maxPages do
            local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&excludeFullGames=true&limit=100", game.PlaceId, sortOrder)
            if cursor then url = url .. "&cursor=" .. cursor end
            local body = httpGet(url)
            if not body then return servers, (#servers == 0) and "no http" or nil end
            local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
            if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
                return servers, (#servers == 0) and "rate limited or blocked" or nil
            end
            for _, sv in ipairs(data.data) do table.insert(servers, sv) end
            cursor = data.nextPageCursor
            if not cursor then break end
            task.wait(0.6)
        end
        return servers, nil
    end

    -- persistent "sweaty" server list (survives teleports)
    local function isBadServer(id)
        for _, b in ipairs(Cfg.hopBad or {}) do
            if b == id then return true end
        end
        return false
    end
    local function markBadServer(id)
        if type(id) ~= "string" or id == "" then return end
        Cfg.hopBad = Cfg.hopBad or {}
        if not isBadServer(id) then
            table.insert(Cfg.hopBad, id)
            while #Cfg.hopBad > 60 do table.remove(Cfg.hopBad, 1) end
        end
    end

    local function hopScore(sv, limit)
        local playing = tonumber(sv.playing) or 0
        local maxP = math.max(tonumber(sv.maxPlayers) or 1, 1)
        local fill = playing / maxP
        local popScore = 1 - math.clamp(playing / math.max(limit, 1), 0, 1)
        local fillScore = 1 - math.clamp(fill, 0, 1)
        local freshBonus = (playing <= 4) and 1 or 0
        local soloBonus = (playing <= 2) and 0.6 or 0
        local fpsScore = 0.5
        if type(sv.fps) == "number" and sv.fps > 0 then
            fpsScore = math.clamp(sv.fps / 60, 0, 1)
        end
        local pingScore = 0.5
        if type(sv.ping) == "number" and sv.ping > 0 then
            pingScore = 1 - math.clamp(sv.ping / 200, 0, 1)
        end
        return popScore * 0.34 + fillScore * 0.18 + freshBonus * 0.20 + soloBonus * 0.14
            + fpsScore * 0.08 + pingScore * 0.06
    end

    -- ---------- NOOB DETECTION (post-join, uses real account ages) ----------
    local function serverNoobStats()
        local sum, noobs, count = 0, 0, 0
        local limit = Cfg.noobMaxAge or 250
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local age = tonumber(plr.AccountAge) or 0
                sum += age
                count += 1
                if age <= limit then noobs += 1 end
            end
        end
        if count == 0 then return { count = 0, avg = 0, ratio = 1, noobs = 0 } end
        return { count = count, avg = sum / count, ratio = noobs / count, noobs = noobs }
    end

    local function isNoobServer(stats)
        if stats.count == 0 then return true end
        local limit = Cfg.noobMaxAge or 250
        local ratio = (Cfg.noobRatio or 60) / 100
        if stats.count <= 2 then
            return stats.ratio >= 0.5 or stats.avg <= limit * 2
        end
        return stats.avg <= limit or stats.ratio >= ratio
    end

    local function tryNext()
        if not Hop.list then Hop.busy = false return end
        Hop.idx += 1
        Cfg.hopTries = (Cfg.hopTries or 0) + 1
        local sv = Hop.list[Hop.idx]
        if not sv then
            Hop.busy, Hop.pending, Hop.list = false, nil, nil
            Toast.show("No more candidate servers. Press the hunt button again.", Theme.Red, 4)
            return
        end
        Hop.pending = sv.id
        Cfg.hopPending = true
        pcall(saveConfig)
        Toast.show("Hopping to " .. tostring(sv.playing) .. "/" .. tostring(sv.maxPlayers) .. " server...", Theme.Accent2, 3)
        local ok = pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, sv.id, LocalPlayer)
        end)
        if not ok then
            if Hop.mode ~= "most" then markBadServer(sv.id) end
            Hop.fails = (Hop.fails or 0) + 1
            if Hop.fails >= 5 then
                Hop.busy, Hop.list = false, nil
                Toast.show("Teleport kept failing.", Theme.Red, 3.5)
                return
            end
            tryNext()
        end
    end

    track(TeleportService.TeleportInitFailed:Connect(function(player)
        if player == LocalPlayer and Hop.pending then
            if Hop.mode ~= "most" then markBadServer(Hop.pending) end
            Hop.pending = nil
            task.delay(0.5, tryNext)
        end
    end))

    local function startHop(mode)
        if Hop.busy then return end
        if game.PrivateServerId ~= "" then
            Toast.show("This is a private server. Public server list doesn't apply.", Theme.Red, 3.5)
            return
        end
        if mode == "noob" then Cfg.hopVerify = true end
        Hop.busy, Hop.fails, Hop.mode = true, 0, mode
        Toast.show(mode == "noob" and "Scanning for noob servers..."
            or (mode == "most" and "Searching for your target player count..." or "Searching servers..."), Theme.Accent, 2)
        task.spawn(function()
            local servers, err
            if mode == "most" then
                servers, err = Hop.fetch("Desc", 10)
            elseif mode == "low" then
                servers, err = Hop.fetch("Asc", 4)
            else
                servers, err = Hop.fetch()
            end
            local pool = {}
            for _, sv in ipairs(servers) do
                if type(sv.id) == "string" and sv.id ~= game.JobId and not isBadServer(sv.id)
                    and type(sv.playing) == "number" and type(sv.maxPlayers) == "number"
                    and sv.playing >= 1 and sv.playing < sv.maxPlayers then
                    table.insert(pool, sv)
                end
            end
            if #pool == 0 then
                Hop.busy = false
                Toast.show(err and ("Server search failed: " .. err) or "No other open servers found.", Theme.Red, 3.5)
                return
            end
            local list = {}
            if mode == "low" then
                -- truly lowest population, no limit: fewest players first, ties broken by fps/ping
                local ranked = {}
                for _, sv in ipairs(pool) do
                    table.insert(ranked, { sv = sv, tie = hopScore(sv, 1) + math.random() * 0.05 })
                end
                table.sort(ranked, function(a, b)
                    if a.sv.playing ~= b.sv.playing then return a.sv.playing < b.sv.playing end
                    return a.tie > b.tie
                end)
                for _, e in ipairs(ranked) do table.insert(list, e.sv) end
                Toast.show(string.format("Lowest-pop server: %d/%d players",
                    ranked[1].sv.playing, ranked[1].sv.maxPlayers), Theme.Accent, 3)
            elseif mode == "most" then
                -- fullest joinable server: fewest free slots first (1 free = best), ties by ping
                local ranked = {}
                for _, sv in ipairs(pool) do
                    local pingPenalty = (type(sv.ping) == "number" and sv.ping > 0) and math.clamp(sv.ping / 1000, 0, 0.5) or 0.25
                    table.insert(ranked, { sv = sv, tie = pingPenalty + math.random() * 0.05 })
                end
                local target = math.floor(tonumber(Cfg.mostTarget) or 12)
                table.sort(ranked, function(a, b)
                    local da, db = math.abs(a.sv.playing - target), math.abs(b.sv.playing - target)
                    if da ~= db then return da < db end
                    return a.tie < b.tie
                end)
                for _, e in ipairs(ranked) do table.insert(list, e.sv) end
                local top = ranked[1].sv
                Toast.show(string.format("Target %d players -> best match: %d/%d players",
                    target, top.playing, top.maxPlayers), Theme.Accent, 3)
            elseif mode == "noob" then
                local limit = Cfg.hopMax or 8
                local under = {}
                for _, sv in ipairs(pool) do
                    if sv.playing <= limit then table.insert(under, sv) end
                end
                if #under == 0 then
                    Hop.busy = false
                    Toast.show("No server with " .. limit .. " or fewer players. Lowest is "
                        .. pool[1].playing .. " - raise the limit.", Theme.Red, 4.5)
                    return
                end
                if Cfg.smartHop then
                    local scored = {}
                    for _, sv in ipairs(under) do
                        table.insert(scored, { sv = sv, score = hopScore(sv, limit) + math.random() * 0.06 })
                    end
                    table.sort(scored, function(a, b) return a.score > b.score end)
                    for _, e in ipairs(scored) do table.insert(list, e.sv) end
                    if mode == "noob" then
                        local top = scored[1]
                        Toast.show(string.format("Best low-pop lobby: %d/%d players (fresh score %.0f%%)",
                            top.sv.playing, top.sv.maxPlayers, top.score * 100), Theme.Accent, 3.5)
                    end
                else
                    list = under
                    for i = #list, 2, -1 do
                        local j = math.random(1, i)
                        list[i], list[j] = list[j], list[i]
                    end
                end
            else
                list = pool
                for i = #list, 2, -1 do
                    local j = math.random(1, i)
                    list[i], list[j] = list[j], list[i]
                end
            end
            Hop.list, Hop.idx = list, 0
            tryNext()
        end)
    end

    -- called on every fresh script run after a hop: verifies the lobby is actually a noob lobby
    local function resumeHopIfPending()
        if not Cfg.hopPending then return end
        Cfg.hopPending = false
        local verify = Cfg.hopVerify
        Cfg.hopVerify = false
        local stats = serverNoobStats()
        local verdict = (stats.count == 0)
            and "empty lobby"
            or ("avg account age " .. math.floor(stats.avg) .. "d, " .. stats.noobs .. "/" .. stats.count .. " noobs")
        if not verify then
            scheduleSave()
            Toast.show("Joined server (" .. verdict .. ")", Theme.Accent2, 3)
            return
        end
        if isNoobServer(stats) then
            Cfg.hopBad, Cfg.hopTries = {}, 0
            scheduleSave()
            Toast.show("NOOB SERVER FOUND: " .. verdict .. ". Happy farming!", Theme.Green, 6)
            return
        end
        markBadServer(game.JobId)
        local tries = Cfg.hopTries or 0
        if tries >= (Cfg.hopMaxTries or 12) then
            Cfg.hopTries = 0
            scheduleSave()
            Toast.show("Stopped after " .. tries .. " hops. This server: " .. verdict, Theme.Amber, 6)
            return
        end
        scheduleSave()
        Toast.show("Too sweaty (" .. verdict .. "). Hunting again...", Theme.Red, 4)
        task.delay(2.5, function()
            if Runtime.alive and not Hop.busy then
                guard("Noob sniper", nil, startHop, "noob")
            end
        end)
    end

    local serverCard = createCard(toolsPage, "ServerInfo", 60, Theme.Off)
    serverCard:SetAttribute("search", "server players count current low population hop join noob account age")
    local serverDesc = cardLabels(serverCard, "Current Server", "...")
    local function refreshServerInfo()
        local n = #Players:GetPlayers()
        local mx = Players.MaxPlayers
        local stats = serverNoobStats()
        local extra = ""
        if stats.count > 0 then
            extra = "  •  avg age " .. math.floor(stats.avg) .. "d  •  "
                .. stats.noobs .. "/" .. stats.count .. " noobs"
        end
        serverDesc.Text = n .. " / " .. tostring(mx) .. " players" .. extra
    end
    refreshServerInfo()
    task.spawn(function()
        while Runtime.alive and serverCard.Parent do
            task.wait(4)
            pcall(refreshServerInfo)
        end
    end)

    createToggle(toolsPage, {
        key = "smartHop", name = "Smart Matchmaking (Noob Farm)",
        desc = "Rank servers by freshness instead of pure lowest count",
        tip = "Scores every candidate lobby and picks the freshest one: low fill ratio, low population, tiny player clusters, healthy server fps and ping.",
        accent = Theme.Accent2,
        callback = function(on) Cfg.smartHop = on and true or false; scheduleSave() end,
    })
    createInfo(toolsPage,
        "Matchmaking note: the public server list gives id, population, max players, fps and ping - not uptime or account ages. "
        .. "So the NOOB HUNT joins a low-pop lobby first, then reads every player's real AccountAge and re-hops until the lobby is actually full of noobs.", Theme.Off)

    createSlider(toolsPage, {
        key = "hopMax", name = "Low-Pop Limit", desc = "Max players allowed in the server • 1 - 30",
        tip = "Hunt Noob only picks servers with this many players or fewer. Join Low-Pop ignores this and always takes the emptiest server.",
        min = 1, max = 30, value = Cfg.hopMax or 8, accent = Theme.Accent,
        onChange = function(v) Cfg.hopMax = v; scheduleSave() end,
    })
    createSlider(toolsPage, {
        key = "noobMaxAge", name = "Noob Account Age Limit", desc = "Accounts newer than this (days) count as noob • 7 - 3000",
        tip = "A lobby is 'noob' if the average account age is at or below this, OR enough players are under it (see Noob Ratio). Lower = stricter.",
        min = 7, max = 3000, value = Cfg.noobMaxAge or 250, accent = Theme.Green,
        onChange = function(v) Cfg.noobMaxAge = v; scheduleSave() end,
    })
    createSlider(toolsPage, {
        key = "noobRatio", name = "Noob Ratio %", desc = "% of players that must be noob to accept • 10 - 100",
        tip = "If this share of the lobby is under the age limit, the server is accepted even if the average is higher.",
        min = 10, max = 100, value = Cfg.noobRatio or 60, accent = Theme.Green,
        onChange = function(v) Cfg.noobRatio = v; scheduleSave() end,
    })
    createSlider(toolsPage, {
        key = "hopMaxTries", name = "Max Hop Attempts", desc = "Give up after this many hops • 1 - 40",
        tip = "Stops the hunt so it can't loop forever.",
        min = 1, max = 40, value = Cfg.hopMaxTries or 12, accent = Theme.Accent2,
        onChange = function(v) Cfg.hopMaxTries = v; scheduleSave() end,
    })

    createButton(toolsPage, "Hunt Noob Server (Auto)", Theme.Green,
        "Hops through low-pop servers, reads real account ages on arrival, and keeps re-hopping until it lands in a genuine noob lobby.",
        function()
            Cfg.hopBad, Cfg.hopTries = {}, 0
            Cfg.hopVerify = true
            scheduleSave()
            startHop("noob")
        end)
    createButton(toolsPage, "Join Low-Pop Server", Theme.Accent2,
        "Hops to the lowest-population public server available. No player limit; the Low-Pop Limit slider only applies to Hunt Noob.",
        function() startHop("low") end)
    createSlider(toolsPage, {
        key = "mostTarget", name = "Most-Players Target", desc = "Server e koto jon player thakbe • 1 - 30",
        tip = "Join Most-Players Server picks the public server whose player count is closest to this number (never a full server).",
        min = 1, max = 30, value = Cfg.mostTarget or 12, accent = Theme.Amber,
        onChange = function(v) Cfg.mostTarget = v; scheduleSave() end,
    })
    createButton(toolsPage, "Join Most-Players Server", Theme.Amber,
        "Hops to the public server whose player count is closest to the Most-Players Target slider.",
        function() startHop("most") end)
    createButton(toolsPage, "Clear Sweaty Server List", Theme.Off,
        "Forgets the servers that were marked too sweaty so they can be picked again.",
        function()
            Cfg.hopBad, Cfg.hopTries = {}, 0
            scheduleSave()
            Toast.show("Sweaty server list cleared", Theme.Accent2, 2)
        end)

    createSection(toolsPage, "Server Tools")
    local function joinServer(id)
        Hop.pending = id
        pcall(saveConfig)
        Toast.show("Joining server...", Theme.Accent2, 2.5)
        local ok = pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, id, LocalPlayer)
        end)
        if not ok then Toast.show("Teleport failed", Theme.Red, 3) end
    end
    local function rejoin()
        pcall(saveConfig)
        Toast.show("Rejoining...", Theme.Accent, 2.5)
        local ok = false
        if game.PrivateServerId == "" and game.JobId ~= "" then
            ok = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
        end
        if not ok then
            ok = pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
        end
        if not ok then Toast.show("Rejoin failed", Theme.Red, 3) end
    end
    local function copyJobId()
        local ok = pcall(function() setclipboard(game.JobId) end)
        Toast.show(ok and "JobId copied" or "Clipboard unavailable here", ok and Theme.Accent2 or Theme.Red)
    end
    createButton(toolsPage, "Rejoin Current Server", Theme.Accent,
        "Teleports you back into this exact server (or a fresh one if it is private).", rejoin)
    createButton(toolsPage, "Copy JobId", Theme.Accent2,
        "Copies this server's JobId to the clipboard (needs setclipboard).", copyJobId)

    local jobIdCard, jobIdStroke = createCard(toolsPage, "JoinByJobId", 94, Theme.Accent)
    jobIdCard:SetAttribute("search", "join by jobid job id server paste teleport")
    jobIdCard:SetAttribute("desc", "Join by JobId - paste a JobId from this game, then press Join")
    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 22),
        BackgroundTransparency = 1, Text = "Join by JobId", TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, jobIdCard)
    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 29), Size = UDim2.new(1, -28, 0, 18),
        BackgroundTransparency = 1, Text = "Paste a JobId from this game, then press Join",
        TextSize = 12, TextColor3 = Theme.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, jobIdCard)
    local jobIdBox = create("TextBox", {
        Position = UDim2.new(0, 14, 0, 54), Size = UDim2.new(1, -86, 0, 30),
        BackgroundColor3 = Theme.Bg, Text = "", ClearTextOnFocus = false,
        PlaceholderText = "XXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX",
        PlaceholderColor3 = Theme.TextFaint,
        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, jobIdCard)
    addCorner(jobIdBox, 8)
    addStroke(jobIdBox, Theme.Hairline, 1, 0.5)
    create("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }, jobIdBox)
    local joinIdBtn = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 54),
        Size = UDim2.fromOffset(58, 30), BackgroundColor3 = Theme.Bg,
        Text = "Join", TextSize = 13, AutoButtonColor = false, ZIndex = 5,
    }, jobIdCard)
    addCorner(joinIdBtn, 8)
    addStroke(joinIdBtn, Theme.Accent2, 1, 0.3)
    track(joinIdBtn.MouseButton1Click:Connect(function()
        ripple(jobIdCard, Theme.Accent2); Sfx.play("click")
        local id = string.gsub(jobIdBox.Text, "^%s*(.-)%s*$", "%1")
        if id == "" then Toast.show("Enter a JobId first", Theme.Red, 2) return end
        joinServer(id)
    end))
    addHoverFX(jobIdCard, jobIdStroke)

    local ServerBrowser = { busy = false }
    local sbCard = createCard(toolsPage, "ServerBrowser", 250, Theme.Accent)
    sbCard:SetAttribute("search", "server browser list join players count rejoin fresh score")
    sbCard:SetAttribute("desc", "Server Browser - click a server to join it")
    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -120, 0, 22),
        BackgroundTransparency = 1, Text = "Server Browser", TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, sbCard)
    local sbRefresh = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6),
        Size = UDim2.fromOffset(86, 28), BackgroundColor3 = Theme.Bg,
        Text = "Refresh", TextSize = 13, AutoButtonColor = false, ZIndex = 5,
    }, sbCard)
    addCorner(sbRefresh, 8)
    addStroke(sbRefresh, Theme.Accent2, 1, 0.3)
    local sbList = create("ScrollingFrame", {
        Position = UDim2.new(0, 12, 0, 40), Size = UDim2.new(1, -24, 1, -52),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Hairline, CanvasSize = UDim2.new(), ZIndex = 4,
    }, sbCard)
    local sbLayout = create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, sbList)
    track(sbLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        sbList.CanvasSize = UDim2.new(0, 0, 0, sbLayout.AbsoluteContentSize.Y + 4)
    end))
    UI.attachScroll(sbList)
    local sbNote = create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = "Press Refresh to list public servers.",
        TextSize = 12, TextColor3 = Theme.TextDim, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, sbList)
    local function clearRows()
        for _, c in ipairs(sbList:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
    end
    function ServerBrowser.refresh()
        if ServerBrowser.busy then return end
        if game.PrivateServerId ~= "" then
            sbNote.Text = "Private server: public list doesn't apply."
            return
        end
        ServerBrowser.busy = true
        sbNote.Visible = true
        sbNote.Text = "Searching servers..."
        clearRows()
        task.spawn(function()
            local servers, err = Hop.fetch()
            ServerBrowser.busy = false
            if not (sbCard.Parent and Runtime.alive) then return end
            local rows = {}
            for _, sv in ipairs(servers) do
                if type(sv.id) == "string" and type(sv.playing) == "number" and type(sv.maxPlayers) == "number" then
                    table.insert(rows, sv)
                end
            end
            if #rows == 0 then
                sbNote.Text = err and ("Failed: " .. err) or "No servers found."
                return
            end
            if Cfg.smartHop then
                local limit = Cfg.hopMax or 8
                table.sort(rows, function(a, b)
                    local sa = hopScore(a, limit) + (a.playing > limit and -0.3 or 0)
                    local sb2 = hopScore(b, limit) + (b.playing > limit and -0.3 or 0)
                    return sa > sb2
                end)
            else
                table.sort(rows, function(a, b) return a.playing < b.playing end)
            end
            sbNote.Visible = false
            for n = 1, math.min(#rows, 60) do
                local sv = rows[n]
                local here = sv.id == game.JobId
                local bad = isBadServer(sv.id)
                local ping = type(sv.ping) == "number" and (sv.ping .. "ms") or "--"
                local info = string.format("%d / %d players   %s", sv.playing, sv.maxPlayers, ping)
                if Cfg.smartHop then
                    info = string.format("fresh %.0f%%   ", hopScore(sv, Cfg.hopMax or 8) * 100) .. info
                end
                if bad then info = "[sweaty] " .. info end
                local row = create("TextButton", {
                    LayoutOrder = n, Size = UDim2.new(1, -6, 0, 27), BackgroundColor3 = Theme.Bg,
                    Text = string.format("%s%s   %s", here and "* " or "", info, string.sub(sv.id, 1, 6)),
                    TextSize = 12, AutoButtonColor = false, ZIndex = 5,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = here and Theme.Accent2 or Theme.Text,
                }, sbList)
                row:SetAttribute("NoBoost", true)
                create("UIPadding", { PaddingLeft = UDim.new(0, 9) }, row)
                addCorner(row, 7)
                track(row.MouseEnter:Connect(function()
                    Sfx.play("hover")
                    TweenService:Create(row, HOVER_INFO, { BackgroundColor3 = Theme.Surface2 }):Play()
                end))
                track(row.MouseLeave:Connect(function()
                    TweenService:Create(row, HOVER_INFO, { BackgroundColor3 = Theme.Bg }):Play()
                end))
                track(row.MouseButton1Click:Connect(function()
                    Sfx.play("click")
                    if here then Toast.show("You are already in this server", Theme.Off, 2) return end
                    joinServer(sv.id)
                end))
            end
        end)
    end
    track(sbRefresh.MouseButton1Click:Connect(function()
        ripple(sbCard, Theme.Accent2); Sfx.play("click"); guard("Server browser", nil, ServerBrowser.refresh)
    end))

    createSection(toolsPage, "Activity")
    local histCard = createCard(toolsPage, "History", 82, Theme.Off)
    histCard:SetAttribute("search", "notification history log activity toasts")
    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 20),
        BackgroundTransparency = 1, Text = "Notification History", TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, histCard)
    local histBody = create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 34), Size = UDim2.new(1, -28, 1, -42),
        BackgroundTransparency = 1, Text = "", TextSize = 12, TextColor3 = Theme.TextDim,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, histCard)
    local function refreshHistory()
        if not histCard.Parent then return end
        local lines = {}
        for i = 1, math.min(8, #NotifLog.entries) do
            local e = NotifLog.entries[i]
            lines[#lines + 1] = e.t .. "  " .. e.text
        end
        local txt = #lines > 0 and table.concat(lines, "\n") or "Nothing yet. Toggle something and it shows up here."
        histBody.Text = txt
        local w = 400
        local abs = histCard.AbsoluteSize.X
        if abs > 60 then w = math.floor(abs / math.max(scale.Scale, 0.1)) - 32 end
        local _, h = measureText(txt, 12, math.max(w, 160))
        histCard.Size = UDim2.new(1, -10, 0, math.max(62, h + 46))
    end
    table.insert(NotifLog.listeners, refreshHistory)
    refreshHistory()
    createButton(toolsPage, "Clear Notification History", Theme.Off, "Wipes the log above.", function()
        table.clear(NotifLog.entries)
        refreshHistory()
    end)

    -- ======================= GAMES TAB =======================
    local MarketplaceService = game:GetService("MarketplaceService")

    local function fmtAgo(t)
        local d = os.time() - (t or 0)
        if d < 60 then return "just now"
        elseif d < 3600 then return math.floor(d / 60) .. " min ago"
        elseif d < 86400 then return math.floor(d / 3600) .. " h ago" end
        return math.floor(d / 86400) .. " d ago"
    end

    local function joinPlace(placeId, name)
        placeId = tonumber(placeId)
        if not placeId then return end
        if placeId == game.PlaceId then
            Toast.show("You are already in that game", Theme.Off, 2.5)
            return
        end
        pcall(saveConfig)
        Toast.show("Joining " .. tostring(name or placeId) .. "...", Theme.Accent2, 3)
        local ok = pcall(function() TeleportService:Teleport(placeId, LocalPlayer) end)
        if not ok then Toast.show("Couldn't start the teleport", Theme.Red, 3) end
    end

    local function makeList(parent, y)
        local frame = create("ScrollingFrame", {
            Position = UDim2.new(0, 12, 0, y), Size = UDim2.new(1, -24, 1, -(y + 12)),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Hairline, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 4,
        }, parent)
        local layout = create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, frame)
        track(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            frame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)
        end))
        UI.attachScroll(frame)
        return frame
    end
    local function clearList(list)
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
    end
    local function listNote(list, text)
        create("TextLabel", {
            Size = UDim2.new(1, -6, 0, 28), BackgroundTransparency = 1, Text = text,
            TextSize = 13, TextColor3 = Theme.TextDim, TextXAlignment = Enum.TextXAlignment.Left,
        }, list)
    end

    local function makeGameRow(list, order, name, info, placeId)
        local row = create("TextButton", {
            LayoutOrder = order, Size = UDim2.new(1, -6, 0, 38), BackgroundColor3 = Theme.Bg,
            Text = "", AutoButtonColor = false, ZIndex = 5,
        }, list)
        addCorner(row, 8)
        local stroke = addStroke(row, Theme.Hairline, 1, 0.5)
        local nameLbl = create("TextLabel", {
            Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -134, 1, 0),
            BackgroundTransparency = 1, Text = name, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6,
        }, row)
        create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -11, 0, 0), Size = UDim2.new(0, 116, 1, 0),
            BackgroundTransparency = 1, Text = info or "", TextSize = 11, TextColor3 = Theme.TextDim,
            TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6,
        }, row)
        row.MouseEnter:Connect(function()
            Sfx.play("hover")
            TweenService:Create(row, HOVER_INFO, { BackgroundColor3 = Theme.Surface2 }):Play()
        end)
        row.MouseLeave:Connect(function()
            TweenService:Create(row, HOVER_INFO, { BackgroundColor3 = Theme.Bg }):Play()
        end)
        local armed = false
        row.MouseButton1Click:Connect(function()
            Sfx.play("click")
            if armed then
                armed = false
                guard("Join game", nil, joinPlace, placeId, name)
                return
            end
            armed = true
            nameLbl.Text = "Tap again to join"
            nameLbl.TextColor3 = Theme.Accent2
            stroke.Color = Theme.Accent2
            task.delay(3, function()
                if armed and row.Parent then
                    armed = false
                    nameLbl.Text = name
                    nameLbl.TextColor3 = Theme.Text
                    stroke.Color = Theme.Hairline
                end
            end)
        end)
        return row
    end

    createSection(gamesPage, "Recent games")
    local recentCard = createCard(gamesPage, "RecentGames", 260, Theme.Accent)
    recentCard:SetAttribute("search", "recent games history join play last played")
    cardLabels(recentCard, "Recent games", "Games where you used the panel • tap twice to join", 28)
    local recentList = makeList(recentCard, 58)
    local function refreshRecent()
        if not recentList.Parent then return end
        clearList(recentList)
        local list = Cfg.recentGames
        if type(list) ~= "table" or #list == 0 then
            listNote(recentList, "Nothing yet. Games you open the panel in show up here.")
            return
        end
        for i, e in ipairs(list) do
            makeGameRow(recentList, i, e.name, e.id == game.PlaceId and "current game" or fmtAgo(e.t), e.id)
        end
    end

    createSection(gamesPage, "Find & join any game")
    local findCard = createCard(gamesPage, "GameSearch", 350, Theme.Accent2)
    findCard:SetAttribute("search", "search find game join place id link roblox any game")
    cardLabels(findCard, "Find a game", "Type a name, a Place ID or a roblox.com/games link", 28)
    local gameBox = create("TextBox", {
        Position = UDim2.new(0, 14, 0, 58), Size = UDim2.new(1, -112, 0, 32),
        BackgroundColor3 = Theme.Bg, Text = "", PlaceholderText = "Game name, Place ID or link...",
        PlaceholderColor3 = Theme.TextFaint, ClearTextOnFocus = false,
        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, findCard)
    addCorner(gameBox, 8)
    addStroke(gameBox, Theme.Hairline, 1, 0.5)
    create("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }, gameBox)
    local findBtn = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 58),
        Size = UDim2.fromOffset(78, 32), BackgroundColor3 = Theme.Bg, Text = "Search",
        TextSize = 13, AutoButtonColor = false, ZIndex = 5,
    }, findCard)
    addCorner(findBtn, 8)
    addStroke(findBtn, Theme.Accent2, 1, 0.3)
    local resultList = makeList(findCard, 100)
    listNote(resultList, "Results appear here.")

    local function searchGames(query)
        local url = "https://apis.roblox.com/search-api/omni-search?searchQuery=" .. HttpService:UrlEncode(query)
            .. "&sessionId=" .. HttpService:GenerateGUID(false) .. "&pageType=all"
        local body = httpGet(url)
        if not body then return {}, "no HTTP access in this executor" end
        local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok or type(data) ~= "table" then return {}, "search failed or was blocked" end
        local found, seen = {}, {}
        local function walk(t, depth)
            if depth > 7 then return end
            local uid = tonumber(t.universeId)
            if uid and type(t.name) == "string" and not seen[uid] then
                seen[uid] = true
                table.insert(found, { uid = uid, name = t.name, place = tonumber(t.rootPlaceId),
                    players = tonumber(t.playerCount) })
            end
            if #t > 0 then
                for _, v in ipairs(t) do if type(v) == "table" then walk(v, depth + 1) end end
            else
                for _, v in pairs(t) do if type(v) == "table" then walk(v, depth + 1) end end
            end
        end
        walk(data, 0)
        if #found == 0 then return {}, "no games found" end
        local details, ids = {}, {}
        for i = 1, math.min(#found, 30) do table.insert(ids, tostring(found[i].uid)) end
        local body2 = httpGet("https://games.roblox.com/v1/games?universeIds=" .. table.concat(ids, ","))
        if body2 then
            local ok2, d2 = pcall(function() return HttpService:JSONDecode(body2) end)
            if ok2 and type(d2) == "table" and type(d2.data) == "table" then
                for _, g in ipairs(d2.data) do
                    if type(g) == "table" and tonumber(g.id) then details[tonumber(g.id)] = g end
                end
            end
        end
        local rows = {}
        for i = 1, math.min(#found, 30) do
            local e = found[i]
            local d = details[e.uid]
            local place = (d and tonumber(d.rootPlaceId)) or e.place
            local players = (d and tonumber(d.playing)) or e.players
            if place then
                table.insert(rows, { name = e.name, id = place, info = players and (players .. " playing") or "" })
            end
        end
        if #rows == 0 then return {}, "no joinable games found" end
        return rows, nil
    end

    local searchingGames = false
    local function runGameSearch()
        if searchingGames then return end
        local q = string.match(gameBox.Text, "^%s*(.-)%s*$") or ""
        if q == "" then
            Toast.show("Type a game name, Place ID or link first", Theme.Red, 2.5)
            return
        end
        searchingGames = true
        findBtn.Text = "..."
        task.spawn(function()
            clearList(resultList)
            listNote(resultList, "Searching...")
            local rows, err = {}, nil
            local pid = string.match(q, "/games/(%d+)") or string.match(q, "^(%d+)$")
            if pid then
                local name = "Place " .. pid
                pcall(function() name = MarketplaceService:GetProductInfo(tonumber(pid)).Name end)
                rows = { { name = name, id = tonumber(pid), info = "by Place ID" } }
            else
                rows, err = searchGames(q)
            end
            clearList(resultList)
            if #rows == 0 then
                listNote(resultList, err and ("Nothing: " .. err) or "No games found.")
            end
            for i, r in ipairs(rows) do makeGameRow(resultList, i, r.name, r.info, r.id) end
            findBtn.Text = "Search"
            searchingGames = false
        end)
    end
    track(findBtn.MouseButton1Click:Connect(function()
        Sfx.play("click")
        guard("Game search", nil, runGameSearch)
    end))
    track(gameBox.FocusLost:Connect(function(enter)
        if enter then guard("Game search", nil, runGameSearch) end
    end))
    Tooltip.attach(findCard, "Search any public game by name, or paste a Place ID / roblox.com/games link. Tap a result twice to teleport there.")

    local function recordCurrentGame()
        if game.PlaceId == 0 then return end
        local list = type(Cfg.recentGames) == "table" and Cfg.recentGames or {}
        local entry
        for i = #list, 1, -1 do
            if list[i].id == game.PlaceId then entry = table.remove(list, i) end
        end
        entry = entry or { id = game.PlaceId, name = game.Name }
        entry.t = os.time()
        table.insert(list, 1, entry)
        while #list > 25 do table.remove(list) end
        Cfg.recentGames = list
        scheduleSave()
        refreshRecent()
        task.spawn(function()
            local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
            if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
                entry.name = info.Name
                scheduleSave()
                refreshRecent()
            end
        end)
    end
    refreshRecent()
    guard("Recent games", nil, recordCurrentGame)

    -- ======================= SETTINGS TAB =======================
    createSection(settingsPage, "Appearance")
    local themeCard = createCard(settingsPage, "Theme", 104, Theme.Accent)
    themeCard:SetAttribute("search", "theme accent color colour appearance")
    cardLabels(themeCard, "Accent Theme", "Pick a color scheme • applies instantly")
    local swatchRow = create("Frame", {
        Position = UDim2.new(0, 14, 0, 64), Size = UDim2.new(1, -28, 0, 32),
        BackgroundTransparency = 1,
    }, themeCard)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center,
    }, swatchRow)
    local swatches = {}
    local function refreshSwatches()
        for name, st in pairs(swatches) do
            local sel = (name == Cfg.theme)
            st.Color = sel and Theme.Text or Theme.Hairline
            st.Thickness = sel and 3 or 2
        end
    end
    for i, pr in ipairs(THEME_PRESETS) do
        local b = create("TextButton", {
            LayoutOrder = i, Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Theme.White,
            Text = "", AutoButtonColor = false, ZIndex = 5,
        }, swatchRow)
        b:SetAttribute("NoTheme", true)
        addCorner(b, 16)
        create("UIGradient", { Color = ColorSequence.new(pr.c1, pr.c2), Rotation = 45 }, b)
        swatches[pr.name] = create("UIStroke", {
            Color = Theme.Hairline, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, b)
        Tooltip.attach(b, pr.name .. " theme")
        track(b.MouseButton1Click:Connect(function()
            applyTheme(pr.name)
            refreshSwatches()
            Toast.show(pr.name .. " theme applied", Theme.Accent, 1.8)
        end))
    end
    refreshSwatches()

    local styleCard = createCard(settingsPage, "PanelStyle", 104, Theme.Accent)
    styleCard:SetAttribute("search", "panel style manga comic 3d anime look design lite fps lag")
    cardLabels(styleCard, "Panel Style", "Neon, Manga, 3D Comic, or Lite for best FPS")
    for i, styleName in ipairs({ "Neon", "Manga", "Comic", "Lite" }) do
        local b = create("TextButton", {
            Position = UDim2.new((i - 1) / 4, 14 - (i - 1) * 4, 0, 62), Size = UDim2.new(1 / 4, -14, 0, 32),
            Text = styleName == "Comic" and "3D COMIC" or string.upper(styleName), Font = Enum.Font.GothamBold,
            TextSize = 13, TextColor3 = Theme.White, BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, ZIndex = 5,
        }, styleCard)
        addCorner(b, 8)
        addStroke(b, Theme.Hairline, 1, 0.3)
        track(b.MouseButton1Click:Connect(function()
            guard("Panel Style", nil, UI.switchStyle, Main, styleName)
        end))
    end
    task.delay(1.2, function()
        if Cfg.panelStyle == "Manga" or Cfg.panelStyle == "Comic" then
            guard("Panel Style", nil, UI.panelStyle, Main, Cfg.panelStyle)
        end
    end)

    createSlider(settingsPage, {
        key = "uiScale", name = "UI Scale", desc = "Panel size in percent • 70 - 140",
        tip = "Scales the whole panel. Applies a moment after you stop dragging.",
        min = 70, max = 140, value = Cfg.uiScale, accent = Theme.Accent,
        onChange = function(v) Cfg.uiScale = v; applyUiScale(); scheduleSave() end,
    })
    local fontCard = createCard(settingsPage, "FontStyle", 104, Theme.Accent)
    fontCard:SetAttribute("search", "font text style readable bold sharp clean modern retro")
    cardLabels(fontCard, "Text Style", "Pick whichever font is easiest to read")
    local fontRow = create("Frame", {
        Position = UDim2.new(0, 14, 0, 64), Size = UDim2.new(1, -28, 0, 32),
        BackgroundTransparency = 1,
    }, fontCard)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, fontRow)
    local fontStrokes = {}
    local function refreshFontButtons()
        for name, st in pairs(fontStrokes) do
            st.Color = (name == Cfg.font) and Theme.Accent2 or Theme.Hairline
        end
    end
    local nFonts = #FONT_PRESETS
    for i, fp in ipairs(FONT_PRESETS) do
        local b = create("TextButton", {
            LayoutOrder = i, Size = UDim2.new(1 / nFonts, -8 * (nFonts - 1) / nFonts, 1, 0),
            BackgroundColor3 = Theme.Bg, Text = fp.name, TextSize = 13, Font = fp.font,
            AutoButtonColor = false, ZIndex = 5,
        }, fontRow)
        b:SetAttribute("NoFont", true)
        b:SetAttribute("NoBoost", true)
        addCorner(b, 8)
        fontStrokes[fp.name] = addStroke(b, Theme.Hairline, 1, 0.5)
        track(b.MouseButton1Click:Connect(function()
            Cfg.font = fp.name
            Theme.Font = fp.font
            applyTextStyle(true)
            refreshFontButtons()
            scheduleSave()
        end))
    end
    refreshFontButtons()

    createSlider(settingsPage, {
        key = "textBoost", name = "Text Size", desc = "Extra pixels added to all text • 0 - 4",
        tip = "Makes every label bigger. Raise it if anything is hard to read.",
        min = 0, max = 4, value = Cfg.textBoost, accent = Theme.Accent,
        onChange = function(v) Cfg.textBoost = v; applyTextStyle(); scheduleSave() end,
    })

    createSection(settingsPage, "Notifications & Sound")
    createToggle(settingsPage, {
        key = "toasts", name = "Notifications", desc = "Pop-up toasts • history always logs",
        tip = "Turns the corner pop-ups on or off. The Notification History in Tools keeps logging either way.",
        accent = Theme.Accent2,
        callback = function(on) Cfg.toasts = on and true or false; scheduleSave() end,
    })
    createSlider(settingsPage, {
        key = "volume", name = "Master Volume", desc = "Hover, click and toggle sounds • 0 - 100",
        tip = "Controls every UI sound. Set to 0 to mute.",
        min = 0, max = 100, value = Cfg.volume, accent = Theme.Accent2,
        onChange = function(v) Cfg.volume = v; scheduleSave() end,
    })

    createSection(settingsPage, "Keybinds")
    for _, spec in ipairs({
        { id = "toggleUI", name = "Show / Hide Panel", desc = "Toggles the whole window" },
        { id = "minimize", name = "Minimize Panel", desc = "Collapse to the floating logo button" },
        { id = "fly", name = "Toggle Fly", desc = "Quick on / off for Fly Hack Mode" },
        { id = "noclip", name = "Toggle Noclip", desc = "Quick on / off for Noclip" },
        { id = "freecam", name = "Toggle Freecam", desc = "Quick on / off for the free camera" },
        { id = "aimLock", name = "Toggle Aim Lock", desc = "Quick on / off for the auto-aim" },
        { id = "search", name = "Focus Command Bar", desc = "Jumps to the search / command box" },
        { id = "espTp", name = "Toggle ESP Teleport", desc = "On/off the tap-to-teleport on ESP tags" },
    }) do
        createKeybindRow(settingsPage, spec)
    end

    createSection(settingsPage, "Data")
    createToggle(settingsPage, {
        key = "perGame", name = "Per-game settings",
        desc = "Separate config for each game (PlaceId)",
        tip = "Saves to EkantoConfig_" .. tostring(game.PlaceId) .. ".json and loads it here next time.",
        accent = Theme.Accent,
        callback = function(on, silent)
            Cfg.perGame = on and true or false
            scheduleSave()
            if not silent then
                Toast.show(on and "Per-game config on for this place" or "Per-game config off (global file only)", Theme.Accent)
            end
        end,
    })
    local resetArmed = false
    local function doReset()
        for _, k in ipairs(TOGGLE_KEYS) do pcall(function() UI.toggles[k].Set(false, true) end) end
        pcall(function() UI.sliders.speed.Set(SPEED_MIN) end)
        pcall(function() UI.sliders.flySpeed.Set(DEFAULT_CONFIG.flySpeed) end)
        pcall(function() UI.sliders.freecamSpeed.Set(60) end)
        pcall(function() UI.sliders.uiScale.Set(100) end)
        pcall(function() UI.sliders.hopMax.Set(8) end)
        pcall(function() UI.sliders.noobMaxAge.Set(250) end)
        pcall(function() UI.sliders.noobRatio.Set(60) end)
        pcall(function() UI.sliders.hopMaxTries.Set(12) end)
        pcall(function() UI.sliders.renderLevel.Set(0) end)
        pcall(function() UI.sliders.fpsCap.Set(0) end)
        pcall(function() UI.sliders.animCap.Set(0) end)
        pcall(function() UI.sliders.viewDist.Set(0) end)
        pcall(function() UI.sliders.timeOfDay.Set(0) end)
        pcall(function() UI.sliders.camFov.Set(0) end)
        pcall(function() UI.sliders.gravity.Set(0) end)
        pcall(function() UI.sliders.boatSpeed.Set(0) end)
        pcall(function() UI.sliders.chestSpeed.Set(5) end)
        pcall(function() UI.sliders.auraRadius.Set(AURA_RADIUS_DEFAULT) end)
        pcall(function() UI.sliders.hitboxScale.Set(2) end)
        pcall(function() UI.sliders.autoClickCps.Set(10) end)
        pcall(function() UI.sliders.espDistance.Set(0) end)
        pcall(function() UI.sliders.jumpPower.Set(0) end)
        pcall(function() UI.toggles.liteUI.Set(false, true) end)
        pcall(function() UI.toggles.perfGuard.Set(false, true) end)
        pcall(function() UI.sliders.guardFps.Set(30) end)
        pcall(function() UI.sliders.volume.Set(40) end)
        pcall(function() UI.toggles.aimHead.Set(true, true) end)
        pcall(function() UI.toggles.netSleep.Set(true, true) end)
        pcall(function() UI.toggles.smartHop.Set(true, true) end)
        pcall(function() UI.toggles.auraPlayers.Set(false, true) end)
        pcall(function() UI.toggles.fallRescue.Set(true, true) end)
        pcall(function() UI.toggles.antiFling.Set(true, true) end)
        pcall(function() UI.toggles.fovCircle.Set(true, true) end)
        pcall(function() UI.toggles.teamCheck.Set(false, true) end)
        pcall(function() UI.toggles.aimPredict.Set(true, true) end)
        pcall(function() UI.toggles.aimWallCheck.Set(false, true) end)
        pcall(function() UI.toggles.aimPerfect.Set(true, true) end)
        pcall(function() UI.toggles.hitbox.Set(false, true) end)
        pcall(function() UI.toggles.autoClick.Set(false, true) end)
        pcall(function() UI.toggles.freecam.Set(false, true) end)
        pcall(function() UI.toggles.autoJump.Set(false, true) end)
        pcall(function() UI.toggles.espBox.Set(false, true) end)
        pcall(function() UI.toggles.mm2Roles.Set(false, true) end)
        pcall(function() UI.toggles.mm2Notify.Set(false, true) end)
        pcall(function() UI.toggles.mm2Coins.Set(false, true) end)
        pcall(function() UI.toggles.waterWalk.Set(false, true) end)
        pcall(function() UI.toggles.seaBeast.Set(false, true) end)
        pcall(function() UI.toggles.autoChest.Set(false, true) end)
        pcall(function() UI.toggles.dangerGuard.Set(false, true) end)
        pcall(function() UI.sliders.dangerRadius.Set(45) end)
        pcall(function() UI.toggles.mm2GunRadar.Set(false, true) end)
        pcall(function() UI.sliders.aimFov.Set(30) end)
        pcall(function() UI.sliders.aimRange.Set(200) end)
        pcall(function() UI.sliders.aimSmooth.Set(4) end)
        pcall(function() UI.sliders.microStep.Set(20) end)
        pcall(function() UI.sliders.flySpoof.Set(100) end)
        pcall(function() UI.sliders.speedBrake.Set(SPEED_BRAKE_DEFAULT) end)
        Cfg.font = "Clean"
        Theme.Font = fontPreset("Clean").font
        pcall(function() UI.sliders.textBoost.Set(1) end)
        refreshFontButtons()
        applyTextStyle(true)
        pcall(function() UI.toggles.hud.Set(false, true) end)
        pcall(function() UI.toggles.toasts.Set(true, true) end)
        for action, name in pairs(DEFAULT_KEYS) do Cfg.keys[action] = name end
        Rebind.action = nil
        Rebind.refresh()
        applyTheme("Sunset")
        refreshSwatches()
        Cfg.hopBad, Cfg.hopTries, Cfg.hopPending, Cfg.hopVerify = {}, 0, false, false
        Cfg.panelW, Cfg.panelH = PANEL_SIZE.X.Offset, PANEL_SIZE.Y.Offset
        Cfg.posX, Cfg.posY = 0, 0
        PanelSize = PANEL_SIZE
        if not Runtime.minimized then
            TweenService:Create(Main, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Size = PANEL_SIZE, Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
        end
        scheduleSave()
        Toast.show("Everything reset to default", Theme.Accent2)
    end
    createButton(settingsPage, "Copy Settings JSON", Theme.Accent2,
        "Copies your current settings to the clipboard (if your executor supports it).",
        function()
            pcall(saveConfig)
            local ok = pcall(function() setclipboard(HttpService:JSONEncode(Cfg)) end)
            Toast.show(ok and "Settings copied to clipboard" or "Clipboard unavailable here",
                ok and Theme.Accent2 or Theme.Red)
        end)

    local importCard, importStroke = createCard(settingsPage, "ImportConfig", 112, Theme.Accent2)
    importCard:SetAttribute("search", "import config settings paste load json string restore")
    importCard:SetAttribute("desc", "Import Settings - paste a copied config string then press Import")
    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 20),
        BackgroundTransparency = 1, Text = "Import Settings", TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, importCard)
    create("TextLabel", {
        Position = UDim2.new(0, 14, 0, 28), Size = UDim2.new(1, -28, 0, 16),
        BackgroundTransparency = 1, Text = "Paste a copied config (encrypted or JSON), then Import",
        TextSize = 12, TextColor3 = Theme.TextDim, TextXAlignment = Enum.TextXAlignment.Left,
    }, importCard)
    local importBox = create("TextBox", {
        Position = UDim2.new(0, 14, 0, 48), Size = UDim2.new(1, -96, 0, 30),
        BackgroundColor3 = Theme.Bg, Text = "", ClearTextOnFocus = false,
        PlaceholderText = "EK2:... or {json}", PlaceholderColor3 = Theme.TextFaint,
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, importCard)
    addCorner(importBox, 8)
    addStroke(importBox, Theme.Hairline, 1, 0.5)
    create("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }, importBox)
    local importBtn = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 48),
        Size = UDim2.fromOffset(68, 30), BackgroundColor3 = Theme.Bg,
        Text = "Import", TextSize = 13, AutoButtonColor = false, ZIndex = 5,
    }, importCard)
    addCorner(importBtn, 8)
    addStroke(importBtn, Theme.Accent2, 1, 0.3)
    track(importBtn.MouseButton1Click:Connect(function()
        ripple(importCard, Theme.Accent2); Sfx.play("click")
        local raw = string.gsub(importBox.Text, "^%s*(.-)%s*$", "%1")
        if raw == "" then Toast.show("Paste a config string first", Theme.Red, 2) return end
        local data = decodeConfig(raw)
        if not data then Toast.show("Invalid config string", Theme.Red, 2.5) return end
        applyConfigData(data)
        applyConfigToUI()
        pcall(setThemeColors, Cfg.theme)
        applyTheme(Cfg.theme)
        refreshSwatches()
        Theme.Font = fontPreset(Cfg.font).font
        applyTextStyle(true)
        Cfg.freecam = false
        pcall(function() UI.sliders.uiScale.Set(Cfg.uiScale) end)
        scheduleSave()
        Toast.show("Config imported", Theme.Accent2, 2.5)
    end))
    addHoverFX(importCard, importStroke)

    createButton(settingsPage, "Reset Everything to Default", Theme.Red,
        "Turns every feature off and restores theme, scale, keybinds and window size. Saved profiles are kept. Click twice to confirm.",
        function()
            if not resetArmed then
                resetArmed = true
                Toast.show("Click again within 3s to confirm reset", Theme.Red, 3)
                task.delay(3, function() resetArmed = false end)
                return
            end
            resetArmed = false
            doReset()
        end)
    createButton(settingsPage, "Lock Now (ask key next run)", Theme.Off,
        "Forgets the saved key verification, so the next run asks for the key again.",
        function()
            Cfg.verifiedAt = nil
            pcall(saveConfig)
            Toast.show("Locked. Key required on next run.", Theme.Accent)
        end)

    createInfo(settingsPage,
        "Tips: drag the header or the logo to move the panel, drag the bottom-right corner to resize it, and use the search box at the top to filter features across every page. With ESP Tag Teleport on, press TELEPORT above a player to go to them.",
        Theme.Off)

    -- ======================= SEARCH =======================
    local function applySearch(q)
        q = string.lower(q or "")
        for _, name in ipairs(tabNames) do
            local t = tabs[name]
            local hits = 0
            for _, c in ipairs(t.page.frame:GetChildren()) do
                if c:IsA("GuiObject") then
                    if q == "" then
                        c.Visible = true
                    else
                        local hay = c:GetAttribute("search")
                        local m = hay ~= nil and string.find(hay, q, 1, true) ~= nil
                        c.Visible = m
                        if m then hits += 1 end
                    end
                end
            end
            t.hits = hits
        end
        if q ~= "" and (tabs[currentTab].hits or 0) == 0 then
            for _, name in ipairs(tabNames) do
                if (tabs[name].hits or 0) > 0 then
                    selectTab(name)
                    break
                end
            end
        end
    end
    track(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        clearBtn.Visible = searchBox.Text ~= ""
        applySearch(searchBox.Text)
    end))
    track(clearBtn.MouseButton1Click:Connect(function() searchBox.Text = "" end))

    -- ======================= RESIZE GRIP =======================
    do
        local grip = create("TextButton", {
            Name = "ResizeGrip", AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -4, 1, -4), Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 46,
        }, body)
        for _, ln in ipairs({ { 4, 7 }, { 8, 13 }, { 12, 19 } }) do
            create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(20 - ln[1], 20 - ln[1]),
                Size = UDim2.fromOffset(ln[2], 2), Rotation = -45,
                BackgroundColor3 = Theme.TextFaint, BorderSizePixel = 0, ZIndex = 47,
            }, grip)
        end
        local MIN_W, MIN_H, MAX_W, MAX_H = 680, 380, 1000, 800
        local resizing, rStart, rSize, rPos = false, nil, nil, nil
        track(grip.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                resizing = true
                rStart = input.Position
                rSize = Vector2.new(Main.Size.X.Offset, Main.Size.Y.Offset)
                rPos = Main.Position
            end
        end))
        track(UserInputService.InputChanged:Connect(function(input)
            if not resizing then return end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local s = math.max(scale.Scale, 0.1)
            local w = math.clamp(rSize.X + (input.Position.X - rStart.X) / s, MIN_W, MAX_W)
            local h = math.clamp(rSize.Y + (input.Position.Y - rStart.Y) / s, MIN_H, MAX_H)
            Main.Size = UDim2.fromOffset(w, h)
            Main.Position = UDim2.new(rPos.X.Scale, rPos.X.Offset + (w - rSize.X) * s / 2,
                rPos.Y.Scale, rPos.Y.Offset + (h - rSize.Y) * s / 2)
            PanelSize = Main.Size
            Cfg.panelW, Cfg.panelH = math.floor(w), math.floor(h)
            clampOnScreen(Main)
        end))
        track(UserInputService.InputEnded:Connect(function(input)
            if resizing and (input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch) then
                resizing = false
                snapToPixel(Main)
                refreshHistory()
                scheduleSave()
            end
        end))
        track(grip.MouseEnter:Connect(function() Tooltip.set("Drag to resize"); Tooltip.show(); Tooltip.move() end))
        track(grip.MouseMoved:Connect(Tooltip.move))
        track(grip.MouseLeave:Connect(Tooltip.hide))
    end

    -- ======================= PERSISTENCE =======================
    table.insert(PersistHooks, function()
        if Main and Main.Parent and not Runtime.minimized then
            Cfg.panelW, Cfg.panelH = math.floor(Main.Size.X.Offset), math.floor(Main.Size.Y.Offset)
            Cfg.posX, Cfg.posY = math.floor(Main.Position.X.Offset), math.floor(Main.Position.Y.Offset)
        end
    end)
    task.spawn(function()
        while Runtime.alive do
            task.wait(20)
            if Runtime.alive then pcall(saveConfig) end
        end
    end)
    pcall(function()
        if type(Cfg.posX) == "number" and type(Cfg.posY) == "number" then
            local cam = workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
            Main.Position = UDim2.new(0.5, math.clamp(Cfg.posX, -vp.X / 2 + 60, vp.X / 2 - 60),
                0.5, math.clamp(Cfg.posY, -vp.Y / 2 + 40, vp.Y / 2 - 40))
        end
    end)

    track(ScreenGui.DescendantAdded:Connect(function(d) pcall(styleText, d) end))
    applyTextStyle(true)

    UI.toggles.hud.Set(Cfg.hud == true, true)
    UI.toggles.toasts.Set(Cfg.toasts ~= false, true)
    UI.toggles.perGame.Set(Cfg.perGame == true, true)

    FovCircle.ensure()

    applyConfigToUI()
    selectTab("Movement")

    -- ---------- sidebar dot pulse ----------
    task.spawn(function()
        local on = true
        while Runtime.alive and sidebar.Parent do
            TweenService:Create(dot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                { BackgroundTransparency = on and 0.35 or 0 }):Play()
            TweenService:Create(avDot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                { BackgroundTransparency = on and 0.35 or 0 }):Play()
            on = not on
            task.wait(0.9)
        end
    end)

    -- ---------- Minimize ----------
    local MINI_TWEEN = TweenInfo.new(0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local minToken = 0
    local setMinimized

    local function fadeMini(m, visible, duration)
        pcall(function()
            local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            TweenService:Create(m, info, {
                BackgroundTransparency = visible and 0.06 or 1,
                TextTransparency = visible and 0 or 1 }):Play()
            local stroke = m:FindFirstChildOfClass("UIStroke")
            if stroke then
                TweenService:Create(stroke, info, { Transparency = visible and 0 or 1 }):Play()
            end
            local logo = m:FindFirstChild("Logo")
            if logo then
                TweenService:Create(logo, info, { ImageTransparency = visible and 0 or 1 }):Play()
            end
        end)
    end

    local function createMini(pos)
        local m = create("TextButton", {
            Name = "EkantoMini",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = pos, Size = MINI_SIZE,
            BackgroundColor3 = Theme.Surface, BackgroundTransparency = 1,
            BorderSizePixel = 0, Text = "E", TextSize = 24, TextTransparency = 1,
            AutoButtonColor = false, ZIndex = 50,
        }, ScreenGui)
        addCorner(m, 14)
        local logoId = EkantoAssets.getLogo()
        if logoId then
            m.Text = ""
            local img = create("ImageLabel", {
                Name = "Logo", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                Image = logoId, ImageTransparency = 1, ScaleType = Enum.ScaleType.Stretch,
                ImageRectOffset = Vector2.new(9, 5), ImageRectSize = Vector2.new(142, 142),
                BorderSizePixel = 0, ZIndex = 51,
            }, m)
            addCorner(img, 14)
        else
            create("UIGradient", { Color = ColorSequence.new(Theme.Accent, Theme.Accent2), Rotation = 45 }, m)
        end
        local stroke = addStroke(m, Theme.White, 3, 0)
        table.insert(animatedGradients, create("UIGradient", { Color = neonGradient() }, stroke))
        stroke.Transparency = 1
        MiniState.frame = m
        MiniState.bag = {}
        makeDraggable(m, m, function() setMinimized(false) end, MiniState.bag, true)
        clampOnScreen(m, 60)
        fadeMini(m, true, 0.3)
        return m
    end

    local function closeMini()
        local m, bag = MiniState.frame, MiniState.bag
        MiniState.frame, MiniState.bag = nil, nil
        if not m then return end
        fadeMini(m, false, 0.22)
        task.delay(0.26, function()
            if bag then
                for _, c in ipairs(bag) do pcall(function() c:Disconnect() end) end
            end
            pcall(function() m:Destroy() end)
        end)
    end

    local function fadeBody(target, duration)
        if not (body and body.Parent) then return end
        local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(body, info, { GroupTransparency = target }):Play()
        TweenService:Create(bgFill, info, { BackgroundTransparency = target }):Play()
        TweenService:Create(bgStroke, info, { Transparency = 0.4 + 0.6 * target }):Play()
        TweenService:Create(bgBorder, info, { Transparency = 0.15 + 0.85 * target }):Play()
    end

    local function fadeShadow(scaleFade, duration)
        for _, s in ipairs(shadowParts) do
            local target = s.base + (1 - s.base) * scaleFade
            TweenService:Create(s.f, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { BackgroundTransparency = target }):Play()
        end
    end

    setMinimized = function(state)
        if Runtime.minimized == state then return end
        Runtime.minimized = state
        minToken += 1
        local myToken = minToken
        Tooltip.hide()
        if state then
            fadeBody(1, 0.3)
            fadeShadow(1, 0.34)
            local pos = Main.Position + miniDelta()
            local tw = TweenService:Create(Main, MINI_TWEEN, { Size = MINI_SIZE, Position = pos })
            tw.Completed:Connect(function()
                if myToken ~= minToken or not Runtime.minimized or not Main.Parent then return end
                Main.Visible = false
                local m = createMini(pos)
                if not mainShown then m.Visible = false end
            end)
            tw:Play()
        else
            local pos = Main.Position
            if MiniState.frame then pos = MiniState.frame.Position end
            closeMini()
            Main.Position = pos
            Main.Size = MINI_SIZE
            Main.Visible = mainShown
            body.GroupTransparency = 1
            bgFill.BackgroundTransparency = 1
            bgStroke.Transparency = 1
            bgBorder.Transparency = 1
            fadeShadow(1, 0.2)
            fadeBody(0, 0.42)
            fadeShadow(0, 0.46)
            TweenService:Create(Main, MINI_TWEEN, { Size = PanelSize, Position = pos - miniDelta() }):Play()
            task.delay(MINI_TWEEN.Time, function()
                if Main then clampOnScreen(Main) end
            end)
        end
    end
    track(minBtn.MouseButton1Click:Connect(function() pcall(setMinimized, true) end))

    -- ---------- Window toggle ----------
    local toggleToken = 0
    local function setWindowVisible(visible)
        mainShown = visible
        toggleToken += 1
        local myToken = toggleToken
        Tooltip.hide()
        if Runtime.minimized then
            if MiniState.frame then MiniState.frame.Visible = visible end
            return
        end
        if visible then
            Main.Visible = true
            scale.Scale = ENTRY_START_SCALE * userScale()
            TweenService:Create(scale, ENTRY_INFO, { Scale = userScale() }):Play()
        else
            local tw = TweenService:Create(scale,
                TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
                { Scale = ENTRY_START_SCALE * userScale() })
            tw.Completed:Connect(function()
                if myToken == toggleToken and not mainShown and Main and Main.Parent then
                    Main.Visible = false
                end
            end)
            tw:Play()
        end
    end

    local function toggleEspTp()
        Cfg.espTp = not Cfg.espTp
        pcall(function() UI.toggles.espTp.Set(Cfg.espTp, true) end)
        ESP.refreshTpButtons()
        scheduleSave()
        Toast.show("ESP Teleport " .. (Cfg.espTp and "enabled" or "disabled"),
            Cfg.espTp and Theme.Accent2 or Theme.Off, 1.6)
    end

    track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.MouseButton3 then
            if Cfg.aimLock and not UserInputService:GetFocusedTextBox() then
                guard("Aim pin", nil, Aim.pinUnderMouse)
            end
            return
        end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local code = input.KeyCode
        if Rebind.action then
            Rebind.capture(code)
            return
        end
        local typing = UserInputService:GetFocusedTextBox() ~= nil
        if typing and not Rebind.safeWhileTyping(code) then return end
        if code == Rebind.codeOf("toggleUI") then
            pcall(function()
                if Main and Main.Parent then setWindowVisible(not mainShown) end
            end)
            return
        end
        if gameProcessed or typing then return end
        if code == Rebind.codeOf("minimize") then
            if mainShown then pcall(setMinimized, not Runtime.minimized) end
        elseif code == Rebind.codeOf("fly") then
            pcall(function() UI.toggles.fly.Toggle() end)
        elseif code == Rebind.codeOf("noclip") then
            pcall(function() UI.toggles.noclip.Toggle() end)
        elseif code == Rebind.codeOf("freecam") then
            pcall(function() UI.toggles.freecam.Toggle() end)
        elseif code == Rebind.codeOf("espTp") then
            toggleEspTp()
        elseif code == Rebind.codeOf("aimLock") then
            pcall(function() UI.toggles.aimLock.Toggle() end)
        elseif code == Rebind.codeOf("search") then
            if mainShown and not Runtime.minimized then
                task.defer(function()
                    searchBox:CaptureFocus()
                    RunService.Heartbeat:Wait()
                    searchBox.Text = ""
                end)
            end
        end
    end))

    -- ======================= COMMAND PALETTE =======================
    local TOGGLE_ALIASES = {
        fly = "fly", god = "godMode", godmode = "godMode", invis = "invisible", invisible = "invisible",
        esp = "esp", aura = "aura", noclip = "noclip", clip = "noclip", afk = "antiAfk", antiafk = "antiAfk",
        fog = "noFog", nofog = "noFog", bright = "fullBright", fullbright = "fullBright",
        opt = "optimizer", optimizer = "optimizer", fps = "optimizer", hud = "hud", info = "espInfo",
        aim = "aimLock", aimlock = "aimLock", uname = "espUsername", username = "espUsername",
        sleep = "netSleep", netsleep = "netSleep", legacy = "speedLegacy", smart = "smartHop",
        auraplayers = "auraPlayers", rescue = "fallRescue", team = "teamCheck", fov = "fovCircle",
        hitbox = "hitbox", click = "autoClick", autoclick = "autoClick", cam = "freecam",
        freecam = "freecam", jump = "autoJump", fling = "antiFling", box = "espBox", lead = "aimPredict",
        wall = "aimWallCheck", wallcheck = "aimWallCheck", perfect = "aimPerfect",
        roles = "mm2Roles", mm2 = "mm2Roles", alerts = "mm2Notify", coins = "mm2Coins",
        coin = "mm2Coins", coinfarm = "mm2Coins",
        gun = "mm2GunRadar", gunradar = "mm2GunRadar", gundrop = "mm2GunRadar", sheriff = "mm2GunRadar",
    }
    local function runToggle(key, arg)
        local t = UI.toggles[key]
        if not t then return end
        if arg == "on" then t.Set(true, false)
        elseif arg == "off" then t.Set(false, false)
        else t.Toggle() end
    end
    local function resolveCommand(text)
        local words = {}
        for w in string.gmatch(string.lower(text or ""), "%S+") do table.insert(words, w) end
        local cmd, a1 = words[1], words[2]
        if not cmd then return nil end
        if TOGGLE_ALIASES[cmd] then
            return function() runToggle(TOGGLE_ALIASES[cmd], a1) end
        end
        if cmd == "theme" and a1 then
            for _, pr in ipairs(THEME_PRESETS) do
                if string.lower(pr.name) == a1 then
                    return function()
                        applyTheme(pr.name); refreshSwatches()
                        Toast.show(pr.name .. " theme applied", Theme.Accent, 1.8)
                    end
                end
            end
            return nil
        elseif cmd == "hop" or cmd == "lowpop" then
            return function()
                startHop(a1 == "random" and "random"
                    or ((a1 == "most" or a1 == "full") and "most" or "low"))
            end
        elseif cmd == "noob" or cmd == "hunt" then
            return function()
                Cfg.hopBad, Cfg.hopTries, Cfg.hopVerify = {}, 0, true
                scheduleSave()
                startHop("noob")
            end
        elseif cmd == "rejoin" or cmd == "rj" then
            return rejoin
        elseif cmd == "jobid" then
            return copyJobId
        elseif cmd == "servers" then
            return function() selectTab("Tools"); ServerBrowser.refresh() end
        elseif cmd == "pin" then
            return function() Aim.pinUnderMouse() end
        elseif cmd == "unpin" then
            return function() Aim.clearPin() end
        elseif cmd == "gotocam" then
            return function() Freecam.goto() end
        elseif cmd == "gotogun" or cmd == "gunnow" then
            return function() GameMode.gotoGun() end
        elseif cmd == "games" then
            return function() selectTab("Game Modes") end
        elseif (cmd == "speed" or cmd == "flyspeed") and tonumber(a1) then
            return function() UI.sliders[cmd == "speed" and "speed" or "flySpeed"].Set(tonumber(a1)) end
        elseif cmd == "aimfov" and tonumber(a1) then
            return function() UI.sliders.aimFov.Set(tonumber(a1)) end
        elseif cmd == "aimrange" and tonumber(a1) then
            return function() UI.sliders.aimRange.Set(tonumber(a1)) end
        elseif cmd == "micro" and tonumber(a1) then
            return function() UI.sliders.microStep.Set(tonumber(a1)) end
        elseif cmd == "brake" and tonumber(a1) then
            return function() UI.sliders.speedBrake.Set(tonumber(a1)) end
        elseif cmd == "aura" and tonumber(a1) then
            return function() UI.sliders.auraRadius.Set(tonumber(a1)) end
        elseif cmd == "noobage" and tonumber(a1) then
            return function() UI.sliders.noobMaxAge.Set(tonumber(a1)) end
        elseif (cmd == "tp" or cmd == "wp") and tonumber(a1) then
            return function() Waypoints.go(math.floor(tonumber(a1))) end
        elseif cmd == "setwp" and tonumber(a1) then
            return function() Waypoints.set(math.floor(tonumber(a1))) end
        elseif cmd == "profile" and tonumber(a1) then
            return function() ProfileApi.load(math.floor(tonumber(a1))) end
        elseif cmd == "etp" then
            return toggleEspTp
        elseif cmd == "min" or cmd == "minimize" then
            return function() setMinimized(true) end
        elseif cmd == "hide" then
            return function() setWindowVisible(false) end
        elseif cmd == "help" then
            return function()
                Toast.show("Commands: fly god invis esp aura noclip afk fog bright fps hud aim team fov hitbox click cam jump fling box lead wall uname sleep smart legacy rescue roles alerts coins gun • noob • theme <name> • hop [random] • rejoin • jobid • servers • games • pin • unpin • gotogun • gotocam • speed N • brake N • aura N • coinrange N • noobage N • aimfov N • aimrange N • micro N • tp N • setwp N • profile N", Theme.Accent, 6)
            end
        end
        return nil
    end
    track(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        searchBox.TextColor3 = resolveCommand(searchBox.Text) and Theme.Accent2 or Theme.Text
    end))
    track(searchBox.FocusLost:Connect(function(enterPressed)
        if not enterPressed then return end
        local fn = resolveCommand(searchBox.Text)
        if fn then
            Sfx.play("click")
            guard("Command", nil, fn)
            searchBox.Text = ""
        end
    end))

    -- ======================= CONTEXT MENU =======================
    local ctx = { gui = nil }
    local function closeContext()
        if ctx.gui then pcall(function() ctx.gui:Destroy() end); ctx.gui = nil end
    end
    CardContext.open = function(card)
        local now = os.clock()
        if now - CardContext.t < 0.12 then return end
        CardContext.t = now
        closeContext()
        local items = {}
        local rebindAction = card:GetAttribute("rebind")
        if rebindAction then
            table.insert(items, { "Rebind key", function()
                selectTab("Settings")
                Rebind.begin(rebindAction)
                Toast.show("Press a new key for " .. rebindAction .. " (Esc cancels)", Theme.Accent, 3)
            end })
        end
        for i = 1, 3 do
            table.insert(items, { "Save to profile " .. i, function() ProfileApi.save(i) end })
        end
        table.insert(items, { "Copy description", function()
            local ok = pcall(function() setclipboard(card:GetAttribute("desc") or card.Name) end)
            Toast.show(ok and "Description copied" or "Clipboard unavailable here", ok and Theme.Accent2 or Theme.Red, 1.8)
        end })

        local root = create("TextButton", {
            Name = "ContextMenu", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Text = "", AutoButtonColor = false, ZIndex = 96,
        }, ScreenGui)
        ctx.gui = root
        track(root.MouseButton1Click:Connect(closeContext))
        track(root.MouseButton2Click:Connect(closeContext))
        local w, h = 184, #items * 30 + 10
        local m = UserInputService:GetMouseLocation()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
        local menu = create("Frame", {
            Position = UDim2.fromOffset(math.clamp(m.X, 4, vp.X - w - 4), math.clamp(m.Y, 4, vp.Y - h - 4)),
            Size = UDim2.fromOffset(w, h), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, ZIndex = 97,
        }, root)
        addCorner(menu, 10)
        addStroke(menu, Theme.Hairline, 1, 0.3)
        for i, it in ipairs(items) do
            local b = create("TextButton", {
                Position = UDim2.fromOffset(5, 5 + (i - 1) * 30), Size = UDim2.new(1, -10, 0, 28),
                BackgroundColor3 = Theme.Surface, Text = it[1], TextSize = 13, AutoButtonColor = false,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 98,
            }, menu)
            b:SetAttribute("NoBoost", true)
            create("UIPadding", { PaddingLeft = UDim.new(0, 9) }, b)
            addCorner(b, 7)
            track(b.MouseEnter:Connect(function()
                Sfx.play("hover")
                TweenService:Create(b, HOVER_INFO, { BackgroundColor3 = Theme.Surface2 }):Play()
            end))
            track(b.MouseLeave:Connect(function()
                TweenService:Create(b, HOVER_INFO, { BackgroundColor3 = Theme.Surface }):Play()
            end))
            track(b.MouseButton1Click:Connect(function()
                Sfx.play("click")
                closeContext()
                guard(it[1], nil, it[2])
            end))
        end
    end

    -- ---------- Runtime ----------
    registerGameplayLoops()
    track(LocalPlayer.CharacterAdded:Connect(onCharacterAdded))
    task.spawn(function()
        pcall(function() hookCharacter(LocalPlayer.Character) end)
    end)

    Env.startLoop()
    staggerIn(tabs.Movement.page.frame)
    Toast.show("EKANTO v2.7 loaded. " .. Cfg.keys.toggleUI .. " hides, " .. Cfg.keys.minimize
        .. " minimizes, " .. Cfg.keys.fly .. " flies, " .. Cfg.keys.freecam .. " freecam, "
        .. (Cfg.keys.aimLock or "LeftAlt") .. " aims. Tap an ESP tag to teleport.",
        Theme.Accent2, 4.5)

    -- if we just arrived from a hop, verify this lobby
    task.spawn(function()
        task.wait(2)
        guard("Noob sniper", nil, resumeHopIfPending)
    end)
end

-- ============================================================
-- 10. VERIFICATION GATE  (premium animated backdrop)
-- ============================================================
local gateToken = 0

local function buildGateBackdrop(parent)
    local clip = create("Frame", {
        Name = "Backdrop", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Bg, BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 0,
    }, parent)
    addCorner(clip, 16)

    -- animated aurora
    local aurora = create("Frame", {
        Size = UDim2.fromScale(1.8, 1.8), Position = UDim2.fromScale(-0.4, -0.4),
        BackgroundColor3 = Theme.White, BorderSizePixel = 0, ZIndex = 0,
    }, clip)
    aurora:SetAttribute("NoTheme", true)
    local agrad = create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Theme.Bg),
            ColorSequenceKeypoint.new(0.35, Theme.OnAccent),
            ColorSequenceKeypoint.new(0.62, Theme.Bg2),
            ColorSequenceKeypoint.new(1.0, Theme.Bg),
        }),
        Rotation = 0,
    }, aurora)

    -- glow orbs
    local orbs = {}
    for i = 1, 3 do
        local orb = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(140, 140),
            BackgroundColor3 = (i % 2 == 0) and Theme.Accent or Theme.Accent2,
            BackgroundTransparency = 0.84, BorderSizePixel = 0, ZIndex = 0,
        }, clip)
        addCorner(orb, 999)
        table.insert(orbs, orb)
    end

    -- moving grid
    local grid = create("Frame", {
        Size = UDim2.new(1, 60, 1, 60), Position = UDim2.fromOffset(-30, -30),
        BackgroundTransparency = 1, ZIndex = 0,
    }, clip)
    for i = 0, 9 do
        create("Frame", {
            Position = UDim2.new(i / 9, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 0,
        }, grid)
    end
    for i = 0, 11 do
        create("Frame", {
            Position = UDim2.new(0, 0, i / 11, 0), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Theme.Accent2, BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 0,
        }, grid)
    end

    -- floating particles
    local partLayer = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0 }, clip)
    local function spawnParticle()
        if not partLayer.Parent then return end
        local size = math.random(2, 4)
        local p = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(math.random(), 1.08),
            Size = UDim2.fromOffset(size, size),
            BackgroundColor3 = (math.random() < 0.5) and Theme.Accent or Theme.Accent2,
            BackgroundTransparency = 0.15, BorderSizePixel = 0, ZIndex = 0,
        }, partLayer)
        addCorner(p, 999)
        local dur = math.random(30, 70) / 10
        TweenService:Create(p, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
            Position = UDim2.fromScale(math.clamp(p.Position.X.Scale + (math.random(-15, 15) / 100), 0, 1), -0.08),
            BackgroundTransparency = 1,
        }):Play()
        task.delay(dur, function() pcall(function() p:Destroy() end) end)
    end
    for _ = 1, 14 do
        task.delay(math.random() * 40 / 10, spawnParticle)
    end

    local tok = gateToken
    task.spawn(function()
        local t = 0
        while parent.Parent and gateToken == tok and Runtime.alive do
            t += 0.05
            pcall(function()
                agrad.Rotation = (t * 12) % 360
                grid.Position = UDim2.fromOffset(-30 + (t * 8) % 30, -30 + (t * 6) % 30)
                for i, orb in ipairs(orbs) do
                    orb.Position = UDim2.fromScale(
                        0.5 + 0.35 * math.sin(t * (0.3 + i * 0.12) + i),
                        0.5 + 0.35 * math.cos(t * (0.24 + i * 0.1) + i * 1.7))
                end
            end)
            task.wait(0.05)
        end
    end)
    task.spawn(function()
        while parent.Parent and gateToken == tok and Runtime.alive do
            spawnParticle()
            task.wait(0.22)
        end
    end)
    return clip
end

local function buildGate()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local fit = math.clamp(math.min((vp.X - 40) / 440, (vp.Y - 40) / 500), 0.55, 1)

    local GATE_W, GATE_H = 420, 480

    local KeyFrame = create("Frame", {
        Name = "KeyFrame",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(GATE_W, GATE_H),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
    }, ScreenGui)
    addCorner(KeyFrame, 16)
    addStroke(KeyFrame, Theme.Hairline, 1, 0.4)
    local gateBorder = addGradientBorder(KeyFrame, 1.4)
    local basePos = KeyFrame.Position

    buildGateBackdrop(KeyFrame)

    local gateTitle = create("TextLabel", {
        Position = UDim2.new(0, 0, 0, 14), Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1, Text = "EKANTO // SECURE SHELL", TextSize = 16, ZIndex = 2,
    }, KeyFrame)
    local titleGrad = create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Accent),
            ColorSequenceKeypoint.new(0.5, Theme.Accent2),
            ColorSequenceKeypoint.new(1, Theme.Accent),
        }),
    }, gateTitle)
    for _, c in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
        local ax, ay = c[1], c[2]
        local ox = ax == 0 and 10 or -10
        local oy = ay == 0 and 10 or -10
        local bk = create("Frame", {
            AnchorPoint = Vector2.new(ax, ay), Position = UDim2.new(ax, ox, ay, oy),
            Size = UDim2.fromOffset(16, 2), BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
        }, KeyFrame)
        local bv = create("Frame", {
            AnchorPoint = Vector2.new(ax, ay), Position = UDim2.new(ax, ox, ay, oy),
            Size = UDim2.fromOffset(2, 16), BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
        }, KeyFrame)
        local fi = TweenInfo.new(0.8, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        task.delay(0.35 + (ax + ay * 2) * 0.1, function()
            pcall(function()
                TweenService:Create(bk, fi, { BackgroundTransparency = 0.35 }):Play()
                TweenService:Create(bv, fi, { BackgroundTransparency = 0.35 }):Play()
            end)
        end)
    end
    local shellSub = create("TextLabel", {
        Position = UDim2.new(0, 0, 0, 38), Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1, Text = "v2.9  •  PREMIUM ACCESS", TextSize = 10,
        TextColor3 = Theme.TextFaint, ZIndex = 2,
    }, KeyFrame)
    shellSub:SetAttribute("NoBoost", true)

    local scanline = create("Frame", {
        Position = UDim2.new(0, 14, 0, -2),
        Size = UDim2.new(1, -28, 0, 2),
        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.5,
        BorderSizePixel = 0, ZIndex = 3,
    }, KeyFrame)
    addCorner(scanline, 1)

    local bootHolder = create("Frame", {
        Position = UDim2.new(0, 26, 0, 62),
        Size = UDim2.new(1, -52, 0, 58),
        BackgroundTransparency = 1, ZIndex = 2,
    }, KeyFrame)
    local bootLines = {
        "> EKANTO SECURE SHELL V2.7",
        "> AIM CORE / LAST PRIORITY ... OK",
        "> AUTH REQUIRED // AWAITING KEY",
    }

    local noiseLabel = create("TextLabel", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 26, 1, -12),
        Size = UDim2.new(1, -52, 0, 14),
        BackgroundTransparency = 1, Text = "",
        TextSize = 10, TextColor3 = Theme.TextFaint,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
    }, KeyFrame)

    local inputBox = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 130),
        Size = UDim2.new(1, -52, 0, 44),
        BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, Visible = false, ZIndex = 2,
    }, KeyFrame)
    addCorner(inputBox, 10)
    local inputStroke = addStroke(inputBox, Theme.Hairline, 1, 0.3)
    local inputLabel = create("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1, Text = "",
        TextSize = 20, TextColor3 = Theme.Accent2,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
    }, inputBox)
    create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(44, 16), BackgroundTransparency = 1,
        Text = "KEY", TextSize = 10, TextColor3 = Theme.TextFaint,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3,
    }, inputBox)

    local hintLabel = create("TextLabel", {
        Position = UDim2.new(0, 0, 0, 180), Size = UDim2.new(1, 0, 0, 12),
        BackgroundTransparency = 1,
        Text = "keyboard or tap the keypad below",
        TextSize = 10, TextColor3 = Theme.TextFaint,
        Visible = false, ZIndex = 2,
    }, KeyFrame)
    local statusLabel = create("TextLabel", {
        Position = UDim2.new(0, 0, 0, 196), Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1, Text = "",
        TextSize = 13, TextColor3 = Theme.Accent, ZIndex = 2,
    }, KeyFrame)

    local keypad = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 222),
        Size = UDim2.new(1, -52, 0, 154),
        BackgroundTransparency = 1, Visible = false, Active = true, ZIndex = 2,
    }, KeyFrame)
    create("UIGridLayout", {
        CellSize = UDim2.new(1 / 3, -6, 0, 33),
        CellPadding = UDim2.fromOffset(7, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }, keypad)

    local verifyBtn = create("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 386),
        Size = UDim2.new(1, -52, 0, 40),
        BackgroundColor3 = Theme.Surface, Text = "VERIFY",
        TextSize = 16, AutoButtonColor = false, BorderSizePixel = 0, Visible = false, ZIndex = 2,
    }, KeyFrame)
    addCorner(verifyBtn, 10)
    local vStroke = addStroke(verifyBtn, Theme.Accent, 1.2, 0)
    track(verifyBtn.MouseEnter:Connect(function()
        TweenService:Create(verifyBtn, HOVER_INFO, { BackgroundColor3 = Theme.Surface2 }):Play()
        TweenService:Create(vStroke, HOVER_INFO, { Color = Theme.Accent2 }):Play()
    end))
    track(verifyBtn.MouseLeave:Connect(function()
        TweenService:Create(verifyBtn, HOVER_INFO, { BackgroundColor3 = Theme.Surface }):Play()
        TweenService:Create(vStroke, HOVER_INFO, { Color = Theme.Accent }):Play()
    end))

    verifyBtn.ClipsDescendants = true
    local vScale = create("UIScale", { Scale = 1 }, verifyBtn)
    local vShine = create("Frame", {
        Size = UDim2.new(0.3, 0, 1, 0), Position = UDim2.fromScale(-0.4, 0),
        BackgroundColor3 = Theme.White, BackgroundTransparency = 0.82,
        BorderSizePixel = 0, ZIndex = 3,
    }, verifyBtn)
    vShine:SetAttribute("NoTheme", true)
    create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, vShine)
    track(verifyBtn.MouseButton1Down:Connect(function()
        TweenService:Create(vScale, HOVER_INFO, { Scale = 0.96 }):Play()
    end))
    track(verifyBtn.MouseButton1Up:Connect(function()
        TweenService:Create(vScale, SPRING_INFO, { Scale = 1 }):Play()
    end))
    track(verifyBtn.MouseLeave:Connect(function()
        TweenService:Create(vScale, SPRING_INFO, { Scale = 1 }):Play()
    end))
    task.spawn(function()
        local tok = gateToken
        while KeyFrame and KeyFrame.Parent and gateToken == tok and Runtime.alive do
            task.wait(2.4)
            if not (vShine and vShine.Parent) then break end
            vShine.Position = UDim2.fromScale(-0.4, 0)
            local tw = TweenService:Create(vShine,
                TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                { Position = UDim2.fromScale(1.1, 0) })
            tw:Play()
            tw.Completed:Wait()
        end
    end)

    local padButtons = {}
    local padKeys = { "1","2","3","4","5","6","7","8","9","CLR","0","DEL" }
    -- Declare handlers before connecting callbacks so buttons never resolve
    -- to accidental globals. The same path handles mouse and touch input.
    local pushChar, backspace, clearAll
    for i, label in ipairs(padKeys) do
        local b = create("TextButton", {
            LayoutOrder = i, Text = label, TextSize = 15,
            BackgroundColor3 = Theme.Surface, AutoButtonColor = false, BorderSizePixel = 0,
            TextColor3 = (label == "CLR" or label == "DEL") and Theme.Accent2 or Theme.Text,
            Active = true, Selectable = true, ZIndex = 3,
        }, keypad)
        addCorner(b, 9)
        addStroke(b, Theme.Hairline, 1, 0.6)
        local bScale = create("UIScale", { Scale = 1 }, b)
        padButtons[i] = { b = b, scale = bScale }
        track(b.MouseEnter:Connect(function()
            TweenService:Create(b, HOVER_INFO, { BackgroundColor3 = Theme.Surface2 }):Play()
        end))
        track(b.MouseLeave:Connect(function()
            TweenService:Create(b, HOVER_INFO, { BackgroundColor3 = Theme.Surface }):Play()
        end))
        track(b.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            bScale.Scale = 0.88
            TweenService:Create(bScale, SPRING_INFO, { Scale = 1 }):Play()
            b.BackgroundColor3 = Theme.Accent
            TweenService:Create(b, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { BackgroundColor3 = Theme.Surface }):Play()
            if label == "CLR" then clearAll()
            elseif label == "DEL" then backspace()
            else pushChar(label) end
        end))
    end

    local buffer = ""
    local MAX_LEN = 12
    local inputReady = false
    local busy = false
    local attempts = 0

    local function renderInput(cursorOn)
        inputLabel.Text = string.rep("*", #buffer) .. (cursorOn and "_" or " ")
    end
    renderInput(true)

    local inputScale = create("UIScale", { Scale = 1 }, inputBox)
    local function pulseInput()
        inputScale.Scale = 1.03
        TweenService:Create(inputScale, SPRING_INFO, { Scale = 1 }):Play()
        if not busy then
            inputStroke.Color = Theme.Accent2
            TweenService:Create(inputStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Color = Theme.Hairline }):Play()
        end
    end

    pushChar = function(c)
        if not inputReady or busy then return end
        if #buffer < MAX_LEN then
            buffer = buffer .. c
            renderInput(true)
            pulseInput()
        end
    end
    backspace = function()
        if not inputReady or busy then return end
        buffer = string.sub(buffer, 1, -2)
        renderInput(true)
    end
    clearAll = function()
        if not inputReady or busy then return end
        buffer = ""
        renderInput(true)
    end

    task.spawn(function()
        local tok = gateToken
        local t = 0
        while KeyFrame and KeyFrame.Parent and gateToken == tok and Runtime.alive do
            t += 0.03
            pcall(function() titleGrad.Offset = Vector2.new(math.sin(t * 1.2) * 0.5, 0) end)
            task.wait(0.03)
        end
    end)

    -- animated glow border pulse
    task.spawn(function()
        local tok = gateToken
        local on = true
        while KeyFrame.Parent and gateToken == tok and Runtime.alive do
            TweenService:Create(gateBorder, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                { Transparency = on and 0.05 or 0.4, Thickness = on and 1.8 or 1.2 }):Play()
            on = not on
            task.wait(1.4)
        end
    end)

    task.spawn(function()
        local tok = gateToken
        while KeyFrame and KeyFrame.Parent and gateToken == tok do
            scanline.Position = UDim2.new(0, 14, 0, -2)
            local tw = TweenService:Create(scanline,
                TweenInfo.new(2.4, Enum.EasingStyle.Linear),
                { Position = UDim2.new(0, 14, 1, 0) })
            tw:Play()
            tw.Completed:Wait()
        end
    end)

    task.spawn(function()
        local tok = gateToken
        while KeyFrame and KeyFrame.Parent and gateToken == tok do
            local hex = ""
            for _ = 1, 8 do
                local r = math.random(1, 16); hex = hex .. string.sub("0123456789ABCDEF", r, r)
            end
            noiseLabel.Text = "0x" .. hex .. "  //  MEM " .. math.random(34, 62) .. "%  //  NET OK"
            task.wait(0.12)
        end
    end)

    task.spawn(function()
        local tok = gateToken
        local on = true
        while KeyFrame and KeyFrame.Parent and gateToken == tok do
            if inputReady and not busy then renderInput(on) end
            on = not on
            task.wait(0.4)
        end
    end)

    task.spawn(function()
        task.wait(0.4)
        for i, line in ipairs(bootLines) do
            if not (KeyFrame and KeyFrame.Parent) then return end
            local lbl = create("TextLabel", {
                Position = UDim2.new(0, 0, 0, (i - 1) * 19),
                Size = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1, Text = "",
                TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
                TextColor3 = (i == #bootLines) and Theme.Accent2 or Theme.TextDim,
            }, bootHolder)
            for j = 1, #line do
                if not lbl.Parent then return end
                lbl.Text = string.sub(line, 1, j)
                task.wait(0.018)
            end
            task.wait(0.15)
        end
        if KeyFrame and KeyFrame.Parent then
            inputReady = true
            inputBox.Visible = true
            hintLabel.Visible = true
            verifyBtn.Visible = true
            keypad.Visible = true
            statusLabel.Text = "AWAITING KEY..."
            pcall(function()
                local rise = TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                inputBox.Position = UDim2.new(0.5, 0, 0, 144)
                TweenService:Create(inputBox, rise, { Position = UDim2.new(0.5, 0, 0, 130) }):Play()
                verifyBtn.Position = UDim2.new(0.5, 0, 0, 400)
                TweenService:Create(verifyBtn, rise, { Position = UDim2.new(0.5, 0, 0, 386) }):Play()
                for i, pb in ipairs(padButtons) do
                    pb.scale.Scale = 0.5
                    pb.b.BackgroundTransparency = 1
                    task.delay(0.05 + i * 0.035, function()
                        pcall(function()
                            TweenService:Create(pb.scale, SPRING_INFO, { Scale = 1 }):Play()
                            TweenService:Create(pb.b, rise, { BackgroundTransparency = 0 }):Play()
                        end)
                    end)
                end
            end)
        end
    end)

    local function scramble(label, finalText, duration)
        local chars = "ABCDEF0123456789#$%&@!?"
        local steps = math.max(1, math.floor(duration / 0.03))
        for i = 1, steps do
            if not (label and label.Parent) then return end
            local n = math.floor(#finalText * (i / steps))
            local s = string.sub(finalText, 1, n)
            for _ = n + 1, #finalText do
                s = s .. string.sub(chars, math.random(1, #chars), math.random(1, #chars))
            end
            label.Text = s
            task.wait(0.03)
        end
        if label and label.Parent then label.Text = finalText end
    end

    local function fadeOutAndDestroy(root, duration)
        gateToken += 1
        local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local function fade(inst)
            pcall(function()
                if inst:IsA("GuiObject") then
                    TweenService:Create(inst, info, { BackgroundTransparency = 1 }):Play()
                end
                if TEXT_CLASSES[inst.ClassName] then
                    TweenService:Create(inst, info, { TextTransparency = 1 }):Play()
                end
                if inst:IsA("UIStroke") then
                    TweenService:Create(inst, info, { Transparency = 1 }):Play()
                end
            end)
        end
        fade(root)
        for _, d in ipairs(root:GetDescendants()) do fade(d) end
        task.wait(duration + 0.05)
        pcall(function() root:Destroy() end)
    end

    local function attemptVerify()
        if busy or not Runtime.alive then return end
        busy = true
        if checkKey(buffer) then
            statusLabel.TextColor3 = Theme.Accent2
            task.spawn(function()
                pcall(scramble, statusLabel, "ACCESS GRANTED // WELCOME, OPERATOR", 0.7)
                TweenService:Create(inputStroke, TweenInfo.new(0.3), { Color = Theme.Accent2, Transparency = 0 }):Play()
                Cfg.verifiedAt = os.time()
                pcall(saveConfig)
                task.wait(0.5)
                local ks = KeyFrame:FindFirstChildOfClass("UIScale")
                if ks then
                    TweenService:Create(ks, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
                        { Scale = ks.Scale * 0.92 }):Play()
                end
                pcall(function() fadeOutAndDestroy(KeyFrame, 0.35) end)
                task.wait(0.3)
                guard("Unlock FX", nil, UI.unlockBoom)
                if not Cfg.liteUI then task.wait(1.9) end
                if pcall(buildMain) then
                    guard("Panel FX", nil, UI.embers, Main)
                    guard("Panel FX", nil, UI.navIntro, Main)
                end
            end)
        else
            attempts += 1
            statusLabel.TextColor3 = Theme.Red
            statusLabel.Text = "ACCESS DENIED // INVALID KEY [" .. attempts .. "]"
            pcall(UI.flash, Theme.Red, "ACCESS DENIED")
            TweenService:Create(inputStroke, TweenInfo.new(0.1), { Color = Theme.Red, Transparency = 0 }):Play()
            task.spawn(function()
                pcall(function()
                    for i = 1, 12 do
                        if not (KeyFrame and KeyFrame.Parent) then break end
                        local amp = math.max(1, math.floor(7 - i * 0.5))
                        KeyFrame.Position = UDim2.new(basePos.X.Scale, math.random(-amp, amp),
                            basePos.Y.Scale, math.random(-amp, amp))
                        task.wait(0.03)
                    end
                    if KeyFrame and KeyFrame.Parent then KeyFrame.Position = basePos end
                    TweenService:Create(inputStroke, TweenInfo.new(0.4), { Color = Theme.Hairline }):Play()
                end)
                buffer = ""
                pcall(renderInput, true)
                task.wait(0.3)
                busy = false
            end)
        end
    end

    track(verifyBtn.MouseButton1Click:Connect(attemptVerify))

    track(UserInputService.InputBegan:Connect(function(input)
        if not (KeyFrame and KeyFrame.Parent) or not inputReady or busy then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local kc, v = input.KeyCode, input.KeyCode.Value
        if kc == Enum.KeyCode.Return or kc == Enum.KeyCode.KeypadEnter then
            task.spawn(attemptVerify)
        elseif kc == Enum.KeyCode.BackSpace then
            backspace()
        elseif kc == Enum.KeyCode.Escape then
            clearAll()
        else
            local c = nil
            if v >= Enum.KeyCode.Zero.Value and v <= Enum.KeyCode.Nine.Value then
                c = tostring(v - Enum.KeyCode.Zero.Value)
            else
                pcall(function()
                    if v >= Enum.KeyCode.KeypadZero.Value and v <= Enum.KeyCode.KeypadNine.Value then
                        c = tostring(v - Enum.KeyCode.KeypadZero.Value)
                    end
                end)
            end
            if not c and v >= Enum.KeyCode.A.Value and v <= Enum.KeyCode.Z.Value then
                c = string.char(65 + (v - Enum.KeyCode.A.Value))
            end
            if c then pushChar(c) end
        end
    end))

    local kScale = create("UIScale", { Scale = ENTRY_START_SCALE * fit }, KeyFrame)
    TweenService:Create(kScale, ENTRY_INFO, { Scale = fit }):Play()
    guard("Gate FX", nil, UI.panelFx, KeyFrame, KeyFrame, kScale, "Gate Panel FX")
    guard("Gate FX", nil, UI.gateFx, KeyFrame, gateTitle)
    guard("Gate FX", nil, UI.embers, KeyFrame)
    guard("Gate FX", nil, UI.hyper, KeyFrame, "Gate Hyper")
end

-- ============================================================
-- 11. BOOT
-- ============================================================
pcall(function()
    local old = getGuiParent():FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

do
    local okLoad, hadFile = pcall(loadConfig)
    if not (okLoad and hadFile) and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        Cfg.textBoost = 2
    end
    pcall(setThemeColors, Cfg.theme)
    Theme.Font = fontPreset(Cfg.font).font
end

ScreenGui = create("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
})
pcall(function()
    if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
end)
ScreenGui.Parent = getGuiParent()

track(ScreenGui.Destroying:Connect(fullCleanup))
Toast.init(ScreenGui)
Tooltip.init(ScreenGui)
Sfx.init(ScreenGui)

do
    local t = 0
    Loop.register("Visuals", function(dt)
        t += dt
        if Cfg.liteUI then
            for _, step in pairs(countups) do pcall(step, dt) end
            return
        end
        local speedMul = 1
        if Main and Main.Visible then
            pcall(function()
                local m = UserInputService:GetMouseLocation()
                local center = Main.AbsolutePosition + Main.AbsoluteSize * 0.5
                local d = (m - center).Magnitude
                speedMul = 1 + math.clamp(1 - d / 600, 0, 1) * 2.5
            end)
        end
        local gradT = t * 70 * speedMul
        for i = #animatedGradients, 1, -1 do
            local g = animatedGradients[i]
            if g and g.Parent then
                g.Rotation = gradT % 360
            else
                table.remove(animatedGradients, i)
            end
        end
        for _, step in pairs(countups) do
            pcall(step, dt)
        end
    end, { keep = true })
    Loop.register("Theme tween", ThemeFx.step, { keep = true })
    Loop.register("FOV circle", FovCircle.refresh, { interval = 0.05, keep = true })
    Loop.start()
end

do
    local age = type(Cfg.verifiedAt) == "number" and (os.time() - Cfg.verifiedAt) or math.huge
    if age >= 0 and age < KEY_REMEMBER_SECONDS then
        local ok, err = pcall(buildMain)
        if ok then
            guard("Panel FX", nil, UI.embers, Main)
            guard("Panel FX", nil, UI.navIntro, Main)
        end
        if not ok then
            warn("[EKANTO] buildMain failed: " .. tostring(err))
            buildGate()
        end
    else
        buildGate()
    end
end