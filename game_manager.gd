extends Node

signal fragment_collected(count: int)

var fragments: int = 0
var total_fragments: int = 12

func collect_fragment() -> void:
	fragments = min(total_fragments, fragments + 1)
	fragment_collected.emit(fragments)
