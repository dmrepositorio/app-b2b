{{flutter_js}}
{{flutter_build_config}}

window.addEventListener('load', async function (ev) {
  const versionResponse = await fetch('/version.json?version=' + Date.now());
  const versionJson = await versionResponse.json();

  const version = versionJson['version'];
  const build_number = versionJson['build_number'];
  var localVersion = localStorage.getItem('app_version');

  const fullVersion = version + '/' + build_number;

  if (localVersion === null) {
    localStorage.setItem('app_version', fullVersion);
    localVersion = localStorage.getItem('app_version');
  }

  if (localVersion !== null && localVersion !== fullVersion) {
    const keys = Object.keys(localStorage);
    keys.forEach(key => this.localStorage.removeItem(key));

    localStorage.setItem('app_version', fullVersion);
    console.log("Cache limpo, versão antiga:", localVersion);
    console.log("Nova versão em vigor:", fullVersion);
  } else {
    console.log("Versão atualizada já carregada:", fullVersion);
  }

  _flutter.loader.load({
    serviceWorkerSettings: {
      timeoutMillis: 40000,
      serviceWorkerUrl: "flutter_service_worker.js?version_worker=" + version,
      serviceWorkerVersion: version,
    },
  });
});