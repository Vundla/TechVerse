# TechVerse - Job Posting System

## 📋 Project Overview
A full-stack job posting application with authentication, CRUD operations, and modern web technologies.

## 🏗️ Project Structure

```
TechVerse/
├── README.md
├── DEBUG_NOTES.txt
├── ANSWERS.md
├── package.json
├── package-lock.json
│
├── JobPostingAPI/                    # C# .NET API (Legacy)
│   ├── Controllers/
│   ├── Models/
│   ├── Properties/
│   ├── appsettings.json
│   └── Program.cs
│
├── JobPostingSystem/
│   ├── backend/                      # Node.js/Express Backend
│   │   ├── JobPosting.Api/          # .NET Core API
│   │   │   ├── Controllers/
│   │   │   │   ├── AuthController.cs
│   │   │   │   └── JobsController.cs
│   │   │   ├── Models/
│   │   │   │   ├── Job.cs
│   │   │   │   └── User.cs
│   │   │   ├── Services/
│   │   │   │   ├── IAuthService.cs
│   │   │   │   ├── IJobRepository.cs
│   │   │   │   ├── InMemoryAuthService.cs
│   │   │   │   └── InMemoryJobRepository.cs
│   │   │   ├── Dtos/
│   │   │   ├── appsettings.json
│   │   │   └── Program.cs
│   │   ├── server.js                # Express server
│   │   ├── package.json
│   │   └── supabase_schema.sql
│   │
│   └── frontend/                     # Angular Frontend
│       └── techverse/
│           ├── src/
│           │   ├── app/
│           │   │   ├── app.component.ts
│           │   │   ├── app.component.html
│           │   │   ├── app.routes.ts
│           │   │   └── app.config.ts
│           │   ├── environments/
│           │   ├── index.html
│           │   ├── main.ts
│           │   └── styles.css
│           ├── angular.json
│           ├── package.json
│           └── tsconfig.json
│
└── jobpostingapi/                    # Alternative API structure
    └── package.json
```

---

## 🚀 Technologies Used

### Backend
- **C# .NET Core 8.0** - RESTful API
- **Node.js/Express** - Alternative backend server
- **Supabase** - Database (PostgreSQL)
- **JWT** - Authentication

### Frontend
- **Angular 20.3** - Frontend framework
- **TypeScript** - Type-safe JavaScript
- **CSS** - Styling
- **Axios** - HTTP client

### Tools & Services
- **Git/GitHub** - Version control
- **Render** - Deployment platform
- **VS Code** - IDE
- **Angular CLI** - Development tools

---

## 📦 Installation & Setup

### Prerequisites
- Node.js (v18+)
- .NET SDK 8.0
- Git
- Angular CLI (`npm install -g @angular/cli`)

### Backend Setup (.NET)

```powershell
cd JobPostingSystem/backend/JobPosting.Api
dotnet restore
dotnet run
```

Backend runs on: `http://localhost:5000`

### Backend Setup (Node.js)

```powershell
cd JobPostingSystem/backend
npm install
npm start
```

### Frontend Setup

```powershell
cd JobPostingSystem/frontend/techverse
npm install
ng serve
```

Frontend runs on: `http://localhost:4200`

---

## 🔑 Environment Variables

Create `.env` files in respective directories:

### Backend `.env`
```env
PORT=5000
JWT_SECRET=your_secret_key_here
SUPABASE_URL=your_supabase_url
SUPABASE_KEY=your_supabase_key
```

### Frontend `.env`
```env
API_URL=http://localhost:5000
```

---

## 🌐 API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user

### Jobs
- `GET /api/jobs` - Get all jobs
- `GET /api/jobs/:id` - Get job by ID
- `POST /api/jobs` - Create new job (Auth required)
- `PUT /api/jobs/:id` - Update job (Auth required)
- `DELETE /api/jobs/:id` - Delete job (Auth required)

---

## 🧪 Testing

### Run Unit Tests
```powershell
# Backend (.NET)
dotnet test

# Frontend (Angular)
ng test
```

### Run E2E Tests
```powershell
ng e2e
```

