extends CharacterBody2D
enum PlayerState{ # enumerador serva para criar um conjunto de valores com nomes
	idle,
	walk,
	jump,
	duck,
	fall,
	slide,
	hurt,
	wall,
	swim
} 
	

# var é de variavel var = nome: tipo = caminho (onde esta)
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D # variavel anim com o valor do AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D # variavel collision_shape com o valor do CollisionShape2D
@onready var hitbox_collision_shape_2d: CollisionShape2D = $hitbox/CollisionShape2D
@onready var reload_timer: Timer = $ReloadTimer
@onready var leftwalldectetor: RayCast2D = $leftwalldectetor
@onready var rightwalldectetor: RayCast2D = $rightwalldectetor

var jump_cout = 0 # var contador de saltos
@export var max_speed = 180 # maxima velocidade
@export var max_jump_cout = 2 # maxima de saltos 2
@export var acceleration = 400 # acelaraçao
@export var deceleration = 400 # deceleraçao
@export var slide_deceleration = 100 # deceleraçao ao deslizar no chao
@export var wall_acceleration = 40 # acelaraçao na parede
@export var wall_jump_velocity = 240 # velocidade de saltar na parede
@export var water_max_speed = 100 # velocidade maxima na agua
@export var water_accelation = 200 # acelaraçao na agua
@export var water_jump_force = -100 # força de salto na agua

var direction = 0 # direçao
const SPEED = 180 # velocidade
const JUMP_VELOCITY = -300 # velocidade de salto

var status: PlayerState #variavel status vai receber o coteudo do enumerador
													  
func _ready() -> void: # Quando o Node e os seus filhos estão prontos começa a dar a funçao go_to_idle_state() 
	go_to_idle_state() 

#delta serve para compensar os frames de computadores mais lentos ou mais rapidos deixando tudo igual pra nao haver desvantagens
func _physics_process(delta: float) -> void:
	
	match status: # match é um switch
		PlayerState.idle: # se tiver parado
			idle_state(delta) # faz a funaçao idle_state(delta)
		PlayerState.walk: # se a andar
			walk_state(delta)
		PlayerState.jump: # se a saltar
			jump_state(delta)
		PlayerState.duck: # se estiver abaixado
			duck_state(delta)
		PlayerState.fall: # se a cair
			fall_state(delta)
		PlayerState.slide: # se a deslizar
			slide_state(delta)
		PlayerState.hurt: # se for atacado
			hurt_state(delta) 
		PlayerState.wall: # se estiver na parede
			wall_state(delta)
		PlayerState.swim: # se tiver a nadar
			swim_state(delta)
	move_and_slide()


	
#Preparo o estado
func go_to_idle_state():
	status = PlayerState.idle # status do enum idle
	anim.play("idle") # animaçao idle 

func go_to_walk_state():
	status = PlayerState.walk # status do enum walk
	anim.play("walk") #animaçao walk

func go_to_jump_state():
	status = PlayerState.jump # status do enum jump
	anim.play("jump") #animaçao jump
	velocity.y  = JUMP_VELOCITY # velocidade para cima é igual a velocidade do salto para cima nesta funçao
	jump_cout += 1 # contador de saltos

func go_to_duck_state():
	status = PlayerState.duck # status do enum duck
	anim.play("duck") #animaçao duck
	set_small_collider() #chama a funçao para por um colisao grande

func exit_from_duck_state(): #saiu do duck state ou seja nao esta abaixado
	set_large_collide() # volta ao estagio normal com colisao grande

func go_to_fall_state():
	status = PlayerState.fall
	anim.play("fall")
	
func go_to_fall_slide(): # esta a deslizar
	status = PlayerState.slide # status do enum slide
	anim.play("slide") # animaçao slide
	set_small_collider() #chama a funçao para por um colisao pequena

func exit_from_slide_state(): #saiu do slide state ou seja nao esta mais a deslizar
	set_large_collide() #chama a funçao para por um colisao grande

