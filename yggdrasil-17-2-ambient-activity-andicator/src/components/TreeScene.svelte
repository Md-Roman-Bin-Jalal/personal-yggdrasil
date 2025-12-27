<script lang="ts">
  import { Canvas } from '@threlte/core';
  import { GLTF, HTML, OrbitControls } from '@threlte/extras';
  import { T } from '@threlte/core';
  import BackgroundLeaves from './BackgroundLeaves.svelte';
  import LeafProgressMeter from './LeafProgressMeter.svelte';
  import RealmEffectSystem from './RealmEffectSystem.svelte';
  import DoubleClickedRealmEffectSystem from './DoubleClickedRealmEffectSystem.svelte';
  import { REALM_EFFECTS, type RealmName } from '$lib/utils/realmEffects';
  import { DOUBLE_CLICKED_REALM_EFFECTS } from '$lib/utils/doubleClickedRealmEffects';
  import { createEventDispatcher } from 'svelte';
  import * as THREE from 'three';

  export let modelName: string;
  export let socialDensity: number = 0;
  export let productiveDensity: number = 0;
  export let goalProgress: number = 0; // 0-100
  export let currentValue: number = 0;
  export let targetValue: number = 0;
  export let goalType: any = null;
  export let showRealmMarkers: boolean = true;
  export let hideGoalLeaves: boolean = false;
  export let hideForJournal: boolean = false; // Hide realm markers and goal when journal is open

  const dispatch = createEventDispatcher();

  let hoveredRealm: string | null = null;
  let activeRealmEffect: RealmName | null = null;
  let activeDoubleClickedRealm: RealmName | null = null;
  let raycaster: THREE.Raycaster;
  let mouse: THREE.Vector2;
  let camera: THREE.Camera;
  let realmMeshes: Map<string, THREE.Mesh> = new Map();

  const realms = [
    // Top tier - Crown of tree
    { name: 'Asgard' as RealmName, rune: 'ᚨᛊᚷᚨᚱᛞ', position: [0, 5, 0] as [number, number, number] },
    
    // Upper ring - Around the crown
    { name: 'Vanaheim' as RealmName, rune: 'ᚦᚨᚾᚨᚺᛖᛁᛗ', position: [-6, 4, 3] as [number, number, number] },
    { name: 'Alfheim' as RealmName, rune: 'ᚨᛚᚠᚺᛖᛁᛗ', position: [6, 4, 3] as [number, number, number] },
    
    // Middle ring - Around mid trunk  
    { name: 'Midgard' as RealmName, rune: 'ᛗᛁᛞᚷᚨᚱᛞ', position: [0, 3, 6] as [number, number, number] },
    { name: 'Jötunheim' as RealmName, rune: 'ᛃᛟᛏᚢᚾᚺᛖᛁᛗ', position: [7, 2.5, -2] as [number, number, number] },
    { name: 'Svartalfheim' as RealmName, rune: 'ᛊᚦᚨᚱᛏᚨᛚᚠᚺᛖᛁᛗ', position: [-7, 2.5, -2] as [number, number, number] },
    
    // Lower ring - Around base
    { name: 'Niflheim' as RealmName, rune: 'ᚾᛁᚠᛚᚺᛖᛁᛗ', position: [-5, 1.5, 5] as [number, number, number] },
    { name: 'Muspelheim' as RealmName, rune: 'ᛗᚢᛊᛈᛖᛚᚺᛖᛁᛗ', position: [5, 1.5, 5] as [number, number, number] },
    { name: 'Helheim' as RealmName, rune: 'ᚺᛖᛚᚺᛖᛁᛗ', position: [0, 0.5, 7] as [number, number, number] },
  ];
  
  // Realm-based lighting when effect is active
  function getAmbientIntensity(): number {
    if (activeRealmEffect) {
      return REALM_EFFECTS[activeRealmEffect].intensity;
    }
    return 0.8;
  }
  
  function getAmbientColor(): number {
    if (activeRealmEffect) {
      return REALM_EFFECTS[activeRealmEffect].ambientColor;
    }
    return 0xffffff;
  }
  
  function getDirectionalIntensity(): number {
    if (activeRealmEffect) {
      return REALM_EFFECTS[activeRealmEffect].intensity * 0.8;
    }
    return 1.0;
  }

  // Handle left-click: toggle realm effect
  function handleRealmClick(realmName: RealmName) {
    console.log('Realm clicked (function):', realmName);
    if (activeRealmEffect === realmName) {
      activeRealmEffect = null;
    } else {
      activeRealmEffect = realmName;
    }
  }

  // Handle double-click: toggle double clicked realm effect
  function handleRealmDoubleClick(realmName: RealmName) {
    console.log('Realm double clicked (function):', realmName);
    if (activeDoubleClickedRealm === realmName) {
      activeDoubleClickedRealm = null;
    } else {
      activeDoubleClickedRealm = realmName;
    }
  }

  // Handle right-click: open journal
  function handleRealmRightClick(e: MouseEvent, realmName: RealmName) {
    console.log('Realm right clicked (function):', realmName);
    e.preventDefault();
    dispatch('openJournal', { realm: realmName });
  }

  // Handle click on canvas for realm detection
  function handleCanvasClick(event: MouseEvent) {
    if (!camera || realmMeshes.size === 0) return;
    
    const canvas = event.target as HTMLCanvasElement;
    const rect = canvas.getBoundingClientRect();
    
    mouse = new THREE.Vector2(
      ((event.clientX - rect.left) / rect.width) * 2 - 1,
      -((event.clientY - rect.top) / rect.height) * 2 + 1
    );
    
    raycaster = new THREE.Raycaster();
    raycaster.setFromCamera(mouse, camera);
    
    const meshArray = Array.from(realmMeshes.values());
    const intersects = raycaster.intersectObjects(meshArray);
    
    if (intersects.length > 0) {
      const clickedMesh = intersects[0].object as THREE.Mesh;
      const realmName = (clickedMesh.userData as any).realmName as RealmName;
      if (realmName) {
        handleRealmClick(realmName);
      }
    }
  }

  function handleCanvasRightClick(event: MouseEvent) {
    if (!camera || realmMeshes.size === 0) return;
    
    const canvas = event.target as HTMLCanvasElement;
    const rect = canvas.getBoundingClientRect();
    
    mouse = new THREE.Vector2(
      ((event.clientX - rect.left) / rect.width) * 2 - 1,
      -((event.clientY - rect.top) / rect.height) * 2 + 1
    );
    
    raycaster = new THREE.Raycaster();
    raycaster.setFromCamera(mouse, camera);
    
    const meshArray = Array.from(realmMeshes.values());
    const intersects = raycaster.intersectObjects(meshArray);
    
    if (intersects.length > 0) {
      const clickedMesh = intersects[0].object as THREE.Mesh;
      const realmName = (clickedMesh.userData as any).realmName as RealmName;
      if (realmName) {
        handleRealmRightClick(event, realmName);
      }
    }
  }
