func printSpace(item)
{
	print item;
	print " ";
}

func printXtimesN(x, n)
{
	var i=0;
	while(i<n)
	{
		printSpace(x);
		i = i+1;
	}
}

printXtimesN("H", 2);
printXtimesN("E", 3);
printXtimesN("L", 6);
printXtimesN("O", 2);

