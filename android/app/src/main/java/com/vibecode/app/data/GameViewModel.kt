package com.vibecode.app.data

import android.app.Application
import android.content.Context
import android.util.Log
import androidx.lifecycle.AndroidViewModel
import com.vibecode.app.audio.SoundPlayer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import org.json.JSONArray
import org.json.JSONObject

data class GameState(
    val discovered: List<String> = emptyList(),
    val selected: String? = null,
    val legendaryId: String? = null,
    val trophyAwarded: Boolean = false,
    val pendingTrophyReveal: Boolean = false,
    val pendingLegendaryReveal: Boolean = false,
    /** creature id -> slot name -> accessory id */
    val outfits: Map<String, Map<String, String>> = emptyMap(),
    val soundOn: Boolean = false,
    val musicOn: Boolean = true,
    val calmMotion: Boolean = false,
    val bubblePops: Int = 0,
) {
    val legendary get() = Legendary.find(legendaryId)

    val discoveredRecipes get() = discovered.mapNotNull { Catalogue.recipes[it] }.filter { Catalogue.isPlayable(it.id) }

    val unlocked get() = discoveredRecipes + listOfNotNull(legendary?.recipe)

    fun isUnlocked(id: String) = legendary?.id == id || (id in discovered && Catalogue.isPlayable(id))

    val active: Recipe? get() = selected?.takeIf { isUnlocked(it) }?.let { Catalogue.anyRecipe(it) } ?: unlocked.firstOrNull()

    val featuredFound get() = Catalogue.playable.count { it.id in discovered }

    fun outfit(id: String): Map<Slot, String> = buildMap {
        outfits[id]?.forEach { (slot, accessory) ->
            val a = Accessory.byId[accessory]
            if (a != null && a.slot.name == slot) put(a.slot, a.id)
        }
    }
}

class GameViewModel(app: Application) : AndroidViewModel(app) {
    private val prefs = app.getSharedPreferences("wacky", Context.MODE_PRIVATE)
    private val sounds = SoundPlayer(app)
    private var visible = false
    private val _state: MutableStateFlow<GameState>
    val state: StateFlow<GameState>

    init {
        Catalogue.load(app)
        WardrobeFit.load(app)
        _state = MutableStateFlow(load())
        state = _state.asStateFlow()
    }

    fun play(effect: String) {
        if (_state.value.soundOn) sounds.play(effect)
    }

    private fun update(change: (GameState) -> GameState) {
        _state.value = change(_state.value)
        save()
    }

    private fun awarded(s: GameState): GameState =
        if (!s.trophyAwarded && Catalogue.playable.isNotEmpty() && s.featuredFound >= Catalogue.playable.size) {
            s.copy(trophyAwarded = true, pendingTrophyReveal = true)
        } else s

    /** Returns true when the creature is new to the collection. */
    fun discover(id: String): Boolean {
        if (!Catalogue.isPlayable(id) || id in _state.value.discovered) return false
        Log.i(TAG, "discovered $id")
        update { awarded(it.copy(discovered = it.discovered + id)) }
        return true
    }

    fun select(id: String) = update { it.copy(selected = id) }
    fun setSound(on: Boolean) = update { it.copy(soundOn = on) }
    fun setMusic(on: Boolean) {
        update { it.copy(musicOn = on) }
        sounds.setMusic(on && visible)
    }

    fun setVisible(shown: Boolean) {
        visible = shown
        sounds.setMusic(shown && _state.value.musicOn)
    }

    fun setCalm(on: Boolean) = update { it.copy(calmMotion = on) }
    fun popBubble() = update { it.copy(bubblePops = it.bubblePops + 1) }
    fun finishTrophyReveal() = update { it.copy(pendingTrophyReveal = false) }
    fun finishLegendaryReveal() = update { it.copy(pendingLegendaryReveal = false) }

    /** Picks and saves the dragon on the first ritual; afterwards returns the same one. Null if it couldn't be saved. */
    fun completeRitual(): Legendary? {
        val before = _state.value
        if (!before.trophyAwarded) return null
        before.legendary?.let { return it }
        val pick = Legendary.all.random()
        _state.value = before.copy(legendaryId = pick.id, pendingLegendaryReveal = true)
        if (!save(now = true)) {
            _state.value = before
            return null
        }
        return pick
    }

    /** Wear an item; tapping the worn item takes it off. */
    fun toggle(accessory: Accessory, id: String) = update { s ->
        val current = s.outfits[id].orEmpty()
        val slot = accessory.slot.name
        val next = if (current[slot] == accessory.id) current - slot else current + (slot to accessory.id)
        s.copy(outfits = if (next.isEmpty()) s.outfits - id else s.outfits + (id to next))
    }

    fun clearOutfit(id: String) = update { it.copy(outfits = it.outfits - id) }

    fun resetAll() = update { GameState(soundOn = it.soundOn, musicOn = it.musicOn, calmMotion = it.calmMotion) }

    private fun load(): GameState {
        val text = prefs.getString(KEY, null) ?: return GameState()
        return try {
            val o = JSONObject(text)
            val list = o.optJSONArray("discovered") ?: JSONArray()
            val outfits = o.optJSONObject("outfits") ?: JSONObject()
            val legendary = Legendary.find(o.optString("legendaryID"))?.id
            var s = GameState(
                discovered = List(list.length()) { list.getString(it) }.filter { Catalogue.recipes[it] != null }.distinct(),
                legendaryId = legendary,
                trophyAwarded = o.optBoolean("trophyAwarded"),
                pendingTrophyReveal = o.optBoolean("pendingTrophyReveal"),
                pendingLegendaryReveal = o.optBoolean("pendingLegendaryReveal") && legendary != null,
                outfits = outfits.keys().asSequence().associateWith { id ->
                    val slots = outfits.getJSONObject(id)
                    slots.keys().asSequence().associateWith { slots.getString(it) }
                },
                soundOn = o.optBoolean("sound"),
                musicOn = o.optBoolean("music", true),
                calmMotion = o.optBoolean("reduceMotion"),
            )
            val selected = o.optString("selected")
            if (s.isUnlocked(selected)) s = s.copy(selected = selected)
            awarded(s)
        } catch (e: Exception) {
            Log.e(TAG, "could not read save", e)
            GameState()
        }
    }

    private fun save(now: Boolean = false): Boolean {
        val s = _state.value
        val outfits = JSONObject()
        s.outfits.forEach { (id, slots) -> outfits.put(id, JSONObject(slots)) }
        val o = JSONObject()
            .put("version", 3)
            .put("discovered", JSONArray(s.discovered))
            .put("selected", s.selected ?: "")
            .put("legendaryID", s.legendaryId ?: "")
            .put("trophyAwarded", s.trophyAwarded)
            .put("pendingTrophyReveal", s.pendingTrophyReveal)
            .put("pendingLegendaryReveal", s.pendingLegendaryReveal)
            .put("outfits", outfits)
            .put("sound", s.soundOn)
            .put("music", s.musicOn)
            .put("reduceMotion", s.calmMotion)
        val edit = prefs.edit().putString(KEY, o.toString())
        return if (now) edit.commit() else true.also { edit.apply() }
    }

    override fun onCleared() = sounds.release()

    private companion object {
        const val TAG = "Game"
        const val KEY = "wacky.save.v1"
    }
}
