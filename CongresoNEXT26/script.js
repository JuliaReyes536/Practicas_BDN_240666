"use strict";

const DAYS = [
  { id: 23, name: "Lunes", date: "23 de noviembre", modality: "Modalidad virtual" },
  { id: 24, name: "Martes", date: "24 de noviembre", modality: "Presencial · Cancha techada" },
  { id: 25, name: "Miércoles", date: "25 de noviembre", modality: "Presencial · Centro Cultural Xicotepec" },
  { id: 26, name: "Jueves", date: "26 de noviembre", modality: "Presencial · Cancha techada" },
  { id: 27, name: "Viernes", date: "27 de noviembre", modality: "Presencial · Cancha techada" }
];

const evidence = (prefix, speaker, count) => Array.from(
  { length: count },
  (_, index) => `evidencias/${prefix}_${speaker}_${String(index + 1).padStart(2, "0")}.jpeg`
);

const ACTIVITIES = [
  {
    id: "m-yenny", day: 23, start: "10:00", end: "11:00", kind: "Conferencia",
    title: "Innovación digital con Inteligencia Artificial responsable e inclusiva: sesgos algorítmicos, transparencia y representación equitativa",
    speaker: "Dra. Yenny Villuendas-Rey", place: "Virtual",
    photos: evidence("Lunes_01", "Yenny_Villuendas_Rey", 3)
  },
  {
    id: "m-erika", day: 23, start: "11:00", end: "12:00", kind: "Conferencia",
    title: "No se acabó el futuro: cómo trabajar con IA, LLMs y agentes sin quedarte atrás",
    speaker: "Mtra. Erika Vilches González", place: "Virtual",
    photos: evidence("Lunes_02", "Erika_Vilches_Gonzalez", 5)
  },
  {
    id: "m-ricardo", day: 23, start: "13:00", end: "14:00", kind: "Conferencia",
    title: "Hackeando Mentes: La ingeniería Social y su impacto en México",
    speaker: "MGTI. Ricardo Luis Ignacio Sánchez", place: "Virtual",
    photos: evidence("Lunes_03", "Ricardo_Luis_Ignacio_Sanchez", 5)
  },
  {
    id: "m-hector", day: 23, start: "14:00", end: "15:00", kind: "Conferencia",
    title: "Ask Me Anything: Pregunta lo que quieras a un Ex-Googler y emprendedor en IA Responsable",
    speaker: "Dr. Héctor Pérez-Urbina", place: "Virtual",
    photos: evidence("Lunes_04", "Hector_Perez_Urbina", 1)
  },
  {
    id: "m-irving", day: 23, start: "15:00", end: "16:00", kind: "Conferencia",
    title: "IA en entornos de desarrollo reales",
    speaker: "Ing. Irving Jahir Ramírez Flores", place: "Virtual",
    photos: evidence("Lunes_05", "Irving_Jahir_Ramirez_Flores", 3)
  },
  {
    id: "m-alexander", day: 23, start: "16:00", end: "17:00", kind: "Conferencia",
    title: "Multimodal Architecture for Mobile Robot Navigation Combining Natural Language Commands and Learning from Demonstration",
    speaker: "Mtro. Alexander Agudelo Cárdenas", place: "Virtual",
    photos: evidence("Lunes_06", "Alexander_Agudelo_Cardenas", 3)
  },
  {
    id: "m-lesly", day: 23, start: "17:00", end: "18:00", kind: "Conferencia",
    title: "Análisis de datos para la toma de decisiones estratégicas",
    speaker: "Dra. Lesly Katherin Herrera Riveros", place: "Virtual",
    photos: evidence("Lunes_07", "Lesly_Katherin_Herrera_Riveros", 4)
  },
  {
    id: "t-paco", day: 24, start: "09:00", end: "10:00", kind: "Conferencia magistral",
    title: "Que nadie robe tu sonrisa",
    speaker: "Paco de las Empanadas", place: "Cancha techada", photos: []
  },
  {
    id: "w-juan", day: 25, start: "09:00", end: "09:50", kind: "Conferencia",
    title: "Análisis de la marcha humana basado en inteligencia artificial y ambientes virtuales",
    speaker: "Dr. Juan Carlos González Islas", place: "Centro Cultural Xicotepec", photos: []
  },
  {
    id: "w-felix", day: 25, start: "09:50", end: "10:40", kind: "Conferencia",
    title: "Estado Actual de la Inteligencia Artificial",
    speaker: "Dr. Félix Agustín Castro Espinoza", place: "Centro Cultural Xicotepec",
    photos: evidence("Miercoles_02", "Felix_Agustin_Castro_Espinoza", 2)
  },
  {
    id: "w-sergio", day: 25, start: "10:40", end: "11:30", kind: "Conferencia",
    title: "Conectar, proteger y evolucionar: seguridad informática en la era de la inteligencia artificial",
    speaker: "Ing. Sergio Cruz Molina", place: "Centro Cultural Xicotepec", photos: []
  },
  {
    id: "w-abril", day: 25, start: "12:00", end: "12:50", kind: "Conferencia",
    title: "Machine Learning: aplicaciones en la salud",
    speaker: "Dra. Abril Valeria Uriarte Arcia", place: "Centro Cultural Xicotepec",
    photos: evidence("Miercoles_04", "Abril_Valeria_Uriarte_Arcia", 2)
  },
  {
    id: "w-antonio", day: 25, start: "12:50", end: "13:40", kind: "Conferencia",
    title: "La transición hacia el diagnóstico Médico Aumentado por IA",
    speaker: "Dr. Antonio Alarcón Paredes", place: "Centro Cultural Xicotepec",
    photos: evidence("Miercoles_05", "Antonio_Alarcon_Paredes", 2)
  },
  {
    id: "w-elias", day: 25, start: "13:40", end: "14:30", kind: "Conferencia",
    title: "Descifrando el sueño: El impacto de la Inteligencia Artificial en la Apnea Obstructiva",
    speaker: "Dr. Elías Jesús Ventura Molina", place: "Centro Cultural Xicotepec", photos: []
  },
  {
    id: "j-adolfo", day: 26, start: "09:00", end: "", kind: "Conferencia magistral",
    title: "Construyendo tu ventaja desde cero",
    speaker: "Adolfo Lazzari", place: "Cancha techada", photos: []
  },
  {
    id: "v-rafa", day: 27, start: "09:00", end: "10:30", kind: "Conferencia magistral",
    title: "Si todo está saliendo bien, algo estás haciendo mal",
    speaker: "Rafa Carbajal", place: "Cancha techada", photos: []
  },
  {
    id: "v-projects", day: 27, start: "09:00", end: "", kind: "Demostración",
    title: "6.ª Demostración de Proyectos Integradores 2026",
    speaker: "Área de Tecnologías de la Información", place: "Cancha techada", photos: []
  },
  {
    id: "v-duilio", day: 27, start: "10:30", end: "11:00", kind: "Conferencia magistral",
    title: "Conferencia magistral (título no especificado en el programa)",
    speaker: "Atleta Duilio Jared Carrillo González", place: "Cancha techada", photos: []
  },
  {
    id: "v-ia-tu", day: 27, start: "11:00", end: "11:30", kind: "Conferencia magistral",
    title: "¿IA-tú sabes?",
    speaker: "L.S.C.A. Raúl Eduardo González Argote", place: "Cancha techada", photos: []
  },
  {
    id: "v-copilots", day: 27, start: "11:30", end: "12:00", kind: "Conferencia magistral",
    title: "Copilotos en el Aula: Código, Algoritmos y el Futuro de la Educación con IA",
    speaker: "Ing. Fernando Alberto Aguilar Cano", place: "Cancha techada", photos: []
  },
  {
    id: "v-school", day: 27, start: "12:45", end: "13:30", kind: "Conferencia magistral",
    title: "¿De qué escuela vienes?",
    speaker: "I.T.I.C. Rodolfo J. Cuevas Cabrera", place: "Cancha techada", photos: []
  },
  {
    id: "v-code-data", day: 27, start: "13:30", end: "14:15", kind: "Conferencia magistral",
    title: "Del Código al Dato: Construyendo la Tecnología del Futuro",
    speaker: "Ing. Uriel Arturo Leal Romero", place: "Cancha techada", photos: []
  },
  {
    id: "v-product", day: 27, start: "14:15", end: "15:00", kind: "Conferencia magistral",
    title: "Más Allá del Producto: Personas, Procesos e Innovación",
    speaker: "I.T.I.C. Edith Calva Pacheco", place: "Cancha techada", photos: []
  },
  {
    id: "v-ecosystems", day: 27, start: "15:00", end: "15:45", kind: "Conferencia magistral",
    title: "Ecosistemas Digitales",
    speaker: "M.B.A. Perla Salcedo Sánchez", place: "Cancha techada", photos: []
  },
  {
    id: "v-closing", day: 27, start: "", end: "", kind: "Clausura",
    title: "Clausura del congreso",
    speaker: "No especificado en el programa", place: "No especificado en el programa", photos: []
  }
];

