TITLE Library Book Borrowing & File Management System 
.model small
.stack 0100h
.data

	; Data Structures Used in the Program
	BOOK_IDS      dw 10 dup(0)      ; Stores up to 10 16-bit Book IDs (0 = empty slot)
    BOOK_TITLES   db 200 dup('$')   ; 10 records x 20 bytes each (Index * 20 byte offset)
    BOOK_CAT      db 10 dup(0)      ; Category code (1-4) per book
    BOOK_TOTAL    db 10 dup(0)      ; Total copies owned by the library (1-10)
    BOOK_AVAIL    db 10 dup(0)      ; Currently available copies on shelf (0-10)
    LAST_BORROWER dw 10 dup(0)      ; Stores the ID of the most recent borrower per book (0 = none)
    TOTAL_FINES   dw 0				; Accumulator for total overdue fines collected (0-65535)
    TOTAL_BORROWED dw 0             ; [MEMBER 2] Count of all successful borrow transactions
	; Input for Title (Max 25 chars to detect if user inputs more than 19 chars)
    Title_Buffer    db 25           ; Max char that will be accepted
    Title_Len       db ?            ; Actual characters typed (excluding Enter)
    Title_Data      db 25 dup('$')  ; Typed characters are stored here
    ; Temporary variables for add_book
    Slot_Index      dw ?            ; Stores free slot index (0-9)
    Temp_ID         dw ?			; Temp holder of Book ID
    Temp_Category   db ?			; Temp holder of Book Category
    Temp_Copies     db ?			; Temp holder of Book Copies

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

	; List of Strings for the Add_Book function
	Add_BookID db 13, 10, 'Enter Book ID (1000-9999): $'
	Add_BookTitle db 13, 10, 'Enter Book Title (Max 19 Chars): $'
	Add_BookCategory db 13, 10, 'Select Category [1-CS, 2-Sci, 3-Hist, 4-Lit]: $'
	Add_BookCopies db 13, 10, 'Enter Total Copies (1-10): $'
	Added_Book db 13, 10, '[OK] Book record added to library catalog.$'

	; List of Error Messages for the Add_Book function
	Library_Full_Error db 13, 10, 'Library is Already Full$'
	Add_BookID_Error0 db 13, 10, 'Invalid Book ID$'
	Add_BookID_Error1 db 13, 10, 'Book ID Already Exists$'
	Add_BookTitle_Error db 13, 10, 'Too Long Book Title$'
	Add_BookCategory_Error db 13, 10, 'Invalid Category$'
	Add_BookCopies_Error db 13, 10, 'Invalid Number of Copies$'

	; List of Strings for the Borrow_Book function
	Borrow_BookID db 13, 10, 'Enter Book ID (1000-9999): $' 
	Borrow_BookTitle db 13, 10, 'Book: $' 
	Book_Borrower db 13, 10, 'Enter Borrower / Student ID (1000-9999): $' 
	; [MEMBER 2] The original Book_Borrowed string had the borrower ID and copy count in the MIDDLE of
	; the sentence, so it is split in 2 parts. The numbers are printed between them with print_number.
	Book_Borrowed1 db 13, 10, '[OK] Book checked out to Borrower $'
	Book_Borrowed2 db '. Remaining Copies: $'
	Borrow_AvailLbl db ' | Available Copies: $'
	Borrow_Invalid_Err db 13, 10, '[ERR] Invalid Borrower ID.$'
	Borrow_Stock_Err db 13, 10, '[ERR] Out of stock. All copies are currently borrowed.$'
	Book_NotFound_Err db 13, 10, '[ERR] Book ID not found in catalog.$'

	; List of Strings for the Return_Book function
	Return_BookID db 13, 10, 'Enter Book ID (1000-9999): $'
	Return_BookTitle db 13, 10, 'Book: $'
	Return_BookDays db 13, 10, 'Enter Days Overdue (0 if on time): $'
	Return_BookReceiptHead db 13, 10, '----------------------------------------'
					 	   db		  '         LIBRARY RETURN RECEIPT         ', 13, 10
					 	   db		  '----------------------------------------$'
	Return_BookIDReceipt db 13, 10, 	'Book ID        : $'
	Return_BookTitleReceipt db 13, 10, 	'Book Title     : $'
	Return_BookDaysReceipt db 13, 10, 	'Days Overdue   : $'
	Return_BookFineReceipt db 13, 10, 	'Base Fine      : $'
	Return_BookChargeReceipt db 13, 10, 'Late Surcharge : $'
	Return_BookTotalFine db 13, 10, 	 '----------------------------------------', 13, 10
						 db 			 '   TOTAL FINE DUE : $'
	Return_BookAvailbleCopies db 13, 10, '========================================', 13, 10
							  db 		 ' [OK] Book returned. Available Copies: $' 


	; List of Strings for the Search_Book function
	Search_BookID db 13, 10, 'Enter Book ID (1000-9999): $'
	Search_BookDeets db 13, 10, '========================================', 13, 10
					 db         '           BOOK RECORD DETAILS          ', 13, 10
					 db         '========================================$'
	Search_BookIDDeets db 13, 10, 		'Book ID        : $'
	Search_BookTitleDeets db 13, 10, 	'Book Title     : $'
	Search_BookCategoryDeets db 13, 10, 'Category       : $'
	Search_BookCopies db 13, 10, 		'Total Copies   : $'
	Search_BookAvailable db 13, 10, 	'Available      : $'
	Search_BookBorrower db 13, 10, 		'Last Borrower  : $'
	Search_BookStatus db 13, 10, 		'Status         : $'
	Search_BookDeetsFooter db 13, 10, '========================================$'
	; [MEMBER 2] Extra strings for Search_Book (category names, status text, "none" for no borrower)
	Cat_CS   db 'CS/IT$'
	Cat_Sci  db 'Science$'
	Cat_Hist db 'History$'
	Cat_Lit  db 'Literature$'
	Status_Avail db 'AVAILABLE$'
	Status_Out   db 'ALL COPIES BORROWED$'
	No_Borrower  db 'None$'

	; List of Strings for the Master_Lib function
    Master_LibHeader db 13, 10, '============================================================', 13, 10
                   db '             MASTER LIBRARY CIRCULATION SUMMARY             ', 13, 10
                   db '============================================================', 13, 10
                   db 'ID    TITLE                CAT       AVAIL/TOT  STATUS', 13, 10
                   db '------------------------------------------------------------', 13, 10, '$'
    Master_LibTot1   db '------------------------------------------------------------', 13, 10
                   db 'Total Cataloged Titles   : $'
    Master_LibTot2   db 13, 10, 'Total Copies Out on Loan : $'
    Master_LibTot3   db 13, 10, 'Total Overdue Fines Paid : $'
    Master_LibFooter db 13, 10, '============================================================', 13, 10, '$'

	; Just Placeholders for now DELETE when List of String are added to the given functions
	Return_Book db 13, 10, '3$' 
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
		jne Intro_loop      ; Repeats if Choice != 6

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
	call add_book
	jmp end_switch			; Acts as break like in a switch-case function
