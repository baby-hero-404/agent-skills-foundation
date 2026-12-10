export function loadConfig(text) {
  return text.trim() === '' ? {} : JSON.parse(text);
}
