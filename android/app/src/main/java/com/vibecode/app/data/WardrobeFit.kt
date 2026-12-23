package com.vibecode.app.data

import android.content.Context
import android.util.Log
import org.json.JSONObject
import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

/**
 * Port of the wardrobe fit kit's geometry. Profile coordinates are normalized to the full
 * original creature image, including its transparent margin.
 */
object WardrobeFit {
    private class Creature(
        val width: Float, val height: Float,
        val head: List<Float>?, val eyes: List<Float>?, val neck: List<Float>?,
        val back: List<Float>?, val waist: List<Float>?, val grip: List<Float>?,
        val wings: Boolean, val headgear: Boolean,
    )

    private class Item(
        val slot: String, val pivot: List<Float>, val factor: Float, val layer: String,
        val splitY: Float, val width: Float, val height: Float,
        val lensLeft: List<Float>?, val lensRight: List<Float>?,
    )

    enum class Clip { None, Top, Bottom }

    data class Placed(
        val id: String, val slot: String, val width: Float, val height: Float,
        val centerX: Float, val centerY: Float, val angle: Float,
        val layer: String, val splitY: Float, val clip: Clip = Clip.None,
    )

    class Stage(
        val x: Float, val y: Float, val width: Float, val height: Float,
        val back: List<Placed>, val front: List<Placed>,
    )

    private var creatures: Map<String, Creature> = emptyMap()
    private var items: Map<String, Item> = emptyMap()

    fun load(context: Context) {
        if (creatures.isNotEmpty()) return
        try {
            val json = JSONObject(context.assets.open("wardrobe_fit_manifest.json").bufferedReader().use { it.readText() })
            fun JSONObject.floats(key: String): List<Float>? =
                optJSONArray(key)?.let { a -> List(a.length()) { a.getDouble(it).toFloat() } }
            fun JSONObject.num(key: String, fallback: Double) = optDouble(key, fallback).toFloat()

            val c = json.getJSONObject("creatures")
            creatures = c.keys().asSequence().associateWith { id ->
                val o = c.getJSONObject(id)
                Creature(
                    o.num("spriteWidth", 1.0), o.num("spriteHeight", 1.0),
                    o.floats("head"), o.floats("eyes"), o.floats("neck"),
                    o.floats("back"), o.floats("waist"), o.floats("grip"),
                    o.optBoolean("intrinsicWings"), o.optBoolean("intrinsicHeadgear"),
                )
            }
            val a = json.getJSONObject("accessories")
            items = a.keys().asSequence().associateWith { id ->
                val o = a.getJSONObject(id)
                Item(
                    o.getString("slot"), o.floats("pivot") ?: listOf(0.5f, 0.5f), o.num("factor", 1.0),
                    o.getString("layer"), o.num("splitY", 0.5), o.num("width", 1.0), o.num("height", 1.0),
                    o.floats("lensLeft"), o.floats("lensRight"),
                )
            }
        } catch (e: Exception) {
            Log.e("WardrobeFit", "could not load fit profiles", e)
        }
    }

    /** Null when the accessory fits, otherwise the reason it can't be worn. */
    fun problem(creatureId: String, accessoryId: String): String? {
        val c = creatures[creatureId] ?: return "Missing fit profile"
        val a = items[accessoryId] ?: return "Missing fit profile"
        return when {
            a.slot == "head" && (c.headgear || c.head == null) -> "This creature already has special headgear."
            a.slot == "face" && c.eyes == null -> "These glasses do not fit this side-facing creature."
            a.slot == "neck" && c.neck == null -> "This creature has no suitable neck position."
            a.slot == "back" && (c.wings || c.back == null) -> "This creature already has wings or no suitable wing attachment."
            a.slot == "waist" && c.waist == null -> "This float does not fit this creature's shape."
            a.slot == "hand" && c.grip == null -> "This creature has no suitable wand-holding pose."
            else -> null
        }
    }

    private fun rad(deg: Float) = Math.toRadians(deg.toDouble()).toFloat()
    private fun deg(rad: Float) = Math.toDegrees(rad.toDouble()).toFloat()

    private fun place(
        id: String, a: Item, tx: Float, ty: Float, width: Float, angle: Float = 0f,
        pivot: List<Float> = a.pivot, height: Float = width * a.height / a.width,
    ): Placed {
        val x = (0.5f - pivot[0]) * width
        val y = (0.5f - pivot[1]) * height
        val r = rad(angle)
        return Placed(
            id, a.slot, width, height,
            tx + x * cos(r) - y * sin(r), ty + x * sin(r) + y * cos(r),
            angle, a.layer, a.splitY,
        )
    }