Choice2:
	call borrow_book		; [MEMBER 2] Borrow a Book (Checkout)
	jmp end_switch
Choice3:
	mov ah, 09h
	lea dx, Return_Book		; Displays Borrow_Book String
	int 21h
	jmp end_switch
Choice4:
	call search_book		; [MEMBER 2] Search Book & Check Availability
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

add_book proc
	mov cx, 10                  	; Total slots
    mov si, 0                   
    mov bx, 0

	; Finding Slots
	Find_slot:						; Loop that checks whether there's an empty slot
		cmp BOOK_IDS[si], 0         
    	je slot_found				; Jump to slot_found
    	add si, 2                   
    	inc bx                      ; Next index
    	loop Find_slot
		mov ah, 09h					; Error Handling for Full Library
		lea dx, Library_Full_Error
		int 21h
		ret							; Return
	Slot_found:
    	mov Slot_Index, bx          ; Save available index
	
	; Input and Error handling for Book ID
	ID_input:
		mov ah, 09h
		lea dx, Add_BookID			; Displays Add_BookID
		int 21h
		call read_number       		; Calls the read number function
		cmp ax, 1000
		jb invalid_id               ; If ID >= 1000 or elese then reject it
		cmp ax, 9999
		ja invalid_id               ; If ID <= 9999 or elese then reject it
		mov cx, 10					
    	mov si, 0
			; Goes back to ID_input
	Duplicate_ID:					; This checks for duplicate IDs
		cmp BOOK_IDS[si], ax
		je dup_id					; Jump to duplicate_id
		add si, 2
		loop Duplicate_ID			
		mov Temp_ID, ax             
		jmp Input_title				; If it passes the check then it will jump to Input_Title
	dup_id:
		mov ah, 09h
		lea dx, Add_BookID_Error1	; Add_BookID_Error1
		int 21h
		jmp ID_input				; Goes back to ID_input
	invalid_id:
		mov ah, 09h
		lea dx, Add_BookID_Error0	; Displays Add_BookID_Error0
		int 21h
		jmp ID_input	
	
	; Input and Error handling for Book Title
	Input_title:
		mov ah, 09h
		lea dx, Add_BookTitle		; Displays Add_BookTitle
		int 21h
		mov ah, 0Ah                 ; Buffer string input
		lea dx, Title_Buffer
		int 21h
		cmp Title_Len, 0            ; If length is 0 then reject it
		je invalid_title
		cmp Title_Len, 19           ; If length is more than chars 19 then reject it
		ja invalid_title
		jmp Input_category			; If everything is valid then it will jump to Input_category
	invalid_title:
		mov ah, 09h
		lea dx, Add_BookTitle_Error ; Displays Add_BookTitle_Error
		int 21h
		jmp Input_title				; Goes back to Input_title
	
	; Input and Error handling for Category
	Input_category:
		mov ah, 09h
		lea dx, Add_BookCategory	; Displays Add_BookCategory
		int 21h
		mov ah, 01h                 ; Read single character -> stored in al as ASCII
		int 21h
		sub al, 30h                 ; Convert ASCII to a number
		cmp al, 1					; If category < 1 then it will reject it
		jb invalid_cat				
		cmp al, 4					; If category > 4 then it will reject it
		ja invalid_cat
		mov Temp_Category, al		; Store the number to the Temp_Category
		jmp Input_copies			; If everything is valid then it will jump to Input_copies
	invalid_cat:
		mov ah, 09h
		lea dx, Add_BookCategory_Error	; Displays Add_BookCategory_Error
		int 21h
		jmp Input_category			;Goes back to Input_category
	
	; Input and Error handling for Book Copies
	Input_copies:
		mov ah, 09h
		lea dx, Add_BookCopies		; Displays Add_BookCopies
		int 21h
		call read_number            ; Calls read_number function
		cmp ax, 1					; If copy < 1 then reject it
		jb invalid_copies
		cmp ax, 10					; If copy > 10 then reject it
    	ja invalid_copies			
		mov Temp_Copies, al
		jmp save_record				; If everthing is valid it will now jump to saving the given data
	invalid_copies:
		mov ah, 09h
		lea dx, Add_BookCopies_Error	; Displays Add_BookCopies_Error
		int 21h
		jmp Input_copies		; Goes back to the Input_copies

	; This saves the input data of the user
	save_record: 					
		mov si, Slot_Index			; This saves the ID and reset the LAST_BORROWER variable
		shl si, 1                   
		mov ax, Temp_ID
		mov BOOK_IDS[si], ax
		mov LAST_BORROWER[si], 0
		mov di, Slot_Index			; This saves the category, BOOK_TOTAL variable, BOOK_AVAIL variable
		mov al, Temp_Category
		mov BOOK_CAT[di], al
		mov al, Temp_Copies
		mov BOOK_TOTAL[di], al
		mov BOOK_AVAIL[di], al      ; available copies = total copies
		mov ax, Slot_Index			; Moves Title into BOOK_TITLES variable
		mov bl, 20
		mul bl                      
		mov di, ax                  
		mov cx, 20
		mov bx, di
	Clear_title_slot:				; This just clears the title slot
		mov BOOK_TITLES[bx], '$'
		inc bx
		loop Clear_title_slot
		mov cl, Title_Len			; Copy typed characters from Title_Data into BOOK_TITLES
		mov ch, 0
		mov si, 0
	Copy_title:
		mov al, Title_Data[si]
		mov BOOK_TITLES[di], al
		inc si
		inc di
		loop Copy_title
		mov ah, 09h
		lea dx, Added_Book			; Displays Added_Book
		int 21h

	ret								;return
