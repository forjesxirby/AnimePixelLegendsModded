local BoostConfig = {}

BoostConfig.Presets = {
    Normal = {
        Damage = 1,
        Luck = 1,
        XP = 1,
        Gems = 1,
        Drops = 1,
        Speed = 1
    },

    Balanced = {
        Damage = 2,
        Luck = 2,
        XP = 2,
        Gems = 2,
        Drops = 2,
        Speed = 1
    },

    Power = {
        Damage = 10,
        Luck = 5,
        XP = 10,
        Gems = 10,
        Drops = 10,
        Speed = 2
    },

    Extreme = {
        Damage = 100,
        Luck = 10,
        XP = 100,
        Gems = 100,
        Drops = 100,
        Speed = 3
    },

    Ultimate = {
        Damage = 1000,
        Luck = 100,
        XP = 1000,
        Gems = 1000,
        Drops = 1000,
        Speed = 5
    }
}

BoostConfig.Limits = {
    Damage = 1000,
    Luck = 100,
    XP = 1000,
    Gems = 1000,
    Drops = 1000,
    Speed = 10
}

return BoostConfig