</script>

<!-- svelte-ignore a11y-click-events-have-key-events -->
<!-- svelte-ignore a11y-no-static-element-interactions -->
<div class="w-full h-full" on:click={handleCanvasClick} on:contextmenu={handleCanvasRightClick}>
  <Canvas rendererParameters={{ preserveDrawingBuffer: true }}>
    <!-- Camera -->
    <T.PerspectiveCamera
      makeDefault
      position={[12, 4, 12]}
      fov={55}
      bind:ref={camera}
    >
      <OrbitControls 
        enableDamping
        maxPolarAngle={Math.PI * 0.7}
        minPolarAngle={Math.PI * 0.2}
        minDistance={8}
        maxDistance={35}
        target={[0, 2, 0]} 
      />
    </T.PerspectiveCamera>

    <!-- Lighting (Dynamic based on active realm effect) -->
    <T.AmbientLight intensity={getAmbientIntensity()} color={getAmbientColor()} />
    <T.DirectionalLight position={[10, 10, 5]} intensity={getDirectionalIntensity()} castShadow />

    <!-- Model -->
    {#if modelName}
      <GLTF 
        url={`/model/${modelName}`} 
        position={[0, 2, 0]} 
        scale={8.5}
      />
    {/if}

    <!-- Background Leaves -->
    <BackgroundLeaves {socialDensity} {productiveDensity} />
    
    <!-- Realm Effect System (replaces WeatherSystem) -->
    <RealmEffectSystem activeRealm={activeRealmEffect} />
    <DoubleClickedRealmEffectSystem activeRealm={activeDoubleClickedRealm} />

    <!-- Realm Markers as clickable spheres (hidden when journal is open) -->
    {#if showRealmMarkers && !hideForJournal}
      {#each realms as realm}
        <T.Group position={realm.position}>
          <!-- Invisible clickable sphere -->
          <T.Mesh
            userData={{ realmName: realm.name }}
            on:create={({ ref }) => {
              realmMeshes.set(realm.name, ref);
            }}
          >
            <T.SphereGeometry args={[0.8, 16, 16]} />
            <T.MeshBasicMaterial transparent opacity={0} />
          </T.Mesh>
          
          <!-- Visual HTML label -->
          <HTML transform>
            <!-- svelte-ignore a11y-click-events-have-key-events -->
            <!-- svelte-ignore a11y-no-static-element-interactions -->
            <div 
              class="realm-marker {activeRealmEffect === realm.name ? 'active' : ''}"
              style={activeRealmEffect === realm.name ? `--realm-color: ${REALM_EFFECTS[realm.name].color}` : ''}
              on:click|stopPropagation={(e) => { console.log('click event on div', realm.name); handleRealmClick(realm.name); }}
              on:dblclick|stopPropagation={(e) => { console.log('dblclick event on div', realm.name); handleRealmDoubleClick(realm.name); }}
              on:contextmenu|stopPropagation={(e) => handleRealmRightClick(e, realm.name)}
              on:mouseenter={() => {
                hoveredRealm = realm.name;
                // Trigger single click effect on hover
                activeRealmEffect = realm.name;
              }}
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
    {/if}

    <!-- Leaf Progress Meter (hidden when journal is open) -->
    {#if goalProgress > 0 && goalType && !hideGoalLeaves && !hideForJournal}
      <LeafProgressMeter 
        progress={goalProgress} 
        {currentValue}
        {targetValue}
        {goalType}
      />
    {/if}
  </Canvas>
</div>

<!-- Active Effect Indicator (hidden when journal is open) -->
{#if activeRealmEffect && !hideForJournal}
  <div class="effect-indicator" style="--realm-color: {REALM_EFFECTS[activeRealmEffect].color}">
    <span class="text-lg">{REALM_EFFECTS[activeRealmEffect].icon}</span>
    <span class="font-medium">{activeRealmEffect}</span>
    <span class="text-xs opacity-70">{REALM_EFFECTS[activeRealmEffect].name}</span>
    <button 
      class="ml-2 px-2 py-1 bg-white/10 hover:bg-white/20 rounded text-xs"
      on:click={() => activeRealmEffect = null}
    >
      ✕
    </button>
  </div>
{/if}

{#if activeDoubleClickedRealm && !hideForJournal}
  <div class="effect-indicator double-clicked" style="--realm-color: {DOUBLE_CLICKED_REALM_EFFECTS[activeDoubleClickedRealm].color}">
    <span class="text-lg">{DOUBLE_CLICKED_REALM_EFFECTS[activeDoubleClickedRealm].icon}</span>
    <span class="font-medium">{activeDoubleClickedRealm}</span>
    <span class="text-xs opacity-70">{DOUBLE_CLICKED_REALM_EFFECTS[activeDoubleClickedRealm].name}</span>
    <button 
      class="ml-2 px-2 py-1 bg-white/10 hover:bg-white/20 rounded text-xs"
      on:click={() => activeDoubleClickedRealm = null}
    >
      ✕
    </button>
  </div>
{/if}

<style>
  .realm-marker {
    cursor: pointer;
    padding: 4px 8px;
    border-radius: 4px;
    text-align: center;
    transition: all 0.3s ease;
    user-select: none;
    pointer-events: auto;
  }

  .realm-marker.active {
    background-color: var(--realm-color, #ffd700);
    box-shadow: 0 0 20px var(--realm-color, #ffd700);
  }

  .text-rune {
    font-size: 1.2rem;
    font-weight: bold;
    color: #ffd700; /* Golden */
    text-shadow: 0 0 10px #ffaa00, 0 0 20px #ffaa00;
    pointer-events: none; /* Ensure clicks pass through to parent */
  }

  .text-english {
    display: block;
    font-size: 1.2rem;
    font-weight: bold;
    color: #ffffff;
    background-color: rgba(0, 0, 0, 0.7);
    padding: 4px 12px;
    border-radius: 4px;
    border: 1px solid #ffd700;
    box-shadow: 0 0 10px #ffd700;
    pointer-events: none; /* Ensure clicks pass through to parent */
  }

  .effect-indicator {
    position: absolute;
    bottom: 80px;
    left: 50%;
    transform: translateX(-50%);
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 8px 16px;
    background: rgba(0, 0, 0, 0.7);
    backdrop-filter: blur(8px);
    border-radius: 9999px;
    border: 1px solid var(--realm-color, #ffd700);
    color: var(--realm-color, #ffd700);
    box-shadow: 0 0 20px var(--realm-color, #ffd700)30;
    z-index: 50;
  }

  .effect-indicator.double-clicked {
    bottom: 130px; /* Stack above the single click indicator */
  }
</style>