add_book endp

read_number proc					; This is used in reading multi digit values such as for Book ID and copies
    push bx
    push cx
    push dx
    mov bx, 0                   	; BX accumulates the result
    mov cx, 0                   	; CX tracks if at least 1 digit was entered
Read_digit:
    mov ah, 01h
    int 21h
    cmp al, 13                  	; Check for Carriage Return
    je done_reading
    cmp al, '0'						; If < 0 then go to invalid_digit
    jb invalid_digit
    cmp al, '9'
    ja invalid_digit				; If > 9 then go to invalid_digit
    sub al, 30h                		; Convert ASCII to a number
    mov ah, 0
    push ax                     	; Saves the new digit
    mov ax, bx
    mov dx, 10
    mul dx                      	; AX = current_total * 10
    mov bx, ax
    pop ax                      	; Restore new digit
    add bx, ax                 		; current_total = (current_total * 10) + digit
    inc cx
    jmp Read_digit					; Loops back

invalid_digit:						; Flush remaining characters until Enter is pressed
	Flush:
		mov ah, 01h
		int 21h
		cmp al, 13
		jne Flush
		mov ax, 0FFFFh              ; Return invalid marker
		jmp exit_read_num
	done_reading:
		cmp cx, 0                   ; If user just pressed Enter with no digits
		je no_digits
		mov ax, bx                  ; Return accumulated number in AX
		jmp exit_read_num
	no_digits:
		mov ax, 0FFFFh
	exit_read_num:
		pop dx
		pop cx
		pop bx
		ret
