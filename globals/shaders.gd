extends Node
class_name ShaderGlobal

var player_position: Vector3 = Vector3(0, 0, 0):
	set(value):
		player_position = value
		setGlobalShaderParameterHelper('player_position', value)
var wind_direction: Vector3 = Vector3(1, 0, 0):
	set(value):
		wind_direction = value
		setGlobalShaderParameterHelper("wind_direction", value)
var wind_intensity: float = 0.0:
	set(value):
		wind_intensity = value
		setGlobalShaderParameterHelper("wind_intensity", value)

func setGlobalShaderParameterHelper(param: String, value: Variant):
	RenderingServer.global_shader_parameter_set(param, value)
