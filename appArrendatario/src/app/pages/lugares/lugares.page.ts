import { CurrencyPipe } from '@angular/common';
import { Component, OnInit, effect, inject } from '@angular/core';
import { RouterLink } from '@angular/router';
import {
  IonButton,
  IonContent,
  IonIcon,
  IonSpinner, IonImg } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { add, home, logOutOutline, locationOutline } from 'ionicons/icons';
import { AuthViewModel } from '../../viewModel/auth.viewmodel';
import { LugaresViewModel } from '../../viewModel/lugares.viewmodel';
import { RemoteImageDirective } from '../../directives/remote-image.directive';

@Component({
  selector: 'app-lugares',
  templateUrl: './lugares.page.html',
  styleUrls: ['./lugares.page.scss'],
  imports: [CurrencyPipe, RouterLink, IonButton, IonContent, IonIcon, IonSpinner, RemoteImageDirective],
})
export class LugaresPage implements OnInit {
  readonly vm = inject(LugaresViewModel);
  readonly authVm = inject(AuthViewModel);
   readonly fallback = 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?auto=format&fit=crop&w=900&q=80';

  constructor() {
    addIcons({ add, home, logOutOutline, locationOutline });
    effect(() => {
      console.log(this.vm.lugares());
    });
  }

  ngOnInit(): void {
    this.vm.cargarMisLugares();
  }

  ionViewWillEnter(): void {
    this.vm.cargarMisLugares();
  }
}
