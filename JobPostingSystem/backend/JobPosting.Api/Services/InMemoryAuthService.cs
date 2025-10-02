using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using JobPosting.Api.Models;

namespace JobPosting.Api.Services
{
    public class InMemoryAuthService : IAuthService
    {
        private readonly ConcurrentDictionary<string, User> _users = new();

        public InMemoryAuthService()
        {
            // seed an admin
            var admin = new User { FirstName = "Admin", LastName = "User", Email = "admin@local", Role = "admin", Password = "admin" };
            _users[admin.Email.ToLower()] = admin;
        }

        public User Register(User user)
        {
            var email = user.Email.ToLower();
            if (_users.ContainsKey(email)) throw new InvalidOperationException("Email already registered");

            // validate email by role
            if (!IsEmailAllowedForRole(email, user.Role)) throw new InvalidOperationException("Email not allowed for role");

            _users[email] = user;
            return user;
        }

        public IEnumerable<User> GetAll() => _users.Values;

        public User Login(string email, string password)
        {
            if (!_users.TryGetValue(email.ToLower(), out var user)) return null;
            return user.Password == password ? user : null;
        }

        private bool IsEmailAllowedForRole(string email, string role)
        {
            if (role.Equals("seeker", StringComparison.OrdinalIgnoreCase))
            {
                return email.EndsWith("@gmail.com", StringComparison.OrdinalIgnoreCase);
            }

            if (role.Equals("recruiter", StringComparison.OrdinalIgnoreCase))
            {
                // recruiter must be firstname.lastname@domain.tld
                return Regex.IsMatch(email, "^[a-zA-Z]+\\.[a-zA-Z]+@.+\\..+$");
            }

            if (role.Equals("employer", StringComparison.OrdinalIgnoreCase))
            {
                // employer allowed: gmail, outlook, or company email
                return email.EndsWith("@gmail.com", StringComparison.OrdinalIgnoreCase)
                    || email.EndsWith("@outlook.com", StringComparison.OrdinalIgnoreCase)
                    || Regex.IsMatch(email, "^.+@.+\\..+$");
            }

            return false;
        }
    }
}
