#Bash script
# Note: I tried my best to implement each task but failed
# Therefore most of these will fail including the fibonnacci
# Looked up for to make a asser_equal function in bash
count=0
passes=0
kill(){
    echo ""
    echo "Final result:"
    echo "Cases Passed: $passes"
    echo "Cases Failed: $(($count-$passes))"
    echo "Score: $passes/$count"

    make clean
    rm print_*.w bs_*.w adv_*.w if_*.w while_*.w fib_*.w fact_*.w
}
assert_equal() {
    local expected="$1"
    local actual="$2"
    local message="${3:-"Assertion failed: '$expected' != '$actual'"}"
    count=$(($count+1))
    if [[ "$expected" == "$actual" ]]; then
        #echo "PASS: '$expected' == '$actual'"
        echo "PASS: $actual"
        passes=$(($passes+1))
    else
        echo "FAIL: $message"
        echo "  Expected: '$expected'"
        echo "  Actual:   '$actual'"
        return 1
    fi
}
sed_replace_literal() {
    local search="$1"
    local replace="$2"
    local file="${3:-}"

    # Escape special sed regex characters in search string
    local safe_search safe_replace
    safe_search=$(printf '%s\n' "$search" | sed 's/[[\^$.*#\]/\\&/g')

    # Escape special sed replacement characters
    safe_replace=$(printf '%s\n' "$replace" | sed 's/[&#\]/\\&/g')

    # Read from file if provided, otherwise read from stdin (pipe)
    if [ -n "$file" ]; then
        sed "s#$safe_search#$safe_replace#g" "$file"
    else
        sed "s#$safe_search#$safe_replace#g"
    fi
}
threeInRow(){
    local boolAlgF="$1"
    local boolAlgL="$2"
    local op="$3"
    local file="$4"
    sed_replace_literal '$inp1' "$boolAlgF" 'templates/adv_expr.temp' | sed_replace_literal '$op' "$op" | sed_replace_literal '$inp2' "$boolAlgL" > "$file"
}
threeInRowIf(){
    local boolAlgF="$1"
    local boolAlgL="$2"
    local op="$3"
    local file="$4"
    sed_replace_literal '$inp1' "$boolAlgF" 'templates/if.temp' | sed_replace_literal '$op' "$op" | sed_replace_literal '$inp2' "$boolAlgL" > "$file"
}
fourInRow(){
    local init="$1"
    local cond="$2"
    local case="$3"
    local jump="$4"
    local file="$5"
    sed_replace_literal '$init' "$init" 'templates/while.temp' | sed_replace_literal '$cond' "$cond" | sed_replace_literal '$check' "$case" | sed_replace_literal '$jump' "$jump"> "$file"
}
# Fibonacci Test cases
#sed 's/$inp/0/' FibonacciTemplate.w > Fibonacci_0.w

# Factorial Test Cases
#sed 's/$inp/0/' factorialTemplate.w > factorial_0.w

# Print files
echo "Preparing print test cases..."
sed 's/$vars/var testing = "Hello World!";/' 'templates/print.temp' | sed 's/$print/testing/' > print_1.w
sed 's/$vars//' 'templates/print.temp' | sed 's/$print/"Testing"/' > print_2.w
sed 's/$vars//' 'templates/print.temp' | sed 's/$print/1/' > print_3.w
sed 's/$vars//' 'templates/print.temp' | sed 's/$print/8237/' > print_4.w
sed 's/$vars//' 'templates/print.temp' | sed 's/$print/true/' > print_5.w
sed 's/$vars//' 'templates/print.temp' | sed 's/$print/false/' > print_6.w
sed 's/$vars//' 'templates/print.temp' | sed 's/$print/-63/' > print_7.w
sed 's/$vars/var testing = -192;/' 'templates/print.temp' | sed 's/$print/testing/' > print_8.w
sed 's/$vars/var testing = 0;/' 'templates/print.temp' | sed 's/$print/testing/' > print_9.w
sed 's/$vars/var testing = false;/' 'templates/print.temp' | sed 's/$print/testing/' > print_10.w

echo "Preparing basic arithmetic test cases"
sed 's/$inp1/0/g' 'templates/bs_arith.temp' | sed 's/$inp2/2/g' > bs_arith_1.w
sed 's/$inp1/78/g' 'templates/bs_arith.temp' | sed 's/$inp2/29/g' > bs_arith_2.w
sed 's/$inp1/-238/g' 'templates/bs_arith.temp' | sed 's/$inp2/-721/g' > bs_arith_3.w
sed 's/$inp1/-500/g' 'templates/bs_arith.temp' | sed 's/$inp2/10/g' > bs_arith_4.w

