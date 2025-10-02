# 🔧 TROUBLESHOOTING GUIDE
## TechVerse Job Portal - Quick Fixes

---

## 🚨 COMMON ISSUES & SOLUTIONS

### Issue 1: Application Not Loading
**Symptoms**: Blank page at http://localhost:4200

**Solutions**:
1. Check if dev server is running in terminal
2. Look for errors in terminal output
3. Check browser console (F12) for errors
4. Try hard refresh: Ctrl+Shift+R (Windows) or Cmd+Shift+R (Mac)
5. Clear browser cache and reload

**Quick Fix**:
```bash
# In terminal, press Ctrl+C to stop server
npm start
```

---

### Issue 2: No Jobs Showing
**Symptoms**: Job list page is empty

**Solutions**:
1. Open browser console (F12)
2. Run this command:
```javascript
localStorage.clear();
location.reload();
```
3. Sample data will reload automatically

**Why it happens**: LocalStorage might have been cleared or corrupted

---

### Issue 3: Filters Not Working
**Symptoms**: Typing in filter inputs doesn't update results

**Solutions**:
1. Check if there are any jobs loaded (see Issue 2)
2. Try selecting a category from dropdown
3. Refresh the page
4. Check browser console for errors

**Quick Fix**: Refresh page (F5)

---

### Issue 4: Modal Won't Open
**Symptoms**: Clicking job card doesn't show detail modal

**Solutions**:
1. Try clicking a different job card
2. Check browser console for errors
3. Refresh the page
4. Ensure JavaScript is enabled in browser

**Quick Fix**: Hard refresh (Ctrl+Shift+R)

---

### Issue 5: "Apply Now" Not Working
**Symptoms**: Nothing happens when clicking Apply button

**Solutions**:
1. Make sure you're logged in as a "seeker"
2. Check browser console for errors
3. Try logging out and back in
4. Check if currentUser exists in AuthService

**How to verify**:
```javascript
// In browser console
console.log(localStorage.getItem('techverse_current_user'));
```

---

### Issue 6: Applications Page Empty
**Symptoms**: No applications showing even after applying

**Solutions**:
1. Check localStorage:
```javascript
console.log(localStorage.getItem('applications'));
```
2. Apply to a job again
3. Navigate to Applications page again
4. Check if logged in with correct role

---

### Issue 7: Status Update Not Working
**Symptoms**: Clicking status buttons doesn't change application status

**Solutions**:
1. Make sure you're logged in as employer/recruiter (not seeker)
2. Check browser console for errors
3. Refresh the page
4. Try a different application

---

### Issue 8: Job Posting Form Submit Fails
**Symptoms**: Form doesn't submit or shows error

**Solutions**:
1. Check if all required fields are filled
2. Ensure title, company, category, location, description, closingDate are provided
3. Check browser console for errors
4. Try removing dynamic fields and re-adding

---

### Issue 9: Port 4200 Already in Use
**Symptoms**: Error when starting server: "Port 4200 is already in use"

**Solutions**:

**Windows**:
```powershell
# Find process using port 4200
netstat -ano | findstr :4200

# Kill the process (replace PID with actual number)
taskkill /PID <PID> /F

# Start server again
npm start
```

**Alternative**: Use different port
```bash
ng serve --port 4201
```

---

### Issue 10: Build Errors
**Symptoms**: npm start shows compilation errors

**Solutions**:
1. Check which file has the error
2. Look at line number in error message
3. Common fixes:
   - Missing import statement
   - Typo in variable name
   - Missing closing bracket

**Nuclear option**:
```bash
# Delete node_modules and reinstall
rm -rf node_modules
npm install
npm start
```

---

## 🆘 EMERGENCY PROCEDURES

### Emergency 1: Complete Application Failure
**If nothing works and presentation is in 5 minutes**:

1. Open PRESENTATION_GUIDE.md
2. Show documentation instead of live demo
3. Walk through code in VS Code:
   - Show component structure
   - Explain architecture
   - Display code quality
4. Show screenshots if available

---

### Emergency 2: Network/Backend Issues
**If trying to connect to backend and getting errors**:

The app already falls back to LocalStorage automatically!
Just ensure localStorage has data:
```javascript
localStorage.setItem('techverse_jobs_v1', JSON.stringify([...]));
```

