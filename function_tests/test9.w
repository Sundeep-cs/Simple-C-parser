func println(item)
{
	print item;
	print "\n";
}

func something(num1, num2, bool, str1, str2)
{
	if(bool)
	{
		if(num1+num2>362){println(str1);}
		else{println(str2);}
	}
	else
	{
		if(num1-num2 == 0){println(str2);println(str1);}
	}
}

var str1 = "bob";
var str2 = "joe";

something(3*8*9*4, -100*2, true, str2, str1);
something(-200, -100*2, false, str2, str1);
