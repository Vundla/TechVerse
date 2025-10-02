using System;

namespace JobPosting.Api.Models
{
    public class Job
    {
        public Guid Id { get; set; } = Guid.NewGuid();
        public string Title { get; set; }
        public string Description { get; set; }
        public string Location { get; set; }
        public string Type { get; set; }
        public DateTime ClosingDate { get; set; }
        public string Company { get; set; }
    }
}