read_number endp

;==============================================================================
; [MEMBER 2] BEGIN: find_book, borrow_book, search_book + helpers
;==============================================================================

;------------------------------------------------------------------------------
; find_book  (shared lookup routine - used by Borrow AND Search)
;   Input : AX = Book ID to look for
;   Output: CF = 0 -> found,     BX = record index (0-9)
;           CF = 1 -> not found, BX = undefined
;   Offset formulas (index is kept in BX, byte offset for words is index*2):
;       word arrays  (BOOK_IDS, LAST_BORROWER) : BASE + index*2   (SI = BX*2)
;       byte arrays  (BOOK_CAT, BOOK_TOTAL, BOOK_AVAIL) : BASE + index (BX)
;       titles                                  : BOOK_TITLES + index*20
;   Preserves every register except BX and the flags.
;------------------------------------------------------------------------------
find_book proc
	push cx
	push si
	mov cx, 10					; 10 records to check -> LOOP counter
	mov si, 0					; SI = word offset (steps of 2, because BOOK_IDS is DW)
	mov bx, 0					; BX = record index (steps of 1)
Find_loop:
	cmp BOOK_IDS[si], ax		; Does this slot hold the ID we want? (empty slot = 0 never matches, ID >= 1000)
	je Find_hit					; Equal -> jump to found
	add si, 2					; Next word
	inc bx						; Next index
	loop Find_loop				; CX-1, repeat while CX != 0
	stc							; Fell out of the loop: set carry flag = NOT FOUND
	jmp Find_exit
Find_hit:
	clc							; Clear carry flag = FOUND
Find_exit:
	pop si						; POP does not change flags, so CF survives
	pop cx
	ret
find_book endp

