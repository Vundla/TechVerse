using System;

namespace JobPosting.Api.Models
{
    public class User
    {
        public Guid Id { get; set; } = Guid.NewGuid();
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Email { get; set; }
        public string Role { get; set; } // seeker, employer, recruiter, admin
        public string Phone { get; set; }
        // NOTE: For demo only — store password hash in real apps
        public string Password { get; set; }
    }
}
