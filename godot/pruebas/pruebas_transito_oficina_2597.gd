## Regresión de la salida de la oficina (#2597). Ejecutar con datos aislados.
extends SceneTree

const DIA := preload("res://escenas/dia.tscn")

var _fallos := 0


func _initialize() -> void:
	if OS.get_environment("LEGADO_PRUEBAS_AISLADAS") != "1":
		quit(1)
		return
	_probar.call_deferred()


func _probar() -> void:
	var dia = DIA.instantiate()
	root.add_child(dia)
	await process_frame
	# El mundo anterior sigue en el árbol hasta el final del fotograma.
	dia._entrar_en("trayecto")
	dia._entrar_en("casa")
	await process_frame
	_comprobar(dia._viento == null, "el viento no sigue a casa")
	_comprobar(dia._ventanas_vivas == null, "las ventanas no siguen a casa")

	dia._entrar_en("trayecto")
	await process_frame
	_comprobar(dia._viento != null, "la nueva calle sí recibe viento")
	dia._mostrar_selector_ruta()
	var selector: ConfirmationDialog = dia._selector_ruta
	_comprobar(not dia._caminante.is_physics_processing(), "movimiento bloqueado")
	_comprobar(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "puntero disponible")
	selector.custom_action.emit(&"escaleras")
	_comprobar(not selector.visible, "el selector se oculta en el mismo fotograma")
	var ruta = dia._escaleras
	if ruta != null:
		ruta._distancia = ruta._longitud_total
		ruta._actualizar_camara()
		var frente: Vector3 = -ruta._camara.basis.z
		_comprobar(frente.z > 0.9, "en el portal se sigue mirando hacia la salida")
		ruta._process(0.0)
		_comprobar(dia._escaleras == null, "se termina el descenso")
		_comprobar(dia._caminante.is_physics_processing(), "se recupera el control")
		_comprobar(dia._hud.visible, "se recupera el HUD")
	else:
		_comprobar(false, "se abre la ruta de escaleras")
	dia.queue_free()
	await process_frame
	print("Tránsito de oficina #2597 · fallos %d" % _fallos)
	quit(1 if _fallos else 0)


func _comprobar(condicion: bool, mensaje: String) -> void:
	if not condicion:
		printerr(mensaje)
		_fallos += 1
