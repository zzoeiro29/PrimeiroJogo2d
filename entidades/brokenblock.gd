extends StaticBody2D #- Indica que este script pertence a um StaticBody2D.
# É um corpo físico normalmente usado em objetos que não se movimentam por física, como plataformas e paredes.
@onready var area_2d: Area2D = $Area2D # variavel q tem a area2d; Este nó serve para detetar outros corpos que estejam dentro da sua área.
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D # variavel q tem o AnimatedSprite2D; Permite controlar as animações do bloco.
@onready var broken_timer: Timer = $BrokenTimer # variavel q tem o timer; neste caso é o tempo de quebrar o bloco
@onready var reset_timer: Timer = $ResetTimer # variavel q tem o timer; neste caso é o tempo de voltar ao normal o bloco

var is_broken = false # esta quebrado começa com falso logo nao esta quebrado
var start_postion: Vector2 # começa na posiçao defenida
#- Cria uma variável que guarda uma posição 2D.
#- Vai guardar a posição inicial do bloco.

func _ready() -> void: # _ready() é executada quando o nó fica pronto na SceneTree.
	start_postion = global_position # - global_position representa a posição global do bloco.
	#- Guarda essa posição em start_postion.

func _process(_delta: float) -> void: 
	if is_broken:# a cada frame ele vai ferificar se nao esta quebrado
		return # se nao esta ele da um return pra dao dar o resto do codigo
		
	var bodies = area_2d.get_overlapping_bodies()  # - get_overlapping_bodies() procura os corpos físicos que estão dentro da área do Area2D.
		#- bodies guarda a lista desses corpos
	for body in bodies: # ciclo para ver cada bloco individualmente; - É um ciclo que percorre todos os corpos encontrados.
 		#Em cada repetição, body representa um dos corpos da lista.
		var player: CharacterBody2D = body # - Cria uma variável chamada player.
		#- Indica que espera receber um CharacterBody2D.
		#- Está a atribuir-lhe o corpo encontrado.
		if player.is_on_floor(): # se o player esta no chao , segundo o sistema de colisões do CharacterBody2D
			is_broken = true # quebra
			anim.play("broken") # animaçao de quebrar
			broken_timer.start() # inicia o timer para ele quebrar
		
func _on_broken_timer_timeout() -> void: # quando o bloco quebre significa q o tempo acabou ent ele manda um sinal a dizer q o tempo acabou
	anim.play("falling") # animaçao das pedras a cairem do blco
	collision_layer = 0 # colison_layer q servia para ficar em cima do bloco desaparece 
	var final_position  = global_position + Vector2.DOWN * 40 
	#- global_position: posição atual do bloco.
	#- Vector2.DOWN: vetor que aponta para baixo, ou seja, (0, 1).
	#- * 40: multiplica esse vetor por 40.

	var fall_tween = create_tween() # - Cria um Tween para animar o movimento do bloco.
	fall_tween.set_trans(Tween.TRANS_QUAD) # Define uma transição quadrática.	
	fall_tween.set_ease(Tween.EASE_IN) # - Faz o movimento começar devagar e acelerar progressivamente.
	fall_tween.tween_property(self, "global_position", final_position, 0.5) # a posiçao do bloco volta para a posiçao final que era a posiçao onde ele tava originalmente em 0.5 segundos
	#1. self: o próprio bloco.
	#2. "global_position": propriedade que vai mudar.
	#3. final_position: posição de destino.
	#4. 0.5: duração da animação em segundos.
	
	var fade_out_tween = create_tween() # Cria outro Tween, independente do primeiro.
	fade_out_tween.tween_property(anim, "modulate:a", 0, 0.5)
	#- anim: o AnimatedSprite2D que vai ser alterado.
	#- "modulate:a": altera o canal alfa (transparência).
	#- 0: fica totalmente transparente.
	#- 0.5: demora meio segundo.
	
	reset_timer.start() # Inicia o temporizador que controla quando o bloco volta ao normal.
	
func _on_reset_timer_timeout() -> void: # quando o tempo de volar o bloco ao normal acaba
	is_broken = false # ele volta a nao estar quebrado
	anim.play("default") # a animaçao padrao volta
	collision_layer = 1 # da para colidir de novo em cima
	global_position = start_postion # Devolve o bloco à posição global que guardámos no início.
	var fade_in_tween = create_tween() # cria outra transiçao
	fade_in_tween.tween_property(anim, "modulate:a", 1, 0.5)
	#- Altera a transparência do sprite para 1.
	#- O bloco volta a ficar completamente visível em meio segundo.
	
