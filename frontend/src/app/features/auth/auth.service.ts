import { Injectable, computed, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { RecordModel } from 'pocketbase';
import { PocketbaseClientService } from '../../shared/infrastructure/pocketbase-client.service';
import { AuthUser, LoginPayload, RegisterPayload } from './auth.models';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly pb = inject(PocketbaseClientService).client;
  private readonly router = inject(Router);
  private readonly userSignal = signal<AuthUser | null>(this.toAuthUser(this.pb.authStore.model));

  readonly user = this.userSignal.asReadonly();
  readonly isAuthenticated = computed(() => this.pb.authStore.isValid && this.userSignal() !== null);

  constructor() {
    this.pb.authStore.onChange(() => {
      this.userSignal.set(this.toAuthUser(this.pb.authStore.model));
    }, true);
  }

  async login(payload: LoginPayload) {
    await this.pb.collection('users').authWithPassword(payload.email, payload.password);
  }

  async register(payload: RegisterPayload) {
    await this.pb.collection('users').create({
      email: payload.email,
      password: payload.password,
      passwordConfirm: payload.passwordConfirm,
      name: payload.name,
    });

    await this.login(payload);
  }

  logout() {
    this.pb.authStore.clear();
    void this.router.navigateByUrl('/login');
  }

  private toAuthUser(model: RecordModel | null): AuthUser | null {
    if (!model) {
      return null;
    }

    return {
      id: model.id,
      email: String(model['email'] ?? ''),
      name: model['name'] ? String(model['name']) : undefined,
    };
  }
}