echo "Preparing basic expression test cases"
sed 's/$inp1/5/g' 'templates/bs_expr.temp' | sed 's/$op/>/g' | sed 's/$inp2/2/g' > bs_expr_1.w
sed 's/$inp1/-8934/g' 'templates/bs_expr.temp' | sed 's/$op/>=/g' | sed 's/$inp2/-25361/g' > bs_expr_2.w
sed 's/$inp1/0/g' 'templates/bs_expr.temp' | sed 's/$op/>=/g' | sed 's/$inp2/0/g' > bs_expr_3.w
sed 's/$inp1/8/g' 'templates/bs_expr.temp' | sed 's/$op/</g' | sed 's/$inp2/8/g' > bs_expr_4.w
sed 's/$inp1/-123/g' 'templates/bs_expr.temp' | sed 's/$op/<=/g' | sed 's/$inp2/362/g' > bs_expr_5.w
sed 's/$inp1/-4/g' 'templates/bs_expr.temp' | sed 's/$op/<=/g' | sed 's/$inp2/-4/g' > bs_expr_6.w
sed 's/$inp1/923/g' 'templates/bs_expr.temp' | sed 's/$op/==/g' | sed 's/$inp2/923/g' > bs_expr_7.w
sed 's/$inp1/0/g' 'templates/bs_expr.temp' | sed 's/$op/==/g' | sed 's/$inp2/1/g' > bs_expr_8.w
sed 's/$inp1/false/g' 'templates/bs_expr.temp' | sed 's/$op/==/g' | sed 's/$inp2/true/g' > bs_expr_9.w
sed 's/$inp1/false/g' 'templates/bs_expr.temp' | sed 's/$op/==/g' | sed 's/$inp2/false/g' > bs_expr_10.w
sed 's/$inp1/false/g' 'templates/bs_expr.temp' | sed 's/$op/!=/g' | sed 's/$inp2/false/g' > bs_expr_11.w
sed 's/$inp1/true/g' 'templates/bs_expr.temp' | sed 's/$op/!=/g' | sed 's/$inp2/false/g' > bs_expr_12.w
sed 's/$inp1/7/g' 'templates/bs_expr.temp' | sed 's/$op/!=/g' | sed 's/$inp2/7/g' > bs_expr_13.w
sed 's/$inp1/3/g' 'templates/bs_expr.temp' | sed 's/$op/!=/g' | sed 's/$inp2/14/g' > bs_expr_14.w
sed 's/$inp1/true/g' 'templates/bs_expr.temp' | sed 's/$op/\&\&/g' | sed 's/$inp2/true/g' > bs_expr_15.w
sed 's/$inp1/true/g' 'templates/bs_expr.temp' | sed 's/$op/\&\&/g' | sed 's/$inp2/false/g' > bs_expr_16.w
sed 's/$inp1/false/g' 'templates/bs_expr.temp' | sed 's/$op/\&\&/g' | sed 's/$inp2/true/g' > bs_expr_17.w
sed 's/$inp1/false/g' 'templates/bs_expr.temp' | sed 's/$op/\&\&/g' | sed 's/$inp2/false/g' > bs_expr_18.w
sed 's/$inp1/true/g' 'templates/bs_expr.temp' | sed 's/$op/\|\|/g' | sed 's/$inp2/true/g' > bs_expr_19.w
sed 's/$inp1/true/g' 'templates/bs_expr.temp' | sed 's/$op/\|\|/g' | sed 's/$inp2/false/g' > bs_expr_20.w
sed 's/$inp1/false/g' 'templates/bs_expr.temp' | sed 's/$op/\|\|/g' | sed 's/$inp2/true/g' > bs_expr_21.w
sed 's/$inp1/false/g' 'templates/bs_expr.temp' | sed 's/$op/\|\|/g' | sed 's/$inp2/false/g' > bs_expr_22.w
sed 's/$inp1//g' 'templates/bs_expr.temp' | sed 's/$op/!/g' | sed 's/$inp2/false/g' > bs_expr_23.w
sed 's/$inp1//g' 'templates/bs_expr.temp' | sed 's/$op/!/g' | sed 's/$inp2/true/g' > bs_expr_24.w

