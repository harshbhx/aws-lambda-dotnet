using System.Threading.Tasks;
using Amazon.Lambda.Annotations;
using Amazon.Lambda.Core;
using Amazon.Lambda.SQSEvents;
using Microsoft.Extensions.DependencyInjection;

[assembly: LambdaSerializer(typeof(Amazon.Lambda.Serialization.SystemTextJson.DefaultLambdaJsonSerializer))]

namespace Repro
{
    /// <summary>Payload.</summary>
    public class MyPayload { }

    /// <summary>Handler.</summary>
    public class MyHandler { }

    /// <summary>Processor.</summary>
    public class SqsBatchProcessor<TPayload, THandler> { }

    /// <summary>Startup.</summary>
    [LambdaStartup]
    public class Startup
    {
        /// <summary>Services.</summary>
        public void ConfigureServices(IServiceCollection services) => services.AddScoped<SqsBatchProcessor<MyPayload, MyHandler>>();
    }

    /// <summary>Functions.</summary>
    public class Functions
    {
        /// <summary>The handler from the issue.</summary>
        [LambdaFunction]
        public Task<SQSBatchResponse> Handle(SQSEvent evt, ILambdaContext ctx, [FromServices] SqsBatchProcessor<MyPayload, MyHandler> processor)
            => Task.FromResult(new SQSBatchResponse());
    }
}
