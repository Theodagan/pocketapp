import { Component, input } from '@angular/core';

@Component({
  selector: 'app-form-error',
  standalone: true,
  templateUrl: './form-error.component.html',
})
export class FormErrorComponent {
  message = input<string | null | undefined>();
}
