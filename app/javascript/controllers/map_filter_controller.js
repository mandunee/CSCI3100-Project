// app/javascript/controllers/map_filter_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["map", "data"]
  static values = { apiKey: String }

  connect() {
    this.items = JSON.parse(this.dataTarget.dataset.items || "[]")
    this.markers = []
    this.loadMap()
  }

  loadMap() {
    if (typeof google === "undefined") {
      this.loadGoogleMapsScript()
    } else {
      this.initMap()
    }
  }

  loadGoogleMapsScript() {
    const script = document.createElement("script")
    script.src = `https://maps.googleapis.com/maps/api/js?key=${this.apiKeyValue}&callback=initMapFilter`
    script.defer = true
    window.initMapFilter = this.initMap.bind(this)
    document.head.appendChild(script)
  }

  initMap() {
    const defaultCenter = { lat: 22.4192, lng: 114.2068 } // CUHK
    this.map = new google.maps.Map(this.mapTarget, {
      zoom: 14,
      center: defaultCenter,
      mapTypeControl: false,
      streetViewControl: false,
      fullscreenControl: true,
      zoomControl: true
    })

    this.addAllMarkers()
  }

  addAllMarkers() {
    const bounds = new google.maps.LatLngBounds()
    this.items.forEach(item => {
      if (!item.lat || !item.lng) return
      const position = { lat: item.lat, lng: item.lng }
      bounds.extend(position)

      const marker = new google.maps.Marker({
        position,
        map: this.map,
        title: item.title,
        college: item.college // store for filtering
      })

      const infoWindow = new google.maps.InfoWindow({
        content: `<strong>${item.title}</strong><br>${item.college || ""}`
      })
      marker.addListener("click", () => infoWindow.open(this.map, marker))

      this.markers.push(marker)
    })

    if (this.items.length > 0) {
      this.map.fitBounds(bounds)
    }
  }

  filter(event) {
    const college = event.params.college
    this.markers.forEach(marker => {
      if (college === "All") {
        marker.setVisible(true)
      } else {
        marker.setVisible(marker.college === college)
      }
    })
  }
}
