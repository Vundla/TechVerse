import { Routes } from '@angular/router';
import { LoginComponent } from './pages/login/login.component';
import { RegisterComponent } from './pages/register/register.component';
import { JobListComponent } from './pages/job-list/job-list.component';
import { JobFormComponent } from './pages/job-form/job-form.component';
import { DashboardComponent } from './pages/dashboard/dashboard.component';
import { AssessmentComponent } from './pages/assessment/assessment.component';
import { ApplicationsListComponent } from './pages/applications-list/applications-list.component';

export const routes: Routes = [
  { path: '', redirectTo: 'jobs', pathMatch: 'full' },
  { path: 'login', component: LoginComponent },
  { path: 'register', component: RegisterComponent },
  { path: 'jobs', component: JobListComponent },
  { path: 'jobs/new', component: JobFormComponent },
  { path: 'applications', component: ApplicationsListComponent },
  { path: 'dashboard', component: DashboardComponent },
  { path: 'assessment', component: AssessmentComponent },
  { path: '**', redirectTo: 'jobs' }
];
