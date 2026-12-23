extends Sprite2D

const board_size=8
const cell_width=250 # i might need to change this later.

const texture_holder=preload("res://scenes/texture_holder.tscn")
const piece_move = preload("res://chess-pack/download.png")

const black_bishop = preload("res://chess-pack/chess-bishop-black.png")
const white_bishop = preload("res://chess-pack/chess-bishop-white.png")
const black_king = preload("res://chess-pack/chess-king-black.png")
const white_king = preload("res://chess-pack/chess-king-white.png")
const black_knight = preload("res://chess-pack/chess-knight-black.png")
const white_knight = preload("res://chess-pack/chess-knight-white.png")
const black_pawn = preload("res://chess-pack/chess-pawn-black.png")
const white_pawn = preload("res://chess-pack/chess-pawn-white.png")
const black_queen = preload("res://chess-pack/chess-queen-black.png")
const white_queen = preload("res://chess-pack/chess-queen-white.png")
const black_rook = preload("res://chess-pack/chess-rook-black.png")
const white_rook = preload("res://chess-pack/chess-rook-white.png")

@onready var pieces=$pieces
@onready var dots=$dots
@onready var turn=$turn
@onready var white_pro=$"../CanvasLayer/white_pieces"
@onready var black_pro=$"../CanvasLayer/black_pieces"
@onready var bdraw=$"../BlackDraw"
@onready var wdraw=$"../DrawWhite"
@onready var white_req=$"../black_action"
@onready var black_req=$"../white_action"
@onready var white_turn=$"../JudgeMessage/white_turn"
@onready var black_turn=$"../JudgeMessage/black_turn"
@onready var accept_button=$"../accept card"
@onready var accept_card=$"../accepted"
@onready var card1 = $"../Card1"
@onready var card2 = $"../Card2"
@onready var card3 = $"../Card3"
@onready var card4 = $"../Card4"
@onready var card5 = $"../Card5"
@onready var card6 = $"../Card6"
@onready var card=$"../cards"
@onready var checkmate=$"../JudgeMessage/checkmate"
#variable
# for black pieces -6--> black king -5--> black queen -4--> black rook -3--> black bishop -2--> black knight -1--> black pawn
#for empty space 0 mate
# for white pieces 6--> white king 5--> white queen 4--> white rook 3--> white bishop 2--> white knight 1--> white pawn
var selected_piece : Vector2
var board : Array = []
var white : bool=true
var state : bool=false
var moves = []
var selected_move : Vector2
var promotion_square=null
var unique_board_move: Array = []
var amount_of_same : Array =[]
var white_lazy_rook:bool=false
var  black_lazy_rook:bool=false
var steps_rook=0
var alpha

var w_king=false
var b_king=false
var w_rook_l=false
var w_rook_r=false
var b_rook_l=false
var b_rook_r=false
var fifty_move_rule=0

var random_promotion=false

var en_passant = null

var white_king_pos=Vector2(0,4)
var black_king_pos=Vector2(7,4)

var left_white_knight=2
var right_white_knight=2
var left_white_rook=4
var right_white_rook=4
var left_white_bishop=3
var right_white_bishop=3
var w_queen=5

