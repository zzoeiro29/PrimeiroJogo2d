extends CharacterBody2D 
#Significa que este esqueleto é um CharacterBody2D.

#Isto permite-lhe:
	#- Ter velocidade (velocity).
	#- Sofrer efeitos da gravidade.
	#- Detetar colisões.
	#- Movimentar-se com move_and_slide().

enum SkeletonState{ # enumerador serva para criar um conjunto de valores com nomes
	walk,
	hurt,
	attack
}
const SPINING_BONE = preload("uid://b6oaa4k5eki4h") # cria uma constante cujo o valor n pode ser alterado 
#- const → cria uma constante, cujo valor não pode ser alterado.
#- preload() → carrega antecipadamente um recurso.
#- SPINING_BONE → guarda a referência à cena ou recurso do osso.
@onready var ground_decter: RayCast2D = $ground_decter #  rayCast para dectar o chao
@onready var wall_decter: RayCast2D = $wallDecter # rayCast para dectar a parede
@onready var hitbox: Area2D = $hitbox # hitbox do esqueleto
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D # animaçoes
@onready var player_decetor: RayCast2D = $PlayerDecetor # rayCast para dectar o p player
@onready var bone_star_position: Node2D = $boneStarPosition # Definir onde o osso aparece antes de ser lançado.

#O que fazem?
#- @onready → espera que o nó esteja pronto na árvore da cena antes de atribuir a referência.
#- var → cria uma variável.
#- $ → procura um nó pelo caminho indicado.
#- : RayCast2D, : Area2D, etc. → indicam o tipo de nó esperado.

const SPEED = 7 # velocidade do esqueleto
const JUMP_VELOCITY = -400.0 # velocidade de salto para cima
var status: SkeletonState # status é igual ao enum
var direction = 1 # direçao é direita
var can_throw = true # indica que pode lançar um osso.
func _physics_process(delta: float) -> void: # Esta função é executada em cada atualização da física do jogo.
	if not is_on_floor(): # se nao esta no chao
		velocity += get_gravity() * delta # aplica a gravidade á velocidade
	
	match status: # switch
		SkeletonState.walk: #se estiver a andar
			walk_state(delta) # estado de andar
		SkeletonState.hurt: #se tomou dano
			hurt_state(delta) # estado de levar dano
		SkeletonState.attack: #se estiver a atacar
			attack_state(delta) # estado de atacar
		
	
	move_and_slide() # Esta instrução movimenta o esqueleto usando a variável velocity e trata das colisões.

func go_to_walk_state(): # animaçao andar
	status = SkeletonState.walk # status vira walk
	anim.play("walk") # animaçao de andar
	
func go_to_hurt_state(): # animaçao tomar dano
	status = SkeletonState.hurt # status vira dano
	anim.play("hurt") # animaçao de dao
	hitbox.process_mode = Node.PROCESS_MODE_DISABLED # desativa a hitbox do esqueleto quando morre
	#Desativa o processamento da Hitbox do esqueleto.
	#Isto significa que a Hitbox deixa de processar normalmente, impedindo que continue a executar a sua lógica enquanto estiver desativada.
	#Atenção: isto não elimina a Hitbox nem o esqueleto. Apenas desativa o processamento desse nó.
	velocity = Vector2.ZERO  # velocidade do Vector2 vira 0
	#- Vector2 representa um vetor com dois valores: X e Y.
	#- Vector2.ZERO representa (0, 0)
	# equivale a:  velocity.x = 0; velocity.y = 0
	
func go_to_attack_state(): # quando ataca
	status = SkeletonState.attack # estado muda para ataque
	anim.play("attack") # animaçao de ataque
	velocity = Vector2.ZERO # velocidade vira 0 em todas direçoes (ou seja ele n se mexe so ataca)
	can_throw = true # Define can_throw como true, ou seja, indica que o esqueleto está autorizado a lançar um osso.


func _ready() -> void: # quando o jogo começa
	#É uma função especial da Godot que é executada quando o nó e os seus filhos já estão prontos na árvore de cenas.
	#Não significa necessariamente que o jogo acabou de começar, porque pode ser executada novamente se o nó sair e voltar a entrar na árvore.
	go_to_walk_state() # chama a funçao walk state
	

func walk_state(_delta):
	if anim.frame == 3 or anim.frame ==4:  # animaçao chegar nos 3 ou 4 frames a velocidade pra os lados vira a velocidade * direçao
		velocity.x = SPEED * direction # se der positivo anda para a direita se nao anda para a esquerda
	else: # se nao 
		velocity.x = 0 # n se mexe
	
	if wall_decter.is_colliding(): #se dectectar uma parede; verifica se o RayCast2D detetou uma colisão.
		scale.x *= -1 # inverte a escala horizontal do esqueleto. ou seja vira o sprite
		direction *= -1 # a direçao * - 1 muda a direçao
		
	if not ground_decter.is_colliding(): # se nao estiver dectar o chao ; verifica se o raio está a detetar o chão
		scale.x *= -1 # inverte a escala horizontal do esqueleto. ou seja vira o sprite
		direction *= -1 # a direçao * - 1 muda a direçao
	
	if player_decetor.is_colliding(): # se estiver a colidir com o player
		go_to_attack_state() # chama a funçao para atacar
		return
				
func attack_state(_delta): # estado de ataque
	if anim.frame == 2 && can_throw: # se animaçao estiver no segundo frame e ele puder atirar o osso
		throw_bone() # a tira o osso
		can_throw = false # e ja nao pode atirar de novo

func hurt_state(delta):
	pass
	
func take_damage():
	go_to_hurt_state()

func throw_bone(): # funçao de lançar o osso
	var new_bone = SPINING_BONE.instantiate() # cria um novo osso
	#- var new_bone → cria uma variável chamada new_bone.
	#- SPINING_BONE → é a cena do osso que guardámos anteriormente com preload().
	#- .instantiate() → cria uma nova instância dessa cena.
	#Imagina que tens uma cena de osso guardada como um modelo. instantiate() cria uma cópia desse modelo para aparecer no jogo.
	
	add_sibling(new_bone) # irmao; o irmao esta na raiz tmb
	
	#- add_sibling() → adiciona um nó como irmão do esqueleto.
	#- new_bone → é o novo osso que acabámos de criar.
	#Um irmão é um nó que tem o mesmo nó pai que outro nó.
	#O osso fica ao mesmo nível do esqueleto, dentro de World.
	#Isto é útil porque o osso não fica dependente da posição ou transformação do esqueleto depois de ser lançado.
	
	
	new_bone.position = bone_star_position.global_position 
	#- new_bone.position → define a posição local do osso.
	#- bone_star_position → é o Node2D que guardámos anteriormente.
	#- .global_position → obtém a posição desse ponto no mundo do jogo.
	#Ou seja, o osso aparece na posição definida pelo nó bone_star_position.
	
	new_bone.set_direction(self.direction) # self é dentro da propria classe neste caso é o esqueleto
	#Esta linha passa a direção do esqueleto para o osso.
	#- new_bone → o osso que acabámos de criar.
	#- set_direction() → chama uma função que existe no script do osso.
	#- self.direction → obtém a variável direction deste esqueleto
	
func _on_animated_sprite_2d_animation_finished() -> void:  # funçao chamada quando a animaçao a acabou ( sinal ); função ligada ao sinal animation_finished do AnimatedSprite2D.
	if anim.animation == "attack":  # se animaçao é de ataque
		go_to_walk_state() # ent volta a andar
		return
