import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["map", "walkingTime", "directionsSteps"]

  connect() {
    this.mapInstance = null
    this.directionsRenderer = null
    this.itemMarker = null
    this.isInitializing = false

    this.init()
  }

  disconnect() {
    this.cleanup()
  }

  init() {
    if (this.isInitializing) return
    if (typeof google === 'undefined' || !google.maps) {
      this.scheduleRetry()
      return
    }

    this.isInitializing = true
    this.initMap()
  }

  initMap() {
    this.cleanup()
    this.mapTarget.innerHTML = ''

    const itemPos = {
      lat: parseFloat(this.mapTarget.dataset.lat),
      lng: parseFloat(this.mapTarget.dataset.lng)
    }
    const fallbackCollegePos = (this.mapTarget.dataset.userCollegeLat && this.mapTarget.dataset.userCollegeLng)
      ? {
          lat: parseFloat(this.mapTarget.dataset.userCollegeLat),
          lng: parseFloat(this.mapTarget.dataset.userCollegeLng)
        }
      : null
    const itemTitle = this.mapTarget.dataset.title

    this.mapInstance = new google.maps.Map(this.mapTarget, {
      zoom: 15,
      center: itemPos,
      disableDefaultUI: true,
      zoomControl: true,
      gestureHandling: 'cooperative'
    })

    this.itemMarker = new google.maps.Marker({
      position: itemPos,
      map: this.mapInstance,
      title: itemTitle,
      animation: google.maps.Animation.DROP
    })

    const directionsService = new google.maps.DirectionsService()
    this.directionsRenderer = new google.maps.DirectionsRenderer({
      map: this.mapInstance,
      panel: this.directionsStepsTarget,
      suppressMarkers: true,
      polylineOptions: {
        strokeColor: "#2563eb",
        strokeWeight: 5
      }
    })

    this.renderWalkingRoute(
      directionsService,
      itemPos,
      fallbackCollegePos,
      itemTitle
    )
  }

  renderWalkingRoute(directionsService, itemPos, fallbackCollegePos, itemTitle) {
    const renderRoute = (originPos, originLabel) => {
      directionsService.route({
        origin: originPos,
        destination: itemPos,
        travelMode: google.maps.TravelMode.WALKING,
      }, (response, status) => {
        if (status === 'OK') {
          this.directionsRenderer.setDirections(response)
          const route = response.routes[0].legs[0]
          this.walkingTimeTarget.innerHTML = `🚶 <strong>${route.duration.text}</strong> walk from ${originLabel} (${route.distance.text})`
        } else {
          this.walkingTimeTarget.innerHTML = `📍 Walking directions unavailable.`
        }
        this.isInitializing = false
      })
    }

    if (navigator.geolocation) {
      navigator.geolocation.getCurrentPosition((position) => {
        const userPos = {
          lat: position.coords.latitude,
          lng: position.coords.longitude
        }
        renderRoute(userPos, 'your location')
      }, () => {
        if (fallbackCollegePos) {
          renderRoute(fallbackCollegePos, 'your college')
        } else {
          this.walkingTimeTarget.innerHTML = `📍 Location access denied.`
          this.isInitializing = false
        }
      })
    } else {
      if (fallbackCollegePos) {
        renderRoute(fallbackCollegePos, 'your college')
      } else {
        this.walkingTimeTarget.innerHTML = `📍 Geolocation not supported.`
        this.isInitializing = false
      }
    }
  }

  retry() {
    this.isInitializing = false
    this.init()
  }

  cleanup() {
    if (this.mapInstance) {
      google.maps.event.clearInstanceListeners(this.mapInstance)
      this.mapInstance = null
    }
    if (this.directionsRenderer) {
      this.directionsRenderer.setMap(null)
      this.directionsRenderer = null
    }
    if (this.itemMarker) {
      this.itemMarker.setMap(null)
      this.itemMarker = null
    }
  }

  scheduleRetry() {
    setTimeout(() => {
      if (typeof google !== 'undefined' && google.maps) {
        this.init()
      } else {
        this.scheduleRetry()
      }
    }, 100)
  }
}
