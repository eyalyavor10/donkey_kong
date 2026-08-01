IDEAL
MODEL small
STACK 100h
DATASEG
; --------------------------
	ScrLine 	db 320 dup (0)  ; One Color line read buffer

 	;BMP File data
	FileName 	db 'propics/',?,?,?,?,?,?,?,?,'.bmp',0
	FileHandle	dw ?
	Header 	    db 54 dup(0)
	Palette 	db 400h dup (0)
	ErrorFile   db 0

	BmpFileErrorMsg    	db 'Error At Opening Bmp File $'


	BmpLeft dw ?
	BmpTop dw ?
	BmpColSize dw ?
	BmpRowSize dw ?
	
	RndCurrentPos dw 0


		;variables for mario

	x dw 180
	y dw 115
	direction db 1
	;1= right
	;2=left
	jumping db 0; is mario jumping, if no [jumping]=0
	ladder db 0 ;like the var jump but for climbing up the ladder
	fall db 0 ; like the other vars jumping and ladder but for falling
	directionladder db 1;1
	
	movup db 0; on the board you can se that every 30 pixels, the floor goes up by 1 pixel
	steps db 1; there are two pictures of mario for each direction, and you need to switch between them


	;for the erase if mario
	savex dw ?
	matrix1 db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   db ?,?,?,?,?,?,?,?,?,?
		   
	matrix dw ?





	;you need to know what floor you are in sow you now the bordes at each level, odd level is more to the left than even levels

	floor db 1;7
	
	
	
	
	;for the barrels
	movupbar db 20 dup(0)
	xbar dw 20 dup(43);43
	ybar dw 20 dup(80);80
	active db 20 dup (0)
	floorbar db 20 dup(6);5
	fallbar db 20 dup(0)
	directionbar db 20 dup(1)
	stepsbar db 20 dup(1)

	countdown db 0
	;1= right
	;2=left
	
	
	;for the time
	
	ms db 0
	seconds db 0
	
	nexttoss db 1
	
	;for the hammer
	hammertime db 0;
	
	;for monkey
	monkeytime db 0
	
	
	ladderdown db 10 dup(0)
	lives db 3
	dontcount db 1
	
; --------------------------

CODESEG
start:
	mov ax, @data
	mov ds, ax
; --------------------------
	mov ax,13h
	int 10h
	call titlescreen
	call main
; --------------------------

exit:
	mov ax, 4c00h
	int 21h

;===========================
;description - the title screen, all the nouse functions
;input - none
;output - screen
;variables - none
;===========================

proc titlescreen
	call changefilenametitlescreen
	mov ax,0
	int 33h
	mov ax,1
	int 33h
@@loop:
	mov ax,3
	int 33h
	
	cmp bx,0
	je @@loop
	
	cmp bx,2
	je @@loop
	
	shr cx,1
	
	
	cmp cx,114
	jb @@check2
	
	cmp cx,193
	ja @@check2
	
	cmp dx,68
	jb @@check2
	
	cmp dx,109
	ja @@check2
	
	jmp  @@end
@@check2:
	cmp cx,114
	jb @@loop
	
	cmp cx,193
	ja @@loop
	
	cmp dx,117
	jb @@loop
	
	cmp dx,159
	ja @@loop
	
	call instruction
	jmp @@loop
@@end:
	mov ax,2
	int 33h
	ret
endp

;===========================
;description - the instruction page
;input - 
;output - screen
;variables - x,y, 
;===========================
proc  instruction
	mov ax,2
	int 33h
	call changefilenameinstructionscreen
	mov ax,1
	int 33h
	
@@loop:
	mov ax,3
	int 33h
	
	cmp bx,0
	je @@loop
	
	cmp bx,2
	je @@loop
	
	shr cx,1
	
	
	cmp dx,28
	ja @@loop
	
	cmp cx,65
	ja @@loop
	
	mov ax,2
	int 33h
	call changefilenametitlescreen
	mov ax,1
	int 33h
	ret
endp

;===========================
;description - the main program
;input - 
;output - screen
;variables - x,y, 
;===========================
	proc main


	
	call changefilenamescreen
	call OpenShowBmp
	call savebackroundmario
	call showmarioright; shows the start screen and ,mario
	call changefilenamebarrelsmonkey
	
@@start:
	call LoopDelay10mssec
	inc [ms]
	cmp [ms],100
	jne @@notfullsecond
	
	inc [seconds]
	mov [ms],0
	call writetime
	call writecountdown
	
	cmp [countdown],0
	jna @@notfullsecond
	dec [countdown]

	
@@notfullsecond:
	call showmonkey
	call spawnbarrel
	call movactivebarrels
	call showladders
	call checkifgameover
	cmp bx,0
	je @@barreldidnthit
	jmp @@gameover
@@barreldidnthit:	
	
	cmp [hammertime],0
	jne @@space
	
	cmp [jumping],0; if you are already jumping you want to keep jumping
	je @@nojump
	call jump
@@nojump:

	cmp [ladder],0
	je @@noclimb
	
	cmp [directionladder],1
	jne @@climbdown
	call checkladderandclimbup
	jmp @@start
@@climbdown:
	call checkladderandclimbdown
	jmp @@start
@@noclimb:

	call checkfallandfall
	
	cmp [floor],7
	jne @@didntwin
	jmp @@win
@@didntwin:
	mov ah,1;checks if something was pressed
	int 16h
	jnz @@pressed
	jmp @@start

@@pressed:
	mov ah,0;input
	int 16h
	
	cmp ah,57
	je @@space
	
	cmp ah,72
	je @@up
 
	cmp ah,75
	je @@left

	cmp ah,77
	je @@right

	cmp ah,80
	je @@down
	
	jmp @@start


@@space:
	cmp [jumping],0
	je @@countdownover
	jmp @@start
@@countdownover:
	cmp [countdown],0
	je @@noinjump
	jmp @@start
@@noinjump:

	call spawnhammer

	jmp @@start
	
@@up:
	cmp [jumping],0; if you are already jumping you dont want to start  a new jump
	jne @@checkladder
	call jump
	
	
@@checkladder:; checking if you are climbing a ladder, and if yes it continues to climb
	cmp [ladder],0
	je @@notclimbingladder
	jmp @@start
@@notclimbingladder:
	mov [directionladder],1
	call checkladderandclimbup
	jmp @@start
	
@@down:
	cmp [ladder],0
	je @@notonladder
	jmp @@start
@@notonladder:
	mov [directionladder],2
	call checkladderandclimbdown
	jmp @@start
@@left:
	mov [direction],2
	call movmarioleftright
	jmp @@start
@@right:
	mov [direction],1
	call movmarioleftright
	jmp @@start
@@win:
	call changefilenameheart
	jmp @@waittofinish
@@gameover:
	cmp [lives],0
	je @@nolives
	sub [lives],1
	call updatehearts
	jmp @@start
@@nolives:
	call changefilenamegameover

@@waittofinish:
	mov ah,1;checks if something was pressed
	int 16h
	jnz @@end
	jmp @@waittofinish
@@end:
	ret
	endp






























;===========================
;description - it makes the jump feture, it checks if you jumped to another level,and if yes, it stops jumping 
;input - [jump],[x],[y],[floors]
;output -bmp moving on screen
;variables -[jump],[x],[y],[floors]
;===========================
                                                                                                                                                 ;procedures for mario!!!!
	proc jump
	push ax
	push bx
	push cx
	push dx

	cmp [jumping],0; if you are already jumping then continue
	jne @@proceed

	cmp [floor],6; you want to check in floor 6 seperatly because it is a different kind of floor
	jne @@notfloor7
	cmp [y],193
	ja @@proceed
	
@@notfloor7:
	mov al,[floor]; wants check if you are on the right place to jump
	shr al,1
	jc @@onoddfloor
	jmp @@onevenfloor

	@@onoddfloor:;in the odd floors the space that you can jump are in the right side

	cmp [y],292
	ja @@proceed
	
	jmp @@end

	@@onevenfloor:;in the even floors the space that you can jump are in the left side
	cmp [y],15
	jb @@proceed
	
	jmp @@end



@@proceed:
	call xymarioToNum
	
	mov di,ax
	mov dx,10
	mov cx,16
	mov [matrix], offset matrix1
	call putMatrixInScreen
	
	cmp [jumping],35; mario goes up 35 pixel then down, so every time he moves up one pixel you add to the variable jumping, when it hits 35 you want to start going down
	jb @@goingup
	jae @@goingdown

@@goingup:
	dec [x]
	inc [jumping]
	jmp @@drawnewmario