---

### Emergency 3: Browser Compatibility Issues
**If application looks broken in specific browser**:

1. Switch to Chrome (best compatibility)
2. Clear cache and cookies
3. Disable browser extensions
4. Try incognito/private mode

---

## 🔍 DIAGNOSTIC COMMANDS

### Check Application Status
```javascript
// In browser console (F12)

// Check if jobs loaded
console.log('Jobs:', localStorage.getItem('techverse_jobs_v1'));

// Check if logged in
console.log('User:', localStorage.getItem('techverse_current_user'));

// Check applications
console.log('Apps:', localStorage.getItem('applications'));

// Check all localStorage
console.log('All data:', localStorage);
```

---

### Check Server Status
```bash
# In terminal

# Check if process running
netstat -ano | findstr :4200

# Check Angular version
ng version

# Check npm version
npm --version

# Check node version
node --version
```

---

## 🎯 PRE-PRESENTATION CHECKS

### 5 Minutes Before
- [ ] Open http://localhost:4200
- [ ] Verify 5 jobs are visible
- [ ] Test one filter (type "developer")
- [ ] Click one job card (modal should open)
- [ ] Close modal (X button)
- [ ] Check navigation links work

### If Any Check Fails
1. Refresh page (F5)
2. Clear localStorage and refresh
3. Restart dev server
4. Use backup plan (show docs)

---

## 💡 PREVENTIVE MEASURES

### Before Presentation
1. **Don't close terminal** (keep server running)
2. **Don't close browser** (keep tab open)
3. **Don't clear cache** right before demo
4. **Don't update npm packages**
5. **Don't make code changes** during presentation

### During Presentation
1. **Don't refresh** unless necessary
2. **Don't open dev tools** unless showing console
3. **Don't resize too aggressively** (test responsive at end)
4. **Keep browser zoom at 100%**

---

## 🆘 CONTACT & RESOURCES

### Documentation Files (In Order of Priority)
1. **QUICK_REFERENCE.md** - Single page demo guide
2. **PRESENTATION_GUIDE.md** - Full presentation script
3. **COMPLETION_REPORT.md** - Complete project overview
4. **TROUBLESHOOTING_GUIDE.md** - This file

### Useful Links
- Application: http://localhost:4200
- Angular Docs: https://angular.io
- TypeScript Docs: https://typescriptlang.org

---

## 🎬 BACKUP DEMO PLAN

### If Live Demo Completely Fails

**Plan A**: Show Code Tour
1. Open VS Code
2. Show component structure
3. Walk through one component (job-list)
4. Show service architecture
5. Display models
6. Explain routing

**Plan B**: Documentation Walkthrough
1. Open COMPLETION_REPORT.md
2. Walk through features list
3. Show file structure
4. Discuss architecture
5. Share technical achievements

**Plan C**: Slides/Whiteboard
1. Draw architecture diagram
2. Explain component relationships
3. Discuss data flow
4. Technical stack overview
5. Future roadmap

---

## ✅ FINAL CONFIDENCE CHECKLIST

Before presentation, verify:
- [ ] Dev server running (terminal open)
- [ ] Application loads (http://localhost:4200)
- [ ] Jobs visible (should see 5)
- [ ] No console errors (F12 check)
- [ ] Browser at 100% zoom
- [ ] Network tab closed (cleaner demo)
- [ ] This guide open for reference

---

## 🎯 REMEMBER

### If Something Breaks
1. **Don't panic** - You have backup plans
2. **Don't rush** - Take a breath
3. **Acknowledge it** - "Let me refresh this"
4. **Move on** - Show docs if needed

### You Have
✅ Working application
✅ Comprehensive documentation
✅ Backup demo plans
✅ Code to show
✅ Knowledge to explain

### Most Important
**The code is solid. The features are implemented. The documentation is thorough.**
Even if the demo has hiccups, your work speaks for itself!

---

## 🚀 YOU'VE GOT THIS!

*"The best demo is the one where you're confident, prepared, and ready to adapt."*

---

*Troubleshooting Guide Last Updated: October 2, 2025 at 4:50 AM*
*Remember: Breathe, smile, and show what you've built!*
