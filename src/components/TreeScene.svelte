<script lang="ts">
  import { Canvas } from '@threlte/core';
  import { GLTF, HTML, OrbitControls } from '@threlte/extras';
  import { T } from '@threlte/core';
  import BackgroundLeaves from './BackgroundLeaves.svelte';
  import LeafProgressMeter from './LeafProgressMeter.svelte';
  import SocialSquirrel from './SocialSquirrel.svelte';

  export let modelName: string;
  export let socialDensity: number = 0;
  export let productiveDensity: number = 0;
  export let goalProgress: number = 0; // 0-100
  export let currentValue: number = 0;
  export let targetValue: number = 0;
  export let goalType: any = null;

  let hoveredRealm: string | null = null;

  const realms = [
    // Upper Branches (Heavenly)
    { name: 'Asgard', rune: 'ᚨᛊᚷᚨᚱᛞ', position: [0, 8, 2] as [number, number, number] },
    { name: 'Vanaheim', rune: 'ᚦᚨᚾᚨᚺᛖᛁᛗ', position: [-4, 6, -2] as [number, number, number] },
    { name: 'Alfheim', rune: 'ᚨᛚᚠᚺᛖᛁᛗ', position: [4, 6, -2] as [number, number, number] },

    // Middle Trunk (Earthly)
    { name: 'Midgard', rune: 'ᛗᛁᛞᚷᚨᚱᛞ', position: [0, 2, 4] as [number, number, number] },
    { name: 'Jötunheim', rune: 'ᛃᛟᛏᚢᚾᚺᛖᛁᛗ', position: [5, 2, 0] as [number, number, number] },
    { name: 'Svartalfheim', rune: 'ᛊᚦᚨᚱᛏᚨᛚᚠᚺᛖᛁᛗ', position: [-5, 2, 0] as [number, number, number] },

    // Roots (Underworld)
    { name: 'Niflheim', rune: 'ᚾᛁᚠᛚᚺᛖᛁᛗ', position: [-3, -2, 3] as [number, number, number] },
    { name: 'Muspelheim', rune: 'ᛗᚢᛊᛈᛖᛚᚺᛖᛁᛗ', position: [3, -2, 3] as [number, number, number] },
    { name: 'Helheim', rune: 'ᚺᛖᛚᚺᛖᛁᛗ', position: [0, -4, 0] as [number, number, number] },
  ];
</script>

<div class="w-full h-full">
  <Canvas>
    <!-- Camera -->
    <T.PerspectiveCamera
      makeDefault
      position={[10, 2, 10]}
      fov={50}
    >
      <OrbitControls 
        enableDamping
        maxPolarAngle={Math.PI / 2}
        minPolarAngle={Math.PI / 2}
        minDistance={2}
        maxDistance={30}
        target={[0, 0, 0]} 
      />
    </T.PerspectiveCamera>

    <!-- Lighting -->
    <T.AmbientLight intensity={0.5} />
    <T.DirectionalLight position={[10, 10, 5]} intensity={1} castShadow />

    <!-- Model -->
    {#if modelName}
      <GLTF 
        url={`/model/${modelName}`} 
        position={[0, 0, 0]} 
        scale={5}
      />
    {/if}

    <!-- Background Leaves -->
    <BackgroundLeaves {socialDensity} {productiveDensity} />

    <!-- Social Squirrel -->
    <SocialSquirrel {socialDensity} />

    <!-- Realm Markers -->
    {#each realms as realm}
      <T.Group position={realm.position}>
        <HTML transform>
          <!-- svelte-ignore a11y-mouse-events-have-key-events -->
          <!-- svelte-ignore a11y-no-static-element-interactions -->
          <div 
            class="realm-marker"
            on:mouseenter={() => hoveredRealm = realm.name}
            on:mouseleave={() => hoveredRealm = null}
          >
            {#if hoveredRealm === realm.name}
              <span class="text-english">{realm.name}</span>
            {:else}
              <span class="text-rune">{realm.rune}</span>
            {/if}
          </div>
        </HTML>
      </T.Group>
    {/each}

    <!-- Leaf Progress Meter -->
    {#if goalProgress > 0 && goalType}
      <LeafProgressMeter 
        progress={goalProgress} 
        {currentValue}
        {targetValue}
        {goalType}
      />
    {/if}

    <!-- Ground (Optional visual aid) -->
    <!-- <T.Mesh rotation.x={-Math.PI / 2} receiveShadow>
      <T.PlaneGeometry args={[100, 100]} />
      <T.MeshStandardMaterial color="#1a3a2e" />
    </T.Mesh> -->
  </Canvas>
</div>

<style>
  .realm-marker {
    cursor: pointer;
    padding: 4px 8px;
    border-radius: 4px;
    text-align: center;
    transition: all 0.3s ease;
    user-select: none;
    pointer-events: auto; /* Ensure HTML content captures events */
  }

  .text-rune {
    font-size: 0.75rem; /* Reduced by 50% from 1.5rem */
    font-weight: bold;
    color: #ffd700; /* Golden */
    text-shadow: 0 0 10px #ffaa00, 0 0 20px #ffaa00;
  }

  .text-english {
    font-size: 0.6rem; /* Reduced by 50% from 1.2rem */
    font-weight: bold;
    color: #ffffff;
    background-color: rgba(0, 0, 0, 0.7);
    padding: 2px 6px;
    border-radius: 4px;
    border: 1px solid #ffd700;
    box-shadow: 0 0 10px #ffd700;
  }
</style>
