--fiz tcomp a um seculo mas essa eh uma maquina de turing multifita(3 fitas)
-- o script é executado se vc rodar (lua day02.lua < input.txt)
--happy coding lolol
local colors = { "r", "o", "y", "g", "b", "v" }
local syms1  = { "r", "o", "y", "g", "b", "v", "_" }

-- delta[state][s1][s2] = { next_state, move1, move2, write3, move3 }
local delta = { READ = {}, SEEK = {} }

for _, s1 in ipairs(syms1) do
    delta.READ[s1] = {}
    delta.SEEK[s1] = {}

    for _, s2 in ipairs(colors) do
        if s1 == "_" then
            delta.READ[s1][s2] = { "HALT", 0, 0, "_", 0 }
            delta.SEEK[s1][s2] = { "HALT", 0, 0, "_", 0 }
        else
            -- READ: starta a fita 2 e marca 1 na Fita 3
            delta.READ[s1][s2] = { "SEEK", 0, 1, "1", 1 }

            -- SEEK: se achou a cor na Fita 2, avança a Fita 1 e vai pra READ; caso contrario continua
            if s1 == s2 then
                delta.SEEK[s1][s2] = { "READ", 1, 0, "_", 0 }
            else
                delta.SEEK[s1][s2] = { "SEEK", 0, 1, "1", 1 }
            end
        end
    end
end

-- Fita 1: entrada
local raw = io.read("*a")
local tape1 = {}
for _, c in ipairs({ "r", "v", "b", "g", "y", "o" }) do
    for ch in raw:gmatch(c) do
        tape1[#tape1 + 1] = ch
    end
end

-- Fita 2: fita infinita sem estourar a memória do sistema com a metatable __index do lua
local tape2 = setmetatable({}, {
    __index = function(_, i)
        return colors[(i - 1) % 6 + 1]
    end
})

-- Fita 3: contador unário
local tape3 = {}

local head1, head2, head3 = 1, 1, 1
local state = "READ"

while state ~= "HALT" do
    local s1 = tape1[head1] or "_"
    local s2 = tape2[head2]
    local tr = delta[state][s1][s2]

    state = tr[1]
    head1 = head1 + tr[2]
    head2 = head2 + tr[3]
    tape3[head3] = tr[4]
    head3 = head3 + tr[5]
end

-- loop pra contar quantos 1 tem na fita 3
local dist = 0
for i = 1, #tape3 do
    if tape3[i] == "1" then
        dist = dist + 1
    end
end

print("distance:", dist)