var left_black_knight=-2
var right_black_knight=-2
var left_black_rook=-4
var right_black_rook=-4
var left_black_bishop=-3
var right_black_bishop=-3
var b_queen=-5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Imp.wlk==true:
		left_white_knight=0
	if Imp.wrk == true:
		right_white_knight=0
	if Imp.blk == true:
		left_black_knight=0
	if Imp.brk == true:
		right_black_knight=0
	if Imp.wlr == true:
		left_white_rook=0
		w_rook_l=true
	if Imp.wrr == true:
		right_white_rook=0
		w_rook_r=true
	if Imp.blr == true:
		left_black_rook=0
		b_rook_l=true
	if Imp.brr == true:
		right_black_rook=0
		b_rook_r=true
	if Imp.wlb == true:
		left_white_bishop=0
	if Imp.wrb == true:
		right_white_bishop=0
	if Imp.blb == true:
		left_black_bishop=0
	if Imp.brb == true:
		right_black_bishop=0
	if Imp.wq == true:
		w_queen=0
	if Imp.bq == true:
		b_queen=0
	board.append([left_white_rook,left_white_knight,left_white_bishop, w_queen,6,right_white_bishop,right_white_knight,right_white_rook]) 
	board.append([1,1,1,1,1,1,1,1])
	board.append([0,0,0,0,0,0,0,0])
	board.append([0,0,0,0,0,0,0,0])
	board.append([0,0,0,0,0,0,0,0])
	board.append([0,0,0,0,0,0,0,0])
	board.append([-1,-1,-1,-1,-1,-1,-1,-1])
	board.append([right_black_rook,right_black_knight,right_black_bishop,b_queen,-6,left_black_bishop,left_black_knight,left_black_rook])
	#board.append([4,1,0,0,0,0,-1,-4])
	#board.append([2,1,0,0,0,0,-1,-2])
	#board.append([3,1,0,0,0,0,-1,-3])
	#board.append([5,1,0,0,0,0,-1,-5])
	#board.append([6,1,0,0,0,0,-1,-6])
	#board.append([3,1,0,0,0,0,-1,-3])
	#board.append([2,1,0,0,0,0,-1,-2])
	#board.append([4,1,0,0,0,0,-1,-4])
	display_board()
	
	var white_buttons=get_tree().get_nodes_in_group("white_pieces")
	var black_buttons=get_tree().get_nodes_in_group("black_pieces")
	
	
	for button in white_buttons:
		button.pressed.connect(self._on_button_pressed.bind(button))
	for button in black_buttons:
		button.pressed.connect(self._on_button_pressed.bind(button))
	
	
func _input(event):
	if event is InputEventMouseButton && event.pressed && promotion_square==null && !black_req.visible && !white_req.visible:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if is_mouse_out(): return
			var var1 = snapped(get_global_mouse_position().x,0)/cell_width
			var var2 = abs(snapped(get_global_mouse_position().y,0))/cell_width  #my board may vary here so recheck 
			if !state && (white && board[var2][var1]>0 || !white && board[var2][var1] < 0):
				selected_piece = Vector2(var2,var1)
				show_option()
				state = true
			elif state: set_move(var2,var1)
			

func is_mouse_out():
	if (get_global_mouse_position().x <= 0 || get_global_mouse_position().x >= 2000 || get_global_mouse_position().y <= -2000 || get_global_mouse_position().y >= 0): return true
	return false
	
func display_board():
	for child in pieces.get_children():
		child.queue_free()
	for i in board_size:
		for j in board_size:
			var holder = texture_holder.instantiate()
			pieces.add_child(holder)
			holder.global_position=Vector2(j*cell_width+cell_width*0.5,-i*cell_width-cell_width*0.9)#if position seems not fixed properly change from here
			match board[i][j]:
				#black pieces
				-6:holder.texture = black_king
				-5:holder.texture = black_queen
				-4:holder.texture = black_rook
				-3:holder.texture = black_bishop
				-2:holder.texture = black_knight
				-1:holder.texture = black_pawn
				#empty space
				0:holder.texture = null
				#white pieces
				6:holder.texture = white_king
				5:holder.texture = white_queen
				4:holder.texture = white_rook
				3:holder.texture = white_bishop
				2:holder.texture = white_knight
				1:holder.texture = white_pawn
	#if white:turn.texture=TURN_WHITE
	#else: turn.texture=TURN_BLACK
func show_option():
	moves = get_moves(selected_piece)
	if moves == []:
		state = false
		return
	show_dots()

func show_dots():
	for i in moves:
		var holder = texture_holder.instantiate()
		dots.add_child(holder)
		holder.texture = piece_move
		holder.global_position=Vector2(i.y*cell_width+cell_width*0.5,-i.x*cell_width-cell_width*0.5)