expr1="(23+6)*2-8*(923/6)"
expr2="(39-28*23+29)*(23*43-82)*34/(92/3+9-1) * -1"
expr3="((8*2)+(2*(5/2)))/7"
expr4="(17*9-23*6+41)/8 + (13*7-19*4)/11 - (29/5*3-16)/7 + 6/4"
expr5="100 / 7 * 3 + 43 / 9 - 11 * 4"
expr6="((147 / 11) - (121 / 3 * 7) + 53 / 8) * (89 / 9) / 100 - (19 * 3 / (17 - 5))+28"
expr7="((987/13*(456-23/5)))/(19-8/3)*(78/9+4)-(1054/17*3)"
expr8="(143 / (19 - 12) * 50) - (807 / 8 * (500 + 54 / 5))"
expr9="(1234 / 8 * (17 - 12)) + (98 / 9 * 3) - 23"
expr10="(89 / 4 * (11 - 9)) - ((575 / 7 * (12 - 2)) + 1)"
echo "Preparing basic arithmetic test cases"
sed "s|\$inp|$expr1|g" 'templates/adv_arith.temp' > adv_arith_1.w
sed "s|\$inp|$expr2|g" 'templates/adv_arith.temp' > adv_arith_2.w
sed "s|\$inp|$expr3|g" 'templates/adv_arith.temp' > adv_arith_3.w
sed "s|\$inp|$expr4|g" 'templates/adv_arith.temp' > adv_arith_4.w
sed "s|\$inp|$expr5|g" 'templates/adv_arith.temp' > adv_arith_5.w
sed "s|\$inp|$expr6|g" 'templates/adv_arith.temp' > adv_arith_6.w
sed "s|\$inp|$expr7|g" 'templates/adv_arith.temp' > adv_arith_7.w
sed "s|\$inp|$expr8|g" 'templates/adv_arith.temp' > adv_arith_8.w
sed "s|\$inp|$expr9|g" 'templates/adv_arith.temp' > adv_arith_9.w
sed "s|\$inp|$expr10|g" 'templates/adv_arith.temp' > adv_arith_10.w

boolAlg1='((true && !false) == (false || true))'
boolAlg2='(!true || (false == (true && !false)))'
boolAlg3='!((true && false) || !true)'
boolAlg4='((false == !true) && (true || !false))'
expr11='(((137 / 6 * (14 - 9)) >= (450 / 4)))'
expr12='((89 / 9 != 9) == ((15 - 8 * 2) < 0))'
expr13='((82 / 9 * 3) + 1)'
expr14='((160 / 5) - (25 / 4 + 1))'
echo "Preparing advance arithmetic test cases"
threeInRow "$boolAlg1" "$boolAlg2" "!=" "adv_expr_1.w"
threeInRow "(!false && true)" "(false || !false)" "!=" "adv_expr_2.w"
threeInRow "!(true || !false)" "(!true && false)" "==" "adv_expr_3.w"
threeInRow "$boolAlg3" "$boolAlg4" "!=" "adv_expr_4.w"
threeInRow "$expr11" "$expr12" "&&" "adv_expr_5.w"
threeInRow "$expr13" "$expr14" "<" "adv_expr_6.w"
threeInRow "$expr7" "$expr3" ">=" "adv_expr_7.w"

echo "Preparing while loop test cases"
fourInRow "$expr5" "n <= ($expr5+9)" "n" "n+1" while_1.w
fourInRow "$expr10" "n <= $expr7" "1" "n+$expr9" while_2.w
fourInRow "$expr5" "n >= $expr8" "n" "n*($expr10)" while_3.w

echo "Preparing if statement test cases"
threeInRowIf "$boolAlg2" "$boolAlg3" "==" if_1.w
threeInRowIf "$expr4" "$expr6" ">" if_2.w
threeInRowIf "$expr9" "$expr10" "<=" if_3.w

echo "Preparing factorial test cases"
sed 's/$inp/0/g' 'templates/fact.temp' > fact_0.w
sed 's/$inp/1/g' 'templates/fact.temp' > fact_1.w
sed 's/$inp/2/g' 'templates/fact.temp' > fact_2.w
sed 's/$inp/3/g' 'templates/fact.temp' > fact_3.w
sed 's/$inp/4/g' 'templates/fact.temp' > fact_4.w
sed 's/$inp/5/g' 'templates/fact.temp' > fact_5.w
sed 's/$inp/6/g' 'templates/fact.temp' > fact_6.w
sed 's/$inp/7/g' 'templates/fact.temp' > fact_7.w
sed 's/$inp/8/g' 'templates/fact.temp' > fact_8.w
sed 's/$inp/9/g' 'templates/fact.temp' > fact_9.w
sed 's/$inp/10/g' 'templates/fact.temp' > fact_10.w

