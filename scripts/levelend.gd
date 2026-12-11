extends Area2D
#- Indica que este objeto é um Area2D.
#- Permite detetar quando outros corpos entram na sua área.

@export var next_level = ""
#- Cria uma variável chamada next_level.
#- @export permite alterar o seu valor no Inspector.
#- Começa vazia (""), mas podes escrever o nome do próximo nível



# sinais; a funçao faz com q aconteça alguma coisa quando um corpo passe pelo levelend 
func _on_body_entered(_body: Node2D) -> void:
#- _on_body_entered é chamada quando um corpo físico entra na área do Area2D.
#- _body representa o corpo que entrou, por exemplo, o jogador.
#- call_deferred("load_next_scene") pede ao Godot para executar a função load_next_scene() mais tarde, quando for seguro fazê-lo.
	#pra n dar erros, por causa da fisica do jogo
	call_deferred("load_next_scene")
	#Porquê usar call_deferred()?
	#Porque mudar de cena durante o processamento de uma colisão pode causar problemas com a física do jogo. Adiar a chamada ajuda a evitar isso.
	

func load_next_scene():
	#troca a cena atraves de uma variavel quem tem um arquivo
	get_tree().change_scene_to_file("res://scene/" + next_level + ".tscn")
#- get_tree() acede à SceneTree, que controla as cenas do jogo.
#- change_scene_to_file() muda a cena atual para outra através do caminho de um ficheiro.
#- "res://scene/" é o início do caminho da pasta onde estão guardadas as cenas.
#- next_level é o nome do nível que escolheste no Inspector.
#- ".tscn" é a extensão dos ficheiros de cenas do Godot.
