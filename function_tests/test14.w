func recur1(i, x1, x2)
{
    if ((i!=0) && (i!=1))
    {
        var div = i/2;
        var remainder = i - div*2;
        if (remainder==0)
        {
            print x1;
            recur2(i-1, x1, x2);
        }
        else
        {
            recur2(i, x1, x2);
        }
    }
}
func recur2(i, x1, x2)
{
    if ((i!=0) && (i!=1))
    {
        var div = i/2;
        var remainder = i - div*2;
        if (remainder==1)
        {
            print x2;
            recur1(i-1, x1, x2);
        }
        else
        {
            recur1(i, x1, x2);
        }
    }
}
recur1(10, ".", "-");