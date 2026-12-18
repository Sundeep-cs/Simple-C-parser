
func recTesting(i, n, x)
{
    if(i>n){print "done";}
    else{print x; recTesting(i+1, n, x);}
}

recTesting(1, 5, "/_\ ");