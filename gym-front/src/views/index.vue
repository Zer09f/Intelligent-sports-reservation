<template>
  <div class="app-container home">
    <dashboard />
  </div>
</template>

<script setup name="Index">
import Dashboard from '@/views/gym/dashboard/index.vue'
</script>

<style scoped lang="scss">
.home {
  padding: 0; // dashboard components usually handles their own padding
}
</style>
