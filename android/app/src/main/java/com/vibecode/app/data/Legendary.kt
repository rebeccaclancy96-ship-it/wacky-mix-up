package com.vibecode.app.data

enum class Ability { RainbowBubbles, ShootingStars, CloudFloat }

/** The three secret dragons. Exactly one is assigned per save, once, by the ritual. */
data class Legendary(
    val id: String,
    val name: String,
    val personality: String,
    val snack: String,
    val abilityName: String,
    val ability: Ability,
) {
    val recipe get() = Recipe(id, name, abilityName, "rainbow", "star")

    companion object {
        val ritualIngredients = setOf("rainbow", "star", "cloud")
        val all = listOf(
            Legendary("legendary_prism_puff", "Prism Puff", "Bubbly and adventurous!", "Rainbow berries",
                "Blows colourful rainbow bubbles", Ability.RainbowBubbles),
            Legendary("legendary_stardust", "Stardust", "Curious, sleepy and magical!", "Moon biscuits",
                "Makes a gentle shower of shooting stars", Ability.ShootingStars),
            Legendary("legendary_nimbus_noodle", "Nimbus Noodle", "Goofy, cuddly and bouncy!", "Cloud puffs",
                "Floats on a soft little cloud", Ability.CloudFloat),
        )

        fun find(id: String?) = all.firstOrNull { it.id == id }
    }
}

enum class Slot { Head, Face, Neck, Body, Back, Hand }

data class Accessory(val id: String, val name: String, val slot: Slot) {
    val art get() = "acc_$id"

    companion object {
        val all = listOf(
            Accessory("cap", "Paw Cap", Slot.Head),
            Accessory("crown", "Royal Crown", Slot.Head),
            Accessory("wizard-hat", "Wizard Hat", Slot.Head),
            Accessory("sunglasses", "Cool Shades", Slot.Face),
            Accessory("pink-bow", "Pink Bow", Slot.Head),
            Accessory("bow-tie", "Bow Tie", Slot.Neck),
            Accessory("scarf", "Cosy Scarf", Slot.Neck),
            Accessory("medal", "Gold Medal", Slot.Neck),
            Accessory("donut-ring", "Donut Float", Slot.Body),
            Accessory("swim-ring", "Splash Ring", Slot.Body),
            Accessory("wings", "Fairy Wings", Slot.Back),
            Accessory("wand", "Magic Wand", Slot.Hand),
        )
        val byId = all.associateBy { it.id }
    }
}
