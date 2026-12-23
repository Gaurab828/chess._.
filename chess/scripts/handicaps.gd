extends Control
@onready var white_queen=$white_queen
@onready var w_right_knight=$w_right_knight
@onready var w_left_knight=$w_left_knight
@onready var w_right_bishop=$w_right_bishop
@onready var w_left_bishop =$w_left_bishop
@onready var w_right_rook =$w_right_rook
@onready var w_left_rook =$w_left_rook
@onready var b_right_bishop =$b_right_bishop
@onready var b_left_bishop =$b_left_bishop
@onready var b_right_rook =$b_right_rook
@onready var b_left_rook =$b_left_rook
@onready var b_right_knight =$b_right_knight
@onready var b_left_knight =$b_left_knight
@onready var black_queen =$black_queen
@onready var black_RNGpromotion =$black_RNGpromotion
@onready var white_RNGpromotion=$white_RNGpromotion

func _on_white_queen_pressed() -> void:Imp.wq=true if !Imp.wq else false
func _on_w_right_knight_pressed() -> void:Imp.wrk = true if !Imp.wrk else false
func _on_w_left_knight_pressed() -> void:Imp.wlk=true if !Imp.wlk else false
func _on_w_right_bishop_pressed() -> void:Imp.wrb=true if !Imp.wrb else false
func _on_w_left_bishop_pressed() -> void:Imp.wlb=true if !Imp.wlb else false
func _on_w_right_rook_pressed() -> void:Imp.wrr=true if !Imp.wrr else false
func _on_w_left_rook_pressed() -> void:Imp.wlr=true if !Imp.wlr else false
func _on_b_right_bishop_pressed() -> void:Imp.brb=true if !Imp.brb else false
func _on_b_left_bishop_pressed() -> void:Imp.blb=true if !Imp.blb else false
func _on_b_right_rook_pressed() -> void:Imp.brr=true if !Imp.brr else false
func _on_b_left_rook_pressed() -> void:Imp.blr=true if !Imp.blr else false
func _on_b_right_knight_pressed() -> void:Imp.brk=true if !Imp.brk else false
func _on_b_left_knight_pressed() -> void:Imp.blk=true if !Imp.blk else false
func _on_black_queen_pressed() -> void:Imp.bq=true if !Imp.bq else false
func _on_black_rn_gpromotion_pressed() -> void:Imp.brp = true if !Imp.brp else false
func _on_white_rn_gpromotion_pressed() -> void:Imp.wrp = true if !Imp.wrp else false

func _ready()->void:
	if Imp.wq:
		white_queen.button_pressed=true
	if Imp.wrk:
		w_right_knight.button_pressed=true
	if Imp.wlk:
		w_left_knight.button_pressed=true
	if Imp.wrb:
		w_right_bishop.button_pressed=true
	if Imp.wlb:
		w_left_bishop.button_pressed=true
	if Imp.wrr:
		w_right_rook.button_pressed=true
	if Imp.wlr:
		w_left_rook.button_pressed=true
	if Imp.brb:
		b_right_bishop.button_pressed=true
	if Imp.blb:
		b_left_bishop.button_pressed=true
	if Imp.brr:
		b_right_rook.button_pressed=true
	if Imp.blr:
		b_left_rook.button_pressed=true
	if Imp.brk:
		b_right_knight.button_pressed=true
	if Imp.blk:
		b_left_knight.button_pressed=true
	if Imp.bq:
		black_queen.button_pressed=true
	if Imp.brp:
		black_RNGpromotion.button_pressed=true
	if Imp.wrp:
		white_RNGpromotion.button_pressed=true
	