func set_move(var2, var1):
	var just_now = false
	for i in moves:
		if (i.x == var2 && i.y == var1):
			fifty_move_rule+=1
			if is_enemy(Vector2(var2,var1)):fifty_move_rule=0
			match board[selected_piece.x][selected_piece.y]:
				1:
					fifty_move_rule=0
					if (i.x==7):
						if (!Imp.wrp):promote(i)
						else:random_promotion=true
					if i.x==3 && selected_piece.x==1:
						en_passant=i
						just_now=true
					elif en_passant != null:
						if en_passant.y == i.y && selected_piece.y != i.y && en_passant.x == selected_piece.x:
							board[en_passant.x][en_passant.y]=0
				-1:
					fifty_move_rule=0
					if(i.x==0):
						if (!Imp.brp):promote(i)
						else:random_promotion=true
					if i.x==4 && selected_piece.x==6:
						en_passant=i
						just_now=true
					elif en_passant != null:
						if en_passant.y == i.y && selected_piece.y != i.y && en_passant.x == selected_piece.x:
							board[en_passant.x][en_passant.y]=0
				4:
					if selected_piece.x == 0 && selected_piece.y == 0:w_rook_l=true
					elif selected_piece.x == 0 && selected_piece.y == 7:w_rook_r=true
				-4:
					if selected_piece.x == 7 && selected_piece.y == 0:b_rook_l=true
					elif selected_piece.x == 7 && selected_piece.y == 7:b_rook_r=true
				6:
					if selected_piece.x == 0 && selected_piece.y == 4:
						w_king=true
						if i.y==2:
							w_rook_l=true
							w_rook_r=true
							board[0][0]=0
							board[0][3]=4
						if i.y==6:
							w_rook_l=true
							w_rook_r=true
							board[0][7]=0
							board[0][5]=4
					white_king_pos=i
				-6:
					if selected_piece.x == 7 && selected_piece.y == 4:
						b_king=true
						if i.y==2:
							b_rook_l=true
							b_rook_r=true
							board[7][0]=0
							board[7][3]=-4
						if i.y==6:
							b_rook_l=true
							b_rook_r=true
							board[7][7]=0
							board[7][5]=-4
					black_king_pos=i
			if !just_now: en_passant = null
			board[var2][var1]=board[selected_piece.x][selected_piece.y]
			board[selected_piece.x][selected_piece.y] = 0
			white = !white
			if white :
				white_turn.visible=true
				black_turn.visible=false
			else:
				white_turn.visible=false
				black_turn.visible=true
			if random_promotion:
				random_promotion=false
				apply_random_promotion(i)
			threefold_position(board)
			display_board()
			break
	delete_dots()
	state = false
	if (selected_piece.x!=var2 || selected_piece.y!=var1)&&(white && board[var2][var1]>0)&&(!white && board[var2][var1]<0):
		selected_piece=Vector2(var2,var1)
		show_option()
		state = true
	elif is_stalemate():
		if white && is_in_check(white_king_pos) || !white && is_in_check(black_king_pos):
			checkmate.visible=true
			white_turn.visible=false
			black_turn.visible=false
		else:
			wdraw.visible=true
			bdraw.visible=true
	if fifty_move_rule==50:
		wdraw.visible=true
		bdraw.visible=true
	if insufficient_materials():
		wdraw.visible=true
		bdraw.visible=true
	
func delete_dots():
	for child in dots.get_children():
		child.queue_free()

func get_moves(selected: Vector2):
	var _moves = []
	match abs(board[selected.x][selected.y]):
		1:_moves = get_pawn_moves(selected)
		2:_moves = get_knight_moves(selected)
		3:_moves = get_bishop_moves(selected)   
		4:_moves = get_rook_moves(selected)
		5:_moves = get_queen_moves(selected)
		6:_moves = get_king_moves(selected)
	return _moves

