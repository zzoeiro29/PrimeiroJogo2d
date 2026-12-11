extends Camera2D
#- Indica que este script pertence a uma Camera2D.
#- É a câmara que mostra a zona do jogo que o jogador está a ver.

var target = Node2D
#- Cria uma variável chamada target.
#- A ideia é guardar nela o objeto que a câmara vai seguir, neste caso, o jogador.

#- _ready() é executada quando a câmara fica pronta.
func _ready() -> void:
	get_target() #- get_target() chama a função que procura o jogador.
	
#- _process() é executada em cada frame.
func _process(_delta: float) -> void: 
	position = target.position 
	#- target.position representa a posição do jogador.
	#- position = target.position faz a câmara ficar na mesma posição que o jogador.
	# Ou seja a cada frame q o jogo roda o position vai ver onde esta o jogador q é o target.position

# ver se tem algum objeto dentro do grupo player
func get_target():
	var nodes = get_tree().get_nodes_in_group("player") #nodes guarda o grupo player
	#- get_tree() acede à SceneTree.
	#- get_nodes_in_group("player") procura todos os nós que pertencem ao grupo chamado "player".
	#- nodes guarda os nós encontrados.
	
	if nodes.size() == 0: # se nao tiver nenhum da erro; #- nodes.size() verifica quantos nós foram encontrados. #- == 0 verifica se não foi encontrado nenhum.
		push_error("ERRO! not found")#- push_error() mostra uma mensagem de erro no painel de Debugger/Output.
		return #- return termina a função para evitar continuar sem encontrar um jogador.
	
# target vira o primeiro objeto em q encontrar
	target = nodes[0]
#- Guarda na variável target o primeiro nó encontrado no grupo player.
#- Os índices começam em zero, por isso nodes[0] é o primeiro elemento.
