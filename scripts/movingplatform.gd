extends AnimatableBody2D
#- Indica que este objeto é um AnimatableBody2D.
#- É um tipo de corpo físico usado, por exemplo, para plataformas que se movimentam e interagem com outros corpos
@onready var target: Sprite2D = $Target
#- Guarda uma referência ao nó Target, que é um Sprite2D.
#- Assim, podes aceder à sua posição e visibilidade através de target

@export var time = 3
#- Cria uma variável chamada time com o valor inicial de 3.
#- @export permite alterar esse valor no Inspector do Godot.
#- Neste script, representa o tempo que a plataforma demora em cada movimento.


#Um Tween permite animar propriedades de um objeto ao longo do tempo, sem precisares de alterar a posição manualmente em cada frame.
func _ready() -> void:  # é executada quando o nó está pronto na SceneTree
	target.visible = false # torna o Sprite2D invisível
	#var origem = global_position # posiçao atual
	#var destino = origem # posiçao de destino
	#destino.y = 100 # sobe
	var tween = create_tween() # uma ligaçao de um ponto a outro
	#- Cria um Tween para animar propriedades deste objeto.
	#- Guarda-o na variável tween
	tween.set_trans(Tween.TRANS_QUAD) # animaçao; - Define o tipo de transição.
	#- TRANS_QUAD faz com que a velocidade da animação varie seguindo uma curva quadrática.
	
	tween.set_ease(Tween.EASE_IN_OUT) # suavizar a animaçao; - Faz com que o movimento comece devagar, acelere a meio e abrande no final
	
	tween.tween_property(self, "global_position", target.global_position, time)  #(objeto que vai sofrer, propriedade que ele quer alterar, coordenanda final, tempo a chegar naquela posiçao)
	#1. self: o objeto que vai ser animado (a própria plataforma).
	#2. "global_position": a propriedade que vai mudar.
	#3. target.global_position: a posição final.
	#4. time: o tempo que demora a chegar lá.
	
	tween.tween_property(self, "global_position", global_position, time) # Esta segunda linha faz o contrário: anima a plataforma de volta à sua posição inicial.
	#Atenção: global_position é o valor da posição global do objeto. Como o Tween executa estas animações por ordem, o valor desta linha corresponde à posição inicial da plataforma, assumindo que não foi alterada entretanto.
	
	tween.set_loops() # loop
	#- Faz o Tween repetir continuamente.
	#	- A plataforma vai até ao Target, volta à posição inicial e repete o processo.
	