func get_rook_moves(piece_position: Vector2):
	var _moves=[]
	var directions = [Vector2(0,1),Vector2(0,-1),Vector2(1,0),Vector2(-1,0)]
	for i in directions:
		var pos = piece_position
		pos += i
		while is_valid_position(pos):
			if (white_lazy_rook && white) || (black_lazy_rook && !white):
				if(steps_rook<4):
					steps_rook+=1
				else:break
			if is_empty(pos):
				board[pos.x][pos.y]=4 if white else -4
				board[piece_position.x][piece_position.y]=0
				if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
				board[pos.x][pos.y]=0
				board[piece_position.x][piece_position.y]=4 if white else -4
			elif is_enemy(pos):
				var t = board[pos.x][pos.y]
				board[pos.x][pos.y]=4 if white else -4
				board[piece_position.x][piece_position.y]=0
				if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
				board[pos.x][pos.y]=t
				board[piece_position.x][piece_position.y]=4 if white else -4
				break
			else: 
				steps_rook=0
				break
			pos += i
		steps_rook=0
	return _moves
	
func get_bishop_moves(piece_position: Vector2):
	var _moves=[]
	var directions = [Vector2(1,1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,-1)]
	for i in directions:
		var pos = piece_position
		pos += i
		while is_valid_position(pos):
			if is_empty(pos):
				board[pos.x][pos.y]=3 if white else -3
				board[piece_position.x][piece_position.y]=0
				if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
				board[pos.x][pos.y]=0
				board[piece_position.x][piece_position.y]=3 if white else -3
			elif is_enemy(pos):
				var t = board[pos.x][pos.y]
				board[pos.x][pos.y]=3 if white else -3
				board[piece_position.x][piece_position.y]=0
				if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
				board[pos.x][pos.y]=t
				board[piece_position.x][piece_position.y]=3 if white else -3
				break
			else: break
			pos += i
			
	return _moves
	
func get_queen_moves(piece_position: Vector2):
	var _moves=[]
	var directions = [Vector2(0,1),Vector2(0,-1),Vector2(1,0),Vector2(-1,0),Vector2(1,1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,-1)]
	for i in directions:
		var pos = piece_position
		pos += i
		while is_valid_position(pos):
			if is_empty(pos):
				board[pos.x][pos.y]=5 if white else -5
				board[piece_position.x][piece_position.y]=0
				if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
				board[pos.x][pos.y]=0
				board[piece_position.x][piece_position.y]=5 if white else -5
			elif is_enemy(pos):
				var t = board[pos.x][pos.y]
				board[pos.x][pos.y]=5 if white else -5
				board[piece_position.x][piece_position.y]=0
				if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
				board[pos.x][pos.y]=t
				board[piece_position.x][piece_position.y]=5 if white else -5
				break
			else: break
			pos += i
	return _moves
	
func get_king_moves(piece_position: Vector2):
	var _moves=[]
	var directions = [Vector2(0,1),Vector2(0,-1),Vector2(1,0),Vector2(-1,0),Vector2(1,1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,-1)]
	
	if white:
		board[white_king_pos.x][white_king_pos.y]=0
	else:
		board[black_king_pos.x][black_king_pos.y]=0
	
	for i in directions:
		var pos = piece_position
		pos += i
		if is_valid_position(pos):
			if !is_in_check(pos):
				if is_empty(pos):_moves.append(pos)
				elif is_enemy(pos):
					_moves.append(pos)
	if white && !w_king:
		if !w_rook_l && is_empty(Vector2(0,1)) && is_empty(Vector2(0,2))&& !is_in_check(Vector2(0,2)) && is_empty(Vector2(0,3)) && !is_in_check(Vector2(0,3)) && !is_in_check(Vector2(0,4)):
			_moves.append(Vector2(0,2))
		if !w_rook_r && is_empty(Vector2(0,5)) && !is_in_check(Vector2(0,5)) && is_empty(Vector2(0,6)) && !is_in_check(Vector2(0,4)) && !is_in_check(Vector2(0,6)):
			_moves.append(Vector2(0,6))
	elif !white && !b_king:
		if !b_rook_r && is_empty(Vector2(7,1)) && is_empty(Vector2(7,2)) && is_empty(Vector2(7,3)) && !is_in_check(Vector2(7,3)) && !is_in_check(Vector2(7,4))&& !is_in_check(Vector2(7,2)):
			_moves.append(Vector2(7,2))
		if !b_rook_l && is_empty(Vector2(7,5))&& !is_in_check(Vector2(7,5)) && is_empty(Vector2(7,6))&& !is_in_check(Vector2(7,4))&& !is_in_check(Vector2(7,6)):
			_moves.append(Vector2(7,6))
	if white:
		board[white_king_pos.x][white_king_pos.y]=6
	else:
		board[black_king_pos.x][black_king_pos.y]=-6
	return _moves

