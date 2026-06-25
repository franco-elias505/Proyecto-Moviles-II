import { AfterViewInit, Component, ElementRef, OnInit, ViewChild, effect, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import {
  IonButton,
  IonCheckbox,
  IonContent,
  IonIcon,
  IonInput,
  IonNote,
  IonSpinner,
  IonTextarea,
} from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { arrowBack, calendarOutline, cameraOutline, locateOutline, locationOutline, saveOutline } from 'ionicons/icons';
import { Lugar } from '../../models/lugar.model';
import { LugaresViewModel } from '../../viewModel/lugares.viewmodel';
import { environment } from '../../../environments/environment';
import { RemoteImageDirective } from '../../directives/remote-image.directive';

declare const google: any;

@Component({
  selector: 'app-lugar-form',
  templateUrl: './lugar-form.page.html',
  styleUrls: ['./lugar-form.page.scss'],
  imports: [FormsModule, RouterLink, IonButton, IonCheckbox, IonContent, IonIcon, IonInput, IonNote, IonSpinner, IonTextarea, RemoteImageDirective],
})
export class LugarFormPage implements OnInit, AfterViewInit {
  @ViewChild('mapCanvas') mapCanvas?: ElementRef<HTMLDivElement>;

  readonly vm = inject(LugaresViewModel);
  private readonly route = inject(ActivatedRoute);
  readonly fallback = 'https://images.unsplash.com/photo-1560448204-603b3fc33ddc?auto=format&fit=crop&w=900&q=80';
  private readonly googleMapsApiKey = environment.googleMapsApiKey;

  id?: number;
  private map?: any;
  private marker?: any;
  private geocoder?: any;
  private mapReady = false;
  private mapInitPending = false;
  mapLoadFailed = false;
  direccionSeleccionada = '';
  ubicacionError = '';
  ubicacionLoading = false;
  private fotosPendientes: Array<{ file: File; preview: string }> = [];

  constructor() {
    addIcons({ arrowBack, calendarOutline, cameraOutline, locateOutline, locationOutline, saveOutline });
    effect(() => {
      const lugar = this.vm.lugarActual();
      if (this.mapReady && lugar.latitud != null && lugar.longitud != null) {
        this.setMapPosition(Number(lugar.latitud), Number(lugar.longitud), false);
      }
    });
    effect(() => {
      if (!this.vm.loading()) {
        queueMicrotask(() => this.scheduleMapInit());
      }
    });
  }

  ngOnInit(): void {
    const id = Number(this.route.snapshot.paramMap.get('id'));
    if (Number.isFinite(id) && id > 0) {
      this.id = id;
      this.vm.cargarLugar(id);
    } else {
      this.vm.nuevo();
    }

    this.instalarDetectorErrorGoogle();
  }

  ngAfterViewInit(): void {
    this.scheduleMapInit();
  }

  ionViewDidEnter(): void {
    this.scheduleMapInit();
    this.refreshMapSize();
  }

  get lugar(): Lugar {
    return this.vm.lugarActual();
  }

  guardar(): void {
    this.vm.guardar(
      this.lugar,
      this.fotosPendientes.map((foto) => foto.file),
    );
  }

  agregarFoto(event: Event): void {
    const input = event.target as HTMLInputElement;
    const files = Array.from(input.files ?? []);
    files.forEach((file) => {
      const reader = new FileReader();
      reader.onload = () => {
        const preview = String(reader.result);
        this.fotosPendientes = [...this.fotosPendientes, { file, preview }];
        this.lugar.fotos = [...this.lugar.fotos, preview];
        this.vm.lugarActual.set({ ...this.lugar });
      };
      reader.readAsDataURL(file);
    });
    input.value = '';
  }

  quitarFoto(index: number): void {
    const foto = this.lugar.fotos[index];
    this.fotosPendientes = this.fotosPendientes.filter((pendiente) => pendiente.preview !== foto);
    this.lugar.fotos = this.lugar.fotos.filter((_, current) => current !== index);
    this.vm.lugarActual.set({ ...this.lugar });
  }

  async seleccionarUbicacion(latitud: number, longitud: number): Promise<void> {
    if (!Number.isFinite(latitud) || !Number.isFinite(longitud)) {
      return;
    }

    const lat = Number(latitud.toFixed(7));
    const lng = Number(longitud.toFixed(7));
    this.lugar.latitud = lat;
    this.lugar.longitud = lng;
    this.setMapPosition(latitud, longitud, false);
    await this.obtenerDireccion(lat, lng);
    this.vm.lugarActual.set({ ...this.lugar });
  }

  seleccionarUbicacionFallback(event: MouseEvent): void {
    if (!this.mapLoadFailed) {
      return;
    }

    const target = event.currentTarget as HTMLElement;
    const rect = target.getBoundingClientRect();
    const x = (event.clientX - rect.left) / rect.width;
    const y = (event.clientY - rect.top) / rect.height;
    const centroSantaCruz = { lat: -17.7828703, lng: -63.180618 };
    const rango = 0.08;
    const lat = centroSantaCruz.lat + (0.5 - y) * rango;
    const lng = centroSantaCruz.lng + (x - 0.5) * rango;

    void this.seleccionarUbicacion(lat, lng);
  }

  async usarUbicacionActual(): Promise<void> {
    this.ubicacionError = '';

    if (!navigator.geolocation) {
      this.ubicacionError = 'Este dispositivo no permite obtener la ubicacion.';
      return;
    }

    this.ubicacionLoading = true;
    try {
      const position = await new Promise<GeolocationPosition>((resolve, reject) => {
        navigator.geolocation.getCurrentPosition(resolve, reject, {
          enableHighAccuracy: true,
          timeout: 12000,
          maximumAge: 0,
        });
      });

      await this.seleccionarUbicacion(position.coords.latitude, position.coords.longitude);
    } catch (error) {
      this.ubicacionError = this.obtenerMensajeUbicacion(error);
    } finally {
      this.ubicacionLoading = false;
    }
  }

  actualizarUbicacionManual(): void {
    const lat = Number(this.lugar.latitud);
    const lng = Number(this.lugar.longitud);
    if (!Number.isFinite(lat) || !Number.isFinite(lng)) {
      return;
    }

    void this.seleccionarUbicacion(lat, lng);
  }

  private scheduleMapInit(): void {
    if (this.mapLoadFailed || this.mapReady || this.vm.loading() || this.mapInitPending) {
      this.refreshMapSize();
      return;
    }

    if (!this.mapCanvas?.nativeElement) {
      return;
    }

    this.mapInitPending = true;
    void this.loadMap().finally(() => {
      this.mapInitPending = false;
    });
  }

  private async loadMap(): Promise<void> {
    try {
      await this.loadGoogleMapsScript();
      if (!this.initMap()) {
        return;
      }
    } catch {
      this.mapLoadFailed = true;
      void this.seleccionarUbicacion(this.lugar.latitud ?? -17.7828703, this.lugar.longitud ?? -63.180618);
    }
  }

  private loadGoogleMapsScript(): Promise<void> {
    if (typeof google !== 'undefined' && google.maps) {
      return Promise.resolve();
    }

    const existing = document.querySelector<HTMLScriptElement>('script[data-google-maps]');
    if (existing) {
      if (typeof google !== 'undefined' && google.maps) {
        return Promise.resolve();
      }

      return new Promise((resolve, reject) => {
        existing.addEventListener('load', () => resolve(), { once: true });
        existing.addEventListener('error', () => reject(), { once: true });
      });
    }

    return new Promise((resolve, reject) => {
      const script = document.createElement('script');
      script.src = `https://maps.googleapis.com/maps/api/js?key=${this.googleMapsApiKey}&v=weekly`;
      script.async = true;
      script.defer = true;
      script.dataset['googleMaps'] = 'true';
      script.onload = () => resolve();
      script.onerror = () => reject();
      document.head.appendChild(script);
    });
  }

  private initMap(): boolean {
    if (!this.mapCanvas?.nativeElement || typeof google === 'undefined' || !google.maps || this.mapLoadFailed || this.mapReady) {
      return false;
    }

    const lat = Number(this.lugar.latitud ?? -17.7828703);
    const lng = Number(this.lugar.longitud ?? -63.180618);
    const center = { lat, lng };

    this.map = new google.maps.Map(this.mapCanvas.nativeElement, {
      center,
      zoom: 15,
      disableDefaultUI: true,
      zoomControl: true,
      mapTypeControl: false,
      streetViewControl: false,
      fullscreenControl: false,
    });
    this.geocoder = new google.maps.Geocoder();

    this.marker = new google.maps.Marker({
      position: center,
      map: this.map,
      draggable: true,
    });

    this.map.addListener('click', (event: any) => {
      const position = event.latLng;
      void this.seleccionarUbicacion(position.lat(), position.lng());
    });

    this.marker.addListener('dragend', (event: any) => {
      const position = event.latLng;
      void this.seleccionarUbicacion(position.lat(), position.lng());
    });

    this.mapReady = true;
    this.refreshMapSize();
    void this.seleccionarUbicacion(lat, lng);
    return true;
  }

  private refreshMapSize(): void {
    if (!this.map || typeof google === 'undefined' || !google.maps) {
      return;
    }

    const position = this.marker?.getPosition?.();
    google.maps.event.trigger(this.map, 'resize');
    if (position) {
      this.map.setCenter(position);
    }
  }

  private setMapPosition(lat: number, lng: number, pan = true): void {
    if (!this.map || !this.marker) {
      return;
    }

    const position = { lat, lng };
    this.marker.setPosition(position);
    if (pan) {
      this.map.panTo(position);
    }
  }

  private async obtenerDireccion(lat: number, lng: number): Promise<void> {
    if (!this.geocoder) {
      return;
    }

    const response = await this.geocoder.geocode({ location: { lat, lng } });
    const result = response.results?.[0];
    if (!result) {
      return;
    }

    this.direccionSeleccionada = result.formatted_address ?? '';
    const city = this.extraerCiudad(result.address_components ?? []);
    if (city) {
      this.lugar.ciudad = city;
    }
  }

  private extraerCiudad(components: Array<{ long_name: string; types: string[] }>): string {
    const priority = ['locality', 'administrative_area_level_2', 'administrative_area_level_1'];
    for (const type of priority) {
      const match = components.find((component) => component.types.includes(type));
      if (match?.long_name) {
        return match.long_name;
      }
    }

    return '';
  }

  private instalarDetectorErrorGoogle(): void {
    const windowWithGoogleError = window as Window & { gm_authFailure?: () => void };
    windowWithGoogleError.gm_authFailure = () => {
      this.mapLoadFailed = true;
      this.map = undefined;
      this.marker = undefined;
      this.geocoder = undefined;
    };
  }

  private obtenerMensajeUbicacion(error: unknown): string {
    const geolocationError = error as GeolocationPositionError;
    if (geolocationError?.code === geolocationError?.PERMISSION_DENIED) {
      return 'Permiso de ubicacion denegado. Activalo para esta app e intenta de nuevo.';
    }

    if (geolocationError?.code === geolocationError?.POSITION_UNAVAILABLE) {
      return 'No se pudo detectar la ubicacion. Revisa el GPS o la conexion.';
    }

    if (geolocationError?.code === geolocationError?.TIMEOUT) {
      return 'La ubicacion tardo demasiado. Intenta nuevamente.';
    }

    return 'No se pudo obtener la ubicacion actual.';
  }
}
