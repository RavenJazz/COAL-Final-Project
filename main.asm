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
	Book_Borrowed db '[OK] Book checked out to Borrower . Remaining Copies: $' 

	; List of Strings for the Return_Book function
	Return_BookID db 13, 10, 'Enter Book ID (1000-9999): $'
	Return_BookTitle db 13, 10, 'Book: $'
	Return_BookDays db 13, 10, 'Enter Days Overdue (0 if on time): $'
	Return_BookReceiptHead db 13, 10, '----------------------------------------'
					 	   db		  '         LIBRARY RETURN RECEIPT         ' 13, 10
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
	Search_BookDeets db 13, 10, '========================================' 13, 10
					 db         '           BOOK RECORD DETAILS          ' 13, 10
					 db         '========================================$'
	Search_BookIDDeets db 13, 10, 		'Book ID        : $'
	Search_BookTitleDeets db 13, 10, 	'Book Title     : $'
	Search_BookCategoryDeets db 13, 10, 'Category       : $'
	Search_BookCopies db 13, 10, 		'Total Copies   : $'
	Search_BookAvailable db 13, 10, 	'Available      : $'
	Search_BookBorrower db 13, 10, 		'Last Borrower  : $'
	Search_BookStatus db 13, 10, 		'Status         : $'
	Search_BookDeetsFooter db 13, 10, '========================================$'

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

end main