const REFLECTION_FIELDS = [
  { id: "conclusion", label: "Mis conclusiones", placeholder: "Escribe aquí tus conclusiones…" },
  { id: "interest", label: "Mis puntos de interés", placeholder: "Anota lo que despertó tu interés…" },
  { id: "goal", label: "Mi meta personal", placeholder: "Define una meta que quieras alcanzar…" }
];
const STORAGE_KEY = "next-utxj-2026-reflections-v1";
const activityById = new Map(ACTIVITIES.map((activity) => [activity.id, activity]));

const daySwitcher = document.querySelector("#daySwitcher");
const activityList = document.querySelector("#activityList");
const searchInput = document.querySelector("#searchInput");
const evidenceFilter = document.querySelector("#evidenceFilter");
const noResults = document.querySelector("#noResults");
const detailDialog = document.querySelector("#detailDialog");
const detailContent = document.querySelector("#detailContent");
const lightboxDialog = document.querySelector("#lightboxDialog");
const toast = document.querySelector("#toast");
const importFile = document.querySelector("#importFile");

let selectedDay = DAYS[0].id;
let currentActivity = null;
let currentPhotoIndex = 0;
let reflectionData = loadReflections();
let toastTimer;

function escapeHtml(value) {
  return String(value ?? "").replace(/[&<>"']/g, (character) => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
  })[character]);
}

