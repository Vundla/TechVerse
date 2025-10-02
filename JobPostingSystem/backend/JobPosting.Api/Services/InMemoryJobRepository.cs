using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Linq;
using JobPosting.Api.Models;

namespace JobPosting.Api.Services
{
    public class InMemoryJobRepository : IJobRepository
    {
        private readonly ConcurrentDictionary<Guid, Job> _jobs = new();

        public InMemoryJobRepository()
        {
            // seed with some tech jobs
            var seed = new[]
            {
                new Job{ Title = "Software Developer", Company = "TechCorp", Type = "Full-Time", Location = "Remote", Description = "Build web apps", ClosingDate = DateTime.UtcNow.AddDays(30) },
                new Job{ Title = "AI Engineer", Company = "AI Labs", Type = "Full-Time", Location = "Cape Town", Description = "Work on ML models", ClosingDate = DateTime.UtcNow.AddDays(20) },
                new Job{ Title = "IT Support", Company = "SupportNow", Type = "Part-Time", Location = "Johannesburg", Description = "Helpdesk support", ClosingDate = DateTime.UtcNow.AddDays(15) }
            };

            foreach (var j in seed) _jobs[j.Id] = j;
        }

        public void Add(Job job)
        {
            _jobs[job.Id] = job;
        }

        public bool Delete(Guid id)
        {
            return _jobs.TryRemove(id, out _);
        }

        public Job Get(Guid id)
        {
            _jobs.TryGetValue(id, out var job);
            return job;
        }

        public IEnumerable<Job> GetAll()
        {
            return _jobs.Values.OrderBy(j => j.Title);
        }

        public IEnumerable<Job> Filter(string type, string location)
        {
            var q = _jobs.Values.AsEnumerable();
            if (!string.IsNullOrWhiteSpace(type)) q = q.Where(j => j.Type.Equals(type, StringComparison.OrdinalIgnoreCase));
            if (!string.IsNullOrWhiteSpace(location)) q = q.Where(j => j.Location?.IndexOf(location, StringComparison.OrdinalIgnoreCase) >= 0);
            return q.OrderBy(j => j.Title);
        }
    }
}
