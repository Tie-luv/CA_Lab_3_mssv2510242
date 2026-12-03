.data
    input_a:  .asciiz "\nEnter a =  "
    input_b:  .asciiz "\nEnter b =  "
    input_c:  .asciiz "\nEnter c =  "
    input_d:  .asciiz "\nEnter d =  "
    input_e:  .asciiz "\nEnter e =  "
    input_u:  .asciiz "\nEnter u =  "
    input_v:  .asciiz "\nEnter v =  "
    res:      .asciiz "\nRes =  "
    invalid:  .asciiz "\nInvalid!  "
    .align 2
    zero:     .float 0.0
    seven:    .float 7.0
    six:      .float 6.0
    two:      .float 2.0

.text
.globl main

main:
    # Nhập u
    li    $v0, 4
    la    $a0, input_u
    syscall
    li    $v0, 6
    syscall
    mov.s $f12, $f0      # lưu u vào $f12

    # Nhập v
    li    $v0, 4
    la    $a0, input_v
    syscall
    li    $v0, 6
    syscall
    mov.s $f16, $f0      # lưu v vào $f16

    # Nhập a và chia 7
    li    $v0, 4
    la    $a0, input_a
    syscall
    li    $v0, 6
    syscall
    mov.s $f2, $f0
    l.s   $f20, seven
    div.s $f2, $f2, $f20

    # Nhập b và chia 6
    li    $v0, 4
    la    $a0, input_b
    syscall
    li    $v0, 6
    syscall
    mov.s $f4, $f0
    l.s   $f20, six
    div.s $f4, $f4, $f20

    # Nhập c và chia 2
    li    $v0, 4
    la    $a0, input_c
    syscall
    li    $v0, 6
    syscall
    mov.s $f6, $f0
    l.s   $f20, two
    div.s $f6, $f6, $f20

    # Nhập d
    li    $v0, 4
    la    $a0, input_d
    syscall
    li    $v0, 6
    syscall
    mov.s $f8, $f0

    # Nhập e
    li    $v0, 4
    la    $a0, input_e
    syscall
    li    $v0, 6
    syscall
    mov.s $f10, $f0

    l.s   $f0, zero

    # Tính d^4
    move  $t1, $zero
    li    $t0, 3
    mov.s $f14, $f8
    mov.s $f18, $f8
    jal   pow_loop
    mov.s $f8, $f14

    # Tính e^3
    move  $t1, $zero
    li    $t0, 2
    mov.s $f14, $f10
    mov.s $f18, $f10
    jal   pow_loop
    mov.s $f10, $f14

    # Tính d^4 + e^3, nếu = 0 thì invalid
    add.s $f8, $f8, $f10
    c.eq.s $f8, $f0
    bc1t  invalid_case

    # Tính (a/7)*(u^7 - v^7)
    li    $a0, 6
    jal   pow_u_v
    mul.s $f2, $f2, $f20

    # Tính (b/6)*(u^6 - v^6)
    li    $a0, 5
    jal   pow_u_v
    mul.s $f4, $f4, $f20

    # Tính (c/2)*(u^2 - v^2)
    li    $a0, 1
    jal   pow_u_v
    mul.s $f6, $f6, $f20

    # Cộng 3 hạng tử rồi chia cho (d^4 + e^3)
    add.s $f2, $f2, $f4
    add.s $f2, $f2, $f6
    div.s $f2, $f2, $f8

    li    $v0, 4
    la    $a0, res
    syscall

    li    $v0, 2
    mov.s $f12, $f2
    syscall
    j     exit

pow_loop:
    beq   $t1, $t0, pow_done
    mul.s $f14, $f14, $f18
    addi  $t1, $t1, 1
    j     pow_loop

pow_done:
    jr    $ra

pow_u_v:
    addi  $sp, $sp, -4
    sw    $ra, 0($sp)

    # Tính u^(a0+1)
    move  $t1, $zero
    move  $t0, $a0
    mov.s $f14, $f12
    mov.s $f18, $f12
    jal   pow_loop
    mov.s $f20, $f14

    # Tính v^(a0+1)
    move  $t1, $zero
    move  $t0, $a0
    mov.s $f14, $f16
    mov.s $f18, $f16
    jal   pow_loop
    sub.s $f20, $f20, $f14

    lw    $ra, 0($sp)
    addi  $sp, $sp, 4
    jr    $ra

invalid_case:
    li    $v0, 4
    la    $a0, invalid
    syscall

exit:
    li    $v0, 10
    syscall