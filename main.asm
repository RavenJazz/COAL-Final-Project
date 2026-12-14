TITLE Library Book Borrowing & File Management System 
.model small
.stack 0100h
.data

	;Data Structures Used in the Program
	BOOK_IDS      dw 10 dup(0)      ; Stores up to 10 16-bit Book IDs (0 = empty slot)
    BOOK_TITLES   db 200 dup('$')   ; 10 records x 20 bytes each (Index * 20 byte offset)
    BOOK_CAT      db 10 dup(0)      ; Category code (1-4) per book
    BOOK_TOTAL    db 10 dup(0)      ; Total copies owned by the library (1-10)
    BOOK_AVAIL    db 10 dup(0)      ; Currently available copies on shelf (0-10)
    LAST_BORROWER dw 10 dup(0)      ; Stores the ID of the most recent borrower per book (0 = none)
    TOTAL_FINES   dw 0				; Accumulator for total overdue fines collected (0-65535)

	Intro db 13, 10, '========================================', 13, 10 ; Intro is the multiline string that will pop-up at the start of the program, 
          db '  8086 LIBRARY BORROWING & FINE SYSTEM  ', 13, 10			; where 13 = Carriage Return, 10 = Line Feed, '$' = End of string
		  db '========================================', 13, 10			; -> It is used in the pop_up Function of the program.
		  db '  [1] Add New Book Record               ', 13, 10
		  db '  [2] Borrow a Book (Checkout)          ', 13, 10
		  db '  [3] Return a Book & Compute Fine      ', 13, 10
		  db '  [4] Search Book & Check Availability  ', 13, 10
		  db '  [5] View Master Library Summary       ', 13, 10
		  db '  [6] Exit Program                      ', 13, 10
		  db '----------------------------------------', 13, 10
		  db ' Enter Choice: $'

	Choice db ?			; Variable that holds the value of the choice of the user in the first part of the program.

	; Just Placeholders for now
	Add_Book db 13, 10, '1$'
	Borrow_Book db 13, 10, '2$' 
	Return_Book db 13, 10, '3$' 
	Search_Book db 13, 10, '4$' 
	Master_Lib db 13, 10, '5$'


	Error_Choice db 13, 10, '================================', 13, 10	;Multiline String for handling error of user	
	             db 'Invalid Choice - Pick from [1-6]', 13, 10
	             db '================================$'

.code
main proc				; Main function
	mov ax, @data		; Initialize the program
	mov ds, ax


	Intro_loop:          ;Will loop the intro till the user selects to exit the program.
		call pop_up         ; Calls pop_up function
		call condition      ; Calls condition function
		cmp Choice, 6       ; Check if user wants to exit the program
		jne Intro_loop       ; Repeats if Choice != 6

	mov ah, 4ch			; Exit the program
	int 21h
main endp

pop_up proc				; This function displays the Intro multiline string
	mov ah, 09h
	lea dx, Intro		; Displays Intro String
	int 21h

    mov ah, 01h			; Read single character -> stored in al as ASCII
    int 21h

    sub al, 30h      	; Convert ASCII to a number
    mov Choice, al      ; Store the number to the Choice variable
	ret					; Return
pop_up endp

condition proc			; This reads the value of the choice and direct the user to their choice
	cmp Choice, 1		; cmp Choice, n -> Choice = var1 & n = var2
	je Choice1			; je BLANK -> je = IF EQUAL TO, BLANK = the case it will jump to
	cmp Choice, 2
	je Choice2
	cmp Choice, 3
	je Choice3
	cmp Choice, 4
	je Choice4
	cmp Choice, 5
	je Choice5
	cmp Choice, 6
	je Exit_prog
	jmp def_Choice		; If Choice does not equal to [1-6]

Choice1:
	mov ah, 09h
	lea dx, Add_Book		; Displays Add_Book String
	int 21h
	jmp end_switch			; Acts as break like in a switch-case function
Choice2:
	mov ah, 09h
	lea dx, Borrow_Book		; Displays Borrow_Book String
	int 21h
	jmp end_switch
Choice3:
	mov ah, 09h
	lea dx, Return_Book		; Displays Borrow_Book String
	int 21h
	jmp end_switch
Choice4:
	mov ah, 09h
	lea dx, Search_Book		; Displays Search_Book String
	int 21h
	jmp end_switch
Choice5:
	mov ah, 09h
	lea dx, Master_Lib		; Displays Master_Lib String
	int 21h
	jmp end_switch
Exit_prog:
	jmp end_switch
def_Choice:
	mov ah, 09h
	lea dx, Error_Choice	; Displays Error_Choice String
	int 21h
end_switch:					; Ends the switch
	ret						; Return
condition endp

end main
