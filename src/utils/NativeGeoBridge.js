import * as Location from "expo-location";

export default class NativeGeoBridge {
  constructor(webViewRef) {
    this.webViewRef = webViewRef;
    this.watchId = null;
  }

  async init() {
    const { status } = await Location.requestForegroundPermissionsAsync();

    if (status !== "granted") {
      console.log("Location permission denied");
      return;
    }

    console.log("Location permission granted");
  }

  async getCurrentPosition() {
    try {
      const location = await Location.getCurrentPositionAsync({
        accuracy: Location.Accuracy.High,
      });

      return location.coords;
    } catch (e) {
      console.log("Location error:", e);
      return null;
    }
  }

  async sendOnce() {
    const coords = await this.getCurrentPosition();

    if (!coords) return;

    this.webViewRef.current?.postMessage(
      JSON.stringify({
        type: "location",
        coords,
      })
    );
  }

  startWatch(interval = 5000) {
    this.stopWatch();

    this.watchId = setInterval(async () => {
      await this.sendOnce();
    }, interval);
  }

  stopWatch() {
    if (this.watchId) {
      clearInterval(this.watchId);
      this.watchId = null;
    }
  }
}