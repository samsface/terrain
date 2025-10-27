extends Resource
class_name  TerrainProfile

@export var size:int
@export var continentalness:Noise
@export var continentalness_curve:Curve
@export var erosion:Noise
@export var erosion_curve:Curve
@export var peaks_and_valleys:Noise
@export var peaks_and_valleys_curve:Curve

@export var heat:Noise
@export var humidity:Noise

@export var grass_biome:GradientTexture1D
