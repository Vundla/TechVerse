using System;
using System.ComponentModel.DataAnnotations;

namespace JobPosting.Api.Dtos
{
    public class CreateJobDto
    {
        [Required]
        public string Title { get; set; }

        public string Description { get; set; }

        public string Location { get; set; }

        [Required]
        public string Type { get; set; }

        [Required]
        public DateTime ClosingDate { get; set; }

        public string Company { get; set; }
    }
}