func go_to_hurt_state(): # tomou dano
	if status == PlayerState.hurt: # se status ja estiver no ja for o estado do player
		return # termina a funçao
	status = PlayerState.hurt # status do enum hurt
	anim.play("hurt") # animaçao hurt
	velocity.x = 0 # velocidade para os lados é zerado ja nao consegue andar mais
	reload_timer.start() # tempo de voltar a nascer é iniciado
	
func go_to_wall_state():
	status = PlayerState.wall
	anim.play("wall")
	velocity.x = 0 # velocidade para os lados 0
	jump_cout = 0 # contador de saltos

func go_to_swim_state():
	status = PlayerState.swim
	anim.play("swim")
	velocity.y = min(velocity.y, 150) # Impede que velocity.y ultrapasse os 150 no sentido positivo (para baixo).
	
# funçoes que rodam o tempo todo ate q trocam de estado	
func idle_state(delta):
	apply_gravity(delta) # chama a funçao apply_gravity
	move(delta) # e a move
	
	if Input.is_action_just_pressed("jump"): # presionar o botao de pular
		go_to_jump_state() # pula
		return
	
	if velocity.x != 0: #nao estiver parado
		go_to_walk_state() #move-se
		return
			
	if Input.is_action_pressed("duck"): # se presionar o botao para se abaixar
		go_to_duck_state() # fica abaixado
		return
		
func walk_state(delta):
	apply_gravity(delta)
	move(delta)
	if velocity.x == 0: # se estiver parado
		go_to_idle_state() # faz a animaçao de parado
		return # return para nao chamar mais funçoes
	if !is_on_floor(): # se nao esta no chao
		jump_cout += 1 # significa q pulou ent ganha mais um o contador
		go_to_fall_state() # e faz a animaçao de quando ele esta a cair
		return
	if Input.is_action_just_pressed("jump"): # presionou o botao de salto
		go_to_jump_state() # esta a saltar faz a animaçao de salto
		return
	if Input.is_action_just_pressed("duck"):  # presionou o botao de deslizar
		go_to_fall_slide() # faz a animaçao
		return
		
func jump_state(delta):
	apply_gravity(delta)
	update_direction()
	move(delta)
	
	if Input.is_action_just_pressed("jump") && can_jump(): # se esta presionado o salto e ainda tiver saltos desponiveis
		go_to_jump_state() # animaçao de salto
		return
	
	if velocity.y > 0: # se velocidade para baixo é maior que 0 entao ele esta a cair
		go_to_fall_state() # animaçao de cair
		return
	
func duck_state(delta):
	apply_gravity(delta)
	update_direction()
	if Input.is_action_just_released("duck"): # se ja nao esta apertar o botao de abaixar
		exit_from_duck_state() # sai do estado de abaixado (animaçao)
		go_to_idle_state() # volta ao estado normal (animaçao)
		return	
	
func fall_state(delta):
	apply_gravity(delta)
	move(delta)
	
	if Input.is_action_just_pressed("jump") and can_jump(): # se esta presionado o salto e ainda tiver saltos desponiveis
		go_to_jump_state() # animaçao de salto
	
	if is_on_floor(): # esta no chao
		jump_cout = 0 # contador de saltos vai pra 0
		if velocity.x == 0: # se esta parado
			go_to_idle_state() # volta a ficar parado a animaçao
		else: # se nao volta a andar
			go_to_walk_state()
		return
	
	if (leftwalldectetor.is_colliding() or rightwalldectetor.is_colliding()) and is_on_wall(): # se o rayquest(leftwalldectetor) esta a colidr ou o da direita esta colidir e o personagem estiver a tocar numa parede
		go_to_wall_state() # animaçao do wall
		return
		