echo "Preparing fibonacci test cases"
sed 's/$inp/0/g' 'templates/fib.temp' > fib_0.w
sed 's/$inp/1/g' 'templates/fib.temp' > fib_1.w
sed 's/$inp/2/g' 'templates/fib.temp' > fib_2.w
sed 's/$inp/3/g' 'templates/fib.temp' > fib_3.w
sed 's/$inp/4/g' 'templates/fib.temp' > fib_4.w
sed 's/$inp/5/g' 'templates/fib.temp' > fib_5.w
sed 's/$inp/6/g' 'templates/fib.temp' > fib_6.w
sed 's/$inp/7/g' 'templates/fib.temp' > fib_7.w
sed 's/$inp/8/g' 'templates/fib.temp' > fib_8.w
sed 's/$inp/9/g' 'templates/fib.temp' > fib_9.w
sed 's/$inp/10/g' 'templates/fib.temp' > fib_10.w
sed 's/$inp/23/g' 'templates/fib.temp' > fib_23.w
sed 's/$inp/27/g' 'templates/fib.temp' > fib_27.w


echo ""
echo "Compiling the program..."
make compile

echo ""
echo "Running test cases for print..."
assert_equal "Hello World!" "$(./w print_1.w)"
assert_equal "Testing" "$(./w print_2.w)"
assert_equal "1" "$(./w print_3.w)"
assert_equal "8237" "$(./w print_4.w)"
assert_equal "True" "$(./w print_5.w)"
assert_equal "False" "$(./w print_6.w)"
assert_equal "-63" "$(./w print_7.w)"
assert_equal "-192" "$(./w print_8.w)"
assert_equal "0" "$(./w print_9.w)"
assert_equal "False" "$(./w print_10.w)"

echo ""
echo "Running test cases for basic arithmetic operations..."
assert_equal "0+2=2 0-2=-2 0*2=0 0/2=0" "$(./w bs_arith_1.w)"
assert_equal "78+29=107 78-29=49 78*29=2262 78/29=2" "$(./w bs_arith_2.w)"
assert_equal "-238+-721=-959 -238--721=483 -238*-721=171598 -238/-721=0" "$(./w bs_arith_3.w)"
assert_equal "-500+10=-490 -500-10=-510 -500*10=-5000 -500/10=-50" "$(./w bs_arith_4.w)"

echo ""
echo "Running test cases for basic expressions..."
echo "Relational operators:"
assert_equal "5 > 2 = True" "$(./w bs_expr_1.w)"
assert_equal "-8934 >= -25361 = True" "$(./w bs_expr_2.w)"
assert_equal "0 >= 0 = True" "$(./w bs_expr_3.w)"
assert_equal "8 < 8 = False" "$(./w bs_expr_4.w)"
assert_equal "-123 <= 362 = True" "$(./w bs_expr_5.w)"
assert_equal "-4 <= -4 = True" "$(./w bs_expr_6.w)"
echo "Equality  operators:"
assert_equal "923 == 923 = True" "$(./w bs_expr_7.w)"
assert_equal "0 == 1 = False" "$(./w bs_expr_8.w)"
assert_equal "false == true = False" "$(./w bs_expr_9.w)"
assert_equal "false == false = True" "$(./w bs_expr_10.w)"
assert_equal "false != false = False" "$(./w bs_expr_11.w)"
assert_equal "true != false = True" "$(./w bs_expr_12.w)"
assert_equal "7 != 7 = False" "$(./w bs_expr_13.w)"
assert_equal "3 != 14 = True" "$(./w bs_expr_14.w)"
echo "Logic  operators:"
assert_equal "true && true = True" "$(./w bs_expr_15.w)"
assert_equal "true && false = False" "$(./w bs_expr_16.w)"
assert_equal "false && true = False" "$(./w bs_expr_17.w)"
assert_equal "false && false = False" "$(./w bs_expr_18.w)"
assert_equal "true || true = True" "$(./w bs_expr_19.w)"
assert_equal "true || false = True" "$(./w bs_expr_20.w)"
assert_equal "false || true = True" "$(./w bs_expr_21.w)"
assert_equal "false || false = False" "$(./w bs_expr_22.w)"
assert_equal " ! false = True" "$(./w bs_expr_23.w)"
assert_equal " ! true = False" "$(./w bs_expr_24.w)"

echo ""
echo "Running test cases for advance arithmetic operations..."
assert_equal "$expr1 = -1166" "$(./w adv_arith_1.w)"
assert_equal "$expr2 = 467440" "$(./w adv_arith_2.w)"
assert_equal "$expr3 = 2" "$(./w adv_arith_3.w)"
assert_equal "$expr4 = 10" "$(./w adv_arith_4.w)"
assert_equal "$expr5 = 2" "$(./w adv_arith_5.w)"
assert_equal "$expr6 = 0" "$(./w adv_arith_6.w)"
assert_equal "$expr7 = 23742" "$(./w adv_arith_7.w)"
assert_equal "$expr8 = -50000" "$(./w adv_arith_8.w)"
assert_equal "$expr9 = 777" "$(./w adv_arith_9.w)"
assert_equal "$expr10 = -777" "$(./w adv_arith_10.w)"

