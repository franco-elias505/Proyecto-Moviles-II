import { CurrencyPipe, DatePipe } from '@angular/common';
import { Component, OnInit, inject } from '@angular/core';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { IonContent, IonIcon, IonSpinner } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { arrowBack, calendarOutline, moonOutline } from 'ionicons/icons';
import { ReservasViewModel } from '../../viewModel/reservas.viewmodel';
import { RemoteImageDirective } from '../../directives/remote-image.directive';

@Component({
  selector: 'app-reservas',
  templateUrl: './reservas.page.html',
  styleUrls: ['./reservas.page.scss'],
  imports: [CurrencyPipe, DatePipe, RouterLink, IonContent, IonIcon, IonSpinner, RemoteImageDirective],
})
export class ReservasPage implements OnInit {
  readonly vm = inject(ReservasViewModel);
  private readonly route = inject(ActivatedRoute);
  readonly fallback = 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=900&q=80';

  constructor() {
    addIcons({ arrowBack, calendarOutline, moonOutline });
  }

  ngOnInit(): void {
    const id = Number(this.route.snapshot.paramMap.get('id'));
    if (Number.isFinite(id) && id > 0) {
      this.vm.cargar(id);
    }
  }
}
