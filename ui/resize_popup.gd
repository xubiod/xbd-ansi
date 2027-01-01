class_name ResizePopup extends Popup

@onready var width_spin_box:	SpinBox =		%WidthSpinBox
@onready var height_spin_box:	SpinBox =		%HeightSpinBox
@onready var offsetx_spin_box:	SpinBox =		%OffsetXSpinBox
@onready var offsety_spin_box:	SpinBox =		%OffsetYSpinBox
@onready var cancel:			Button =		$MarginContainer/VBoxContainer/Buttons/Cancel
@onready var confirm:			Button =		$MarginContainer/VBoxContainer/Buttons/Confirm
@onready var warning:			RichTextLabel =	$MarginContainer/VBoxContainer/Warning

var existing_size: Vector2

signal request_resize(size: Vector2i, offset: Vector2i)

func summon(reference: Document) -> void:
	width_spin_box.value  = float(reference.document_size.x)
	height_spin_box.value = float(reference.document_size.y)
	offsetx_spin_box.value = 0
	offsety_spin_box.value = 0

	existing_size = Vector2(reference.document_size.x, reference.document_size.y)
	warning.self_modulate.a = 0

	_size_check(0)

	popup_centered()

#region Editor set signals
func _on_cancel_pressed() -> void:
	hide()

func _on_confirm_pressed() -> void:
	request_resize.emit(Vector2i(int(width_spin_box.value), int(height_spin_box.value)), Vector2i(int(offsetx_spin_box.value), int(offsety_spin_box.value)))
	hide()

func _on_popup_hide() -> void:
	_on_cancel_pressed()

func _size_check(_value: float) -> void:
	# Clamp size based on offset (only if cropping)
	if width_spin_box.value <= existing_size.x:
		offsetx_spin_box.editable = true
		if offsetx_spin_box.value + width_spin_box.value > existing_size.x:
			width_spin_box.value = existing_size.x - offsetx_spin_box.value
	else:
		offsetx_spin_box.editable = false

	if height_spin_box.value <= existing_size.y:
		offsety_spin_box.editable = true
		if offsety_spin_box.value + height_spin_box.value > existing_size.y:
			height_spin_box.value = existing_size.y - offsety_spin_box.value
	else:
		offsety_spin_box.editable = false

	var will_crop: bool = width_spin_box.value < existing_size.x \
		|| height_spin_box.value < existing_size.y \
		|| offsetx_spin_box.value != 0. \
		|| offsety_spin_box.value != 0.
	warning.self_modulate.a = 1.0 if will_crop else 0.0
#endregion
