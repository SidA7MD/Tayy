using Thiyabi.Domain;

namespace Thiyabi.UnitTests;

public class RoutePathTests
{
    private static readonly Place Start = new(18.08, -15.97);

    [Fact]
    public void Points_on_one_road_are_visited_one_after_the_other()
    {
        Place[] points = [new(18.12, -15.97), new(18.09, -15.97), new(18.14, -15.97), new(18.10, -15.97)];

        Assert.Equal([1, 3, 0, 2], RoutePath.From(Start, points));
        Assert.Empty(RoutePath.From(Start, []));
    }

    [Fact]
    public void The_way_is_never_longer_than_going_to_the_nearest_each_time()
    {
        // The nearest first would leave the point behind the start for the end.
        Place[] points = [new(18.085, -15.97), new(18.074, -15.97), new(18.10, -15.97), new(18.13, -15.97)];

        var path = RoutePath.From(Start, points);

        Assert.Equal([0, 1, 2, 3], path.Order());
        Assert.Equal(1, path[0]);
    }

    [Fact]
    public void One_more_point_goes_where_it_costs_the_least()
    {
        Place[] path = [new(18.09, -15.97), new(18.12, -15.97)];

        Assert.Equal(1, RoutePath.Cheapest(path, new(18.10, -15.97), 0, 2));
        Assert.Equal(2, RoutePath.Cheapest(path, new(18.13, -15.97), 0, 2));
        Assert.Equal(2, RoutePath.Cheapest(path, path[1], 0, 2)); // the same door: after the one that was there
        Assert.Equal(0, RoutePath.Cheapest([], Start, 0, 0));
    }
}
