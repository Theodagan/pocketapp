import { Routes } from '@angular/router';
import { authGuard } from '../auth/auth.guard';
import { DashboardComponent } from './dashboard.component';

export const dashboardRoutes: Routes = [
  { path: '', component: DashboardComponent, canActivate: [authGuard] },
];
