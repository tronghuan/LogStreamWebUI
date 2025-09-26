<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
const logs = ref([])
let socket

onMounted(() => {
  socket = new WebSocket("ws://localhost:8000/ws/logs")
  socket.onmessage = (e) => {
    try {
      const row = JSON.parse(e.data)   // {ts, level, msg}
      logs.value.push(row)
    } catch {
      // fallback nếu backend gửi plain text
      logs.value.push({ ts: new Date().toISOString(), level: 'INFO', msg: e.data })
    }
  }
})

onUnmounted(() => socket?.close())
</script>

<template>
  <div class="log-container">
    <div v-for="(row, i) in logs" :key="i" class="log-line">
      <!-- dùng v-text để không render HTML, emoji vẫn hiển thị -->
      <span class="ts" v-text="row.ts" /> 
      <span class="level" v-text="row.level" />
      <span class="msg" v-text="row.msg" />
    </div>
  </div>
</template>

<style>
.log-container { background:#000; color:#eee; font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, "Liberation Mono", monospace, "Segoe UI Emoji","Apple Color Emoji","Noto Color Emoji"; 
                 padding:10px; max-height:60vh; overflow:auto; }
.log-line { white-space: pre-wrap; word-break: break-word; }
.level { margin: 0 8px; }
</style>
<!--
  LogViewer.vue
  Component hiển thị log từ WebSocket
  - Kết nối WebSocket tới backend (ws://localhost:8000/ws/logs)
  - Nhận log dạng JSON {ts, level, msg} hoặc plain text
  - Hiển thị log trong khung cuộn với định dạng đơn giản
-->