;------------------------------------------------------------------------------
; borrow_book  (menu option 2)
;   Steps: ask Book ID -> find it -> show title + copies -> reject if 0 copies
;          -> ask Borrower ID -> save it, BOOK_AVAIL-1, TOTAL_BORROWED+1
;   Register roles: BX = record index, SI = BX*2 (word offset), AX = numbers
;   Jump conditions: JC  = book not found (carry set by find_book)
;                    JE  = BOOK_AVAIL = 0 (out of stock)
;                    JB  = borrower ID < 1000;  JE (0FFFFh) = unreadable input
;------------------------------------------------------------------------------
borrow_book proc
	mov ah, 09h
	lea dx, Borrow_BookID		; "Enter Book ID (1000-9999): "
	int 21h
	call read_number			; AX = typed number (0FFFFh if invalid)
	call find_book				; BX = index, CF = 1 if not found
	jc Borrow_notfound			; Not in catalog -> error

	mov ah, 09h
	lea dx, Borrow_BookTitle	; "Book: "
	int 21h
	call print_title			; Prints title of record BX
	mov ah, 09h
	lea dx, Borrow_AvailLbl		; " | Available Copies: "
	int 21h
	mov al, BOOK_AVAIL[bx]		; Byte array -> BASE + BX
	mov ah, 0					; Clear AH so AX = 0..10
	call print_number

	cmp BOOK_AVAIL[bx], 0		; Is there at least 1 copy on the shelf?
	je Borrow_nostock			; 0 copies -> reject

Borrow_ask:						; Borrower ID input (loops until valid, like the other inputs)
	mov ah, 09h
	lea dx, Book_Borrower		; "Enter Borrower / Student ID (1000-9999): "
	int 21h
	call read_number
	cmp ax, 1000				; Must be >= 1000
	jb Borrow_badid
	cmp ax, 0FFFFh				; 0FFFFh is read_number's "invalid" marker
	je Borrow_badid

	; --- Record the checkout ---
	mov si, bx					; SI = index
	shl si, 1					; SI = index * 2 (LAST_BORROWER is a word array)
	mov LAST_BORROWER[si], ax	; Remember who borrowed it
	dec BOOK_AVAIL[bx]			; One less copy on the shelf (safe: we checked > 0 above)
	inc TOTAL_BORROWED			; One more borrow transaction

	; --- Success message: "[OK] Book checked out to Borrower 20261. Remaining Copies: 1." ---
	mov ah, 09h
	lea dx, Book_Borrowed1
	int 21h
	mov ax, LAST_BORROWER[si]	; Borrower ID we just saved
	call print_number
	mov ah, 09h
	lea dx, Book_Borrowed2
	int 21h
	mov al, BOOK_AVAIL[bx]		; Remaining copies after the decrement
	mov ah, 0
	call print_number
	mov ah, 02h					; Print the final "."
	mov dl, '.'
	int 21h
	ret

Borrow_badid:
	mov ah, 09h
	lea dx, Borrow_Invalid_Err
	int 21h
	jmp Borrow_ask				; Ask for the borrower ID again
Borrow_nostock:
	mov ah, 09h
	lea dx, Borrow_Stock_Err
	int 21h
	ret
Borrow_notfound:
	mov ah, 09h
	lea dx, Book_NotFound_Err
	int 21h
	ret
borrow_book endp

;------------------------------------------------------------------------------
; search_book  (menu option 4)
;   Steps: ask Book ID -> find it -> print every field of record BX
;   Register roles: BX = record index (byte arrays), SI = BX*2 (word arrays)
;   Jump conditions: JC = not found;  JE = last borrower is 0 -> print "None";
;                    JE = BOOK_AVAIL is 0 -> status ALL COPIES BORROWED
;------------------------------------------------------------------------------
search_book proc
	mov ah, 09h
	lea dx, Search_BookID		; "Enter Book ID (1000-9999): "
	int 21h
	call read_number
	call find_book
	jc Search_notfound

	mov si, bx
	shl si, 1					; SI = index * 2 for the word arrays

	mov ah, 09h
	lea dx, Search_BookDeets	; Header box
	int 21h

	mov ah, 09h
	lea dx, Search_BookIDDeets	; "Book ID        : "
	int 21h
	mov ax, BOOK_IDS[si]
	call print_number

	mov ah, 09h
	lea dx, Search_BookTitleDeets	; "Book Title     : "
	int 21h
	call print_title			; Title at BOOK_TITLES + BX*20

	mov ah, 09h
	lea dx, Search_BookCategoryDeets	; "Category       : "
	int 21h
	mov al, BOOK_CAT[bx]
	call print_category			; 1..4 -> CS/IT, Science, History, Literature

	mov ah, 09h
	lea dx, Search_BookCopies	; "Total Copies   : "
	int 21h
	mov al, BOOK_TOTAL[bx]
	mov ah, 0
	call print_number

	mov ah, 09h
	lea dx, Search_BookAvailable	; "Available      : "
	int 21h
	mov al, BOOK_AVAIL[bx]
	mov ah, 0
	call print_number

	mov ah, 09h
	lea dx, Search_BookBorrower	; "Last Borrower  : "
	int 21h
	mov ax, LAST_BORROWER[si]
	cmp ax, 0					; 0 = nobody has borrowed it yet
	je Search_noborrower
	call print_number
	jmp Search_status
