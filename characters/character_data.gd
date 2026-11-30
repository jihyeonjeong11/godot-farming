class_name CharacterData extends Resource

# 스탯
@export var max_hp: int
@export var attack_power: int
@export var defense_power: int
@export var speed: int

# 텍스쳐
@export var texture: Texture2D

# 사운드
@export var idle_sound: AudioStream
@export var death_sound: AudioStream
@export var attack_sount: AudioStream
@export var hurt_sound: AudioStream

# 상속용

# 몬스터
@export var detection_range: int


# 플레이어
@export var max_hunger: int
@export var max_thirst: int
@export var max_stamina: int