### Test Files Location
- Backend: `JobPosting.Api.Tests/`
- Frontend: `src/app/**/*.spec.ts`

---

## 🏗️ Building for Production

### Frontend Build
```bash
ng build
```

This compiles your project and stores optimized build artifacts in the `dist/` directory.

### Backend Build
```bash
dotnet publish -c Release
```

---

## 🐛 Debugging

See `DEBUG_NOTES.txt` for common issues and solutions.

### Common Issues:
1. **CORS errors** - Ensure CORS is configured in backend
2. **Port conflicts** - Check if ports 5000/4200 are available
3. **Missing dependencies** - Run `npm install` or `dotnet restore`
4. **Angular CLI errors** - Update to latest: `npm install -g @angular/cli@latest`

---

## 📝 Part 5 – General Development Questions

### 1. What's the difference between synchronous and asynchronous code?

**Synchronous Code:**
- Executes line by line, blocking further execution until current operation completes
- Example: Reading a file synchronously blocks the program until file is read

```javascript
// Synchronous
const data = fs.readFileSync('file.txt');
console.log(data); // Waits for file to be read
```

**Asynchronous Code:**
- Allows program to continue executing while waiting for operations to complete
- Uses callbacks, promises, or async/await
- Non-blocking execution

```javascript
// Asynchronous
fs.readFile('file.txt', (err, data) => {
  console.log(data); // Executes when ready
});
console.log('This runs immediately');
```

**Benefits of Async:**
- Better performance
- Improved user experience
- Efficient resource utilization

---

### 2. Why is database normalization important?

**Database Normalization** organizes data to reduce redundancy and improve integrity.

**Benefits:**
1. **Eliminates Data Redundancy** - Same data not stored multiple times
2. **Ensures Data Integrity** - Updates happen in one place
3. **Improves Query Performance** - Smaller, organized tables
4. **Reduces Storage Space** - No duplicate data
5. **Easier Maintenance** - Logical data structure

**Normal Forms:**
- **1NF:** Eliminate repeating groups
- **2NF:** Remove partial dependencies
- **3NF:** Remove transitive dependencies

**Example:**
```
// Before Normalization
Users: [id, name, email, job_title, job_company, job_location]

// After Normalization
Users: [id, name, email]
Jobs: [id, user_id, title, company, location]
```

---

### 3. Explain dependency injection in simple terms.

**Dependency Injection (DI)** is a design pattern where objects receive their dependencies from external sources rather than creating them internally.

**Simple Analogy:**
Instead of making your own coffee at home, a barista (injector) brings you coffee. You don't need to know how to make it.

**Without DI:**
```csharp
public class JobService {
    private JobRepository _repo = new JobRepository(); // Tightly coupled
}
```

**With DI:**
```csharp
public class JobService {
    private IJobRepository _repo;
    
    public JobService(IJobRepository repo) { // Injected
        _repo = repo;
    }
}
```

**Benefits:**
- **Loose Coupling** - Classes don't depend on concrete implementations
- **Testability** - Easy to mock dependencies for testing
- **Flexibility** - Swap implementations easily
- **Maintainability** - Changes in one class don't affect others

**Types:**
1. Constructor Injection (most common)
2. Property Injection
3. Method Injection

---

### 4. How do you secure API endpoints?

**Security Measures:**

**1. Authentication & Authorization**
```csharp
[Authorize] // Requires authentication
public IActionResult GetSecureData() { }

[Authorize(Roles = "Admin")] // Role-based
public IActionResult DeleteJob() { }
```

**2. JWT Tokens**
- Stateless authentication
- Include in Authorization header
```
Authorization: Bearer <token>
```

**3. HTTPS/TLS**
- Encrypt data in transit
- Prevent man-in-the-middle attacks

**4. Input Validation**
```csharp
[Required]
[StringLength(100)]
public string Title { get; set; }
```

**5. Rate Limiting**
- Prevent brute force attacks
- Limit requests per IP/user

