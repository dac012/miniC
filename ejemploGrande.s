##################
# Seccion de datos
	.data
_a:
	.word 0
_b:
	.word 0
_c:
	.word 0
_d:
	.word 0
$str1:
	.asciiz "a: "
$str2:
	.asciiz "\n"
$str3:
	.asciiz "b: "
$str4:
	.asciiz "\n"
$str5:
	.asciiz "c: "
$str6:
	.asciiz "\n"
$str7:
	.asciiz "a: "
$str8:
	.asciiz "\n"
_i:
	.word 0
$str9:
	.asciiz "i: "
$str10:
	.asciiz "\n"
_j:
	.word 0
$str11:
	.asciiz "j: "
$str12:
	.asciiz "\n"
_k:
	.word 0
$str13:
	.asciiz "k: "
$str14:
	.asciiz "\n"
$str15:
	.asciiz "k+a: "
$str16:
	.asciiz "\n"

##################
# Seccion de codigo
	.text
	.globl main
main:
	li $t0, 10
	sw $t0, _a
	li $t0, 3
	sw $t0, _b
	li $t0, 0
	sw $t0, _c
	li $t0, 4
	sw $t0, _d
	lw $t0, _a
	lw $t1, _b
	sgt $t0, $t0, $t1
	beqz $t0, $l0
	li $v0, 4
	la $a0, $str1
	syscall
	lw $t1, _a
	li $v0, 1
	move $a0, $t1
	syscall
	li $v0, 4
	la $a0, $str2
	syscall
$l0:
	lw $t1, _b
	lw $t2, _c
	sgt $t1, $t1, $t2
	beqz $t1, $l1
	li $v0, 4
	la $a0, $str3
	syscall
	lw $t2, _b
	li $v0, 1
	move $a0, $t2
	syscall
	li $v0, 4
	la $a0, $str4
	syscall
	b $l2
$l1:
	li $v0, 4
	la $a0, $str5
	syscall
	lw $t2, _c
	li $v0, 1
	move $a0, $t2
	syscall
	li $v0, 4
	la $a0, $str6
	syscall
$l2:
$l3:
	lw $t2, _a
	beqz $t2, $l4
	li $v0, 4
	la $a0, $str7
	syscall
	lw $t3, _a
	li $v0, 1
	move $a0, $t3
	syscall
	li $v0, 4
	la $a0, $str8
	syscall
	lw $t3, _a
	li $t4, 1
	sub $t3, $t3, $t4
	sw $t3, _a
	b $l3
$l4:
	li $t4, 0
	sw $t4, _i
$l5:
	lw $t4, _i
	li $t5, 11
	slt $t4, $t4, $t5
	beqz $t4, $l6
	li $v0, 4
	la $a0, $str9
	syscall
	lw $t5, _i
	li $v0, 1
	move $a0, $t5
	syscall
	li $v0, 4
	la $a0, $str10
	syscall
	lw $t5, _i
	addi $t5, $t5, 1
	sw $t5, _i
	b $l5
$l6:
	li $t4, 0
	sw $t4, _j
$l8:
	lw $t4, _j
	li $t5, 11
	slt $t4, $t4, $t5
	beqz $t4, $l9
	lw $t5, _j
	lw $t6, _b
	add $t5, $t5, $t6
	lw $t6, _a
	slt $t5, $t5, $t6
	beqz $t5, $l7
	li $v0, 4
	la $a0, $str11
	syscall
	lw $t6, _j
	li $v0, 1
	move $a0, $t6
	syscall
	li $v0, 4
	la $a0, $str12
	syscall
$l7:
	lw $t6, _j
	addi $t6, $t6, 1
	sw $t6, _j
	b $l8
$l9:
	li $t4, 0
	sw $t4, _k
$l12:
	lw $t4, _k
	li $t6, 11
	slt $t4, $t4, $t6
	beqz $t4, $l13
	lw $t6, _k
	lw $t7, _a
	add $t6, $t6, $t7
	lw $t7, _c
	lw $t8, _d
	add $t7, $t7, $t8
	slt $t6, $t6, $t7
	beqz $t6, $l10
	li $v0, 4
	la $a0, $str13
	syscall
	lw $t7, _k
	li $v0, 1
	move $a0, $t7
	syscall
	li $v0, 4
	la $a0, $str14
	syscall
	b $l11
$l10:
	li $v0, 4
	la $a0, $str15
	syscall
	lw $t7, _k
	lw $t8, _a
	add $t7, $t7, $t8
	li $v0, 1
	move $a0, $t7
	syscall
	li $v0, 4
	la $a0, $str16
	syscall
$l11:
	lw $t7, _k
	addi $t7, $t7, 1
	sw $t7, _k
	b $l12
$l13:

##################
# Fin
	li $v0, 10
	syscall