Search_noborrower:
	mov ah, 09h
	lea dx, No_Borrower
	int 21h

Search_status:
	mov ah, 09h
	lea dx, Search_BookStatus	; "Status         : "
	int 21h
	cmp BOOK_AVAIL[bx], 0
	je Search_allout
	mov ah, 09h
	lea dx, Status_Avail		; AVAILABLE
	int 21h
	jmp Search_footer
Search_allout:
	mov ah, 09h
	lea dx, Status_Out			; ALL COPIES BORROWED
	int 21h
Search_footer:
	mov ah, 09h
	lea dx, Search_BookDeetsFooter
	int 21h
	ret

Search_notfound:
	mov ah, 09h
	lea dx, Book_NotFound_Err
	int 21h
	ret
search_book endp

;------------------------------------------------------------------------------
; print_title
;   Input : BX = record index.  Prints BOOK_TITLES + BX*20 (stops at '$').
;   Titles are max 19 chars + '$', so the '$' always exists inside the 20 bytes.
;   Preserves all registers.
;------------------------------------------------------------------------------
print_title proc
	push ax
	push cx
	push dx
	mov ax, bx					; AX = index
	mov cl, 20
	mul cl						; AX = AL * 20 = byte offset of the title
	lea dx, BOOK_TITLES			; DX = start of the title table
	add dx, ax					; DX = address of this book's title
	mov ah, 09h
	int 21h
	pop dx
	pop cx
	pop ax
	ret
print_title endp

;------------------------------------------------------------------------------
; print_category
;   Input : AL = category code (1-4).  Prints its name.  Preserves all registers.
;------------------------------------------------------------------------------
print_category proc
	push ax
	push dx
	cmp al, 1
	je Cat_is1
	cmp al, 2
	je Cat_is2
	cmp al, 3
	je Cat_is3
	lea dx, Cat_Lit				; Otherwise it must be 4
	jmp Cat_print
Cat_is1:
	lea dx, Cat_CS
	jmp Cat_print
Cat_is2:
	lea dx, Cat_Sci
	jmp Cat_print
Cat_is3:
	lea dx, Cat_Hist
Cat_print:
	mov ah, 09h
	int 21h
	pop dx
	pop ax
	ret
print_category endp

;------------------------------------------------------------------------------
; print_number
;   Input : AX = unsigned 16-bit number.  Prints it in decimal.
;   Method: divide by 10 again and again; each remainder is one digit, but they
;           come out last-digit-first, so push them on the stack (CX counts them)
;           and pop them back to print in the right order.
;   Preserves all registers.
;------------------------------------------------------------------------------
print_number proc
	push ax
	push bx
	push cx
	push dx
	mov bx, 10					; Divisor
	mov cx, 0					; Digit counter
Pn_divide:
	mov dx, 0					; DX:AX / BX needs DX = 0
	div bx						; AX = quotient, DX = remainder (a digit 0-9)
	push dx						; Save the digit
	inc cx
	cmp ax, 0					; Quotient 0 -> no more digits
	jne Pn_divide
Pn_print:
	pop dx						; Digits come back first-to-last
	add dl, '0'					; Number -> ASCII
	mov ah, 02h
	int 21h
	loop Pn_print
	pop dx
	pop cx
	pop bx
	pop ax
	ret
print_number endp

;==============================================================================
; [MEMBER 2] END
;==============================================================================

end main
