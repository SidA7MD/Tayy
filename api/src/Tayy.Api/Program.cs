using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Database;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddDbContext<TayyDb>(options => options.UseNpgsql(
    builder.Configuration.GetConnectionString("Main"),
    npgsql => npgsql.UseNetTopologySuite()));

var app = builder.Build();

app.Run();