function normalizeText(value) {
  return String(value).normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLocaleLowerCase("es");
}

function dayData(dayId) {
  return DAYS.find((day) => day.id === dayId);
}

function scheduleLabel(activity) {
  if (!activity.start) return "Horario no especificado en el programa";
  if (!activity.end) return `${activity.start} h · hora de término no especificada`;
  return `${activity.start}–${activity.end} h`;
}

function dateLabel(dayId) {
  const day = dayData(dayId);
  return `${day.name} ${day.date} de 2026`;
}

function activityCounts(dayId) {
  const activities = ACTIVITIES.filter((activity) => activity.day === dayId);
  return {
    activities: activities.length,
    photos: activities.reduce((total, activity) => total + activity.photos.length, 0)
  };
}

function renderDays() {
  daySwitcher.innerHTML = DAYS.map((day) => {
    const counts = activityCounts(day.id);
    const active = day.id === selectedDay;
    return `
      <button class="day-tab" type="button" data-day="${day.id}" aria-pressed="${active}">
        <span class="day-tab-top"><span class="day-tab-name">${day.name}</span><span class="day-tab-dot" aria-hidden="true"></span></span>
        <span class="day-tab-date">${day.date}</span>
        <span class="day-tab-meta"><b>${counts.activities} ${counts.activities === 1 ? "actividad" : "actividades"}</b><span class="mini-separator"></span>${counts.photos} fotos</span>
      </button>`;
  }).join("");
}