**6. CORS Configuration**
```csharp
builder.Services.AddCors(options => {
    options.AddPolicy("AllowSpecificOrigin",
        builder => builder.WithOrigins("https://myapp.com"));
});
```

**7. API Keys**
- Identify and authenticate API consumers

**8. SQL Injection Prevention**
- Use parameterized queries
- ORM frameworks (Entity Framework)

**9. Security Headers**
```
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
Content-Security-Policy: default-src 'self'
```

**10. Logging & Monitoring**
- Track suspicious activities
- Monitor failed authentication attempts

---

### 5. What's the difference between unit testing and integration testing?

**Unit Testing:**
- Tests individual components in isolation
- Fast execution
- Tests smallest testable parts (methods, functions)
- Uses mocks/stubs for dependencies

```csharp
[Test]
public void AddJob_ValidInput_ReturnsJob() {
    // Arrange
    var mockRepo = new Mock<IJobRepository>();
    var service = new JobService(mockRepo.Object);
    
    // Act
    var result = service.AddJob(new Job { Title = "Developer" });
    
    // Assert
    Assert.IsNotNull(result);
}
```

**Integration Testing:**
- Tests multiple components working together
- Slower execution
- Tests interactions between modules
- Uses real dependencies (database, APIs)

```csharp
[Test]
public void JobsController_CreateAndRetrieve_Success() {
    // Tests controller + service + database together
    var response = _client.PostAsync("/api/jobs", jobData);
    var getResponse = _client.GetAsync("/api/jobs/1");
    
    Assert.AreEqual(HttpStatusCode.OK, getResponse.StatusCode);
}
```

| **Aspect** | **Unit Testing** | **Integration Testing** |
|-----------|-----------------|------------------------|
| **Scope** | Single component | Multiple components |
| **Speed** | Very fast | Slower |
| **Dependencies** | Mocked | Real |
| **Purpose** | Verify logic | Verify interaction |
| **When to Run** | Every commit | Before deployment |
| **Cost** | Low | Higher |

**Best Practice:** Use both!
- Unit tests for business logic (70%)
- Integration tests for workflows (20%)
- End-to-end tests for critical paths (10%)

---

## 🚀 Deployment

### Deploy to Render

**Backend:**
1. Connect GitHub repo to Render
2. Set build command: `dotnet publish -c Release`
3. Set start command: `dotnet JobPosting.Api.dll`
4. Add environment variables

**Frontend:**
1. Build: `ng build`
2. Deploy static site from `dist/techverse/browser` folder
3. Configure routing for SPA

---

## 📚 Angular CLI Commands Reference

### Development
```bash
ng serve                    # Start dev server
ng serve --open            # Start and open browser
ng serve --port 4300       # Custom port
```

### Code Generation
```bash
ng generate component name     # Create component
ng generate service name       # Create service
ng generate module name        # Create module
ng generate --help            # See all options
```

### Testing
```bash
ng test                    # Run unit tests
ng test --code-coverage   # With coverage report
ng e2e                     # Run e2e tests
```

### Building
```bash
ng build                   # Development build
ng build --configuration production  # Production build
ng build --watch          # Build on file changes
```

---

## 👥 Contributors
- **Vundla Mandlenkosi** - Full Stack Developer

---

## 📧 Contact
- Email: vundlamandlenkosi0@gmail.com
- GitHub: [@Vundla](https://github.com/Vundla)

---

## 📄 License
This project is for educational purposes.

---

## 🎯 Presentation Notes

**Key Points to Cover:**
1. Architecture overview (frontend + backend)
2. Authentication flow
3. CRUD operations implementation
4. Security measures implemented
5. Testing strategy
6. Debugging challenges faced
7. Deployment process

**Demo Flow:**
1. Show running application
2. Register/Login
3. Create/Edit/Delete jobs
4. Show API responses
5. Demonstrate error handling
6. Walk through code structure

---

## 📖 Additional Resources

For more information on using the Angular CLI:
- [Angular CLI Overview and Command Reference](https://angular.dev/tools/cli)
- [Angular Documentation](https://angular.dev)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/)

---

**Created with ❤️ for TechVerse Assessment**
