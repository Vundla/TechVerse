using JobPosting.Api.Models;
using System.Collections.Generic;

namespace JobPosting.Api.Services
{
    public interface IAuthService
    {
        User Register(User user);
        User Login(string email, string password);
        IEnumerable<User> GetAll();
    }
}
