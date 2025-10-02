import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { CommonModule } from '@angular/common';
import { AuthService } from './services/auth.service';
import { ThemeService } from './services/theme.service';
import { Router } from '@angular/router';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet, CommonModule],
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.css']
})
export class AppComponent {
  bgOptions = ['bg1','bg2','bg3','cyber1','cyber2','hacked','banner'];

  constructor(public auth: AuthService, public theme: ThemeService, private router: Router) { this.theme.init(); }

  toggleDark() { this.theme.dark = !this.theme.dark; }

  setBg(event: Event) {
    const target = event.target as HTMLSelectElement | null;
    if (!target) return;
    this.theme.background = target.value;
  }

  logout() {
    this.auth.logout();
    this.router.navigate(['/']);
  }
}