func get_knight_moves(piece_position: Vector2):
	var _moves=[]
	var directions = [Vector2(2,1),Vector2(2,-1),Vector2(1,2),Vector2(-1,2),Vector2(1,-2),Vector2(-1,-2),Vector2(-2,1),Vector2(-2,-1)]
	for i in directions:
		var pos = piece_position
		pos += i
		if is_valid_position(pos):
			if is_empty(pos):
				board[pos.x][pos.y]=2 if white else -2
				board[piece_position.x][piece_position.y]=0
				if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
				board[pos.x][pos.y]=0
				board[piece_position.x][piece_position.y]=2 if white else -2
			elif is_enemy(pos):
				var t = board[pos.x][pos.y]
				board[pos.x][pos.y]=2 if white else -2
				board[piece_position.x][piece_position.y]=0
				if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
				board[pos.x][pos.y]=t
				board[piece_position.x][piece_position.y]=2 if white else -2
	return _moves
	
func get_pawn_moves(piece_position: Vector2):
	var _moves = []
	var direction 
	var is_first_move = false
	if white: direction=Vector2(1,0)
	if !white: direction=Vector2(-1,0)
	
	if (white && piece_position.x==1 || !white && piece_position.x==6): is_first_move=true
	
	if en_passant!= null &&(white && piece_position.x==4 || !white && piece_position.x==3)&& abs(en_passant.y-piece_position.y)==1:
		var epos = en_passant + direction
		var enemy = board[en_passant.x][en_passant.y]
		board[epos.x][epos.y]=1 if white else -1
		board[piece_position.x][piece_position.y]=0
		board[en_passant.x][en_passant.y]=0
		if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(epos)
		board[epos.x][epos.y]=0
		board[piece_position.x][piece_position.y]=1 if white else -1
		board[en_passant.x][en_passant.y]=enemy
	var pos = piece_position + direction
	if is_empty(pos):
		board[pos.x][pos.y]=1 if white else -1
		board[piece_position.x][piece_position.y]=0
		if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
		board[pos.x][pos.y]=0
		board[piece_position.x][piece_position.y]=1 if white else -1
	
	pos = piece_position + Vector2(direction.x,1)
	if is_valid_position(pos):
		if is_enemy(pos): 
			var t = board[pos.x][pos.y]
			board[pos.x][pos.y]=1 if white else -1
			board[piece_position.x][piece_position.y]=0
			if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
			board[pos.x][pos.y]=t
			board[piece_position.x][piece_position.y]=1 if white else -1
		
	pos = piece_position + Vector2(direction.x,-1)
	if is_valid_position(pos):
		if is_enemy(pos): 
			var t = board[pos.x][pos.y]
			board[pos.x][pos.y]=1 if white else -1
			board[piece_position.x][piece_position.y]=0
			if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
			board[pos.x][pos.y]=t
			board[piece_position.x][piece_position.y]=1 if white else -1
	pos = piece_position + direction*2
	
	if (is_first_move && is_empty(pos) && is_empty(selected_piece+direction)): 
		board[pos.x][pos.y]=1 if white else -1
		board[piece_position.x][piece_position.y]=0
		if white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):_moves.append(pos)
		board[pos.x][pos.y]=0
		board[piece_position.x][piece_position.y]=1 if white else -1
	return _moves

