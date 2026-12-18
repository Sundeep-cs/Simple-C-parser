func one(ele)
{
    print ele;
}
func two(elem)
{
    one("1");
    print elem;
}
func three(ele)
{
    two(true);
    print ele;
}
func four(ele)
{
    three("3");
    print ele;
}
func five(elem)
{
    four(4);
    three(elem);
}

five("_-_");