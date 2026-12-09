# Шина событий
extends Node
@warning_ignore_start("unused_signal")

# Cигналы игрока
signal player_joined(payload: Dictionary)
signal player_left(payload: Dictionary)
signal position_update(payload: Dictionary)
signal interact_success(payload: Dictionary)

signal chat_message(payload: Dictionary)

# Сигналы для нпс
signal npc_spawn(payload: Dictionary)
signal npc_move(payload: Dictionary)