function filteredActivities() {
  const query = normalizeText(searchInput.value.trim());
  const photoFilter = evidenceFilter.value;
  return ACTIVITIES.filter((activity) => {
    if (activity.day !== selectedDay) return false;
    if (photoFilter === "with" && activity.photos.length === 0) return false;
    if (photoFilter === "without" && activity.photos.length > 0) return false;
    if (!query) return true;
    return normalizeText(`${activity.title} ${activity.speaker}`).includes(query);
  });
}

function icon(name) {
  const paths = {
    clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7v5l3 2"/>',
    place: '<path d="M19 10.1c0 5.1-7 10.4-7 10.4S5 15.2 5 10.1a7 7 0 1 1 14 0Z"/><circle cx="12" cy="10" r="2.2"/>',
    person: '<circle cx="12" cy="8" r="3.3"/><path d="M5 20c.5-3.5 3.2-5.5 7-5.5s6.5 2 7 5.5"/>',
    image: '<rect x="3.5" y="4" width="17" height="16" rx="2"/><circle cx="8.5" cy="9" r="1.5"/><path d="m20.5 15-5-5-8 8"/>',
    calendar: '<rect x="3.5" y="5" width="17" height="15" rx="2"/><path d="M7.5 3.5v3M16.5 3.5v3M4 9.5h16"/>'
  };
  return `<svg viewBox="0 0 24 24" aria-hidden="true">${paths[name]}</svg>`;
}

function renderActivities() {
  const day = dayData(selectedDay);
  const counts = activityCounts(selectedDay);
  const dayIndex = DAYS.findIndex((item) => item.id === selectedDay) + 1;
  const activities = filteredActivities();

  document.querySelector("#activityHeading").textContent = `${day.name} ${day.date}`;
  document.querySelector("#selectedDayLabel").textContent = `Jornada ${dayIndex} de ${DAYS.length}`;
  document.querySelector("#selectedDayPercent").textContent = `${Math.round((dayIndex / DAYS.length) * 100)}%`;
  document.querySelector("#dayProgress").setAttribute("aria-valuenow", String(dayIndex));
  document.querySelector("#dayProgressBar").style.width = `${(dayIndex / DAYS.length) * 100}%`;
  document.querySelector("#dayContext").innerHTML = `
    <span class="day-context-main">${icon("calendar")} ${escapeHtml(day.modality)}</span>
    <span class="day-context-badge">${counts.activities} ${counts.activities === 1 ? "actividad" : "actividades"} · ${counts.photos} ${counts.photos === 1 ? "evidencia" : "evidencias"}</span>`;
  document.querySelector("#resultCount").textContent = `${activities.length} de ${counts.activities}`;

  activityList.innerHTML = activities.map((activity, index) => {
    const hasPhotos = activity.photos.length > 0;
    return `
      <article class="event-card" tabindex="0" data-event-id="${activity.id}" data-evidence="${hasPhotos}" style="--card-index:${index}">
        <span class="event-index" aria-hidden="true">${String(index + 1).padStart(2, "0")}</span>
        <div class="event-body">
          <div class="event-type"><span class="event-type-mark"></span>${escapeHtml(activity.kind)}</div>
          <h4 class="event-title">${escapeHtml(activity.title)}</h4>
          <div class="event-meta">
            <span class="event-meta-item">${icon("person")}<span class="event-speaker">${escapeHtml(activity.speaker)}</span></span>
            <span class="event-meta-item">${icon("clock")}${escapeHtml(scheduleLabel(activity))}</span>
            <span class="event-meta-item">${icon("calendar")}${escapeHtml(dateLabel(activity.day))}</span>
            <span class="event-meta-item">${icon("place")}${escapeHtml(activity.place)}</span>
          </div>
        </div>
        <div class="event-side">
          <span class="evidence-indicator">${icon("image")}${hasPhotos ? `${activity.photos.length} ${activity.photos.length === 1 ? "fotografía" : "fotografías"}` : "Sin fotografías"}</span>
          <button class="view-event" type="button" aria-label="Ver conferencia: ${escapeHtml(activity.title)}">Ver conferencia</button>
        </div>
      </article>`;
  }).join("");

  const isEmpty = activities.length === 0;
  noResults.hidden = !isEmpty;
  activityList.hidden = isEmpty;
}

