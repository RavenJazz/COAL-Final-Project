TITLE display message
.model small
.stack 0100h
.data
	string1 db 'I love', '$'
	string2 db 10, 13, 'CCIS', '$'
.code
	mov ax, @data
	mov ds, ax
	
	lea dx, string1
	mov ah, 9
	int 21h

	lea dx, string2
	mov ah, 9
	int 21h

	mov ah, 4ch
	int 21h
	int 20h
end