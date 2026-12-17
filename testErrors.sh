make compile
count=1
test() {
    local str="$1"
    echo -e "\e[36mCase Number: $count \e[0m"
    echo -e "\e[2mStatement: $str \e[0m"
    echo "$str" >  test.w && ./w test.w |& head -n 1
    echo -e "\e[0m"
    count=$(($count+1))
}

test "print 3+9;"
echo ""
test "print 3-9;"
echo ""
test "print 3*9;"
echo ""
test "print 3/9;"
echo ""
test "print false+9;"
test "print 10-true;"
test "print false*2;"
test "print 4/true;"
test "print false-true;"
test "print true*true;"
test "print true>true;"
test "print 1>=true;"
test "print 1<true;"
test "print false<=4;"
test "print false==4;"
test "print 4==true;"
test "print 4==5;"
echo ""
test "print false!=4;"
test "print \"4\"!=true;"
test "print 4!=5;"
echo ""
test "print 4 && 5;"
test "print \"literal\" && true;"
test "print 4 || 5;"
test "print \"False\" || true;"
test "if (5){print \"hello\";}else{}"
test "if (true-4){print \"hello\";}else{}"
test "while (5){print \"hello\";}"
test "while (true-4){print \"hello\";}"
test "var ok =5;ok=true;"
test "{var b=21+723==921+12; print b+\"ok done\";}"
test "print \"great\";"
echo ""
test "var n=0;while (5>n){print \"1 \";n=n+1;}"
echo ""
test "if (5<8){print \"hello\";}else{}"
echo ""
test "var a=\"str\"; var a=\"ok\";"
test "print a;"
test "print 2==2;"
echo ""
test "print 2!=2;"
echo ""
test "print false!=true;"
echo ""
test "print 2>1;"
echo ""
test "print 3>=2;"
echo ""
test "print 4<4;"
echo ""
test "print 5<=7;"
echo ""
test "print 5+7;"
echo ""
test "print 5-7;"
echo ""
test "print 5/7;"
echo ""
test "print 5*7;"
echo ""
test "print false&&true;"
echo ""
test "print false||false;"
echo ""
test "print !true;"
echo ""
test 'var n = 0-4; while (n<=8){print "T: "; print n; n=n+1; print ", ";} {print "times_up";}'
test 'func main(){} func main(){}'
test 'var main = "3";func main(){}'
test 'main();'
test 'var  main = "a"; main();'
test 'func main(p1, p2){} main();'
test 'func main(p1, p2){} main(3, 4, 5);'
test 'func main(p1, p2){print p1+p2;} main("Hola", 4);'
test 'func main(p1, p2){if (p1){print "hello";}} main(3, 4);'

rm ./test.w
make clean