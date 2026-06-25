import { Component, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { IonButton, IonContent, IonIcon, IonInput, IonSpinner } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { close, eyeOutline, personOutline } from 'ionicons/icons';
import { AuthViewModel } from '../../viewModel/auth.viewmodel';

@Component({
  selector: 'app-registro',
  templateUrl: './registro.page.html',
  styleUrls: ['./registro.page.scss'],
  imports: [FormsModule, RouterLink, IonButton, IonContent, IonIcon, IonInput, IonSpinner],
})
export class RegistroPage {
  readonly vm = inject(AuthViewModel);
  nombreCompleto = '';
  email = '';
  telefono = '';
  password = '';
  mostrarPassword = false;

  constructor() {
    addIcons({ close, eyeOutline, personOutline });
  }

  registrar(): void {
    this.vm.registro({
      nombreCompleto: this.nombreCompleto,
      email: this.email,
      telefono: this.telefono,
      password: this.password,
    });
  }
}
