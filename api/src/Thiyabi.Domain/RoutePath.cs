namespace Thiyabi.Domain;

/// <summary>A point on the map, in degrees.</summary>
public readonly record struct Place(double Lat, double Lng);

/// <summary>
/// The short way through the stops of one evening, in a straight line: no map service, and good enough for one town.
/// Dispatch may still change the order by hand.
/// </summary>
public static class RoutePath
{
    private const double MetersPerDegree = 111_320;

    /// <summary>The order in which to visit the points, as their indexes: the nearest first, then crossings are undone.</summary>
    public static List<int> From(Place start, IReadOnlyList<Place> points)
    {
        var left = Enumerable.Range(0, points.Count).ToList();
        var path = new List<int>(points.Count);
        for (var at = start; left.Count > 0; at = points[path[^1]])
        {
            var nearest = left.MinBy(i => Meters(at, points[i]));
            left.Remove(nearest);
            path.Add(nearest);
        }

        for (var better = true; better;)
        {
            better = false;
            for (var i = 0; i < path.Count - 1; i++)
            {
                for (var j = i + 1; j < path.Count; j++)
                {
                    var before = i == 0 ? start : points[path[i - 1]];
                    var now = Meters(before, points[path[i]]) + (j + 1 < path.Count ? Meters(points[path[j]], points[path[j + 1]]) : 0);
                    var turned = Meters(before, points[path[j]]) + (j + 1 < path.Count ? Meters(points[path[i]], points[path[j + 1]]) : 0);
                    if (turned < now - 1) // a meter, so that it always ends
                    {
                        path.Reverse(i, j - i + 1);
                        better = true;
                    }
                }
            }
        }

        return path;
    }

    /// <summary>Where one more point lengthens a path the least, between two of its places. The last one when several are equal.</summary>
    public static int Cheapest(IReadOnlyList<Place> path, Place added, int first, int last)
    {
        var best = last;
        var least = double.MaxValue;
        for (var i = first; i <= last; i++)
        {
            var extra = (i > 0 ? Meters(path[i - 1], added) : 0) + (i < path.Count ? Meters(added, path[i]) : 0)
                - (i > 0 && i < path.Count ? Meters(path[i - 1], path[i]) : 0);
            if (extra <= least)
            {
                (best, least) = (i, extra);
            }
        }

        return best;
    }

    public static double Meters(Place a, Place b)
    {
        var east = (b.Lng - a.Lng) * Math.Cos((a.Lat + b.Lat) * Math.PI / 360);
        return Math.Sqrt((east * east) + ((b.Lat - a.Lat) * (b.Lat - a.Lat))) * MetersPerDegree;
    }
}
