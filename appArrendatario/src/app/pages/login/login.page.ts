import { Component, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import {
  IonButton,
  IonContent,
  IonIcon,
  IonInput,
  IonSpinner,
} from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { mailOutline, lockClosedOutline, compass } from 'ionicons/icons';
import { AuthViewModel } from '../../viewModel/auth.viewmodel';

@Component({
  selector: 'app-login',
  templateUrl: './login.page.html',
  styleUrls: ['./login.page.scss'],
  imports: [FormsModule, RouterLink, IonButton, IonContent, IonIcon, IonInput, IonSpinner],
})
export class LoginPage {
  readonly vm = inject(AuthViewModel);
  email = '';
  password = '';

  constructor() {
    addIcons({ mailOutline, lockClosedOutline, compass });
  }

  ingresar(): void {
    this.vm.login({ email: this.email, password: this.password });
  }
}