function renderStats() {
  const photoCount = ACTIVITIES.reduce((total, activity) => total + activity.photos.length, 0);
  const withPhotos = ACTIVITIES.filter((activity) => activity.photos.length > 0).length;
  document.querySelector("#statDays").textContent = String(DAYS.length);
  document.querySelector("#statActivities").textContent = String(ACTIVITIES.length);
  document.querySelector("#statPhotos").textContent = String(photoCount);
  document.querySelector("#statWithPhotos").textContent = String(withPhotos);
  document.querySelector("#statWithoutPhotos").textContent = String(ACTIVITIES.length - withPhotos);
}

function loadReflections() {
  try {
    const saved = localStorage.getItem(STORAGE_KEY);
    return saved ? normalizeReflections(JSON.parse(saved)) : {};
  } catch (error) {
    showToast(`No se pudieron leer las reflexiones guardadas: ${error.message}`);
    return {};
  }
}

function normalizeReflections(data) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("El contenido de reflexiones no tiene el formato esperado.");
  }
  const cleaned = {};
  for (const [activityId, fields] of Object.entries(data)) {
    if (!activityById.has(activityId)) {
      throw new Error(`La actividad "${activityId}" no pertenece a esta línea de tiempo.`);
    }
    if (!fields || typeof fields !== "object" || Array.isArray(fields)) {
      throw new Error(`Las reflexiones de "${activityId}" no tienen un formato válido.`);
    }
    cleaned[activityId] = {};
    for (const field of REFLECTION_FIELDS) {
      const value = fields[field.id] ?? "";
      if (typeof value !== "string") {
        throw new Error(`El campo "${field.label}" debe ser texto.`);
      }
      cleaned[activityId][field.id] = value;
    }
  }
  return cleaned;
}

function persistReflections() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(reflectionData));
    return true;
  } catch (error) {
    showToast(`No se pudieron guardar las reflexiones: ${error.message}`);
    return false;
  }
}

function showToast(message) {
  window.clearTimeout(toastTimer);
  toast.textContent = message;
  toast.hidden = false;
  toastTimer = window.setTimeout(() => { toast.hidden = true; }, 3600);
}

function openActivity(activityId) {
  const activity = activityById.get(activityId);
  if (!activity) return;
  currentActivity = activity;
  renderDetail();
  if (!detailDialog.open) detailDialog.showModal();
}

function renderGallery(activity) {
  if (activity.photos.length === 0) {
    return `<div class="empty-gallery">${icon("image")}<p>Sin evidencias fotográficas disponibles</p></div>`;
  }
  return `<div class="gallery-grid">${activity.photos.map((src, index) => `
    <button class="gallery-photo" type="button" data-photo-index="${index}" aria-label="Ampliar fotografía ${index + 1} de ${activity.photos.length}">
      <img src="${src}" alt="Evidencia ${index + 1} de ${activity.title}" loading="lazy">
      <span>${escapeHtml(src.split("/").pop())}</span>
    </button>`).join("")}</div>`;
}

function renderReflections(activity) {
  const values = reflectionData[activity.id] || {};
  return `
    <section class="detail-section" aria-labelledby="reflectionsTitle">
      <div class="detail-section-head"><h3 id="reflectionsTitle">Mi bitácora personal</h3><span>Privada · guardada en este dispositivo</span></div>
      <div class="reflections-grid">${REFLECTION_FIELDS.map((field) => `
        <div class="reflection-field">
          <label for="reflection-${field.id}">${field.label}</label>
          <textarea id="reflection-${field.id}" data-reflection-field="${field.id}" placeholder="${field.placeholder}">${escapeHtml(values[field.id] || "")}</textarea>
        </div>`).join("")}
      </div>
      <div class="reflection-status"><span>Las reflexiones no se comparten ni se publican.</span><span id="saveStatus">Guardado automático activo</span></div>
    </section>`;
}

