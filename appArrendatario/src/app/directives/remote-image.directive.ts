import { HttpClient } from '@angular/common/http';
import { Directive, ElementRef, Input, OnDestroy, inject } from '@angular/core';
import { Capacitor } from '@capacitor/core';

@Directive({
  selector: 'img[appRemoteImg]',
  standalone: true,
})
export class RemoteImageDirective implements OnDestroy {
  private readonly http = inject(HttpClient);
  private readonly element = inject(ElementRef<HTMLImageElement>);
  private objectUrl?: string;

  @Input() set appRemoteImg(url: string | null | undefined) {
    void this.apply(url ?? '');
  }

  @Input() fallback = '';

  ngOnDestroy(): void {
    this.cleanup();
  }

  private async apply(url: string): Promise<void> {
    this.cleanup();

    if (!url) {
      this.element.nativeElement.removeAttribute('src');
      return;
    }

    if (url.startsWith('data:') || url.startsWith('blob:') || !Capacitor.isNativePlatform()) {
      this.element.nativeElement.src = url;
      return;
    }

    this.http.get(url, { responseType: 'blob' }).subscribe({
      next: (blob) => {
        this.objectUrl = URL.createObjectURL(blob);
        this.element.nativeElement.src = this.objectUrl;
      },
      error: () => {
        if (this.fallback) {
          this.element.nativeElement.src = this.fallback;
        }
      },
    });
  }

  private cleanup(): void {
    if (this.objectUrl) {
      URL.revokeObjectURL(this.objectUrl);
      this.objectUrl = undefined;
    }
  }
}
