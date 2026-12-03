.data
    fin:        .asciiz "raw_input.txt"
    fout:       .asciiz "formatted_result.txt"
    err_open:   .asciiz "Error: Cannot open raw_input.txt\n"
    header:     .asciiz "-----Student personal information-----\n"
    lbl_name:   .asciiz "Name: "
    lbl_id:     .asciiz "\nID: "
    lbl_addr:   .asciiz "\nAddress: "
    lbl_age:    .asciiz "\nAge: "
    lbl_rel:    .asciiz "\nReligion: "
    newline:    .asciiz "\n"
    read_buf:   .space 1024

.text
.globl main

main:
    # 1. Mo file raw_input.txt de doc (flag = 0)
    li   $v0, 13
    la   $a0, fin
    li   $a1, 0
    li   $a2, 0
    syscall
    bltz $v0, open_error        # neu $v0 < 0 -> loi mo file
    move $s0, $v0               # $s0 = file descriptor

    # 2. Doc noi dung file vao read_buf
    li   $v0, 14
    move $a0, $s0
    la   $a1, read_buf
    li   $a2, 1023
    syscall
    move $s1, $v0               # $s1 = so byte doc duoc

    # 3. Dong file raw_input.txt
    li   $v0, 16
    move $a0, $s0
    syscall

    # 4. Cap phat dong bo nho tren heap cho chuoi input (kich thuoc = $s1 + 1)
    li   $v0, 9
    addi $a0, $s1, 1
    syscall
    move $s2, $v0               # $s2 = dia chi chuoi tren heap

    # 5. Copy tu read_buf sang heap ($s2), bo qua ky tu '\r' va '\n'
    la   $t0, read_buf          # con tro nguon
    move $t1, $s2               # con tro dich
    move $t2, $s1               # bo dem so byte con lai
copy_input_loop:
    blez $t2, copy_input_done
    lb   $t3, 0($t0)
    li   $t4, 13                # '\r'
    beq  $t3, $t4, skip_char
    li   $t4, 10                # '\n'
    beq  $t3, $t4, skip_char
    sb   $t3, 0($t1)
    addi $t1, $t1, 1
skip_char:
    addi $t0, $t0, 1
    addi $t2, $t2, -1
    j    copy_input_loop
copy_input_done:
    sb   $zero, 0($t1)          # ket thuc chuoi bang '\0'

    # 6. Cap phat dong buffer ket qua tren heap ($s1 + 128 bytes)
    li   $v0, 9
    addi $a0, $s1, 128
    syscall
    move $s3, $v0               # $s3 = dia chi dau cua chuoi da format
    move $s4, $s3               # $s4 = con tro ghi hien tai
    move $s5, $s2               # $s5 = con tro doc tu chuoi heap ($s2)

    # 7. Ghep tung truong thong tin vao buffer ket qua
    la   $a0, header
    jal  append_str

    la   $a0, lbl_name
    jal  append_str
    jal  append_field           # <name>

    la   $a0, lbl_id
    jal  append_str
    jal  append_field           # <ID>

    la   $a0, lbl_addr
    jal  append_str
    jal  append_field           # <address>

    la   $a0, lbl_age
    jal  append_str
    jal  append_field           # <age>

    la   $a0, lbl_rel
    jal  append_str
    jal  append_field           # <religion>

    la   $a0, newline
    jal  append_str
    sb   $zero, 0($s4)          # ket thuc chuoi ket qua bang '\0'

    # 8. In ket qua da format ra terminal
    li   $v0, 4
    move $a0, $s3
    syscall

    # 9. Mo file formatted_result.txt de ghi (flag = 1)
    li   $v0, 13
    la   $a0, fout
    li   $a1, 1
    li   $a2, 0
    syscall
    move $s0, $v0               # $s0 = fd cua file output

    # 10. Ghi chuoi ket qua ra file
    li   $v0, 15
    move $a0, $s0
    move $a1, $s3
    sub  $a2, $s4, $s3          # do dai chinh xac cua chuoi da format
    syscall

    # 11. Dong file output
    li   $v0, 16
    move $a0, $s0
    syscall
    j    exit

# Ham noi chuoi ket thuc bang '\0' tu $a0 vao $s4
append_str:
    lb   $t0, 0($a0)
    beqz $t0, append_str_done
    sb   $t0, 0($s4)
    addi $a0, $a0, 1
    addi $s4, $s4, 1
    j    append_str
append_str_done:
    jr   $ra

# Ham tach va noi 1 truong (dung khi gap ',' hoac '\0') tu $s5 vao $s4
append_field:
    lb   $t0, 0($s5)
    beqz $t0, append_field_done
    li   $t1, 44                # ma ASCII cua dau ','
    beq  $t0, $t1, append_field_comma
    sb   $t0, 0($s4)
    addi $s5, $s5, 1
    addi $s4, $s4, 1
    j    append_field
append_field_comma:
    addi $s5, $s5, 1            # bo qua dau ','
append_field_done:
    jr   $ra

open_error:
    li   $v0, 4
    la   $a0, err_open
    syscall

exit:
    li   $v0, 10
    syscall