function renderDetail() {
  const activity = currentActivity;
  if (!activity) return;
  const activityIndex = ACTIVITIES.findIndex((item) => item.id === activity.id);
  detailContent.innerHTML = `
    <header class="detail-header">
      <div class="detail-heading">
        <div class="eyebrow"><span class="eyebrow-line"></span>${escapeHtml(activity.kind)} · ${escapeHtml(dateLabel(activity.day))}</div>
        <h2 id="detailTitle">${escapeHtml(activity.title)}</h2>
        <div class="detail-meta">
          <span>${icon("person")}${escapeHtml(activity.speaker)}</span>
          <span>${icon("clock")}${escapeHtml(scheduleLabel(activity))}</span>
          <span>${icon("place")}${escapeHtml(activity.place)}</span>
        </div>
      </div>
      <button class="detail-close" type="button" data-action="close-detail" aria-label="Cerrar detalle">×</button>
    </header>
    <div class="detail-content">
      <section class="detail-section">
        <div class="detail-section-head"><h3>Evidencias fotográficas</h3><span>${activity.photos.length} ${activity.photos.length === 1 ? "fotografía disponible" : "fotografías disponibles"}</span></div>
        ${renderGallery(activity)}
      </section>
      ${renderReflections(activity)}
    </div>
    <footer class="detail-footer">
      <div class="detail-nav">
        <button class="button button-outline" type="button" data-action="previous-activity" ${activityIndex === 0 ? "disabled" : ""}>← Anterior</button>
        <button class="button button-outline" type="button" data-action="next-activity" ${activityIndex === ACTIVITIES.length - 1 ? "disabled" : ""}>Siguiente →</button>
      </div>
      <button class="button detail-return" type="button" data-action="close-detail">Volver a la línea de tiempo</button>
    </footer>`;

  detailContent.querySelectorAll(".gallery-photo img").forEach((image) => {
    image.addEventListener("error", () => {
      const name = image.getAttribute("src").split("/").pop();
      image.closest(".gallery-photo").replaceWith(Object.assign(document.createElement("span"), {
        className: "photo-load-error",
        textContent: `No se pudo cargar ${name}`
      }));
      showToast(`No se pudo cargar la evidencia ${name}.`);
    }, { once: true });
  });
}

function openLightbox(index) {
  if (!currentActivity || currentActivity.photos.length === 0) return;
  currentPhotoIndex = index;
  updateLightbox();
  lightboxDialog.showModal();
}

function updateLightbox() {
  const photos = currentActivity.photos;
  const src = photos[currentPhotoIndex];
  const image = document.querySelector("#lightboxImage");
  image.src = src;
  image.alt = `Evidencia ${currentPhotoIndex + 1} de ${photos.length}: ${currentActivity.title}`;
  document.querySelector("#lightboxCaption").textContent =
    `${currentPhotoIndex + 1} / ${photos.length} · ${src.split("/").pop()}`;
  document.querySelector("#lightboxPrev").disabled = photos.length < 2;
  document.querySelector("#lightboxNext").disabled = photos.length < 2;
}

function moveLightbox(direction) {
  if (!currentActivity || currentActivity.photos.length < 2) return;
  currentPhotoIndex = (currentPhotoIndex + direction + currentActivity.photos.length) % currentActivity.photos.length;
  updateLightbox();
}

