compile:
	ghc --make Main.hs -o w

test:
	./w test.w
debug:
	./w -d test.w
clean:
	rm *.o *.hi
test_parsing:
	bash testParsing.sh
test_errors:
	bash testErrors.sh 
run_test: compile test_parsing test_errors