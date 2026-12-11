extends Area2D
#- Indica que este objeto é um Area2D.
#- Isso permite, por exemplo, detetar quando o osso entra em contacto com o jogador ou com outras áreas.
var speed = 60 # 60 pixel por segundo
var direction = 1 # direçao ; esquerda -1 ; direita 1
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D # export da animçao do animetesprite

# delta é o tempo que passou entre um frame e outro
func _process(delta: float) -> void:	# _process() é executada continuamente, em cada frame do jogo
	position.x += speed * delta * direction # posiçao para os lados ganha velocidade ,delta e direçao
	#Esta é a linha que faz o osso mover-se; Vamos imaginar que:
		#speed = 60
		#delta = 0.016
		#direction = 1
		#Então:
		#60 *  0.016 *  1 = 0.96
	#O osso avança aproximadamente 0,96 píxeis nesse frame
	
func set_direction(skeleton_direction): # o parametro é a direçao do esqueleto
	direction = skeleton_direction # direçao é igual á direçao do esqueleto
	anim.flip_h = direction < 0 # vai mudar a direçao da animaçao se a direçao foi menor q 0
	
func _on_self_destruct_timer_timeout() -> void: # tempo de destruir o osso
	queue_free() # limpa o osso do jogo; queue_free() pede ao Godot para remover o nó do jogo e libertar a memória que ocupa.

func _on_area_entered( _area: Area2D) -> void: #  quando entra em contacto com outra area 2d
	queue_free() # remove o osso
	
func _on_body_entered(_body: Node2D) -> void: # quando entra em contacto com um body um corpo físico ( neste caso do player ) 
	queue_free() # remove o osso
	