@@goingdown:
	inc [x]
	inc [jumping]
	cmp [jumping],70; when you are going down you want to check that you finised the whole jump and if you did, you have to reset the var jumping
	jne @@dontstopjump
	jmp @@stopjump
@@dontstopjump:;if you didnt finish jumping, you also want to check if you landed on the floor above you 
	mov al,[floor]
	shr al,1  
	jc @@oddfloor;                  
	
	
@@evenfloor:;if you hopped from a even floor
	cmp [floor],6; in floor 6, the romm that you can jump in is different from the other floors, so if you are on that floor, it takes you to a different check
	je @@floor6
	
	cmp [y],10 ;it chacks if you are in the right y to be on another floor, if you are it checks the x aswell
	jae @@dontdrawnewmario
	jmp @@drawnewmario
	
@@dontdrawnewmario:
	cmp [floor],4;every right x is different for each floor
	je @@floor4
	
	cmp [floor],6
	je @@floor6
	
@@floor2:
	cmp [x],126;checking the x for this floor, if this is okay, then you can say that they hopped to another floor
	jne @@drawnewmario
	inc [floor]
	jmp @@stopjump
	
@@floor4:
	cmp [x],71
	jne @@drawnewmario	
	inc [floor]
	jmp @@stopjump
	
@@floor6:; chacks different x and y

	cmp [y],192
	ja @@drawnewmario
	
	cmp [x],16
	jne @@drawnewmario
	inc [floor]
	jmp @@stopjump
	
	
@@oddfloor:; like in the evens but for the odd floors
	cmp [y],292
	ja @@drawnewmario
	
	cmp [floor],3
	je @@floor3
	
	cmp [floor],5
	je @@floor5
	
@@floor1:
	cmp [x],155
	jne @@drawnewmario
	inc [floor]
	jmp @@stopjump
	
@@floor3:
	cmp [x],100
	jne @@drawnewmario
	inc [floor]
	jmp @@stopjump
	
@@floor5:
	cmp [x],41
	jne @@drawnewmario
	inc [floor]
	jmp @@stopjump
	
	
	
	
	

@@stopjump:; resets the jumping var
	mov [jumping],0
	jmp @@endofjump


@@drawnewmario:; draws the mario
	cmp [direction],1
	je @@jumpleft
	jne @@jumpright

@@jumpright:
	call savebackroundmario
	call changefilenamejmpleft
	jmp @@end
@@jumpleft:
	call savebackroundmario
	call changefilenamejmpright
	jmp @@end

@@endofjump:
	call showmario

@@end:
	pop dx
	pop cx
	pop bx
	pop ax
	ret
	endp
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
;===========================
;description - it checks if you can climb a ladder,(the right coardinates), and if yes then it starts to climb
;input - ladder,floor,x,y
;output -bmp moving on screen
;variables -[jump],[x],[y],[floors]
;===========================

	
	proc checkladderandclimbup
	
	
	push ax
	push bx
	push cx
	push dx
	
	
	cmp [ladder],0; if you are already going up a ladder than no need to check cooardinates
	je @@con
	jmp @@proceed
	
	
@@con:
	
	cmp [floor],1; in every floor the ladders are in a different place, so you need to check every floor if mario is there
	jne @@confloor2
	
	jmp @@floor1
@@confloor2:
	cmp [floor],2
	jne @@confloor3
	jmp @@floor2
@@confloor3:	
	cmp [floor],3
	jne @@confloor4
	jmp @@floor3
@@confloor4:
	cmp [floor],4
	jne @@confloor5
	jmp @@floor4
@@confloor5:	
	cmp [floor],5
	jne @@confloor6
	jmp @@floor5
	
@@confloor6:
	cmp [floor],6
	jne @@jumptoend
	jmp @@floor6
	
	
	

@@floor1:
	cmp [y],100 ; it already checked if you are in this floor, so you only need to check the ybar
	jb @@floor1ladder2; checks the left side of the first ladder
	
	cmp [y],125 ; checks the right side of the first ladder
	ja @@floor1ladder2
	
	jmp @@proceed; if you passed both of those test, than you can say that you are on a ladder, if not it checks the next ladder
	
@@floor1ladder2:

	cmp [y],244;checks the left side of the second ladder
	jb @@jumptoend
	
	cmp [y],270; checks the right side of the second ladder
	ja @@jumptoend
	
	
	mov [ladder],8; every height of a ladder is different,so in order that mario goes up the percise amount you add to the var ladder the amount of pixels you want mario to go less, the proc goes until the var is 30, so for this ladder it goes only 22 pixels
	jmp @@proceed
	
	
	
	
@@floor2:; like the first floor
	cmp [y],33
	jb @@floor2ladder2
	
	cmp [y],60
	ja @@floor2ladder2
	
	mov [ladder],8
	jmp @@proceed
	
	@@jumptoend:
	jmp @@end
	
@@floor2ladder2:

	cmp [y],128
	jb @@jumptoend
	
	cmp [y],148
	ja @@jumptoend
	mov [ladder],2
	jmp @@proceed
	
@@jumptoend2:
	jmp @@end

	
	
	
	
@@floor3:
	cmp [y],142
	jb @@floor3ladder2
	
	cmp [y],171
	ja @@floor3ladder2
	
	mov [ladder],3
	jmp @@proceed
	
@@floor3ladder2:

	cmp [y],243
	jb @@jumptoend
	
	cmp [y],270
	ja @@jumptoend
	
	mov [ladder],10
	jmp @@proceed
	
	
	
	
@@floor4:
	cmp [y],33
	jb @@floor4ladder2
	
	cmp [y],60
	ja @@floor4ladder2
	
	mov [ladder],9
	jmp @@proceed
	
@@floor4ladder2:

	cmp [y],185
	jb @@jumptoend
	
	cmp [y],212
	ja @@jumptoend
	
	jmp @@proceed
	
	
	
	
@@floor5:
	cmp [y],244
	jb @@jumptoend2
	
	cmp [y],270
	ja @@jumptoend2
	mov [ladder],8
	jmp @@proceed
	
	
@@floor6:

	cmp [y],171
	jb @@jumptoend2
	
	cmp [y],191
	ja @@end
	mov [ladder],8
	jmp @@proceed
	
@@proceed:; if you passed one of the tests than you get to here
	call xymarioToNum
	
	mov di,ax
	mov dx,10
	mov cx,16
	mov [matrix], offset matrix1
	call putMatrixInScreen; this delete the mario from the screen
	
	cmp [ladder],30; checks if you are at the end of the climb
	je @@endofclimb
	
	dec [x];if you are not, then mario goes one up
	inc [ladder]
	call savebackroundmario
	call changefilenamejmpright; and draws him back
	jmp @@end
	
@@endofclimb:
	mov [ladder],0; if it is the end of the climb than it resets ladder
	call savebackroundmario
	call showmario
	inc [floor]
	
	
@@end:	
	pop dx
	pop cx
	pop bx
	pop ax
	
	ret
	endp 








































;===========================
;description - like the marioclimb, it does the same thing, checks coardinates and if it can climbs down
;input - [jump],[x],[y],[floors]
;output -bmp moving on screen
;variables -[jump],[x],[y],[floors]
;===========================



	proc checkladderandclimbdown ; very the same like checkladderandclimbup
	
	
	push ax
	push bx
	push cx
	push dx
	
	
	cmp [ladder],0; if you are already going up a ladder than no need to check cooardinates
	je @@con
	jmp @@proceed
	
	
@@con:
	cmp [floor],1
	jne @@youcanjump
	jmp @@end
@@youcanjump:
	
	cmp [floor],2; in every floor the ladders are in a different place, so you need to check every floor if mario is there
	jne @@confloor3
	jmp @@floor2
@@confloor3:
	cmp [floor],3
	jne @@confloor4
	jmp @@floor3
@@confloor4:	
	cmp [floor],4
	jne @@confloor5
	jmp @@floor4
@@confloor5:
	cmp [floor],5
	jne @@confloor6
	jmp @@floor5
@@confloor6:	
	cmp [floor],6
	jne @@jumptoend
	jmp @@floor6
	

	
@@floor2:
	cmp [y],100
	jb @@floor2ladder2
	
	cmp [y],125
	ja @@floor2ladder2
	
	cmp [ladderdown],0
	jne @@floor2ladder2
	mov [ladderdown],1
	jmp @@proceed
	
@@floor2ladder2:

	cmp [y],244
	jb @@jumptoend
	
	cmp [y],270
	ja @@jumptoend
	
	cmp [ladderdown+1],0
	jne @@jumptoend
	mov [ladderdown+1],1
	mov [ladder],8
	jmp @@proceed
	
	
	
	
