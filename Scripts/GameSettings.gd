extends Node

# Audio / Accessibility
var tts_enabled: bool = true

# Visual / Layout
# 0 = Rectangle (stretch to fill), 1 = Square (aspect-locked grid cells)
var card_shape_mode: int = 0

# Crafting & Match Session State (persists across scene changes)
var selected_pair_count: int = 8
var crafted_deck: Array[Dictionary] = []
var use_crafted_deck: bool = false

func set_crafted_cards(cards_data: Array[Dictionary]) -> void:
	crafted_deck = cards_data.duplicate(true)
	use_crafted_deck = not crafted_deck.is_empty()

func clear_crafted_cards() -> void:
	crafted_deck.clear()
	use_crafted_deck = false
