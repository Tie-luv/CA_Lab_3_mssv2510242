.data
    input_a:         .asciiz "\nEnter a =  "
    input_b:         .asciiz "\nEnter b =  "
    input_c:         .asciiz "\nEnter c =  "
    output_x1:      .asciiz "\nA x1 = "
   output_x2:      .asciiz ", x2 = "
   output_oneSol:      .asciiz "\n There is one solution, x = "
   output_noSol:      .asciiz "\nThere is no real solution!  "
   output_infSol:      .asciiz "\nThere are infinitely solutions!  "
   four: .float 4.0
   two: .float 2.0
   zero: .float 0.0
.text
.globl main

main:
    li   $v0, 4
    la   $a0, input_a
    syscall
    
 
    # Nhập a (giả sử dùng float)
    li    $v0, 6        # syscall 6: read float
    syscall             # giá trị vừa nhập nằm ở $f0
    mov.s $f2, $f0      # lưu a vào $f2
    
     li   $v0, 4
    la   $a0, input_b
    syscall

    # Nhập b (giả sử dùng float)
    li    $v0, 6        # syscall 6: read float
    syscall             # giá trị vừa nhập nằm ở $f0
    mov.s $f4, $f0      # lưu b vào $f4   
    
     li   $v0, 4
    la   $a0, input_c
    syscall

    # Nhập c (giả sử dùng float)
    li    $v0, 6        # syscall 6: read float
    syscall             # giá trị vừa nhập nằm ở $f0
    mov.s $f6, $f0      # lưu c vào $f6
    
       l.s  $f0, zero #cho f16 la zero de su dung
   #lay theo kieu scale
   
    abs.s $f8, $f2 # coi M la f2
    abs.s $f10, $f4 
    c.lt.s $f8, $f10
    bc1f  check_c
    mov.s $f8,$f10 #M = f10, tuc la abs cua b
  check_c:
    abs.s $f10, $f6
    c.lt.s $f8, $f10
    bc1f  do_scale
    mov.s $f8,$f10 #m=f10, tuc la abs cua c
 do_scale:
    c.eq.s $f8, $f0
    bc1t all_zero  #xu li case dac biet khi tat ca a,b,c  deu bang 0
    
    c.eq.s $f2, $f0 #xu li case khi a =0 => khong phai la phuon trinhg bac hai nua
    bc1t a_zero
    
    div.s $f2, $f2, $f8
    div.s $f4, $f4, $f8
    div.s $f6, $f6, $f8
    
    c.eq.s $f2, $f0       # kiểm tra lại nếu a' bị underflow về 0.0
    bc1t   a_zero         # tránh chia cho 0 ở bước sau
    
   mul.s $f8, $f4, $f4 #cai nay la b^2
   mul.s $f10, $f2, $f6 #cai nay la ac
   l.s  $f12, four
   mul.s $f10, $f10, $f12 #cai nay la 4ac
   
   sub.s $f8, $f8, $f10 #tinh detal = b^2-4ac
   c.lt.s $f8, $f0
   bc1t no_sol_case
   
    c.eq.s $f8, $f0
    bc1t one_sol  #xu li case khi delta=0
   
  two_sol:
   sqrt.s $f8, $f8   #tinh can cua delta
    l.s  $f12, two
   mul.s $f2, $f2, $f12 #cai nay la 2a
   sub.s $f4, $f0, $f4 #cai nay la -b
   
   #in ra nghiem thu nhat 
    li   $v0, 4
    la   $a0, output_x1
    syscall
    
    #tinh toan x1
    sub.s $f10, $f4, $f8 
    div.s $f10,  $f10, $f2
    
     li    $v0, 2          # syscall 2: print float
    mov.s $f12, $f10      # bắt buộc đưa vào $f12
    syscall
    
     li   $v0, 4
    la   $a0, output_x2
    syscall
    
      #tinh toan x2
    add.s $f10, $f4, $f8 
    div.s $f10,  $f10, $f2
    
     li    $v0, 2          # syscall 2: print float
    mov.s $f12, $f10      # bắt buộc đưa vào $f12
    syscall
    j exit
   one_sol:
    li   $v0, 4
    la   $a0, output_oneSol 
    syscall
    
   l.s  $f12, two
   mul.s $f2, $f2, $f12 #cai nay la 2a
    div.s $f4, $f4,  $f2
    sub.s $f4, $f0, $f4 #cai nay la -b
    
    li    $v0, 2          # syscall 2: print float
    mov.s $f12, $f4      # bắt buộc đưa vào $f12
    syscall
    j exit
   
   a_zero:
    c.eq.s $f4, $f0 #xu li case khi b=0 => khong co nghiem
    bc1t no_sol_case
   
    li   $v0, 4
    la   $a0, output_oneSol 
    syscall
   
   
   div.s $f4,$f6,$f4 #x=c/d
   sub.s $f4, $f0, $f4
   
    li    $v0, 2          # syscall 2: print float
    mov.s $f12, $f4      # bắt buộc đưa vào $f12
    syscall
    j exit
   
 all_zero:
    li   $v0, 4
    la   $a0, output_infSol
    syscall
    j exit

no_sol_case:
    li   $v0, 4
    la   $a0, output_noSol 
    syscall
    j exit
    
exit:
    li $v0, 10
    syscall