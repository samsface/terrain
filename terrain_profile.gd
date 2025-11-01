@tool
extends Resource
class_name  TerrainProfile

const map_names := ["continentalness", "erosion", "peaks_and_valleys", "heat", "humidity"]

@export var size:int:
	set(value):
		if size != value:
			size = value
			changed.emit()

@export var height:int:
	set(value):
		if height != value:
			height = value
			changed.emit()

@export var frequency_scale:float = 1.0:
	set(value):
		if frequency_scale != value:
			frequency_scale = value
			changed.emit()

@export var continentalness_frequency:float:
	set(value):
		if continentalness_frequency != value:
			continentalness_frequency = value
			changed.emit()

@export var continentalness_octaves:float:
	set(value):
		if continentalness_octaves != value:
			continentalness_octaves = value
			changed.emit()

@export var continentalness_curve:Curve:
	set(value):
		if continentalness_curve != value:
			continentalness_curve = value
			changed.emit()

@export var erosion_frequency:float:
	set(value):
		if erosion_frequency != value:
			erosion_frequency = value
			changed.emit()

@export var erosion_octaves:float:
	set(value):
		if erosion_octaves != value:
			erosion_octaves = value
			changed.emit()

@export var erosion_curve:Curve:
	set(value):
		if erosion_curve != value:
			erosion_curve = value
			changed.emit()

@export var peaks_and_valleys_frequency:float:
	set(value):
		if peaks_and_valleys_frequency != value:
			peaks_and_valleys_frequency = value
			changed.emit()

@export var peaks_and_valleys_octaves:float:
	set(value):
		if peaks_and_valleys_octaves != value:
			peaks_and_valleys_octaves = value
			changed.emit()

@export var peaks_and_valleys_curve:Curve:
	set(value):
		if peaks_and_valleys_curve != value:
			peaks_and_valleys_curve = value
			changed.emit()

@export var heat_frequency:float:
	set(value):
		if heat_frequency != value:
			heat_frequency = value
			changed.emit()

@export var heat:Noise:
	set(value):
		if heat != value:
			heat = value
			changed.emit()

@export var humidity_frequency:float:
	set(value):
		if humidity_frequency != value:
			humidity_frequency = value
			changed.emit()

@export var humidity:Noise:
	set(value):
		if humidity != value:
			humidity = value
			changed.emit()

@export var grass_biome:GradientTexture1D:
	set(value):
		if grass_biome != value:
			grass_biome = value
			changed.emit()
