run: compile run-test

compile:
	ghc --make Main.hs -o w

test:
	./w -d test.w
clean:
	rm *.o *.hi *.w w
run-test:
	bash test_cases.sh