    private fun placeAccessory(creatureId: String, id: String): Placed? {
        val c = creatures[creatureId] ?: return null
        val a = items[id] ?: return null
        if (problem(creatureId, id) != null) return null
        val e = c.eyes?.takeIf { it.size >= 4 }
        val eyeAngle = if (e != null) deg(atan2((e[3] - e[1]) * c.height, (e[2] - e[0]) * c.width)) else 0f
        fun x(p: List<Float>) = p[0] * c.width
        fun y(p: List<Float>) = p[1] * c.height
        fun w(p: List<Float>) = (p.getOrNull(2) ?: 0f) * c.width

        return when (a.slot) {
            "face" -> {
                val la = a.lensLeft ?: return null
                val lb = a.lensRight ?: return null
                if (e == null) return null
                val lx = e[0] * c.width
                val ly = e[1] * c.height
                val rx = e[2] * c.width
                val ry = e[3] * c.height
                val asset = hypot((lb[0] - la[0]) * a.width, (lb[1] - la[1]) * a.height)
                val scale = hypot(rx - lx, ry - ly) / asset
                val angle = eyeAngle - deg(atan2((lb[1] - la[1]) * a.height, (lb[0] - la[0]) * a.width))
                place(id, a, (lx + rx) / 2, (ly + ry) / 2, a.width * scale, angle,
                    pivot = listOf((la[0] + lb[0]) / 2, (la[1] + lb[1]) / 2))
            }
            "head" -> {
                val h = c.head ?: return null
                var px = x(h)
                var py = y(h)
                var angle = eyeAngle.coerceIn(-14f, 14f)
                if (id == "pink-bow") {
                    px -= w(h) * 0.28f
                    py += w(h) * 0.045f
                    angle -= 10f
                }
                place(id, a, px, py, w(h) * a.factor, angle)
            }
            "neck" -> c.neck?.let { place(id, a, x(it), y(it), w(it) * a.factor, (eyeAngle * 0.45f).coerceIn(-9f, 9f)) }
            "back" -> c.back?.let { place(id, a, x(it), y(it), min(c.width * 0.94f, w(it) * a.factor)) }
            "waist" -> c.waist?.let {
                val width = w(it) * a.factor
                val height = if (id == "donut-ring") width * 0.58f else width * (a.height / a.width) * 0.78f
                place(id, a, x(it), y(it), width, height = height)
            }
            "hand" -> c.grip?.let {
                val backX = (c.back?.firstOrNull() ?: 0.5f) * c.width
                val side = if (x(it) < backX) -1f else 1f
                place(id, a, x(it), y(it), c.width * a.factor, 26f * side)
            }
            else -> null
        }
    }

    /** Fits the whole dressed creature inside a stage of the given size and splits layers. */
    fun stage(creatureId: String, outfitIds: List<String>, width: Float, height: Float, padding: Float = 0.055f): Stage? {
        val c = creatures[creatureId] ?: return null
        val active = outfitIds.mapNotNull { placeAccessory(creatureId, it) }.associateBy { it.slot }.values
        var left = 0f
        var top = 0f
        var right = c.width
        var bottom = c.height
        for (p in active) {
            val cs = abs(cos(rad(p.angle)))
            val sn = abs(sin(rad(p.angle)))
            val hx = (p.width * cs + p.height * sn) / 2
            val hy = (p.width * sn + p.height * cs) / 2
            left = min(left, p.centerX - hx)
            right = max(right, p.centerX + hx)
            top = min(top, p.centerY - hy)
            bottom = max(bottom, p.centerY + hy)
        }
        val pad = min(width, height) * padding
        val scale = min((width - 2 * pad) / (right - left), (height - 2 * pad) / (bottom - top))
        val ox = (width - (right - left) * scale) / 2 - left * scale
        val oy = (height - (bottom - top) * scale) / 2 - top * scale

        val back = mutableListOf<Placed>()
        val front = mutableListOf<Placed>()
        for (raw in active) {
            val p = raw.copy(
                width = raw.width * scale, height = raw.height * scale,
                centerX = raw.centerX * scale + ox, centerY = raw.centerY * scale + oy,
            )
            when (p.layer) {
                "back" -> back += p
                "split" -> {
                    back += p.copy(clip = Clip.Top)
                    front += p.copy(clip = Clip.Bottom)
                }
                else -> front += p
            }
        }
        val rank = listOf("waist", "neck", "hand", "face", "head")
        front.sortBy { rank.indexOf(it.slot) }
        return Stage(ox, oy, c.width * scale, c.height * scale, back, front)
    }
}
