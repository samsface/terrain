global uniform vec3 player_position;
global uniform sampler2D texture_terrain : source_color, repeat_disable;
global uniform sampler2D texture_terrain_low_detail : source_color, repeat_disable;

const float water_level = 0.03;
const float hide = 0.0;