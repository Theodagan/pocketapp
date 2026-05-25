import { Injectable } from '@angular/core';
import PocketBase from 'pocketbase';
import { environment } from '../../../environments/environment';

declare global {
  interface Window {
    __APP_CONFIG?: { pocketBaseUrl?: string };
  }
}

@Injectable({ providedIn: 'root' })
export class PocketbaseClientService {
  readonly client = new PocketBase(
    window.__APP_CONFIG?.pocketBaseUrl ?? environment.pocketBaseUrl,
  );
}
