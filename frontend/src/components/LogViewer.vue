<script setup>
import { ref, onMounted, onUnmounted, nextTick } from 'vue';

const logs = ref([]);
let socket = null;

// Tham chiếu tới container
const logContainer = ref(null);

const scrollToBottom = async () => {
  // Đợi Vue render xong
  await nextTick();
  if (logContainer.value) {
    logContainer.value.scrollTop = logContainer.value.scrollHeight;
  }
};

onMounted(() => {
  socket = new WebSocket("ws://localhost:8000/ws/logs");

  socket.onmessage = async (event) => {
    logs.value.push(event.data);
    await scrollToBottom(); // tự động cuộn xuống cuối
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
  <div>
    <h2>Real-time Logs</h2>
    <div
      ref="logContainer"
      class="log-container"
    >
      <div v-for="(log, index) in logs" :key="index" class="log-line">
        {{ log }}
      </div>
    </div>
  </div>
</template>

<style>
.log-container {
  background: #000;
  color: #0f0;
  padding: 10px;
  font-family: monospace, "Segoe UI Emoji", "Apple Color Emoji", "Noto Color Emoji";
  max-height: 400px;
  overflow-y: auto;
  border: 1px solid #444;
}
.log-line {
  white-space: pre-wrap;
}
</style>