function exportReflections() {
  const content = {
    schema: "next-utxj-reflections",
    version: 1,
    exportedAt: new Date().toISOString(),
    reflections: reflectionData
  };
  const blob = new Blob([`${JSON.stringify(content, null, 2)}\n`], { type: "application/json;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = url;
  link.download = "reflexiones-next-2026.json";
  document.body.append(link);
  link.click();
  link.remove();
  window.setTimeout(() => URL.revokeObjectURL(url), 1000);
  showToast("Reflexiones exportadas en formato JSON.");
}

async function importReflections(file) {
  if (!file) return;
  try {
    const imported = JSON.parse(await file.text());
    if (imported?.schema !== "next-utxj-reflections" || imported.version !== 1) {
      throw new Error("El archivo debe ser una exportación de reflexiones NEXT 2026 (versión 1).");
    }
    const normalized = normalizeReflections(imported.reflections);
    reflectionData = normalized;
    if (!persistReflections()) return;
    if (detailDialog.open && currentActivity) renderDetail();
    showToast("Reflexiones importadas correctamente.");
  } catch (error) {
    showToast(`No se pudieron importar las reflexiones: ${error.message}`);
  } finally {
    importFile.value = "";
  }
}

function changeActivity(offset) {
  const index = ACTIVITIES.findIndex((activity) => activity.id === currentActivity?.id);
  const next = ACTIVITIES[index + offset];
  if (!next) return;
  currentActivity = next;
  renderDetail();
}

daySwitcher.addEventListener("click", (event) => {
  const button = event.target.closest("[data-day]");
  if (!button) return;
  selectedDay = Number(button.dataset.day);
  renderDays();
  renderActivities();
});

activityList.addEventListener("click", (event) => {
  const card = event.target.closest("[data-event-id]");
  if (card) openActivity(card.dataset.eventId);
});

activityList.addEventListener("keydown", (event) => {
  if (!["Enter", " "].includes(event.key) || event.target.closest("button")) return;
  const card = event.target.closest("[data-event-id]");
  if (!card) return;
  event.preventDefault();
  openActivity(card.dataset.eventId);
});

searchInput.addEventListener("input", renderActivities);
evidenceFilter.addEventListener("change", renderActivities);
document.querySelector("#clearFilters").addEventListener("click", () => {
  searchInput.value = "";
  evidenceFilter.value = "all";
  renderActivities();
  searchInput.focus();
});
document.querySelector("#exportButton").addEventListener("click", exportReflections);
document.querySelector("#importButton").addEventListener("click", () => importFile.click());
importFile.addEventListener("change", () => importReflections(importFile.files[0]));

detailContent.addEventListener("click", (event) => {
  const photo = event.target.closest("[data-photo-index]");
  if (photo) {
    openLightbox(Number(photo.dataset.photoIndex));
    return;
  }
  const action = event.target.closest("[data-action]")?.dataset.action;
  if (action === "close-detail") detailDialog.close();
  if (action === "previous-activity") changeActivity(-1);
  if (action === "next-activity") changeActivity(1);
});

detailContent.addEventListener("input", (event) => {
  const field = event.target.dataset.reflectionField;
  if (!field || !currentActivity) return;
  const status = document.querySelector("#saveStatus");
  if (!reflectionData[currentActivity.id]) reflectionData[currentActivity.id] = {};
  reflectionData[currentActivity.id][field] = event.target.value;
  status.classList.remove("save-error");
  status.textContent = "Guardando…";
  if (persistReflections()) {
    status.textContent = "Guardado en este dispositivo";
  } else {
    status.classList.add("save-error");
    status.textContent = "No se pudo guardar";
  }
});

document.querySelector("#lightboxClose").addEventListener("click", () => lightboxDialog.close());
document.querySelector("#lightboxPrev").addEventListener("click", () => moveLightbox(-1));
document.querySelector("#lightboxNext").addEventListener("click", () => moveLightbox(1));
document.addEventListener("keydown", (event) => {
  if (!lightboxDialog.open) return;
  if (event.key === "ArrowLeft") {
    event.preventDefault();
    moveLightbox(-1);
  } else if (event.key === "ArrowRight") {
    event.preventDefault();
    moveLightbox(1);
  } else if (event.key === "Escape") {
    event.preventDefault();
    lightboxDialog.close();
  }
});

renderStats();
renderDays();
renderActivities();