func is_valid_position(pos : Vector2):
	if (pos.x >= 0 && pos.x < board_size && pos.y >= 0 && pos.y < board_size):return true
	return false

func is_empty(pos: Vector2):
	if board[pos.x][pos.y] == 0: return true
	return false
func is_enemy(pos:Vector2):
	if (white && board[pos.x][pos.y]<0 || !white && board[pos.x][pos.y]>0): return true
	return false

func promote(_var : Vector2):
	promotion_square=_var
	white_pro.visible=white
	black_pro.visible=!white
		
func _on_button_pressed(button):
	var num_char = int(button.name.substr(0,1))
	apply_promotion(num_char)
	
func apply_promotion(num_char):
	board[promotion_square.x][promotion_square.y]= -num_char if white else num_char
	white_pro.visible=false
	black_pro.visible=false
	display_board()
	promotion_square = null
	
func apply_random_promotion(_var:Vector2):
	promotion_square= _var
	var num=randi_range(2,5)
	board[promotion_square.x][promotion_square.y]=-num if white else num
	display_board()
	promotion_square = null
	
func is_in_check(king_pos : Vector2):
	var directions = [Vector2(0,1),Vector2(0,-1),Vector2(1,0),Vector2(-1,0),Vector2(1,1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,-1)]
	
	var pawn_direction = 1 if white else -1
	var pawn_attacks = [
		king_pos + Vector2(pawn_direction,1),
		king_pos + Vector2(pawn_direction,-1)
	]
	for i in pawn_attacks:
		if is_valid_position(i):
			if (white && board[i.x][i.y]==-1)||(!white && board[i.x][i.y]==1): return true
	for i in directions:
		var pos = king_pos + i
		if is_valid_position(pos):
			if (white && board[pos.x][pos.y]==-6)||(!white && board[pos.x][pos.y]==6): return true
	for i in directions:
		var pos = king_pos+i
		while is_valid_position(pos):
			if !is_empty(pos):
				var piece = board[pos.x][pos.y]
				if (i.x==0 || i.y ==0) && (white && piece in [-4,-5] || !white && piece in [4,5]):
					return true
				if (i.x!=0 && i.y !=0) && (white && piece in [-3, -5] || !white && piece in [3,5]):
					return true
				break
			pos+=i
	var knight_directions = [Vector2(2,1),Vector2(2,-1),Vector2(1,2),Vector2(-1,2),Vector2(1,-2),Vector2(-1,-2),Vector2(-2,1),Vector2(-2,-1)]
	for i in knight_directions:
		var pos = king_pos + i 
		if is_valid_position(pos):
			if (white && board[pos.x][pos.y]==-2) || (!white && board[pos.x][pos.y]==2):
				return true
	return false

func is_stalemate():
	if white:
		for i in board_size:
			for j in board_size:
				if board[i][j]>0:
					if get_moves(Vector2(i,j))!=[]:return false
	else:
		for i in board_size:
			for j in board_size:
				if board[i][j]<0:
					if get_moves(Vector2(i,j))!=[]:return false
	return true

func insufficient_materials():
	var white_piece=0
	var black_piece=0
	for i in board_size:
		for j in board_size:
			match board[i][j]:
				2,3:
					if white_piece==0: white_piece+=1
					else: return false
				-2,-3:
					if black_piece==0: black_piece+=1
					else: return false
				6,-6,0:
					pass
				_:
					return false
	return true

func threefold_position(var1 : Array):
	for i in unique_board_move.size():
		if var1 == unique_board_move[i]:
			amount_of_same[i] += 1
			if amount_of_same[i]>=3: 
				wdraw.visible=true
				bdraw.visible=true
			return
	unique_board_move.append(var1.duplicate(true))
	amount_of_same.append(1)


func _on_accept_w_pressed() -> void:
	alpha=1
	accept_card.visible=true
	accept_button.visible=true
	var start = $"../accepted".position
	var tween = create_tween()
	for j in range(0,2):
		for i in range(0,3):
			tween.tween_property($"../accepted","position:x",start.x + 20, 0.1)
			tween.tween_property($"../accepted","position:x",start.x - 20, 0.1)
		tween.tween_property($"../accepted","position",start,2)
	