@@floor3:
	cmp [y],33
	jb @@floor3ladder2
	
	cmp [y],60
	ja @@floor3ladder2
	
	cmp [ladderdown+2],0
	jne @@floor3ladder2
	mov [ladderdown+2],1
	
	mov [ladder],8
	jmp @@proceed
	

	@@jumptoend:
	jmp @@end
	
@@floor3ladder2:

	cmp [y],121
	jb @@jumptoend
	
	cmp [y],148
	ja @@jumptoend
	cmp [ladderdown+3],0
	jne @@jumptoend
	mov [ladderdown+3],1
	mov [ladder],2
	jmp @@proceed
	
@@jumptoend2:
	jmp @@end

	
	
	
	
@@floor4:
	cmp [y],142
	jb @@floor4ladder2
	
	cmp [y],171
	ja @@floor4ladder2
	
	cmp [ladderdown+4],0
	jne @@floor3ladder2
	mov [ladderdown+4],1
	
	mov [ladder],3
	jmp @@proceed
	
@@floor4ladder2:

	cmp [y],243
	jb @@jumptoend
	
	cmp [y],270
	ja @@jumptoend
	
	cmp [ladderdown+5],0
	jne @@jumptoend
	mov [ladderdown+5],1
	
	mov [ladder],10
	jmp @@proceed
	
	
	
	
@@floor5:
	cmp [y],33
	jb @@floor5ladder2
	
	cmp [y],60
	ja @@floor5ladder2
	
	cmp [ladderdown+6],0
	jne @@floor5ladder2
	mov [ladderdown+6],1
	
	mov [ladder],9
	jmp @@proceed
	
@@floor5ladder2:

	cmp [y],185
	jb @@end
	
	cmp [y],212
	ja @@end
	
	cmp [ladderdown+7],0
	jne @@end
	mov [ladderdown+7],1
	
	jmp @@proceed
	
	
	
	
@@floor6:
	cmp [y],244
	jb @@end
	
	cmp [y],270
	ja @@end
	
	cmp [ladderdown+8],0
	jne @@end
	mov [ladderdown+8],1
	
	mov [ladder],8
	jmp @@proceed
	
	
	

	
@@proceed:
	call xymarioToNum
	
	mov di,ax
	mov dx,10
	mov cx,16
	mov [matrix], offset matrix1
	call putMatrixInScreen
	
	cmp [ladder],30
	je @@endofclimb
	
	inc [x]
	inc [ladder]
	call savebackroundmario
	call changefilenamejmpright
	jmp @@end
	
@@endofclimb:
	mov [ladder],0
	call savebackroundmario
	call showmario
	dec [floor]
	
	
@@end:	
	pop dx
	pop cx
	pop bx
	pop ax
	
	ret
	endp 

























;===========================
;description - when you are moving mario, you want to save the backround of the board so it will not delete it	
;input - matrix
;output - in matrix, the bacround of mario
;variables - 0a000h,es 
;===========================

	proc savebackroundmario
	push ax
	push bx
	push cx
	push dx

	mov bx,0a000h
	mov es,bx
	mov cx,16;; the rows
	mov si,0
	call xymarioToNum
	mov di,ax
@@loopbig:
	push cx
	mov cx,10;;
@@loopsmall:
	push cx
	
	mov al,[es:di]
	mov [matrix1+si],al
	inc si
	inc di
	pop cx
	loop @@loopsmall
	add di,310
	pop cx
	loop @@loopbig


	pop dx
	pop cx
	pop bx
	pop ax


	ret 
	endp
	

	
;===========================
;description - changes the x,y coardinates to a coardinate of 0-64000
;input - 
;output -ax
;variables -
;===========================
	
	proc xymarioToNum
	push bx
	mov bx,[x]
	mov ax,320
	mul bx
	add ax,[y]
	pop bx
	ret
	endp
	
	
	
	
	
	
	
;===========================
;description - checks the var direction and by that mov mario,and it also checks if while jumping you hit a wall, and it wont let you move more
;input - [jumping],direction,x,y,movup,floor
;output -the mario moved one pixel to  a direction
;variables -
;===========================
	
	
	
	proc movmarioleftright;checks the var direction and by that mov mario
	push ax
	push bx
	push cx
	push dx
	
	call checkborders; checks if mario hitx the borders of the screen
	cmp ax,1
	jne @@okay
	jmp @@end
@@okay:
	cmp [jumping],0; if not than it continues,if you are jumping it goes to  a different place
	je @@nomodejump
	jmp @@modejump
@@nomodejump:
	call xymarioToNum
	
	mov di,ax
	mov dx,10
	mov cx,16
	mov [matrix], offset matrix1
	call putMatrixInScreen; it deletes mario

	cmp [direction],1; checks if you need to move right or left
	je @@right
	cmp [direction],2
	je @@left
	jmp @@end




@@left:; if you are going left
	dec [y]; it moves mario one left
	dec [movup]
	cmp [movup],-1; the floor is not excatly flat, so you want to move mario up one once in a while
	jg @@movmarioleft

	mov al,[floor]
	shr al,1
	jc @@oddleft
	dec [x]; if you are in even floors you wat to go up when you go left
	jmp @@conleft
@@oddleft:
	inc [x]; in odd floors if you go left you want to go down one

@@conleft:
	mov [movup],30
	jmp @@movmarioleft






@@right:;like the left 

	inc [y]
	inc [movup]
	cmp [movup],34
	jb @@movmarioright

	mov al,[floor]
	shr al,1
	jc @@oddright
	inc [x]
	jmp @@conright

@@oddright:
	dec [x]

@@conright:
	mov [movup],0

@@movmarioright:
	call savebackroundmario
	call showmarioright
	jmp @@end
@@movmarioleft:
	call savebackroundmario
	call showmarioleft
	jmp @@end






@@modejump:                   ;this is when mario is jumping and moving left and right, the are more borders that you need to avoid, when you jump you dont want to jump hit the floor above you 

	mov al,[floor]; checks if you are in an even or odd floor
	shr al,1
	jc @@oddfloor
	jmp @@evenfloor
	
	call checkborders; checks if you hit the borders of the screen
	cmp ax,1
	jne @@notendofscreen
	jmp @@end
@@notendofscreen:

@@oddfloor:
	cmp [direction],1;in an odd floor of you are going right the there is np feer that you will hit  the floor above
	jne @@needtocheckborders
	jmp @@proceed
@@needtocheckborders:
	cmp [y],292; all the y are the same in the odd floors
	ja @@proceed; if the y is okay, than you need to check on every floor that the floor you are in that the x is okay, the x is different in every floor



	cmp [floor],3
	je @@floor3

	cmp [floor],5
	je @@floor5
	
@@floor1:
	cmp [x], 151 ; checks the x of every floor
	jb @@proceed
	jmp @@end

@@floor3:

	cmp [x],100
	jb @@proceed
	jmp @@end
@@floor5:
	cmp [x], 41
	jb @@proceed
	jmp @@end
	
	
	
	

@@evenfloor:; check for evens

	cmp [direction],2; like in the odds
	je @@proceed


	cmp  [floor],6; in the 6th floor, the floor above is wiers and with different parameters than the rest
	je @@floor6
	
	cmp [y],16
	ja @@proceed



	cmp [floor],4
	je @@floor4

	cmp [floor],6
	je @@floor6
	
@@floor2:
	cmp [x], 141
	jb @@proceed
	jmp @@end

@@floor4:

	cmp [x],70
	jb @@proceed
	jmp @@end
@@floor6:
	cmp [y],192
	ja @@proceed
	cmp [x], 190
	jb @@proceed
	jmp @@end
	
	
	
	
	
@@proceed:
	jmp @@nomodejump; if everything seems okay, it goes up the code where it moves mario
@@end:

	pop dx
	pop cx
	pop bx
	pop ax

	ret
endp










