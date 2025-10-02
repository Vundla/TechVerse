import { Injectable } from '@angular/core';
@Injectable({ providedIn: 'root' })
export class LocalStorageService {
  private jobsKey = 'techverse_jobs_v1';
  getJobs(){ try { return JSON.parse(localStorage.getItem(this.jobsKey) || '[]'); } catch { return []; } }
  saveJobs(j){ localStorage.setItem(this.jobsKey, JSON.stringify(j)); }
}