func slide_state(delta):
	apply_gravity(delta)
	velocity.x = move_toward(velocity.x, 0, slide_deceleration * delta) # velocidae para os lados( começa em velocidade, vai ate 0, decacelera * delta	
	if Input.is_action_just_released("duck"): # se ja nao esta a apertar o botao para abaixar
		exit_from_slide_state() # sai da animaçao de deslizar
		go_to_walk_state() # volta para a de andar
		return # return para nao returnar outras funçoes
	if velocity.x == 0: # se estiver parado
		exit_from_slide_state() # sai da animaçao de deslizar
		go_to_duck_state() # volta para a animaçao de estar abaixado

func hurt_state(delta): # deste caso se morrer
	apply_gravity(delta) # a gravidade é aplicada (caso ele morra no ar)
	pass

func wall_state(delta):
	velocity.y += wall_acceleration * delta # a velocidade de y é somada a á acelaraçao na parede * o delta
	
	if leftwalldectetor.is_colliding(): # se tiver a colidir numa parede da esquerda
		anim.flip_h = false # nao espelha o sprite horizontalmente
		direction = 1 # direçao vira direita
	elif rightwalldectetor.is_colliding(): # se tiver a colidir numa parede da direita
		anim.flip_h = true # direçao muda
		direction = -1 #  # Espelha o sprite horizontalmente (significa inverter a imagem do personagem da esquerda para a direita)
	else: # nao esta a colidir com ngm parede
		go_to_fall_state() #  entao cham o estado de cair
		return
	
	if is_on_floor(): # se esta no chao
		go_to_idle_state() # fica normal
		return
	
	if Input.is_action_just_pressed("jump"): # se ele apertar o salto
		velocity.x = wall_jump_velocity * direction	 # a velocidade para os lados é igual a velocidade do salto na parede * a direçao
		go_to_jump_state() # animaçao de salto
		return

func swim_state(delta):
	update_direction() # atualiza direçao
	
	if direction: # direçao existe
		velocity.x = move_toward(velocity.x, water_max_speed * direction, water_accelation * delta) # a velocidade para os 
		#lados é igual á velocidade.x, ate á velocidade maxima na agua, quantidade de aceleração aplicada por frame.
	else: # nao esta a ser utilizada
		velocity.x = move_toward(velocity.x, 0, water_accelation * delta) # a velocidade para os lados
		# é igual a velocidade.x ate 0 quantidade de deceleração aplicada por frame.
		#Nota: estás a utilizar water_accelation também para desacelerar. Isso significa que a desaceleração será igual à aceleração.
	#Nado estilo mario
	velocity.y += water_accelation * delta # velcidade para cima e para baixo soma com a acelaraçao * delta ou seja o personagem ganha velocidade para baixo
	velocity.y =  min(velocity.y, water_max_speed) # velcidade.y so pode ser ate á velocidade maxima na agua
	
	if Input.is_action_just_pressed("jump"): # se presionar o salto
		velocity.y = water_jump_force # a velocidade.y ganha um força de salto ou seja vai saltar
	
	
	#outra maneira
	#var vertical_direction = Input.get_axis("jump", "duck")
	#if vertical_direction:
	#	velocity.y = move_toward(velocity.y, water_max_speed * vertical_direction, water_accelation * delta)
	#else:
	#	velocity.y = move_toward(velocity.y, 0, water_accelation * delta)
	
func update_direction():
	direction = Input.get_axis("left", "right") # clicar na esquerda e direita
	
	if direction < 0: # se a direçao for menor q zero ou sejo pra esquerda
		anim.flip_h = true # vira o boneco pra esquerda
	elif direction > 0: # se a direçao for maior q zero ou sejo pra direita
		anim.flip_h = false  # vira o boneco pra direita
		
func can_jump() -> bool: # retorna verdadeiro ou falso pq é uma funçao do tipo bool
	return jump_cout < max_jump_cout # se o contador de saltos for menor q o max do contador de saltos
	