;===========================
;description - it cheks if you are not on a platform, and if you`re so it starts to fall 
;input - floor,x,y,fall		
;output -the mario starts to fall on screen
;variables -
;=========================== 


	proc checkfallandfall; it checks if you are not on a platform and if you need to fall down a floor
	push ax
	push bx
	push cx
	push dx
	
	cmp [floor],1; there os nowhere to fall in the first fall, so you automaticlly leave the proc
	je @@end
	
	cmp [fall],0; if you are already falling than continue
	jne @@fall
	
	mov al,[floor]
	shr al,1
	jc @@odds
	
@@evens:
	cmp [y],292;it checks in the odds the left side and the evens the right side
	ja @@fall
	jmp @@end
@@odds:
	cmp [y],13
	jb @@fall
	jmp @@end
	
@@fall:
	call xymarioToNum
	
	mov di,ax
	mov dx,10
	mov cx,16
	mov [matrix], offset matrix1
	call putMatrixInScreen; deletes mario
	
	inc [x]; moves him one down
	inc [fall]
	
	call savebackroundmario
	call showmario
	cmp [fall],18; checks if you finished the fall
	jne @@end
	mov [fall],0
	dec [floor]
@@end:
	pop dx
	pop cx
	pop bx
	pop ax
	ret
	endp



















;===========================
;description -checks if mario is in the end of the screen and if yes, ax=1
;input -
;output -ax=1 if yes
;variables -
;===========================


	proc checkborders; check if it is the end of the floor, and if it is than ax=1

	cmp [y],305
	jne @@secondcheck
	cmp [direction],1
	je @@thereisborder

@@secondcheck:

	cmp [y],0
	jne @@noborder
	cmp [direction],2 				
	je @@thereisborder
	jmp @@noborder


@@thereisborder:
	mov ax,1
	jmp @@end

@@noborder:
	mov ax,0
	@@end:
	ret
	endp
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
;===========================
;description - it puts a matrix on the screen
;input -
; in dx how many cols 
; in cx how many rows
; in matrix - the bytes
; in di start byte in screen (0 64000 -1)
;output -
;variables -matrix
;===========================
	

proc putMatrixInScreen
	push es
	push ax
	push si
	
	mov ax, 0A000h
	mov es, ax
	cld
	
	push dx
	mov ax,cx
	mul dx
	mov bp,ax
	pop dx
	
	
	mov si,[matrix]
	
NextRow:	
	push cx
	
	mov cx, dx
	rep movsb ; Copy line to the screen
	sub di,dx
	add di, 320
	
	
	pop cx
	loop NextRow
	
	
endProc:	
	
	pop si
	pop ax
	pop es
    ret
endp putMatrixInScreen







proc showmario
	cmp [jumping],0
	jne @@showjump
	cmp [direction],1
	je @@right
	call showmarioleft
	jmp @@end
@@right:
	call showmarioright
	jmp @@end
	
@@showjump:
	cmp [direction],1
	je @@rightjump
	call changefilenamejmpleft
	jmp @@end
@@rightjump:
	call changefilenamejmpright
	jmp @@end
@@end:
ret
endp








	                                                                                                           ;procs for the barrels!!!
																											   
																											   
																											   
																											   
																											   
																											   
																											   
																											   
																											   

																											   
																											   
																											   
;===========================
;description -it activates a barrel,so we know that we need to move it
;input-bx, which barrel	
;output -activates that barrel
;variables -activate
;===========================																									 																										   
proc activatebarrel
	mov [active+bx],1
	ret
endp



;===========================
;description -it deactivates a barrel,so we know that we dont need to move it
;input-bx, which barrel	
;output -activates that barrel
;variables -activate
;===========================
proc deactivatebarrel
	mov [active+bx],0
	ret
endp




;===========================
;description- it moves every barrel that is activated
;input-none
;output - every barrel is moved once
;variables -active,fallbar,xbar,ybar,directionbar,floorbar
;===========================
proc movactivebarrels
	push ax
	push bx
	push cx
	push dx
	mov si,-1
	
@@loop:; the loop is to check every barrel
	inc si
	
	cmp si,20;if you moved every barrel than stop
	jne @@morebarrelstomove
	jmp @@nomorebarrelstomov
	
@@morebarrelstomove:
	
	cmp [active+si],0; if the barrel is not even active, than there is no need to move it
	jne @@con

	jmp @@loop

@@con:
	mov di,si
	shl di,1; for the xy vars you need to mul the index because the vars are a word
	call fallbarrel; checks if the barrels need to fall
	cmp [fallbar+si],0
	je @@notfalling
	jmp @@end
@@notfalling:
	push 0; deletes the barrel
	push [xbar+di]
	push [ybar+di]
	push 9
	push 10
	call malben

	cmp [directionbar+si],1; if you need to move right than it goes to rigth
	je @@right
	cmp [directionbar+si],2
	je @@left
	jmp @@end




@@left:
	sub [ybar+di],3; moves that barrel 3
	sub [movupbar+si],3
	
	cmp [floorbar+si],1       ;in floor 1 there is a flat section, so you dont want to go down there
	jne @@youcangodownfloor1
	
	cmp [ybar+di],157
	jb @@showbarrels
@@youcangodownfloor1:
	cmp [movupbar+si],-1; like mario, the barrel needs to go down once in a while because the floor is not flat
	jg @@showbarrels	

	mov al,[floorbar+si]
	shr al,1
	
	jc @@oddleft
	dec [xbar+di]; in even floors you want to go down
	jmp @@conleft
@@oddleft:
	inc [xbar+di]; like mario, in odd floors you want to go down

@@conleft:
	mov [movupbar+si],30
	jmp @@showbarrels


@@right:
	add [ybar+di],3
	add [movupbar+si],3
	
	cmp [floorbar+si],6       ;in floor 6 there is a flat section, so you dont want to go down there
	jne @@youcangodown
	
	cmp [ybar+di],157
	jb @@showbarrels
	
@@youcangodown:
	cmp [movupbar+si],36
	jb @@showbarrels

	mov al,[floorbar+si]
	shr al,1
	jc @@oddright
	inc [xbar+di]
	jmp @@conright

@@oddright:
	dec [xbar+di]

@@conright:
	mov [movupbar+si],0



@@showbarrels:
	mov bx,si
	call changefilenamebarrelandshowbmp
	call checkifend
	jmp @@end
	
@@end:
	jmp @@loop
	
@@nomorebarrelstomov:
	pop dx
	pop cx
	pop bx
	pop ax
	ret
endp



;===========================
;description -checks if the barrel got to the end of the map, if yes it deactivates it and restarts it
;input-bx, wich barrel
;output - deactivation
;variables -tbar,floor bar
;===========================
proc checkifend; check if the barrel got to the end of the map, if yes, bx=1

	push di
	mov di,bx
	shl di,1
	cmp [floorbar+bx],1
	jne @@end
	
	cmp [ybar+di],60
	jbe @@endofmap
	jmp @@end
	
@@endofmap:
	push 0
	push [xbar+di]
	push [ybar+di]
	push 9
	push 10
	call malben
	
	mov [movupbar+bx],0
	mov [xbar+di],43
	mov [ybar+di],80
	mov [floorbar+bx],6
	mov [fallbar+bx],0
	mov [directionbar+bx],1
	mov [stepsbar+bx],1
	call deactivatebarrel

@@end:
	pop di
	ret
endp




;===========================
;description -it checks if the barrel needs to fall and if it does, it starts to fall
;input-si, which barrel,di-si*2	
;output -it makes the barrel fall
;variables -fallbar,xbar,ybar
;===========================
proc fallbarrel; you get from si the barrel you want to fall

	cmp [fallbar+si],0; if you are already falling than you can continue
	jne @@con

	mov al,[floorbar+si]; if not you want to checkthe coardinates
	shr al,1
	jc @@checkfallodds
	
@@checkfalleven:; in the even floor you need to fall in the right
	cmp [ybar+di],291
	jna @@end
	jmp @@con
@@checkfallodds:;in odd floors you want to fall in the left
	cmp [ybar+di],15
	jnb @@end
	jmp @@con
	
@@con:
	push 0
	push [xbar+di]
	push [ybar+di]
	push 9
	push 10
	call malben; deletes the barrel
	
	
	inc[xbar+di] ;moves the barrel one down
	inc [fallbar+si]
	
	mov bx,si
	call changefilenamebarrelandshowbmp
	cmp [fallbar+si],20; checks if you got to the end of the fall
	jne @@end
	mov [fallbar+si],0
	dec [floorbar+si]
	
	cmp [directionbar+si],1; changes the direction of the barrel
	je @@changeto2
	mov [directionbar+si],1
	jmp @@end
@@changeto2:
	mov [directionbar+si],2
@@end:
	ret
endp







;===========================
;description -it checks all the barrels for a non active barrel 
;input-none
;output -if it found one, bx=index, if not bx=20
;variables -
;===========================
proc checkfornoactive;checks for a in active barrel and puts the index in bx,if not bx=20
mov bx,0

@@loop:
cmp bx,20
je @@didntfind

cmp [active+bx],0
je @@end

inc bx
jmp @@loop


@@didntfind:
	mov bx,20
@@end:
ret
endp












;===========================
;description -checks if mario git hit or 30 sec passed
;input-none
;output -if he died,bx=1
;variables -floor,floobar
;===========================

proc checkifgameover
	cmp [seconds],30
	je @@hit
	mov bx,0
	
@@loop:; checks for al the barrels

	
	mov di,bx
	shl di,1
	
	cmp [active+bx],0; if it is not active, than you dont want to check that barrel
	je @@nope
	
	mov cx,[ybar+di]
	
	cmp bx,20; check if you checked all 20 barrels
	je @@reallydidnthit


	mov ax,[y]
	cmp ax,cx; checks the left side of mario with the left side of the barrels
	ja @@check2
	
	add ax,10
	cmp ax,cx; checks the right side of mario with the left side of the barrel
	jb @@check2
	
	
	
	mov ax,[x]; checks the x
	sub ax,5
	cmp ax,[xbar+di]
	ja @@check2
	
	add ax,21
	cmp ax,[xbar+di]
	jb @@check2
	jmp @@hit
	
@@check2:
	add cx,10
	
	mov ax,[y]
	cmp ax,cx; checks the left side of mario with the right side of the barrel
	ja @@nope
	
	add ax,10; checks the right side of mario with the right side of the barrel
	cmp ax,cx
	jb @@nope
	
	
	
	mov ax,[x]
	sub ax,5
	cmp ax,[xbar+di]
	ja @@nope
	
	add ax,21
	cmp ax,[xbar+di]
	jb @@nope
	jmp @@hit

@@nope:
	inc bx
	jmp @@loop

@@hit:
	cmp [dontcount],1
	jne @@didnthit
	mov [dontcount],0
	mov bx,1
	jmp @@end
@@reallydidnthit:
mov [dontcount],1
@@didnthit:
	mov bx,0
@@end:
ret
endp



proc spawnbarrel
	mov al,[nexttoss]
	cmp al,[seconds]
	jne @@end
	
	cmp [ms],1
	jne @@end
	
	call checkfornoactive
	cmp bx,20
	je @@end
	call activatebarrel
	
	mov bl,1
	mov bh,2
	call RandomByCs
	
	add [nexttoss],al
	
	
@@end:
	ret
endp


                                                                                       ;procs for the hammer
proc checkifhammerhit
mov bx,0

@@loop:
	mov di,bx
	shl di,1

	cmp bx,20
	jne @@notallbarrels
	jmp @@end
	
@@notallbarrels:
	
	mov al,[floorbar+bx]
	cmp al,[floor]
	jne @@nope
	
	mov ax,[ybar+di]
	mov cx,[y]
	
	cmp [direction],1
	je @@right
@@left:
	sub cx,13
	jmp @@con
@@right:
	add cx,22
@@con:
	cmp cx,ax
	jb @@nope
	
	add ax,10
	cmp cx,ax
	ja @@nope
	jmp @@hit


	

@@nope:
	inc bx
	jmp @@loop

@@hit:
	push 0; resets all vars of that barrel
	push [xbar+di]
	push [ybar+di]
	push 10
	push 10
	call malben

	mov [movupbar+bx],0
	mov [xbar+di],43
	mov [ybar+di],80
	mov [floorbar+bx],6
	mov [fallbar+bx],0
	mov [directionbar+bx],1
	mov [stepsbar+bx],1
	call deactivatebarrel
	jmp @@end
@@end:

ret
endp																		   
																					   
																					   
;===========================
;description -in the main it checks if you pressed space and it does this proc, this opens a bmp of the hammer in the right position
;input-none
;output -bmp of hammer on screen
;variables -hammertime direction,x,y
;===========================																		   
proc spawnhammer
	call changefilenamehammer
	inc [hammertime]
	cmp [hammertime],14
	je @@delete
	jmp @@end
@@delete:
	cmp [direction],1
	je @@right

	
@@left: 
	push 0
	
	mov ax,[x]
	add ax,3
	push ax
	
	mov ax,[y]
	sub ax,13
	push ax
	
	push 6
	push 7
	call malben
	mov [hammertime],0
	mov [countdown],2
	jmp @@end
@@right:
	push 0

	mov ax,[x]
	add ax,3
	push ax
	
	mov ax,[y]
	add ax,15
	push ax
	
	push 6
	push 7
	call malben
	mov [hammertime],0
	mov [countdown],2
@@end:
	call checkifhammerhit

	ret
endp




;===========================
;description -writes the time in the corner
;input-seconds
;output -time on screen
;variables -seconds
;===========================
proc writetime

	cmp [seconds],10
	jae @@todig
	mov dl,39
	jmp @@con
@@todig:
	mov dl,38
@@con:
mov ah,2
mov bh,0
mov dh,0
int 10h
mov al,[seconds]
mov ah,0
call printAxDec
ret
endp


;===========================
;description -writes the countdiwnforhammer in the corner
;input-countdown
;output -countdown on screen
;variables -countdown
;===========================
proc writecountdown
mov ah,2
mov bh,0
mov dh,0
mov dl,0
int 10h
mov al,[countdown]
mov ah,0
call printAxDec
ret
endp


  




;===========================
;description -it draws the ladder on the screen but it checks if mario is standing on that ladder,because if it is than you dont want to draw it again
;input-nothing
;output -the ladders are drawn again
;variables -x,y,all the bmp vars
;===========================

proc showladders

@@floor1:
	cmp [floor],1
	jne @@okay1l
	
	cmp [y],104
	jb @@okay1l
	
	cmp [y],126
	ja @@okay1l

	mov al,1
	mov ah,1
	call checkbarrelonladder
	cmp bx,0
	je @@check1r
	
	call changefilenamelad1l
	call showmario	
	jmp @@check1r
@@okay1l:
	call changefilenamelad1l
	

	

@@check1r:	
	cmp [floor],1
	jne @@okay1r
	
	cmp [y],248
	jb @@okay1r
	
	cmp [y],270
	ja @@okay1r
		
	mov al,1	
	mov ah,2
	call checkbarrelonladder
	cmp bx,0
	je @@floor2
	call changefilenamelad1r
	call showmario
	jmp @@floor2
@@okay1r:
	
	call changefilenamelad1r
	
	
	
	
	
	
@@floor2:
	cmp [floor],2
	jne @@okay2l
	
	cmp [y],37
	jb @@okay2l
	
	cmp [y],59
	ja @@okay2l
	
	mov al,2
	mov ah,1
	call checkbarrelonladder
	cmp bx,0
	je @@check2r
	call changefilenamelad2l
	call showmario
	jmp @@check2r
@@okay2l:
	call changefilenamelad2l
	
@@check2r:	
	cmp [floor],2
	jne @@okay2r
	
	cmp [y],125
	jb @@okay2r
	
	cmp [y],147
	ja @@okay2r
	
	mov al,2
	mov ah,2
	call checkbarrelonladder
	cmp bx,0
	je @@floor3
	call changefilenamelad2r
	call showmario
	jmp @@floor3
@@okay2r:
	
	call changefilenamelad2r
	
	

	
@@floor3:
	cmp [floor],3
	jne @@okay3l
	
	cmp [y],147
	jb @@okay3l
	
	cmp [y],170
	ja @@okay3l
	
	mov al,3
	mov ah,1
	call checkbarrelonladder
	cmp bx,0
	je @@check3r
	call changefilenamelad3l
	call showmario
	jmp @@check3r
@@okay3l:
	call changefilenamelad3l
	
@@check3r:	
	cmp [floor],3
	jne @@okay3r
	
	cmp [y],248
	jb @@okay3r
	
	cmp [y],269
	ja @@okay3r
	
	mov al,3
	mov ah,2
	call checkbarrelonladder
	cmp bx,0
	je @@floor4
	call changefilenamelad3r
	call showmario
	jmp @@floor4
@@okay3r:
	call changefilenamelad3r
	
	
	
	
@@floor4:
		cmp [floor],4
	jne @@okay4l
	
	cmp [y],37
	jb @@okay4l
	
	cmp [y],59
	ja @@okay4l
	
	mov al,4	
	mov ah,1
	call checkbarrelonladder
	cmp bx,0
	je @@check4r
	call changefilenamelad4l
	call showmario
	jmp @@check4r
@@okay4l:
	call changefilenamelad4l
	
@@check4r:	
	cmp [floor],4
	jne @@okay4r
	
	cmp [y],190
	jb @@okay4r
	
	cmp [y],212
	ja @@okay4r
	mov al,4	
	mov ah,2
	call checkbarrelonladder
	cmp bx,0
	je @@floor5
	call changefilenamelad4r
	call showmario
	jmp @@floor5
@@okay4r:
	
	call changefilenamelad4r
@@floor5:
	cmp [floor],5
	jne @@okay5r
	
	cmp [y],248
	jb @@okay5r
	
	cmp [y],270
	ja @@okay5r
	mov al,5	
	mov ah,2
	call checkbarrelonladder
	cmp bx,0
	je @@floor6
	call changefilenamelad5
	call showmario
	jmp @@floor6
@@okay5r:
	call changefilenamelad5
@@floor6:

	cmp [floor],6
	jne @@okay6
	
	cmp [y],170
	jb @@okay5r
	
	cmp [y],192
	ja @@okay6
	mov al,6	
	call checkbarrelonladder
	cmp bx,0
	je @@end
	call changefilenamelad6
	call showmario
	jmp @@end
@@okay6:
	call changefilenamelad6
@@end:
	ret
endp




;===========================
;description -t checks if the barresls are on the ladders, and if it is than it draws mario
;input-al-floor,ah-wich ladder-1 is left and 2 is right
;output -bx=1 if there is a barrel 
;variables -x,y,all the bmp vars
;===========================
	proc checkbarrelonladder
	
	
	cmp al,1
	je @@floor1
	
	cmp al,2
	je @@floor2
	
	cmp al,3
	je @@floor3
	
	cmp al,4
	je @@floor4
	
	cmp al,5
	je @@floor5

	
	cmp al,6
	je @@floor6
	jmp @@end
	
@@floor1:
	mov cl,1
	cmp ah,1
	jne @@right1
	
	mov dx,104
	jmp @@startloop
@@right1:
	mov dx,248
	jmp @@startloop



@@floor2:
	mov cl,2
	cmp ah,1
	jne @@right2
	
	mov dx,37
	jmp @@startloop
	
@@right2:
	mov dx,125
	jmp @@startloop





@@floor3:
	mov cl,3
	cmp ah,1
	jne @@right3
	mov dx,147
	jmp @@startloop
@@right3:
	mov dx,269
	jmp @@startloop




@@floor4:
	mov cl,4
	cmp ah,1
	jne @@right4
	
	mov dx,37
	jmp @@startloop
@@right4:
	mov dx,190
jmp @@startloop




@@floor5:	
	mov cl,5
	mov dx,248
	jmp @@startloop
	
@@floor6:
	mov cl,6
	mov dx,170
	
	
@@startloop:
		mov bx,0	
@@loop:
	mov di,bx
	shl di,1
	
	cmp bx,20
	je @@nohit
	
	cmp [active+bx],0
	je @@nope
	
	cmp [floorbar+bx],cl
	jne @@nope
	
	cmp [ybar+di],dx
	jb @@nope
	
	add dx,20
	
	cmp [ybar+di],dx
	ja @@nope
	
	jmp @@hit
@@nope:
	sub dx,20
	inc bx
	jmp @@loop

@@hit:
	mov bx,1
	jmp @@end
	
@@nohit:
	mov bx,0
@@end:
	ret
	endp
	
	
	
	
proc showmonkey
	cmp [monkeytime],0
	jne @@dontchangetomonkeystanding
	
	mov al,[nexttoss]
	cmp al,[seconds]
	jne @@notthesecond

	cmp [ms],1
	jne @@notthesecond
	
	jmp @@dontchangetomonkeystanding
@@restarttimer:
	mov [monkeytime],0
@@notthesecond:
	call changefilenamemonkeystand
	jmp @@end
@@dontchangetomonkeystanding:
	inc [monkeytime]
	cmp [monkeytime],25
	je @@restarttimer
	call changefilenamemonkeyrowbar
	
@@end:
ret
endp
                                                                                                             ;change [filename] for openshowbmp 
proc updatehearts
	cmp [lives],3
	jne @@notlives
	jmp @@end
	
@@notlives:
	
	cmp [lives],2
	jne @@1live
	push 0
	push 0
	push 236
	push 10
	push 20
	call malben
	jmp @@end
@@1live:
	cmp [lives],1
	jne @@0live
	
	push 0
	push 0
	push 222
	push 10
	push 20
	call malben
	
@@0live:
	cmp [lives],0
	jne @@end
	
	push 0
	push 0
	push 196
	push 10
	push 20
	call malben
@@end:
	ret
endp																				 
proc changefilenamegameover

	mov [FileName+8],'g'
	mov [FileName+9],'a'
	mov [FileName+10],'m'
	mov [FileName+11],'e'
	mov [FileName+12],'o'
	mov [FileName+13],'v'
	mov [FileName+14],'e'
	mov [FileName+15],'r'
	mov [BmpColSize],320
	mov [BmpRowSize],200
	mov [BmpTop],0
	mov [BmpLeft],0
	call OpenShowBmp
	ret
	endp																										 
																											 
proc changefilenamelad1l

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'1'
	mov [FileName+15],'l'
	mov [BmpColSize],12
	mov [BmpRowSize],21
	mov [BmpTop],172
	mov [BmpLeft],114
	call OpenShowBmp
	ret
	endp	
proc changefilenamelad1r

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'1'
	mov [FileName+15],'r'
	mov [BmpColSize],12
	mov [BmpRowSize],16
	mov [BmpTop],175
	mov [BmpLeft],258
	call OpenShowBmp
	ret
	endp	
	
	
	proc changefilenamelad2l

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'2'
	mov [FileName+15],'l'
	mov [BmpColSize],12
	mov [BmpRowSize],13
	mov [BmpTop],148
	mov [BmpLeft],47
	call OpenShowBmp
	ret
	endp

	proc changefilenamelad2r

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'2'
	mov [FileName+15],'r'
	mov [BmpColSize],12
	mov [BmpRowSize],18
	mov [BmpTop],146
	mov [BmpLeft],135
	call OpenShowBmp
	ret
	endp
	
	proc changefilenamelad3l

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'3'
	mov [FileName+15],'l'
	mov [BmpColSize],13
	mov [BmpRowSize],20
	mov [BmpTop],117
	mov [BmpLeft],157
	call OpenShowBmp
	ret
	endp
	
	proc changefilenamelad3r

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'3'
	mov [FileName+15],'r'
	mov [BmpColSize],12
	mov [BmpRowSize],14
	mov [BmpTop],120
	mov [BmpLeft],258
	call OpenShowBmp
	ret
	endp
	
	proc changefilenamelad4l

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'4'
	mov [FileName+15],'l'
	mov [BmpColSize],12
	mov [BmpRowSize],14
	mov [BmpTop],92
	mov [BmpLeft],47
	call OpenShowBmp
	ret
	endp
	
	proc changefilenamelad4r

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'4'
	mov [FileName+15],'r'
	mov [BmpColSize],12
	mov [BmpRowSize],21
	mov [BmpTop],89
	mov [BmpLeft],200
	call OpenShowBmp
	ret
	endp
	
	
	proc changefilenamelad5

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'5'
	mov [FileName+15],'r'
	mov [BmpColSize],12
	mov [BmpRowSize],14
	mov [BmpTop],65
	mov [BmpLeft],258
	call OpenShowBmp
	ret
	endp
	
	proc changefilenamelad6

	mov [FileName+8],'l'
	mov [FileName+9],'a'
	mov [FileName+10],'d'
	mov [FileName+11],'d'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	mov [FileName+14],'6'
	mov [FileName+15],'r'
	mov [BmpColSize],13
	mov [BmpRowSize],16
	mov [BmpTop],38
	mov [BmpLeft],180
	call OpenShowBmp
	ret
	endp
	
	
	
	proc changefilenamebarrelsmonkey
	mov [FileName+8],'b'
	mov [FileName+9],'a'
	mov [FileName+10],'r'
	mov [FileName+11],'r'
	mov [FileName+12],'e'
	mov [FileName+13],'l'
	mov [FileName+14],'s'
	mov [FileName+15],'s'
	mov [BmpColSize],30
	mov [BmpRowSize],44
	mov [BmpTop],10
	mov [BmpLeft],13
	call OpenShowBmp
	ret
endp

proc changefilenamemonkeystand
	mov [FileName+8],'m'
	mov [FileName+9],'o'
	mov [FileName+10],'n'
	mov [FileName+11],'k'
	mov [FileName+12],'s'
	mov [FileName+13],'t'
	mov [FileName+14],'a'
	mov [FileName+15],'n'
	mov [BmpColSize],30
	mov [BmpRowSize],24
	mov [BmpTop],30
	mov [BmpLeft],48
	call OpenShowBmp
	ret
endp


proc changefilenamemonkeyrowbar
	mov [FileName+8],'m'
	mov [FileName+9],'o'
	mov [FileName+10],'n'
	mov [FileName+11],'k'
	mov [FileName+12],'m'
	mov [FileName+13],'o'
	mov [FileName+14],'v'
	mov [FileName+15],'b'
	mov [BmpColSize],30
	mov [BmpRowSize],24
	mov [BmpTop],30
	mov [BmpLeft],48
	call OpenShowBmp
	ret
endp
proc changefilenamehammer

	mov [FileName+8],'h'
	mov [FileName+9],'a'
	mov [FileName+10],'m'
	mov [FileName+11],'m'
	mov [FileName+12],'e'
	mov [FileName+13],'r'
	
	cmp [direction],1
	je @@right
	
@@left:
	mov [filename+14],'l'
	mov [filename+15],'e'
	mov ax,[y]
	sub ax,13
	mov [BmpLeft],ax
	mov ax,[x]
	add ax,3
	mov [BmpTop],ax
	mov [BmpColSize],7
	mov [BmpRowSize],5
	jmp @@con
@@right:
	mov [filename+14],'r'
	mov [filename+15],'i'
	mov ax,[y]
	add ax,15
	mov [BmpLeft],ax
	mov ax,[x]
	add ax,3
	mov [BmpTop],ax
	mov [BmpColSize],7
	mov [BmpRowSize],5
@@con:
	call OpenShowBmp
	ret
endp

	proc changefilenamejmpright; changes filename to the file of mario jumping to the right
	push ax
	mov [FileName+8],'m'
	mov [FileName+9],'a'
	mov [FileName+10],'r'
	mov [FileName+11],'u'
	mov [FileName+12],'p'
	mov [FileName+13],'r'
	mov [FileName+14],'i'
	mov [filename+15],'g'

	mov [BmpColSize],10
	mov [BmpRowSize],15
	mov ax,[x]
	mov [BmpTop],ax
	mov ax,[y]
	mov [BmpLeft],ax
	call OpenShowBmp
	pop ax
	ret
	endp


	proc changefilenamejmpleft; changes filename to the file of mario jumping to the left
	push ax
	mov [FileName+8],'m'
	mov [FileName+9],'a'
	mov [FileName+10],'r'
	mov [FileName+11],'u'
	mov [FileName+12],'p'
	mov [FileName+13],'l'
	mov [FileName+14],'e'
	mov [filename+15],'f'

	mov [BmpColSize],10
	mov [BmpRowSize],15
	mov ax,[x]
	mov [BmpTop],ax
	mov ax,[y]
	mov [BmpLeft],ax
	call OpenShowBmp
	pop ax
	ret
	endp


	proc changefilenamescreen;changes file name to the backround

	mov [FileName+8],'a'
	mov [FileName+9],'l'
	mov [FileName+10],'l'
	mov [FileName+11],'s'
	mov [FileName+12],'c'
	mov [FileName+13],'r'
	mov [FileName+14],'e'
	mov [FileName+15],'n'
	mov [BmpColSize],320
	mov [BmpRowSize],200
	mov [BmpTop],0
	mov [BmpLeft],0

	ret
	endp


	proc changefilenameheart;changes file name to the backround

	mov [FileName+8],'h'
	mov [FileName+9],'e'
	mov [FileName+10],'a'
	mov [FileName+11],'r'
	mov [FileName+12],'t'
	mov [FileName+13],'w'
	mov [FileName+14],'i'
	mov [FileName+15],'n'
	mov [BmpColSize],25
	mov [BmpRowSize],21
	mov [BmpTop],0
	mov [BmpLeft],130
	call openshowbmp

	ret
	endp




	proc showmarioright; changes the file name to the mario picture, and switches between them
	push ax
	mov [FileName+8],'m'
	mov [FileName+9],'a'
	mov [FileName+10],'r'
	mov [FileName+11],'i'
	mov [FileName+12],'g'
	mov [FileName+13],'h'
	mov [FileName+14],'t'

	cmp [steps],1
	je @@step1
	mov [FileName+15],'3'
	mov [steps],1
	jmp @@con
@@step1:
	mov [FileName+15],'1'
	mov [steps],2
@@con:
	mov [BmpColSize],10
	mov [BmpRowSize],15
	mov ax,[x]
	mov [BmpTop],ax
	mov ax,[y]
	mov [BmpLeft],ax
	call OpenShowBmp
	pop ax
	ret
	endp


	proc showmarioleft; changes the file name to the mario picture, and switches between them
	push ax
	mov [FileName+8],'m'
	mov [FileName+9],'a'
	mov [FileName+10],'r'
	mov [FileName+11],'l'
	mov [FileName+12],'e'
	mov [FileName+13],'f'
	mov [FileName+14],'t'

	cmp [steps],1
	je @@step1
	mov [FileName+15],'3'
	mov [steps],1
	jmp @@con
@@step1:
	mov [FileName+15],'1'
	mov [steps],2
@@con:
	mov [BmpColSize],10
	mov [BmpRowSize],15
	mov ax,[x]
	mov [BmpTop],ax
	mov ax,[y]
	mov [BmpLeft],ax
	call OpenShowBmp
	pop ax
	ret
	endp






	proc changefilenamebarrelandshowbmp; input is bx, for wich barrel you want to show
	push si
	push di
	push ax
	push bx
	mov [FileName+8],'b'
	mov [FileName+9],'a'
	mov [FileName+10],'r'
	mov [FileName+11],'r'
	mov [FileName+12],'e'
	mov [FileName+13],'l'
	mov [FileName+14],'b'

	cmp [stepsbar+bx],1
	je @@step1
	mov [FileName+15],'2'
	mov [stepsbar+bx],1
	jmp @@con
@@step1:
	mov [FileName+15],'1'
	mov [stepsbar+bx],2
@@con:
	mov [BmpColSize],10
	mov [BmpRowSize],9
	shl bx,1
	mov ax,[xbar+bx]
	mov [BmpTop],ax
	mov ax,[ybar+bx]
	mov [BmpLeft],ax
	call OpenShowBmp
	pop bx
	pop ax
	pop di
	pop si
	endp
	ret

	proc changefilenametitlescreen
	mov [FileName+8],'t'
	mov [FileName+9],'i'
	mov [FileName+10],'t'
	mov [FileName+11],'l'
	mov [FileName+12],'e'
	mov [FileName+13],'s'
	mov [FileName+14],'c'
	mov [FileName+15],'r'
	mov [BmpColSize],320
	mov [BmpRowSize],200
	mov [BmpTop],0
	mov [BmpLeft],0
	call openshowbmp
	ret
	endp

	proc changefilenameinstructionscreen
	mov [FileName+8],'i'
	mov [FileName+9],'n'
	mov [FileName+10],'s'
	mov [FileName+11],'t'
	mov [FileName+12],'r'
	mov [FileName+13],'u'
	mov [FileName+14],'c'
	mov [FileName+15],'t'
	mov [BmpColSize],320
	mov [BmpRowSize],200
	mov [BmpTop],0
	mov [BmpLeft],0
	call openshowbmp
	ret
	endp

																														;help procedures that i made





;push color(bp+12)
;push y (bp+10)
;push x (bp+8)
;push height(bp+6)
;push length(bp+4)
	proc malben;; draws a cube
	push bp
	mov bp,sp

	push ax
	push bx
	push cx
	push dx


	mov cx,[bp+6];; the rows

	mov ax,[bp+8]
	mov [saveX],ax;;x
@@loopbig:
	push cx
	mov cx,[bp+4];;
	mov ax,[saveX]
	mov [bp+8],ax
@@loopsmall:
	push cx

	mov bh,0
	mov cx,[bp+8]
	mov dx,[bp+10]
	mov ah,0ch
	mov al,[bp+12]
	int 10h
	inc [word bp+8]
	pop cx
	loop @@loopsmall
	inc [word bp+10]
	pop cx
	loop @@loopbig


	pop dx
	pop cx
	pop bx
	pop ax

	pop bp

	ret 10
endp









																                                             ;procedures that Emil gave me

	proc OpenShowBmp
	call OpenBmpFile
	cmp [ErrorFile],1
	je @@ExitProc

	call ReadBmpHeader

	call ReadBmpPalette

	call CopyBmpPalette



	call  ShowBmp

	call CloseBmpFile
	jmp @@exit
@@ExitProc:
	lea dx,[BmpFileErrorMsg]
	mov ah,9
	int 21h
@@exit:

	ret
endp OpenShowBmp




	proc OpenBmpFile
	mov ah, 3Dh
	xor al, al
	lea dx,[FileName]
	int 21h
	jc @@ErrorAtOpen
	mov [FileHandle], ax
	jmp @@ExitProc

@@ErrorAtOpen:
	mov [ErrorFile],1
@@ExitProc:
	ret
endp OpenBmpFile







proc CloseBmpFile
	mov ah,3Eh
	mov bx, [FileHandle]
	int 21h
	ret
endp CloseBmpFile







	; Read 54 bytes the Header
proc ReadBmpHeader	near
	push cx
	push dx

	mov ah,3fh
	mov bx, [FileHandle]
	mov cx,54
	mov dx,offset Header
	int 21h

	pop dx
	pop cx
	ret
endp ReadBmpHeader





proc ReadBmpPalette  ; Read BMP file color palette, 256 colors * 4 bytes (400h)
						 ; 4 bytes for each color BGR + null)
	push cx
	push dx

	mov ah,3fh
	mov cx,400h
	mov dx,offset Palette
	int 21h

	pop dx
	pop cx

	ret
endp ReadBmpPalette






	; Will move out to screen memory the colors
; video ports are 3C8h for number of first color
; and 3C9h for all rest
proc CopyBmpPalette		near

	push cx
	push dx

	mov si,offset Palette
	mov cx,256
	mov dx,3C8h
	mov al,0  ; black first
	out dx,al ;3C8h
	inc dx	  ;3C9h
CopyNextColor:
	mov al,[si+2] 		; Red
	shr al,2 			; divide by 4 Max (cos max is 63 and we have here max 255 ) (loosing color resolution).
	out dx,al
	mov al,[si+1] 		; Green.
	shr al,2
	out dx,al
	mov al,[si] 		; Blue.
	shr al,2
	out dx,al
	add si,4 			; Point to next color.  (4 bytes for each color BGR + null)

	loop CopyNextColor

	pop dx
	pop cx

	ret
endp CopyBmpPalette







proc ShowBMP
; BMP graphics are saved upside-down.
; Read the graphic line by line (BmpRowSize lines in VGA format),
; displaying the lines from bottom to top.
	push cx

	mov ax, 0A000h
	mov es, ax

	mov cx,[BmpRowSize]


	mov ax,[BmpColSize] ; row size must dived by 4 so if it less we must calculate the extra padding bytes
	xor dx,dx
	mov si,4
	div si
	cmp dx,0
	mov bp,0
	jz @@row_ok
	mov bp,4
	sub bp,dx

@@row_ok:
	mov dx,[BmpLeft]

@@NextLine:
	push cx
	push dx

	mov di,cx  ; Current Row at the small bmp (each time -1)
	add di,[BmpTop] ; add the Y on entire screen


	; next 5 lines  di will be  = cx*320 + dx , point to the correct screen line
	mov cx,di
	shl cx,6
	shl di,8
	add di,cx
	add di,dx

	; small Read one line
	mov ah,3fh
	mov cx,[BmpColSize]
	add cx,bp  ; extra  bytes to each row must be divided by 4
	mov dx,offset ScrLine
	int 21h
	; Copy one line into video memory
	cld ; Clear direction flag, for movsb
	mov cx,[BmpColSize]
	mov si,offset ScrLine
	rep movsb ; Copy line to the screen

	pop dx
	pop cx

	loop @@NextLine

	pop cx
	ret
endp ShowBMP


	proc LoopDelay10mssec
	push cx
	mov cx,10
@@self1:
	push cx
	mov cx,3000
@@self2:
	loop @@self2
	pop cx
	loop @@self1
	pop cx

	ret
	endp
	
	proc printAxDec  
	   
       push bx
	   push dx
	   push cx
	           	   
       mov cx,0   ; will count how many time we did push 
       mov bx,10  ; the divider
   
put_next_to_stack:
       xor dx,dx
       div bx
       add dl,30h
	   ; dl is the current LSB digit 
	   ; we cant push only dl so we push all dx
       push dx    
       inc cx
       cmp ax,9   ; check if it is the last time to div
       jg put_next_to_stack

	   cmp ax,0
	   jz pop_next_from_stack  ; jump if ax was totally 0
       add al,30h  
	   mov dl, al    
  	   mov ah, 2h
	   int 21h        ; show first digit MSB
	       
pop_next_from_stack: 
       pop ax    ; remove all rest LIFO (reverse) (MSB to LSB)
	   mov dl, al
       mov ah, 2h
	   int 21h        ; show all rest digits
       loop pop_next_from_stack

	   pop cx
	   pop dx
	   pop bx
	   
       ret
endp printAxDec 












; Description  : get RND between any bl and bh includs (max 0 -255)
; Input        : 1. Bl = min (from 0) , BH , Max (till 255)
; 			     2. RndCurrentPos a  word variable,   help to get good rnd number
; 				 	Declre it at DATASEG :  RndCurrentPos dw ,0
;				 3. EndOfCsLbl: is label at the end of the program one line above END start		
; Output:        Al - rnd num from bl to bh  (example 50 - 150)
; More Info:
; 	Bl must be less than Bh 
; 	in order to get good random value again and agin the Code segment size should be 
; 	at least the number of times the procedure called at the same second ... 
; 	for example - if you call to this proc 50 times at the same second  - 
; 	Make sure the cs size is 50 bytes or more 
; 	(if not, make it to be more) 
proc RandomByCs
    push es
	push si
	push di
	
	mov ax, 40h
	mov	es, ax
	
	sub bh,bl  ; we will make rnd number between 0 to the delta between bl and bh
			   ; Now bh holds only the delta
	cmp bh,0
	jz @@ExitP
 
	mov di, [word RndCurrentPos]
	call MakeMask ; will put in si the right mask according the delta (bh) (example for 28 will put 31)
	
RandLoop: ;  generate random number 
	mov ax, [es:06ch] ; read timer counter
	mov ah, [byte cs:di] ; read one byte from memory (from semi random byte at cs)
	xor al, ah ; xor memory and counter
	
	; Now inc di in order to get a different number next time
	inc di
	cmp di,(EndOfCsLbl - start - 1)
	jb @@Continue
	mov di, offset start
@@Continue:
	mov [word RndCurrentPos], di
	
	and ax, si ; filter result between 0 and si (the nask)
	cmp al,bh    ;do again if  above the delta
	ja RandLoop
	
	add al,bl  ; add the lower limit to the rnd num
		 
@@ExitP:	
	pop di
	pop si
	pop es
	ret
endp RandomByCs



















; Description  : get RND between any bl and bh includs (max 0 - 65535)
; Input        : 1. BX = min (from 0) , DX, Max (till 64k -1)
; 			     2. RndCurrentPos a  word variable,   help to get good rnd number
; 				 	Declre it at DATASEG :  RndCurrentPos dw ,0
;				 3. EndOfCsLbl: is label at the end of the program one line above END start		
; Output:        AX - rnd num from bx to dx  (example 50 - 1550)
; More Info:
; 	BX  must be less than DX 
; 	in order to get good random value again and again the Code segment size should be 
; 	at least the number of times the procedure called at the same second ... 
; 	for example - if you call to this proc 50 times at the same second  - 
; 	Make sure the cs size is 50 bytes or more 
; 	(if not, make it to be more) 
proc RandomByCsWord
    push es
	push si
	push di
 
	
	mov ax, 40h
	mov	es, ax
	
	sub dx,bx  ; we will make rnd number between 0 to the delta between bx and dx
			   ; Now dx holds only the delta
	cmp dx,0
	jz @@ExitP
	
	push bx
	
	mov di, [word RndCurrentPos]
	call MakeMaskWord ; will put in si the right mask according the delta (bh) (example for 28 will put 31)
	
@@RandLoop: ;  generate random number 
	mov bx, [es:06ch] ; read timer counter
	
	mov ax, [word cs:di] ; read one word from memory (from semi random bytes at cs)
	xor ax, bx ; xor memory and counter
	
	; Now inc di in order to get a different number next time
	inc di
	inc di
	cmp di,(EndOfCsLbl - start - 2)
	jb @@Continue
	mov di, offset start
@@Continue:
	mov [word RndCurrentPos], di
	
	and ax, si ; filter result between 0 and si (the nask)
	
	cmp ax,dx    ;do again if  above the delta
	ja @@RandLoop
	pop bx
	add ax,bx  ; add the lower limit to the rnd num
		 
@@ExitP:
	
	pop di
	pop si
	pop es
	ret
endp RandomByCsWord


















; make mask acording to bh size 
; output Si = mask put 1 in all bh range
; example  if bh 4 or 5 or 6 or 7 si will be 7
; 		   if Bh 64 till 127 si will be 127
Proc MakeMask    
    push bx

	mov si,1
    
@@again:
	shr bh,1
	cmp bh,0
	jz @@EndProc
	
	shl si,1 ; add 1 to si at right
	inc si
	
	jmp @@again
	
@@EndProc:
    pop bx
	ret
endp  MakeMask

















Proc MakeMaskWord    
    push dx
	
	mov si,1
    
@@again:
	shr dx,1
	cmp dx,0
	jz @@EndProc
	
	shl si,1 ; add 1 to si at right
	inc si
	
	jmp @@again
	
@@EndProc:
    pop dx
	ret
endp  MakeMaskWord

EndOfCsLbl:
END start


