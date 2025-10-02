import { NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';

// Minimal AppModule kept for compatibility with any tooling that still imports it.
// IMPORTANT: Do NOT add standalone components to `declarations` — keep them standalone.
@NgModule({
	imports: [BrowserModule]
})
export class AppModule {}
