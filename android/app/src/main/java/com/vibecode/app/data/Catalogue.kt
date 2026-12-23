package com.vibecode.app.data

import android.content.Context
import android.util.Log
import org.json.JSONObject

data class Ingredient(val id: String, val name: String, val group: String) {
    val art get() = "ing_$id"
}

data class Recipe(
    val id: String,
    val name: String,
    val funFact: String,
    val a: String,
    val b: String,
    val featuredNumber: Int? = null,
) {
    val art get() = "cr_special-$id"
}

/** All game data, built once from the bundled catalogue. */
object Catalogue {
    val groupOrder = listOf(
        "Animals", "Wild Animals", "Dinosaurs", "Sea Creatures",
        "Food & Treats", "Magical & Fantasy", "Objects & Chaos", "Bonus Buddies",
    )

    var ingredients: List<Ingredient> = emptyList()
        private set
    var byId: Map<String, Ingredient> = emptyMap()
        private set
    var recipes: Map<String, Recipe> = emptyMap()
        private set

    /** Recipes with finished, painted art. Only these can be mixed. */
    var playable: List<Recipe> = emptyList()
        private set
    private var playableIds: Set<String> = emptySet()

    fun load(context: Context) {
        if (ingredients.isNotEmpty()) return
        try {
            val json = JSONObject(context.assets.open("catalogue.json").bufferedReader().use { it.readText() })
            val ing = json.getJSONArray("ingredients")
            ingredients = List(ing.length()) {
                val o = ing.getJSONObject(it)
                Ingredient(o.getString("id"), o.getString("name"), o.getString("group"))
            }
            byId = ingredients.associateBy { it.id }
            val featured = json.getJSONArray("featured")
            val list = List(featured.length()) {
                val o = featured.getJSONObject(it)
                Recipe(o.getString("id"), o.getString("name"), o.getString("fun"), o.getString("a"), o.getString("b"), o.getInt("number"))
            }
            val art = context.assets.list("img").orEmpty().toSet()
            playable = list.filter { "${it.art}.webp" in art }
            playableIds = playable.map { it.id }.toSet()
            recipes = list.associateBy { it.id }
            Log.i("Catalogue", "${ingredients.size} ingredients, ${playable.size} playable creatures")
        } catch (e: Exception) {
            Log.e("Catalogue", "could not load catalogue", e)
        }
    }

    fun isPlayable(id: String) = id in playableIds

    fun anyRecipe(id: String): Recipe? = recipes[id] ?: Legendary.find(id)?.recipe

    val firstOptions: Set<String> get() = playable.flatMap { listOf(it.a, it.b) }.toSet()

    fun mates(first: String): Set<String> =
        playable.mapNotNull { if (it.a == first) it.b else if (it.b == first) it.a else null }.toSet()

    fun playableRecipe(a: String, b: String): Recipe? =
        playable.firstOrNull { (it.a == a && it.b == b) || (it.a == b && it.b == a) }

    fun parts(recipe: Recipe): Pair<Ingredient, Ingredient>? {
        val x = byId[recipe.a] ?: return null
        val y = byId[recipe.b] ?: return null
        return x to y
    }
}

/** Gentle, deterministic flavour text derived from the recipe. */
object Flavour {
    private fun hash(s: String): Long {
        var n = 0
        for (c in s) n = n * 31 + c.code
        return n.toLong() and 0xFFFFFFFFL
    }

    private val personalities = listOf(
        "Bouncy, playful and always giggling!", "Curious about absolutely everything!",
        "Cuddly, cheerful and a bit clumsy!", "Super silly and loves a good dance!",
        "Brave, bubbly and full of surprises!", "Sleepy in the morning, zoomy at night!",
    )
    private val snacks = listOf("Rainbow sprinkles", "Banana bites", "Bubble tea", "Jungle berries", "Cheesy crackers", "Star-shaped cookies")

    fun personality(r: Recipe) = personalities[(hash(r.id) % personalities.size).toInt()]

    fun snack(r: Recipe): String {
        for (id in listOf(r.a, r.b)) {
            val i = Catalogue.byId[id]
            if (i != null && i.group == "Food & Treats") return "${i.name} (obviously!)"
        }
        return snacks[(hash(r.id + "snack") % snacks.size).toInt()]
    }
}
