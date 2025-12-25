<script lang="ts">
  import { T, useTask } from '@threlte/core';
  import { useGltf } from '@threlte/extras';
  import { writable } from 'svelte/store';
  import { onDestroy } from 'svelte';

  export let socialDensity: number = 0;

  // Load the 2 squirrel models
  const peach = useGltf('/model/Squirrel/peach.glb');
  const white = useGltf('/model/Squirrel/white.glb');

  // 0 = peach, 1 = white
  let currentModelIndex = 0;
  
  // Cycle model every 10 seconds
  const interval = setInterval(() => {
    currentModelIndex = (currentModelIndex + 1) % 2;
  }, 10000);

  onDestroy(() => {
    clearInterval(interval);
  });

  // Reactive store to simplify template logic
  $: currentModelStore = [peach, white][currentModelIndex];
  $: model = $currentModelStore;

  // Scale mapping: 0=Peach (5), 1=White (2)
  const scales = [5, 2];
  $: currentScale = scales[currentModelIndex];

  let time = 0;
  let position: [number, number, number] = [0, -4, 5];
  let rotation: [number, number, number] = [0, 0, 0];

  useTask((delta) => {
    time += delta;
    
    // Movement logic:
    // "moves along the tree to reflect current activity frequency"
    // "keep them where the leaves are" (Roots area: Y around -4 to -5)
    
    // Base speed + density modifier. Higher density = faster squirrel?
    // Or higher density = moves higher up? 
    // Let's do a simple orbit that varies with density slightly.
    
    const baseSpeed = 0.5;
    const speed = baseSpeed + (socialDensity * 0.05); 
    
    const radius = 7; // Within the 9 radius of leaves
    
    // Reverse direction (counter-clockwise) by negating the angle
    const angle = -(time * speed);
    const x = Math.sin(angle) * radius;
    const z = Math.cos(angle) * radius;
    
    // Bobbing motion + slight height variation based on density
    // If socialDensity is high, maybe it climbs a bit?
    // For now, keep somewhat constrained to leaf area as requested.
    const heightBias = Math.min(socialDensity * 0.5, 2); // Cap height increase
    const y = -4.5 + Math.sin(time * 3) * 0.2 + heightBias;

    position = [x, y, z];
    
    // Rotate to face movement direction
    // Tangent angle is angle + 90 deg (PI/2)
    rotation = [0, angle + Math.PI / 2, 0];
  });
</script>

{#if model}
  <T
    is={model.scene}
    {position}
    {rotation}
    scale={currentScale} 
  />
{/if}
