JobPostingSystem
=================

This workspace contains two main apps:

- backend/JobPosting.Api — ASP.NET Core Web API (in-memory by default)
- frontend/techverse — Angular frontend (development mode)

There is a small legacy backup at `frontend/legacy_src_backup` containing older stub services.

Start the backend:

```powershell
cd backend/JobPosting.Api
dotnet run --urls http://localhost:5000
```

Start the frontend (Angular):

```powershell
cd frontend/techverse
npm install
npm start
```

Notes:
- Keep secrets out of source. Use `.env` or `src/assets/env.js` locally only.