func _on_accept_b_pressed() -> void:
	alpha=-1
	accept_card.visible=true
	accept_button.visible=true
	var start = $"../accepted".position
	var tween = create_tween()
	for j in range(0,3):
		for i in range(0,3):
			tween.tween_property($"../accepted","position:x",start.x + 20, 0.1)
			tween.tween_property($"../accepted","position:x",start.x - 20, 0.1)
		tween.tween_property($"../accepted","position",start,2)
	
func _on_accept_card_pressed() -> void:
	draw_options(alpha)
	card.visible=true
	accept_card.visible=false
	accept_button.visible=false
	

func _on_cards_pressed() -> void:
	card.visible=false
	card1.visible=false
	card2.visible=false
	card3.visible=false
	card4.visible=false
	card5.visible=false
	card6.visible=false

func draw_options(whos):
	var num=randi_range(1,6)
	if num==1:
		card1.visible=true
		trojan_horse(whos)
	elif num==2:
		card2.visible=true
		cursed(whos)
	elif num==3:
		card3.visible=true
		lazy_rook(whos)
	elif num==4:
		card4.visible=true
		elimination(whos)
	elif num==5:
		card5.visible=true
		pawn_promotion(whos)
	else:
		card6.visible=true
		piece_demotion(whos)
func trojan_horse(whos):
	for i in board_size:
		if black_req.visible || white_req.visible:
			for j in board_size:
				if board[j][i]==2*whos:
					board[j][i]=-2*whos
					black_req.visible=false
					white_req.visible=false
					break
	display_board()
	
func cursed(whos):
	var istherepawn=false
	for i in board_size:
		if black_req.visible || white_req.visible:
			for j in board_size:
				if board[j][i]==-1*whos:
					board[j][i]=0
					istherepawn=true
					black_req.visible=false
					white_req.visible=false
					break
	if !istherepawn:
		black_req.visible=false
		white_req.visible=false
	display_board()
	
func lazy_rook(whos):
	if whos==1:
		white_lazy_rook=true
	else:
		black_lazy_rook=true
	black_req.visible=false
	white_req.visible=false
	
func elimination(whos):
	var check=false
	while(black_req.visible)||(white_req.visible):
		var random = randi_range(1,5)
		for i in board_size:
			if black_req.visible || white_req.visible:
				for j in board_size:
					if (whos==1 && board[j][i]!=6) || (whos==-1 && board[j][i]!=-6):
						check=true 
					if board[j][i]==random*whos:
						board[j][i]=0
						if random==4:
							if j == 0:
								if i == 0:
									w_rook_l=true
								elif i == 7:
									b_rook_r=true
							elif j == 7:
								if i == 0:
									w_rook_r=true
								elif i == 7:
									b_rook_l=true
								
						black_req.visible=false
						white_req.visible=false
						break
		if !check:
			black_req.visible=false
			white_req.visible=false
			break
		check=false
	display_board()
	
func pawn_promotion(whos):
	for i in board_size:
		if black_req.visible || white_req.visible:
			for j in board_size:
				if board[j][i]==-1*whos:
					board[j][i]=-whos*randi_range(2,5)
					black_req.visible=false
					white_req.visible=false
					break
	display_board()

func piece_demotion(whos):
	var check=true
	while(black_req.visible)||(white_req.visible):
		var random = randi_range(2,5)
		for i in board_size:
			if black_req.visible || white_req.visible:
				for j in board_size:
					if whos==1 && j==7:break 
					if whos==-1 && j==0:continue
					if (whos==1 && board[j][i]>1 && board[j][i]!=6) || (whos==-1 && -board[j][i]>1 && board[j][i]!=-6):
						check= true
					if board[j][i]==random*whos:
						board[j][i]=1*whos
						black_req.visible=false
						white_req.visible=false
						break
		if !check:
			black_req.visible=false
			white_req.visible=false
		check= false
	display_board()
