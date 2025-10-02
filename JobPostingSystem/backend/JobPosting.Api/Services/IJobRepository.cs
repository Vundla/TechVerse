using System;
using System.Collections.Generic;
using JobPosting.Api.Models;

namespace JobPosting.Api.Services
{
    public interface IJobRepository
    {
        IEnumerable<Job> GetAll();
        IEnumerable<Job> Filter(string type, string location);
        Job Get(Guid id);
        void Add(Job job);
        bool Delete(Guid id);
    }
}