echo ""
echo "Running test cases for advance expressions..."
assert_equal "$boolAlg1 != $boolAlg2 = True" "$(./w adv_expr_1.w)"
assert_equal "(!false && true) != (false || !false) = False" "$(./w adv_expr_2.w)"
assert_equal "!(true || !false) == (!true && false) = True" "$(./w adv_expr_3.w)"
assert_equal "$boolAlg3 != $boolAlg4 = False" "$(./w adv_expr_4.w)"
assert_equal "$expr11 && $expr12 = False" "$(./w adv_expr_5.w)"
assert_equal "$expr13 < $expr14 = False" "$(./w adv_expr_6.w)"
assert_equal "$expr7 >= $expr3 = True" "$(./w adv_expr_7.w)"

echo ""
echo "Running test cases for while loops..."
assert_equal "2 3 4 5 6 7 8 9 10 11 " "$(./w while_1.w)"
assert_equal "1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 " "$(./w while_2.w)"
assert_equal "2 -1554 1207458 " "$(./w while_3.w)"

echo ""
echo "Running test cases for if statements..."
assert_equal "Condition Failed" "$(./w if_1.w)"
assert_equal "Condition Statisfied!" "$(./w if_2.w)"
assert_equal "Condition Failed" "$(./w if_3.w)"

echo ""
echo "Running test cases for factorial..."
assert_equal "result is 1" "$(./w fact_0.w)"
assert_equal "result is 1" "$(./w fact_1.w)"
assert_equal "result is 2" "$(./w fact_2.w)"
assert_equal "result is 6" "$(./w fact_3.w)"
assert_equal "result is 24" "$(./w fact_4.w)"
assert_equal "result is 120" "$(./w fact_5.w)"
assert_equal "result is 720" "$(./w fact_6.w)"
assert_equal "result is 5040" "$(./w fact_7.w)"
assert_equal "result is 40320" "$(./w fact_8.w)"
assert_equal "result is 362880" "$(./w fact_9.w)"
assert_equal "result is 3628800" "$(./w fact_10.w)"

echo ""
echo "Running test cases for fibonacci..."
assert_equal "0" "$(./w fib_0.w)"
assert_equal "1" "$(./w fib_1.w)"
assert_equal "1" "$(./w fib_2.w)"
assert_equal "2" "$(./w fib_3.w)"
assert_equal "3" "$(./w fib_4.w)"
assert_equal "5" "$(./w fib_5.w)"
assert_equal "8" "$(./w fib_6.w)"
assert_equal "13" "$(./w fib_7.w)"
assert_equal "21" "$(./w fib_8.w)"
assert_equal "34" "$(./w fib_9.w)"
assert_equal "55" "$(./w fib_10.w)"
assert_equal "28657" "$(./w fib_23.w)"
assert_equal "196418" "$(./w fib_27.w)"

echo ""
echo "Running test cases for functions..."
assert_equal "Hello World" "$(./w function_tests/test1.w)"
assert_equal "1" "$(./w function_tests/test2.w)"
assert_equal "Hello, my name bob" "$(./w function_tests/test3.w)"
assert_equal "10" "$(./w function_tests/test4.w)"
assert_equal "4936" "$(./w function_tests/test5.w)"
assert_equal "4-9-36" "$(./w function_tests/test6.w)"
assert_equal "The area of square with side length 3 is 9\nThe area of square with side length 8 is 64" "$(./w function_tests/test7.w)"
assert_equal "hello, my name is\nSundeep Chidambaram" "$(./w function_tests/test8.w)"
assert_equal "joe\nbob\njoe" "$(./w function_tests/test9.w)"
assert_equal "H H E E E L L L L L L O O " "$(./w function_tests/test10.w)"
assert_equal "
##   ##  ######  ##
##   ##    ##    ##
#######    ##    ##
##   ##    ##      
##   ##  ######  ##" "$(./w function_tests/test11.w)"
assert_equal "1True341True_-_" "$(./w function_tests/test12.w)"
assert_equal "/_\ /_\ /_\ /_\ /_\ done" "$(./w function_tests/test13.w)"
assert_equal ".-.-.-.-." "$(./w function_tests/test14.w)"
assert_equal "they did absolutely nothing ;(" "$(./w function_tests/test15.w)"

#kill
