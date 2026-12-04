export default function count(text) {
  return text.split(/\s+/).filter(Boolean).length;
}