#movimentaçao
func move(delta):
	update_direction() # chama a funçao update direciton 
	if direction: # direction existe
		velocity.x = move_toward(velocity.x, direction * max_speed, acceleration * delta) # aceleraçao (velocidade, ate direçao * a velocidade maxima, indo da acelaraçao * delta)
		#velocity.x → velocidade horizontal atual.
		#direction * max_speed → velocidade que queremos atingir.
		#acceleration * delta → quanto a velocidade pode aumentar neste frame.
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration * delta) # (velocidade, ate 0, decaindo de speed em speed * delta)

func apply_gravity(delta):
	if not is_on_floor(): # se nao estiver no chao
		velocity += get_gravity() * delta # velocidade ganha gravidade * delta
	
func set_small_collider(): #funçao de colisao pequena (quando ele tiver abaixo por exemplo)
	collision_shape.shape.radius = 5 # largura do colisor é  vira 5
	collision_shape.shape.height = 10 # altura do colisor é vira 10
	collision_shape.position.y = 3 # posiçao em y é 3 ou seja fica 3 para baixo
	
	hitbox_collision_shape_2d.shape.size.y = 10 # hitbox tem um tanho vertical (y) de 10
	hitbox_collision_shape_2d.position.y = 3 # hitbox esta na posiçao 3 referente a y ou  seja fica 3 para baixo

func set_large_collide():  # funçao de colisao grande
	collision_shape.shape.radius = 6 # largura do colisor é vira 6
	collision_shape.shape.height = 16 # altura do colisor é vira 16
	collision_shape.position.y = 0 # posiçao em y vira 0
	
	hitbox_collision_shape_2d.shape.size.y = 15 # hitbox tem um tanho vertical (y) de 10
	hitbox_collision_shape_2d.position.y = 0.5 # hitbox vira na posiçao 0.5 referente a y ou seja para baixo
	
func _on_hitbox_area_entered(area: Area2D) -> void: # funçao q recebe uma area e nao retorna nada
	if area.is_in_group("enemies"): # se Area2D que entrou na Hitbox pertencer ao dos grupo dos inimigos
		hit_enemie(area) # chama funçao hit enemie
	elif area.is_in_group("Lethal_area"): # se nao, ent esta na area lethal
		hit_lethal_area() # e chama funçao lethal area

func _on_hitbox_body_entered(body: Node2D) -> void: # funçao usada so para o player (pode ser usada para outros mas como o player é o unico que tem um corpo fisico)
	if body.is_in_group("Lethal_area"): # se entrar na lethal area
		go_to_hurt_state() # toma dano
	elif body.is_in_group("Water"): #se nao, entrou na agua
		go_to_swim_state() # fica coma animaçao a nadar
	

func hit_enemie(area: Area2D): # Cria uma função que recebe a Area2D do inimigo que entrou em contacto com a Hitbox.
	if velocity.y > 0: # se o Player está a descer
		# inimigo morre
		area.get_parent().take_damage()
		#- area → a área de colisão do inimigo.
		#- get_parent() → obtém o nó pai dessa área.
		#- take_damage() → chama uma função do nó pai para lhe causar dano.
		# get parente é o esqueleto e o  queue_free() apaga da memoria 
		go_to_jump_state() # animaçao de salto
	else: # se o player nao estiver a descer
		# player morre
		go_to_hurt_state() # animaçao de morte

func hit_lethal_area(): # area lethal
	go_to_hurt_state() # estado de dano
	
func _on_reload_timer_timeout() -> void: # tempo de ressuschitar (função normalmente ligada ao sinal timeout do Timer.)
	get_tree().reload_current_scene() # pega da arvore, volta a carregar a cena atual.

func _on_hitbox_body_exited(body: Node2D) -> void: # função ligada ao sinal body_exited; recebe o corpo que saiu da Hitbox.
	if body.is_in_group("Water"): # o corpo esta no grupo da agua
		jump_cout = 0 # contagem de saltos vira 0
		go_to_jump_state() # estado de salto
