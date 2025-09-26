<script setup>
import { ref, onMounted, onUnmounted } from 'vue';

const logs = ref([]);
let socket;

onMounted(() => {
  socket = new WebSocket("ws://localhost:8000/ws/logs");

  socket.onmessage = (event) => {
    logs.value.push(event.data);
  };

  socket.onclose = () => {
    console.log("WebSocket closed");
  };
});

onUnmounted(() => {
  if (socket) socket.close();
});
</script>

<template>
  <div class="log-container">
    <h2>Real-time Logs</h2>
    <div v-for="(log, index) in logs" :key="index" class="log-line">
      {{ log }}
    </div>
  </div>
</template>

<style>
.log-container {
  background: #000;
  color: #0f0;
  padding: 10px;
  font-family: monospace;
  max-height: 400px;
  overflow-y: auto;
}
.log-line {
  white-space: pre-wrap;
}
</style>
